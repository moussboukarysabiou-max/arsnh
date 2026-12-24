-- OAIN DATA — Module sécurisé de dépôt et précontrôle des données
-- ARSNH | Installation complémentaire — à exécuter dans Supabase > SQL Editor.
-- Les dépôts restent en attente de revue. AUCUNE observation n'est publiée par ce module.

BEGIN;

CREATE TABLE IF NOT EXISTS oain.import_submissions (
  submission_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  submitted_by uuid NOT NULL REFERENCES auth.users(id),
  file_name text NOT NULL,
  row_count integer NOT NULL CHECK (row_count BETWEEN 1 AND 5000),
  error_count integer NOT NULL DEFAULT 0,
  warning_count integer NOT NULL DEFAULT 0,
  submission_status text NOT NULL DEFAULT 'pending_review'
    CHECK (submission_status IN ('pending_review','under_review','rejected','approved_for_import')),
  submitted_at timestamptz NOT NULL DEFAULT now(),
  reviewed_by uuid REFERENCES auth.users(id),
  reviewed_at timestamptz,
  review_note text
);

CREATE TABLE IF NOT EXISTS oain.import_submission_rows (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  submission_id uuid NOT NULL REFERENCES oain.import_submissions(submission_id) ON DELETE CASCADE,
  row_number integer NOT NULL,
  raw_data jsonb NOT NULL,
  quality_status text NOT NULL CHECK (quality_status IN ('valid','warning','error')),
  quality_issues jsonb NOT NULL DEFAULT '[]'::jsonb,
  UNIQUE(submission_id,row_number)
);

CREATE INDEX IF NOT EXISTS idx_oain_import_submissions_status
  ON oain.import_submissions(submission_status,submitted_at DESC);
CREATE INDEX IF NOT EXISTS idx_oain_import_rows_submission
  ON oain.import_submission_rows(submission_id,row_number);

ALTER TABLE oain.import_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE oain.import_submission_rows ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON oain.import_submissions,oain.import_submission_rows FROM PUBLIC,anon,authenticated;
GRANT SELECT,INSERT,UPDATE,DELETE ON oain.import_submissions,oain.import_submission_rows TO service_role;

CREATE OR REPLACE FUNCTION public.oain_submit_dataset(p_file_name text,p_rows jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public, oain, auth
AS $$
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
  v_value numeric;
  v_value_status text;
  v_source text;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'Authentification requise.' USING ERRCODE='42501';
  END IF;
  IF NOT EXISTS (
    SELECT 1 FROM oain.user_roles ur
    WHERE ur.user_id=v_user AND ur.is_active=true
      AND ur.app_role IN ('admin','scientific_admin','researcher','analyst','contributor')
  ) THEN
    RAISE EXCEPTION 'Votre compte ne dispose pas du rôle autorisé pour déposer des données.' USING ERRCODE='42501';
  END IF;
  IF p_file_name IS NULL OR length(trim(p_file_name))=0 OR length(p_file_name)>240 THEN
    RAISE EXCEPTION 'Nom de fichier invalide.';
  END IF;
  IF jsonb_typeof(p_rows) <> 'array' THEN
    RAISE EXCEPTION 'Le contenu transmis doit être une liste de lignes.';
  END IF;
  IF jsonb_array_length(p_rows)<1 OR jsonb_array_length(p_rows)>5000 THEN
    RAISE EXCEPTION 'Le fichier doit contenir entre 1 et 5000 lignes de données.';
  END IF;

  INSERT INTO oain.import_submissions(submitted_by,file_name,row_count)
  VALUES(v_user,trim(p_file_name),jsonb_array_length(p_rows))
  RETURNING submission_id INTO v_submission;

  FOR v_row IN SELECT value FROM jsonb_array_elements(p_rows)
  LOOP
    v_num := v_num + 1;
    v_issues := '[]'::jsonb;
    v_iso := upper(trim(COALESCE(v_row->>'iso3','')));
    v_indicator := upper(trim(COALESCE(v_row->>'indicator_code','')));
    v_value_status := lower(trim(COALESCE(v_row->>'value_status','available')));
    v_source := trim(COALESCE(v_row->>'source_reference',''));

    IF v_iso !~ '^[A-Z]{3}$' THEN
      v_issues := v_issues || jsonb_build_array('Code ISO3 absent ou invalide');
    END IF;
    IF v_indicator='' THEN
      v_issues := v_issues || jsonb_build_array('Code indicateur absent');
    END IF;
    IF COALESCE(v_row->>'reference_year','') !~ '^[0-9]{4}$' THEN
      v_issues := v_issues || jsonb_build_array('Année de référence absente ou invalide');
    ELSE
      v_year := (v_row->>'reference_year')::integer;
      IF v_year<1900 OR v_year>extract(year from now())::integer+2 THEN
        v_issues := v_issues || jsonb_build_array('Année hors plage autorisée');
      END IF;
    END IF;
    IF v_value_status NOT IN ('available','not_available','not_applicable','suppressed') THEN
      v_issues := v_issues || jsonb_build_array('Statut de valeur non reconnu');
    END IF;
    IF v_value_status='available' THEN
      IF COALESCE(v_row->>'value','')='' OR COALESCE(v_row->>'value','') !~ '^-?[0-9]+([.,][0-9]+)?$' THEN
        v_issues := v_issues || jsonb_build_array('Valeur numérique absente ou invalide');
      ELSE
        v_value := replace(v_row->>'value',',','.')::numeric;
        IF v_value<0 THEN
          v_issues := v_issues || jsonb_build_array('Valeur négative à vérifier');
        END IF;
      END IF;
    END IF;
    IF trim(COALESCE(v_row->>'unit',''))='' THEN
      v_issues := v_issues || jsonb_build_array('Unité absente');
    END IF;
    IF v_source='' THEN
      v_issues := v_issues || jsonb_build_array('Référence de source absente');
    END IF;

    IF jsonb_array_length(v_issues)>0 THEN
      v_status := 'error';
      v_errors := v_errors + 1;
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
    'message','Dépôt enregistré en zone de contrôle. Aucune donnée n’a été publiée.'
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.oain_admin_list_submissions()
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, oain, auth
AS $$
DECLARE v jsonb;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin','analyst']) THEN
    RAISE EXCEPTION 'Accès réservé aux responsables autorisés.' USING ERRCODE='42501';
  END IF;
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'submission_id',s.submission_id,'file_name',s.file_name,
    'row_count',s.row_count,'error_count',s.error_count,
    'status',s.submission_status,'submitted_at',s.submitted_at,
    'submitted_by',u.email
  ) ORDER BY s.submitted_at DESC),'[]'::jsonb)
  INTO v
  FROM oain.import_submissions s
  LEFT JOIN auth.users u ON u.id=s.submitted_by;
  RETURN v;
END;
$$;

REVOKE ALL ON FUNCTION public.oain_submit_dataset(text,jsonb) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.oain_admin_list_submissions() FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.oain_submit_dataset(text,jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_list_submissions() TO authenticated;

COMMIT;

-- Vérification de l'installation
SELECT table_name FROM information_schema.tables
WHERE table_schema='oain'
AND table_name IN ('import_submissions','import_submission_rows')
ORDER BY table_name;
SELECT routine_name FROM information_schema.routines
WHERE routine_schema='public'
AND routine_name IN ('oain_submit_dataset','oain_admin_list_submissions')
ORDER BY routine_name;
