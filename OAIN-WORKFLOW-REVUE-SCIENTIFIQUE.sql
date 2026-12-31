-- OAIN DATA — Workflow institutionnel de revue, intégration et validation
-- ARSNH | 31 décembre 2026
-- Prérequis : OAIN-MODULE-DEPOT-SECURISE.sql et OAIN-CONSOLE-ADMIN-SECURISEE.sql.
-- Aucune publication automatique. Les fonctions sensibles vérifient le rôle côté serveur.
BEGIN;
CREATE UNIQUE INDEX IF NOT EXISTS oain_observations_natural_key_uidx
ON oain.observations(dataset_id,indicator_id,country_id,reference_year,geographic_level,(COALESCE(geographic_name,'')),source_reference);
CREATE OR REPLACE FUNCTION public.oain_admin_get_submission(p_submission_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE v jsonb;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin','analyst']) THEN
    RAISE EXCEPTION 'Accès réservé aux responsables autorisés.' USING ERRCODE='42501';
  END IF;
  SELECT jsonb_build_object(
    'submission',jsonb_build_object(
      'submission_id',s.submission_id,'file_name',s.file_name,'row_count',s.row_count,
      'error_count',s.error_count,'warning_count',s.warning_count,'status',s.submission_status,
      'submitted_at',s.submitted_at,'reviewed_at',s.reviewed_at,'review_note',s.review_note
    ),
    'rows',COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'row_number',r.row_number,'quality_status',r.quality_status,
        'quality_issues',r.quality_issues,'raw_data',r.raw_data
      ) ORDER BY r.row_number)
      FROM oain.import_submission_rows r WHERE r.submission_id=s.submission_id
    ),'[]'::jsonb)
  ) INTO v
  FROM oain.import_submissions s WHERE s.submission_id=p_submission_id;
  IF v IS NULL THEN RAISE EXCEPTION 'Dépôt introuvable.'; END IF;
  RETURN v;
END;
$function$


