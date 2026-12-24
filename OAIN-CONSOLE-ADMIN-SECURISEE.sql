-- OAIN DATA — Console d'administration sécurisée
-- ARSNH | 24 décembre 2026
-- À exécuter une seule fois dans Supabase > SQL Editor.
-- Authentification obligatoire ; contrôle du rôle côté PostgreSQL.
-- Aucune clé secrète n'est stockée dans ce fichier.

BEGIN;

CREATE SCHEMA IF NOT EXISTS oain;

CREATE TABLE IF NOT EXISTS oain.user_roles (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  app_role text NOT NULL CHECK (app_role IN
    ('admin','scientific_admin','researcher','analyst','contributor','public_reader')),
  is_active boolean NOT NULL DEFAULT true,
  assigned_by uuid REFERENCES auth.users(id),
  assigned_at timestamptz NOT NULL DEFAULT now(),
  notes text
);

ALTER TABLE oain.user_roles ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON oain.user_roles FROM PUBLIC, anon, authenticated;
GRANT SELECT ON oain.user_roles TO authenticated;
GRANT ALL ON oain.user_roles TO service_role;

DROP POLICY IF EXISTS user_roles_read_own ON oain.user_roles;
CREATE POLICY user_roles_read_own ON oain.user_roles
  FOR SELECT TO authenticated USING (user_id = auth.uid());

CREATE INDEX IF NOT EXISTS idx_oain_user_roles_role_active
  ON oain.user_roles(app_role, is_active);

-- Vérifie le rôle actif de la session JWT courante.
CREATE OR REPLACE FUNCTION public.oain_has_role(p_roles text[])
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, oain, auth
AS $$
  SELECT EXISTS (
    SELECT 1 FROM oain.user_roles ur
    WHERE ur.user_id = auth.uid()
      AND ur.is_active = true
      AND ur.app_role = ANY(p_roles)
  );
$$;

-- Vue synthétique réservée aux responsables autorisés.
CREATE OR REPLACE FUNCTION public.oain_admin_overview()
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, oain, auth
AS $$
DECLARE v jsonb;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin','scientific_admin','analyst']) THEN
    RAISE EXCEPTION 'Accès administrateur refusé.' USING ERRCODE = '42501';
  END IF;

  SELECT jsonb_build_object(
    'generated_at', now(),
    'countries', (SELECT count(*) FROM oain.countries WHERE is_active),
    'indicators', (SELECT count(*) FROM oain.indicators WHERE is_active),
    'sources_total', (SELECT count(*) FROM oain.data_sources),
    'sources_verified', (SELECT count(*) FROM oain.data_sources WHERE verification_status='verified'),
    'datasets_total', (SELECT count(*) FROM oain.datasets),
    'datasets_validated', (SELECT count(*) FROM oain.datasets WHERE dataset_status='validated'),
    'observations_total', (SELECT count(*) FROM oain.observations),
    'observations_validated', (SELECT count(*) FROM oain.observations WHERE validation_status='validated' AND value_status='available'),
    'imports', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'import_id',q.import_id,'file_name',q.file_name,'status',q.import_status,
        'rows_received',q.rows_received,'started_at',q.started_at
      ) ORDER BY q.started_at DESC)
      FROM (SELECT import_id,file_name,import_status,rows_received,started_at
            FROM oain.import_batches ORDER BY started_at DESC LIMIT 10) q
    ), '[]'::jsonb),
    'sources', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
        'source_id',q.source_id,'name',q.source_name,'status',q.verification_status
      ) ORDER BY q.source_name)
      FROM (SELECT source_id,source_name,verification_status
            FROM oain.data_sources ORDER BY source_name LIMIT 30) q
    ), '[]'::jsonb)
  ) INTO v;
  RETURN v;
END;
$$;

-- Gestion des rôles : exclusivement l'administrateur principal.
CREATE OR REPLACE FUNCTION public.oain_admin_list_roles()
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, oain, auth
AS $$
DECLARE v jsonb;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin']) THEN
    RAISE EXCEPTION 'Seul un administrateur peut gérer les rôles.' USING ERRCODE = '42501';
  END IF;
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'user_id',ur.user_id,'email',u.email,'role',ur.app_role,
    'active',ur.is_active,'assigned_at',ur.assigned_at,'notes',ur.notes
  ) ORDER BY ur.assigned_at DESC),'[]'::jsonb)
  INTO v
  FROM oain.user_roles ur
  LEFT JOIN auth.users u ON u.id=ur.user_id;
  RETURN v;
END;
$$;

CREATE OR REPLACE FUNCTION public.oain_admin_set_role(
  p_user_id uuid, p_app_role text, p_is_active boolean DEFAULT true
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, oain, auth
AS $$
DECLARE v_email text;
BEGIN
  IF NOT public.oain_has_role(ARRAY['admin']) THEN
    RAISE EXCEPTION 'Seul un administrateur peut modifier les rôles.' USING ERRCODE = '42501';
  END IF;
  IF p_app_role NOT IN ('admin','scientific_admin','researcher','analyst','contributor','public_reader') THEN
    RAISE EXCEPTION 'Rôle non autorisé.';
  END IF;
  SELECT email INTO v_email FROM auth.users WHERE id=p_user_id;
  IF v_email IS NULL THEN RAISE EXCEPTION 'Utilisateur Supabase introuvable.'; END IF;

  INSERT INTO oain.user_roles(user_id,app_role,is_active,assigned_by,notes)
  VALUES(p_user_id,p_app_role,COALESCE(p_is_active,true),auth.uid(),'Gestion depuis la console OAIN DATA')
  ON CONFLICT(user_id) DO UPDATE SET
    app_role=EXCLUDED.app_role,
    is_active=EXCLUDED.is_active,
    assigned_by=auth.uid(),
    assigned_at=now(),
    notes='Gestion depuis la console OAIN DATA';

  INSERT INTO oain.audit_logs(actor_id,action,object_type,object_id,details)
  VALUES(auth.uid(),'ROLE_UPDATED','user_roles',p_user_id::text,
    jsonb_build_object('email',v_email,'role',p_app_role,'active',p_is_active));

  RETURN jsonb_build_object('user_id',p_user_id,'email',v_email,'role',p_app_role,'active',p_is_active);
END;
$$;

REVOKE ALL ON FUNCTION public.oain_has_role(text[]) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.oain_admin_overview() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.oain_admin_list_roles() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.oain_admin_set_role(uuid,text,boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.oain_has_role(text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_overview() TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_list_roles() TO authenticated;
GRANT EXECUTE ON FUNCTION public.oain_admin_set_role(uuid,text,boolean) TO authenticated;

COMMIT;

-- Vérification : le compte principal doit apparaître avec admin / true.
SELECT ur.user_id,u.email,ur.app_role,ur.is_active
FROM oain.user_roles ur
JOIN auth.users u ON u.id=ur.user_id
WHERE ur.user_id='c480fe97-6e54-4295-8b4d-dd6315351161';

-- Test interne de présence des fonctions.
SELECT routine_name
FROM information_schema.routines
WHERE routine_schema='public'
  AND routine_name IN ('oain_has_role','oain_admin_overview','oain_admin_list_roles','oain_admin_set_role')
ORDER BY routine_name;
