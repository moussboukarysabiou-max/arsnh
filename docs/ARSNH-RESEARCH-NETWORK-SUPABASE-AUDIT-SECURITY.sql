-- ARSNH RESEARCH NETWORK — Complément d'audit Supabase en lecture seule
-- À exécuter uniquement sur le projet Supabase ARSNH.
-- Aucune instruction DDL/DML : aucune création, modification ou suppression.
-- Ce complément examine les privilèges SQL et les paramètres de stockage.

-- 1) Privilèges effectifs déclarés sur les tables/vues public
SELECT
  grantee,
  table_schema,
  table_name,
  privilege_type,
  is_grantable
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
ORDER BY table_name, grantee, privilege_type;

-- 2) Privilèges déclarés sur les séquences public
SELECT
  grantee,
  object_schema,
  object_name,
  privilege_type,
  is_grantable
FROM information_schema.role_routine_grants
WHERE specific_schema = 'public'
ORDER BY object_name, grantee, privilege_type;

-- 3) Privilèges sur les fonctions public
SELECT
  grantee,
  routine_schema,
  routine_name,
  privilege_type,
  is_grantable
FROM information_schema.role_routine_grants
WHERE routine_schema = 'public'
ORDER BY routine_name, grantee, privilege_type;

-- 4) Métadonnées des buckets de stockage (ne lit aucun fichier)
SELECT
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types,
  created_at,
  updated_at
FROM storage.buckets
ORDER BY name;

-- 5) Politiques appliquées aux objets du stockage
SELECT
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
FROM pg_policies
WHERE schemaname = 'storage'
ORDER BY tablename, policyname;

-- 6) Tables exposées dans les schémas API usuels avec leur état RLS
SELECT
  schemaname,
  tablename,
  tableowner,
  rowsecurity,
  forcerowsecurity
FROM pg_tables
WHERE schemaname IN ('public', 'storage')
ORDER BY schemaname, tablename;

-- 7) Fonctions SECURITY DEFINER : revue prioritaire
-- Examiner manuellement chaque fonction retournée : search_path, validation des entrées,
-- contrôle d'autorisation et privilèges accordés.
SELECT
  n.nspname AS schema_name,
  p.proname AS function_name,
  pg_get_function_identity_arguments(p.oid) AS arguments,
  p.prosecdef AS security_definer,
  p.proconfig AS function_settings,
  pg_get_userbyid(p.proowner) AS owner
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'public'
  AND p.prosecdef = true
ORDER BY p.proname;

-- 8) Vues public : vérifier qu'aucune vue ne révèle de colonnes privées
SELECT
  schemaname,
  viewname,
  definition
FROM pg_views
WHERE schemaname = 'public'
ORDER BY viewname;

-- 9) Paramètres de privilèges par défaut définis dans public
SELECT
  defaclrole::regrole AS grantor,
  defaclnamespace::regnamespace AS schema_name,
  defaclobjtype AS object_type,
  defaclacl AS default_acl
FROM pg_default_acl
WHERE defaclnamespace = 'public'::regnamespace
ORDER BY grantor, object_type;

-- FIN : requêtes de consultation uniquement.