CREATE OR REPLACE FUNCTION public.oain_admin_integrate_submission(p_submission_id uuid, p_source_id bigint, p_dataset_code text, p_dataset_title text, p_description text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE
  v_sub oain.import_submissions%ROWTYPE;
  v_source oain.data_sources%ROWTYPE;
  v_dataset_id bigint;
  v_row record;
  v_country_id integer;
  v_indicator_id bigint;
  v_expected_unit text;
  v_expected_method text;
  v_iso text;
  v_indicator text;
  v_year integer;
  v_status text;
  v_value numeric;
  v_geo text;
  v_geo_name text;
  v_estimate text;
  v_method text;
  v_num numeric;
  v_den numeric;
  v_ci_low numeric;
  v_ci_high numeric;
  v_weighted boolean;
  v_min_year integer;
  v_max_year integer;
  v_count integer := 0;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin']) THEN
    RAISE EXCEPTION 'Intégration réservée à l’administrateur ou au responsable scientifique.' USING ERRCODE='42501';
  END IF;
  IF p_dataset_code IS NULL OR p_dataset_code !~ '^[A-Z0-9][A-Z0-9._-]{2,79}$' THEN
    RAISE EXCEPTION 'Code du jeu de données invalide.';
  END IF;
  IF p_dataset_title IS NULL OR length(btrim(p_dataset_title))<5 OR length(p_dataset_title)>240 THEN
    RAISE EXCEPTION 'Titre du jeu de données invalide.';
  END IF;
  SELECT * INTO v_sub FROM oain.import_submissions WHERE submission_id=p_submission_id FOR UPDATE;
  IF NOT FOUND OR v_sub.submission_status<>'under_review' THEN
    RAISE EXCEPTION 'Le dépôt doit d’abord être placé explicitement en revue scientifique.';
  END IF;
  IF v_sub.error_count<>0 OR
     (SELECT count(*) FROM oain.import_submission_rows WHERE submission_id=p_submission_id)<>v_sub.row_count OR
     EXISTS (SELECT 1 FROM oain.import_submission_rows WHERE submission_id=p_submission_id AND quality_status<>'valid') THEN
    RAISE EXCEPTION 'Toutes les lignes doivent être présentes et sans erreur bloquante.';
  END IF;
  SELECT * INTO v_source FROM oain.data_sources WHERE source_id=p_source_id FOR SHARE;
  IF NOT FOUND OR v_source.verification_status<>'verified' THEN
    RAISE EXCEPTION 'La source doit être vérifiée explicitement avant intégration.';
  END IF;
  IF EXISTS (SELECT 1 FROM oain.datasets WHERE dataset_code=p_dataset_code) THEN
    RAISE EXCEPTION 'Ce code de jeu de données existe déjà.';
  END IF;
  SELECT min((raw_data->>'reference_year')::integer),max((raw_data->>'reference_year')::integer)
  INTO v_min_year,v_max_year FROM oain.import_submission_rows WHERE submission_id=p_submission_id;
  INSERT INTO oain.datasets(source_id,dataset_code,dataset_title,description,reference_period_start,reference_period_end,dataset_status)
  VALUES(p_source_id,p_dataset_code,btrim(p_dataset_title),NULLIF(btrim(COALESCE(p_description,'')),''),make_date(v_min_year,1,1),make_date(v_max_year,12,31),'prechecked')
  RETURNING dataset_id INTO v_dataset_id;
  FOR v_row IN SELECT row_number,raw_data FROM oain.import_submission_rows WHERE submission_id=p_submission_id ORDER BY row_number LOOP
    v_iso:=upper(trim(COALESCE(v_row.raw_data->>'country_iso3',v_row.raw_data->>'iso3','')));
    v_indicator:=upper(trim(COALESCE(v_row.raw_data->>'indicator_code','')));
    v_year:=(v_row.raw_data->>'reference_year')::integer;
    v_status:=lower(trim(COALESCE(v_row.raw_data->>'value_status','available')));
    v_geo:=lower(trim(COALESCE(v_row.raw_data->>'geographic_level','national')));
    v_geo_name:=NULLIF(trim(COALESCE(v_row.raw_data->>'geographic_name','')),'');
    v_estimate:=lower(trim(v_row.raw_data->>'estimate_type'));
    v_method:=trim(v_row.raw_data->>'methodology_version');
    v_value:=CASE WHEN v_status='available' THEN replace(v_row.raw_data->>'value',',','.')::numeric ELSE NULL END;
    v_num:=CASE WHEN NULLIF(v_row.raw_data->>'numerator','') IS NULL THEN NULL ELSE replace(v_row.raw_data->>'numerator',',','.')::numeric END;
    v_den:=CASE WHEN NULLIF(v_row.raw_data->>'denominator','') IS NULL THEN NULL ELSE replace(v_row.raw_data->>'denominator',',','.')::numeric END;
    v_ci_low:=CASE WHEN NULLIF(v_row.raw_data->>'ci_lower','') IS NULL THEN NULL ELSE replace(v_row.raw_data->>'ci_lower',',','.')::numeric END;
    v_ci_high:=CASE WHEN NULLIF(v_row.raw_data->>'ci_upper','') IS NULL THEN NULL ELSE replace(v_row.raw_data->>'ci_upper',',','.')::numeric END;
    v_weighted:=CASE WHEN lower(COALESCE(v_row.raw_data->>'is_weighted','')) IN ('true','1','yes','oui') THEN true WHEN lower(COALESCE(v_row.raw_data->>'is_weighted','')) IN ('false','0','no','non') THEN false ELSE NULL END;
    SELECT country_id INTO v_country_id FROM oain.countries WHERE iso3=v_iso AND is_active;
    SELECT indicator_id,unit,methodology_version INTO v_indicator_id,v_expected_unit,v_expected_method FROM oain.indicators WHERE indicator_code=v_indicator AND is_active;
    IF v_country_id IS NULL OR v_indicator_id IS NULL THEN RAISE EXCEPTION 'Ligne % : pays ou indicateur non reconnu.',v_row.row_number; END IF;
    IF lower(trim(v_row.raw_data->>'unit'))<>lower(v_expected_unit) THEN RAISE EXCEPTION 'Ligne % : unité différente du catalogue.',v_row.row_number; END IF;
    IF v_expected_method IS NOT NULL AND v_method<>v_expected_method THEN RAISE EXCEPTION 'Ligne % : version méthodologique différente du catalogue.',v_row.row_number; END IF;
    INSERT INTO oain.dataset_countries(dataset_id,country_id) VALUES(v_dataset_id,v_country_id) ON CONFLICT DO NOTHING;
    INSERT INTO oain.observations(dataset_id,indicator_id,country_id,reference_year,geographic_level,geographic_name,estimate_type,value,unit,numerator,denominator,ci_lower,ci_upper,is_weighted,methodology_version,source_reference,value_status,validation_status)
    VALUES(v_dataset_id,v_indicator_id,v_country_id,v_year,v_geo,v_geo_name,v_estimate,v_value,v_expected_unit,v_num,v_den,v_ci_low,v_ci_high,v_weighted,v_method,trim(v_row.raw_data->>'source_reference'),v_status,'prechecked');
    v_count:=v_count+1;
  END LOOP;
  UPDATE oain.import_submissions SET submission_status='approved_for_import',reviewed_by=auth.uid(),reviewed_at=now(),
    review_note='Intégré en statut précontrôlé ; validation scientifique distincte encore requise.'
  WHERE submission_id=p_submission_id;
  INSERT INTO oain.audit_logs(actor_id,action,object_type,object_id,details)
  VALUES(auth.uid(),'SUBMISSION_INTEGRATED','import_submissions',p_submission_id::text,
    jsonb_build_object('dataset_id',v_dataset_id,'dataset_code',p_dataset_code,'source_id',p_source_id,'observations',v_count,'dataset_status','prechecked'));
  RETURN jsonb_build_object('submission_id',p_submission_id,'dataset_id',v_dataset_id,'dataset_code',p_dataset_code,'observations_integrated',v_count,'dataset_status','prechecked',
    'message','Intégration effectuée en statut précontrôlé. Validation scientifique et autorisation de diffusion distinctes.');
END;
$function$


CREATE OR REPLACE FUNCTION public.oain_admin_list_sources()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE v jsonb;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin','analyst']) THEN
    RAISE EXCEPTION 'Accès réservé aux responsables autorisés.' USING ERRCODE='42501';
  END IF;
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'source_id',s.source_id,'name',s.source_name,'type',s.source_type,
    'url',s.official_url,'status',s.verification_status,'notes',s.notes,
    'organization',o.name
  ) ORDER BY s.source_name),'[]'::jsonb)
  INTO v
  FROM oain.data_sources s LEFT JOIN oain.organizations o ON o.organization_id=s.organization_id;
  RETURN v;
END;
$function$


CREATE OR REPLACE FUNCTION public.oain_admin_review_submission(p_submission_id uuid, p_decision text, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE v_status text;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin']) THEN
    RAISE EXCEPTION 'Seul un administrateur ou responsable scientifique peut statuer sur un dépôt.' USING ERRCODE='42501';
  END IF;
  IF p_decision NOT IN ('under_review','rejected') THEN
    RAISE EXCEPTION 'Décision non autorisée : utiliser under_review ou rejected.';
  END IF;
  IF p_note IS NULL OR length(btrim(p_note))<15 OR length(p_note)>2000 THEN
    RAISE EXCEPTION 'Une justification de revue d’au moins 15 caractères est obligatoire.';
  END IF;
  UPDATE oain.import_submissions
  SET submission_status=p_decision,reviewed_by=auth.uid(),reviewed_at=now(),review_note=btrim(p_note)
  WHERE submission_id=p_submission_id
    AND submission_status IN ('pending_review','under_review');
  IF NOT FOUND THEN RAISE EXCEPTION 'Dépôt introuvable ou déjà traité.'; END IF;
  INSERT INTO oain.audit_logs(actor_id,action,object_type,object_id,details)
  VALUES(auth.uid(),'SUBMISSION_REVIEWED','import_submissions',p_submission_id::text,
    jsonb_build_object('decision',p_decision,'note',btrim(p_note)));
  RETURN jsonb_build_object('submission_id',p_submission_id,'status',p_decision,'reviewed_at',now());
END;
$function$


CREATE OR REPLACE FUNCTION public.oain_admin_update_source_verification(p_source_id bigint, p_status text, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE v_url text; v_name text;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin']) THEN
    RAISE EXCEPTION 'Seul un administrateur ou responsable scientifique peut vérifier une source.' USING ERRCODE='42501';
  END IF;
  IF p_status NOT IN ('in_review','verified','rejected') THEN
    RAISE EXCEPTION 'Statut de vérification non autorisé.';
  END IF;
  IF p_note IS NULL OR length(btrim(p_note))<20 OR length(p_note)>2000 THEN
    RAISE EXCEPTION 'Documentez la vérification (au moins 20 caractères).';
  END IF;
  SELECT official_url,source_name INTO v_url,v_name FROM oain.data_sources WHERE source_id=p_source_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Source introuvable.'; END IF;
  IF p_status='verified' AND (v_url IS NULL OR v_url !~* '^https://') THEN
    RAISE EXCEPTION 'Une URL institutionnelle HTTPS doit être renseignée avant vérification.';
  END IF;
  UPDATE oain.data_sources
  SET verification_status=p_status,
      verified_at=CASE WHEN p_status='verified' THEN now() ELSE NULL END,
      notes=btrim(p_note)
  WHERE source_id=p_source_id;
  INSERT INTO oain.audit_logs(actor_id,action,object_type,object_id,details)
  VALUES(auth.uid(),'SOURCE_VERIFICATION_UPDATED','data_sources',p_source_id::text,
    jsonb_build_object('source',v_name,'status',p_status,'note',btrim(p_note),'official_url',v_url));
  RETURN jsonb_build_object('source_id',p_source_id,'name',v_name,'status',p_status);
END;
$function$


CREATE OR REPLACE FUNCTION public.oain_admin_validate_dataset(p_dataset_id bigint, p_validation_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE v_dataset oain.datasets%ROWTYPE; v_total integer; v_source_status text;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin']) THEN
    RAISE EXCEPTION 'Validation réservée à l’administrateur ou au responsable scientifique.' USING ERRCODE='42501';
  END IF;
  IF p_validation_note IS NULL OR length(btrim(p_validation_note))<30 OR length(p_validation_note)>3000 THEN
    RAISE EXCEPTION 'Une justification scientifique détaillée (30 caractères minimum) est obligatoire.';
  END IF;
  SELECT * INTO v_dataset FROM oain.datasets WHERE dataset_id=p_dataset_id FOR UPDATE;
  IF NOT FOUND OR v_dataset.dataset_status NOT IN ('prechecked','in_review') THEN
    RAISE EXCEPTION 'Jeu de données introuvable ou non éligible à la validation.';
  END IF;
  SELECT verification_status INTO v_source_status FROM oain.data_sources WHERE source_id=v_dataset.source_id;
  IF v_source_status<>'verified' THEN RAISE EXCEPTION 'La source institutionnelle doit être vérifiée.'; END IF;
  SELECT count(*)::integer INTO v_total FROM oain.observations WHERE dataset_id=p_dataset_id;
  IF v_total=0 THEN RAISE EXCEPTION 'Aucune observation à valider.'; END IF;
  IF EXISTS (
    SELECT 1 FROM oain.observations ob
    JOIN oain.indicators ind ON ind.indicator_id=ob.indicator_id
    WHERE ob.dataset_id=p_dataset_id AND (
      ob.validation_status<>'prechecked'
      OR ob.unit IS DISTINCT FROM ind.unit
      OR ob.methodology_version IS DISTINCT FROM ind.methodology_version
      OR (ob.value_status='available' AND ob.value IS NULL)
      OR (ob.denominator IS NOT NULL AND ob.denominator<=0)
      OR (ob.numerator IS NOT NULL AND ob.denominator IS NOT NULL AND ob.numerator>ob.denominator)
      OR (ob.ci_lower IS NOT NULL AND ob.ci_upper IS NOT NULL AND ob.ci_lower>ob.ci_upper)
      OR ob.source_reference IS NULL OR btrim(ob.source_reference)=''
      OR NOT EXISTS (SELECT 1 FROM oain.dataset_countries dc WHERE dc.dataset_id=ob.dataset_id AND dc.country_id=ob.country_id)
    )
  ) THEN RAISE EXCEPTION 'Le contrôle de cohérence comporte encore des anomalies ; validation refusée.'; END IF;
  UPDATE oain.observations SET validation_status='validated',validated_at=now() WHERE dataset_id=p_dataset_id;
  UPDATE oain.datasets SET dataset_status='validated',updated_at=now() WHERE dataset_id=p_dataset_id;
  INSERT INTO oain.audit_logs(actor_id,action,object_type,object_id,details)
  VALUES(auth.uid(),'DATASET_SCIENTIFICALLY_VALIDATED','datasets',p_dataset_id::text,
    jsonb_build_object('dataset_code',v_dataset.dataset_code,'observations',v_total,'validation_note',btrim(p_validation_note),'source_id',v_dataset.source_id));
  RETURN jsonb_build_object('dataset_id',p_dataset_id,'dataset_code',v_dataset.dataset_code,'observations_validated',v_total,
    'dataset_status','validated','publication_status','not_authorized_by_this_action',
    'message','Validation scientifique enregistrée. Cette opération n’autorise pas à elle seule une publication publique.');
END;
$function$


CREATE OR REPLACE FUNCTION public.oain_submit_dataset(p_file_name text, p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE
  v_user uuid := auth.uid();
  v_submission uuid;
  v_row jsonb;
  v_issues jsonb;
  v_status text;
  v_num integer := 0;
  v_errors integer := 0;
  v_warnings integer := 0;
  v_iso text;
  v_indicator text;
  v_year integer;
  v_value text;
  v_value_status text;
  v_source text;
  v_unit text;
  v_expected_unit text;
  v_method text;
  v_expected_method text;
  v_geo text;
  v_estimate text;
  v_key text;
  v_seen text[] := ARRAY[]::text[];
  v_numerator numeric;
  v_denominator numeric;
  v_ci_lower numeric;
  v_ci_upper numeric;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'Authentification requise.' USING ERRCODE='42501';
  END IF;
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin','researcher','analyst','contributor']) THEN
    RAISE EXCEPTION 'Votre compte ne dispose pas du rôle autorisé pour déposer des données.' USING ERRCODE='42501';
  END IF;
  IF p_file_name IS NULL OR length(trim(p_file_name))=0 OR length(p_file_name)>240 THEN
    RAISE EXCEPTION 'Nom de fichier invalide.';
  END IF;
  IF jsonb_typeof(p_rows) <> 'array' OR jsonb_array_length(p_rows)<1 OR jsonb_array_length(p_rows)>5000 THEN
    RAISE EXCEPTION 'Le dépôt doit contenir entre 1 et 5 000 lignes structurées.'; 
  END IF;

  INSERT INTO oain.import_submissions(submitted_by,file_name,row_count)
  VALUES(v_user,trim(p_file_name),jsonb_array_length(p_rows))
  RETURNING submission_id INTO v_submission;

  FOR v_row IN SELECT value FROM jsonb_array_elements(p_rows) AS x(value)
  LOOP
    v_num := v_num + 1;
    v_issues := '[]'::jsonb;
    v_iso := upper(trim(COALESCE(v_row->>'country_iso3',v_row->>'iso3','')));
    v_indicator := upper(trim(COALESCE(v_row->>'indicator_code','')));
    v_value_status := lower(trim(COALESCE(v_row->>'value_status','available')));
    v_source := trim(COALESCE(v_row->>'source_reference',''));
    v_unit := trim(COALESCE(v_row->>'unit',''));
    v_method := trim(COALESCE(v_row->>'methodology_version',''));
    v_value := trim(COALESCE(v_row->>'value',''));
    v_geo := lower(trim(COALESCE(v_row->>'geographic_level','national')));
    v_estimate := lower(trim(COALESCE(v_row->>'estimate_type','')));

    IF v_iso !~ '^[A-Z]{3}$' THEN
      v_issues := v_issues || jsonb_build_array('Code ISO3 absent ou invalide');
    ELSIF NOT EXISTS (SELECT 1 FROM oain.countries c WHERE c.iso3=v_iso AND c.is_active) THEN
      v_issues := v_issues || jsonb_build_array('Code ISO3 inconnu du référentiel OAIN');
    END IF;

    IF v_indicator='' THEN
      v_issues := v_issues || jsonb_build_array('Code indicateur absent');
    ELSIF NOT EXISTS (SELECT 1 FROM oain.indicators i WHERE i.indicator_code=v_indicator AND i.is_active) THEN
      v_issues := v_issues || jsonb_build_array('Indicateur absent du catalogue actif OAIN');
    ELSE
      SELECT i.unit,i.methodology_version INTO v_expected_unit,v_expected_method
      FROM oain.indicators i WHERE i.indicator_code=v_indicator AND i.is_active;
      IF v_unit='' OR lower(v_unit)<>lower(v_expected_unit) THEN
        v_issues := v_issues || jsonb_build_array('Unité différente du catalogue : unité attendue « '||v_expected_unit||' »');
      END IF;
      IF v_method='' THEN
        v_issues := v_issues || jsonb_build_array('Version méthodologique absente');
      ELSIF v_expected_method IS NOT NULL AND v_method<>v_expected_method THEN
        v_issues := v_issues || jsonb_build_array('Version méthodologique différente de la référence du catalogue : documenter l’écart');
      END IF;
    END IF;

    IF COALESCE(v_row->>'reference_year','') !~ '^[0-9]{4}$' THEN
      v_issues := v_issues || jsonb_build_array('Année de référence absente ou invalide');
    ELSE
      v_year := (v_row->>'reference_year')::integer;
      IF v_year<1900 OR v_year>extract(year from now())::integer+2 THEN
        v_issues := v_issues || jsonb_build_array('Année hors plage autorisée');
      END IF;
    END IF;

    IF v_value_status NOT IN ('available','not_collected','not_published','missing','suppressed') THEN
      v_issues := v_issues || jsonb_build_array('Statut de valeur non reconnu par le référentiel OAIN');
    ELSIF v_value_status='available' THEN
      IF v_value='' OR v_value !~ '^-?[0-9]+([.,][0-9]+)?$' THEN
        v_issues := v_issues || jsonb_build_array('Valeur numérique absente ou invalide pour une observation disponible');
      END IF;
    ELSIF v_value<>'' THEN
      v_issues := v_issues || jsonb_build_array('Une valeur numérique ne doit pas être fournie pour un statut non disponible');
    END IF;

    IF v_source='' THEN
      v_issues := v_issues || jsonb_build_array('Référence précise de la source absente');
    END IF;

    IF v_geo NOT IN ('national','region','district','community','facility','other') THEN
      v_issues := v_issues || jsonb_build_array('Niveau géographique non reconnu');
    END IF;
    IF v_estimate NOT IN ('point','median','mean','prevalence','incidence','count','other') THEN
      v_issues := v_issues || jsonb_build_array('Type d’estimation absent ou non reconnu');
    END IF;

    IF COALESCE(v_row->>'numerator','')<>'' THEN
      IF (v_row->>'numerator') !~ '^-?[0-9]+([.,][0-9]+)?$' THEN
        v_issues := v_issues || jsonb_build_array('Numérateur non numérique');
      ELSE v_numerator := replace(v_row->>'numerator',',','.')::numeric; END IF;
    ELSE v_numerator := NULL; END IF;
    IF COALESCE(v_row->>'denominator','')<>'' THEN
      IF (v_row->>'denominator') !~ '^-?[0-9]+([.,][0-9]+)?$' THEN
        v_issues := v_issues || jsonb_build_array('Dénominateur non numérique');
      ELSE v_denominator := replace(v_row->>'denominator',',','.')::numeric; END IF;
    ELSE v_denominator := NULL; END IF;
    IF v_denominator IS NOT NULL AND v_denominator<=0 THEN
      v_issues := v_issues || jsonb_build_array('Le dénominateur doit être strictement positif');
    END IF;
    IF v_numerator IS NOT NULL AND v_denominator IS NOT NULL AND v_numerator>v_denominator THEN
      v_issues := v_issues || jsonb_build_array('Le numérateur dépasse le dénominateur');
    END IF;

    IF COALESCE(v_row->>'ci_lower','')<>'' AND (v_row->>'ci_lower') !~ '^-?[0-9]+([.,][0-9]+)?$' THEN
      v_issues := v_issues || jsonb_build_array('Borne inférieure de l’intervalle de confiance invalide');
    ELSE v_ci_lower := CASE WHEN COALESCE(v_row->>'ci_lower','')='' THEN NULL ELSE replace(v_row->>'ci_lower',',','.')::numeric END; END IF;
    IF COALESCE(v_row->>'ci_upper','')<>'' AND (v_row->>'ci_upper') !~ '^-?[0-9]+([.,][0-9]+)?$' THEN
      v_issues := v_issues || jsonb_build_array('Borne supérieure de l’intervalle de confiance invalide');
    ELSE v_ci_upper := CASE WHEN COALESCE(v_row->>'ci_upper','')='' THEN NULL ELSE replace(v_row->>'ci_upper',',','.')::numeric END; END IF;
    IF v_ci_lower IS NOT NULL AND v_ci_upper IS NOT NULL AND v_ci_lower>v_ci_upper THEN
      v_issues := v_issues || jsonb_build_array('Intervalle de confiance inversé');
    END IF;

    v_key := concat_ws('|',v_iso,v_indicator,COALESCE(v_year::text,''),v_geo,COALESCE(v_row->>'geographic_name',''),COALESCE(v_source,''));
    IF v_key=ANY(v_seen) THEN
      v_issues := v_issues || jsonb_build_array('Doublon dans le fichier pour le même pays, indicateur, année et territoire');
    ELSE v_seen := array_append(v_seen,v_key); END IF;

    IF jsonb_array_length(v_issues)>0 THEN
      v_status := 'error'; v_errors := v_errors + 1;
    ELSE
      v_status := 'valid';
    END IF;

    INSERT INTO oain.import_submission_rows(submission_id,row_number,raw_data,quality_status,quality_issues)
    VALUES(v_submission,v_num,v_row,v_status,v_issues);
  END LOOP;

  UPDATE oain.import_submissions
  SET error_count=v_errors,warning_count=v_warnings
  WHERE submission_id=v_submission;

  INSERT INTO oain.audit_logs(actor_id,action,object_type,object_id,details)
  VALUES(v_user,'DATASET_SUBMITTED','import_submissions',v_submission::text,
    jsonb_build_object('file_name',trim(p_file_name),'rows',v_num,'errors',v_errors));

  RETURN jsonb_build_object(
    'submission_id',v_submission,'file_name',trim(p_file_name),
    'rows_received',v_num,'error_count',v_errors,
    'status','pending_review',
    'message','Dépôt enregistré en zone de contrôle. Aucune observation n’a été intégrée ou publiée.'
  );
END;
$function$


REVOKE ALL ON FUNCTION public.oain_submit_dataset(text,jsonb) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.oain_admin_list_sources() FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.oain_admin_get_submission(uuid) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.oain_admin_review_submission(uuid,text,text) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.oain_admin_update_source_verification(bigint,text,text) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.oain_admin_integrate_submission(uuid,bigint,text,text,text) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.oain_admin_validate_dataset(bigint,text) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.oain_submit_dataset(text,jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_list_sources() TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_get_submission(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_review_submission(uuid,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_update_source_verification(bigint,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_integrate_submission(uuid,bigint,text,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_validate_dataset(bigint,text) TO authenticated;
CREATE OR REPLACE FUNCTION public.oain_admin_list_datasets()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'oain', 'auth'
AS $function$
DECLARE v jsonb;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin','analyst']) THEN
    RAISE EXCEPTION 'Accès réservé aux responsables autorisés.' USING ERRCODE='42501';
  END IF;
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'dataset_id',d.dataset_id,'code',d.dataset_code,'title',d.dataset_title,
    'status',d.dataset_status,'source_id',d.source_id,'source_name',s.source_name,
    'observations',(SELECT count(*) FROM oain.observations ob WHERE ob.dataset_id=d.dataset_id),
    'updated_at',d.updated_at
  ) ORDER BY d.updated_at DESC),'[]'::jsonb)
  INTO v FROM oain.datasets d JOIN oain.data_sources s ON s.source_id=d.source_id;
  RETURN v;
END;
$function$

REVOKE ALL ON FUNCTION public.oain_admin_list_datasets() FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.oain_admin_list_datasets() TO authenticated;

-- JME March 2026 catalogue: source stays in review; no third-party data copied or published.
INSERT INTO oain.indicators(domain_id,indicator_code,indicator_name,definition,unit,reference_standard,methodology_version,is_active)
VALUES
(2,'SEVERE_WASTING_U5','Prévalence de l’émaciation sévère chez les enfants de moins de 5 ans','Proportion des enfants âgés de 0 à 59 mois dont le poids-pour-taille ou poids-pour-longueur est inférieur à -3 écarts-types de la médiane des normes OMS de croissance de l’enfant.','Pourcentage','WHO Child Growth Standards (2006); UNICEF-WHO-World Bank Joint Child Malnutrition Estimates (JME), édition mars 2026.','WHO-CGS-2006',true),
(2,'OVERWEIGHT_U5','Prévalence du surpoids chez les enfants de moins de 5 ans','Proportion des enfants âgés de 0 à 59 mois dont le poids-pour-taille ou poids-pour-longueur est supérieur à +2 écarts-types de la médiane des normes OMS de croissance de l’enfant.','Pourcentage','WHO Child Growth Standards (2006); UNICEF-WHO-World Bank Joint Child Malnutrition Estimates (JME), édition mars 2026.','WHO-CGS-2006',true)
ON CONFLICT(indicator_code) DO UPDATE SET indicator_name=EXCLUDED.indicator_name,definition=EXCLUDED.definition,unit=EXCLUDED.unit,reference_standard=EXCLUDED.reference_standard,methodology_version=EXCLUDED.methodology_version,is_active=true;

INSERT INTO oain.data_sources(organization_id,source_name,source_type,official_url,verification_status,notes)
SELECT 2,'UNICEF–OMS–Banque mondiale — Joint Child Malnutrition Estimates (JME), édition mars 2026 — données d’enquêtes harmonisées','institutional',
'https://www.who.int/teams/nutrition-and-food-safety/monitoring-nutritional-status-and-food-safety-and-events/joint-child-malnutrition-estimates/latest-estimates',
'in_review','Source officielle hébergée par l’OMS; édition mars 2026. Les données d’enquêtes proviennent de rapports nationaux et de sources tierces identifiées dans le classeur. Provenance institutionnelle vérifiée; droits de redistribution et conditions applicables aux composantes tierces à clarifier avant intégration ou diffusion dans OAIN.'
WHERE NOT EXISTS (SELECT 1 FROM oain.data_sources WHERE source_name='UNICEF–OMS–Banque mondiale — Joint Child Malnutrition Estimates (JME), édition mars 2026 — données d’enquêtes harmonisées');

INSERT INTO oain.datasets(source_id,dataset_code,dataset_title,description,reference_period_start,reference_period_end,publication_year,source_url,dataset_status)
SELECT s.source_id,'JME_2026_AFRICA_AGEADJ_SURVEYS','JME mars 2026 — données d’enquêtes harmonisées, Afrique, onglet Age-Adjusted',
'Fiche de catalogage uniquement. Sous-ensemble Afrique : 54 pays, période de référence observée 1985–2024. Les valeurs Age-Adjusted peuvent différer des résultats des rapports nationaux en raison des ajustements documentés dans Notes. Aucune observation n’est copiée dans OAIN tant que les droits sur les composantes tierces ne sont pas clarifiés.',
make_date(1985,1,1),make_date(2024,12,31),2026,
'https://cdn.who.int/media/docs/default-source/child-growth/child-growth-standards/jme-database-march2026-edition.xlsx?sfvrsn=19e265c4_3','draft'
FROM oain.data_sources s
WHERE s.source_name='UNICEF–OMS–Banque mondiale — Joint Child Malnutrition Estimates (JME), édition mars 2026 — données d’enquêtes harmonisées'
AND NOT EXISTS (SELECT 1 FROM oain.datasets d WHERE d.dataset_code='JME_2026_AFRICA_AGEADJ_SURVEYS');

INSERT INTO oain.datasets(source_id,dataset_code,dataset_title,description,reference_period_start,reference_period_end,publication_year,source_url,dataset_status)
SELECT s.source_id,'JME_2026_AFRICA_MODELLED_STUNTING_OVERWEIGHT','JME mars 2026 — estimations modélisées de retard de croissance et surpoids, Afrique',
'Fiche de catalogage uniquement. Série modélisée distincte des données d’enquête, couvrant 2000–2024 avec estimations ponctuelles, limites d’incertitude et désagrégations par sexe. Aucune valeur modélisée n’est copiée dans OAIN tant que les droits de réutilisation ne sont pas clarifiés.',
make_date(2000,1,1),make_date(2024,12,31),2026,
'https://cdn.who.int/media/docs/default-source/child-growth/child-growth-standards/jme-country-estimates-march2026.xlsx?sfvrsn=65301f6b_3','draft'
FROM oain.data_sources s
WHERE s.source_name='UNICEF–OMS–Banque mondiale — Joint Child Malnutrition Estimates (JME), édition mars 2026 — données d’enquêtes harmonisées'
AND NOT EXISTS (SELECT 1 FROM oain.datasets d WHERE d.dataset_code='JME_2026_AFRICA_MODELLED_STUNTING_OVERWEIGHT');

COMMIT;
-- Vérification : les sept fonctions et l'index unique doivent être présents.
SELECT routine_name FROM information_schema.routines WHERE routine_schema='public'
AND routine_name IN ('oain_submit_dataset','oain_admin_list_sources','oain_admin_get_submission','oain_admin_review_submission','oain_admin_update_source_verification','oain_admin_integrate_submission','oain_admin_validate_dataset')
ORDER BY routine_name;
SELECT indexname FROM pg_indexes WHERE schemaname='oain' AND indexname='oain_observations_natural_key_uidx';
