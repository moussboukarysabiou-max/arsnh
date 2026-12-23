-- OAIN DATA — Diagnostic initial Supabase
-- Version 1.0 | ARSNH | 24 décembre 2026
-- SCRIPT STRICTEMENT EN LECTURE : aucune création, modification ou suppression.
-- Exécuter dans Supabase > SQL Editor, sur le projet ARSNH.
-- Ne jamais publier de clé service_role, mot de passe ou chaîne de connexion.

-- 1. Vérifier le projet PostgreSQL et les extensions disponibles.
SELECT
  current_database() AS base_active,
  current_user AS role_sql,
  version() AS version_postgresql,
  now() AS date_verification;

SELECT
  extname AS extension,
  extversion AS version
FROM pg_extension
ORDER BY extname;

-- 2. Inventorier les tables, vues et vues matérialisées du schéma OAIN.
SELECT
  n.nspname AS schema_name,
  c.relname AS objet,
  CASE c.relkind
    WHEN 'r' THEN 'table'
    WHEN 'p' THEN 'table_partitionnee'
    WHEN 'v' THEN 'vue'
    WHEN 'm' THEN 'vue_materialisee'
    WHEN 'f' THEN 'table_externe'
    ELSE c.relkind::text
  END AS type_objet,
  pg_get_userbyid(c.relowner) AS proprietaire,
  c.relrowsecurity AS rls_active,
  c.relforcerowsecurity AS rls_forcee
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'oain'
  AND c.relkind IN ('r','p','v','m','f')
ORDER BY type_objet, objet;

-- 3. Lister les colonnes du schéma OAIN.
SELECT
  table_schema,
  table_name,
  ordinal_position,
  column_name,
  data_type,
  is_nullable
FROM information_schema.columns
WHERE table_schema = 'oain'
ORDER BY table_name, ordinal_position;

-- 4. Vérifier les politiques de sécurité RLS existantes.
SELECT
  schemaname AS schema_name,
  tablename AS table_name,
  policyname AS politique,
  permissive,
  roles,
  cmd AS commande,
  qual AS condition_using,
  with_check AS condition_with_check
FROM pg_policies
WHERE schemaname = 'oain'
ORDER BY tablename, policyname;

-- 5. Vérifier les privilèges accordés sur les tables et vues.
SELECT
  table_schema,
  table_name,
  grantee AS role_beneficiaire,
  privilege_type AS privilege
FROM information_schema.role_table_grants
WHERE table_schema = 'oain'
ORDER BY table_name, grantee, privilege_type;

-- 6. Inventorier les fonctions du schéma OAIN (sans afficher leur code).
SELECT
  n.nspname AS schema_name,
  p.proname AS fonction,
  pg_get_function_identity_arguments(p.oid) AS arguments,
  pg_get_userbyid(p.proowner) AS proprietaire,
  p.prosecdef AS security_definer
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
WHERE n.nspname = 'oain'
ORDER BY p.proname;

-- Lecture des résultats :
-- * Si aucun objet n'apparaît dans la section 2, le schéma oain n'est pas présent
--   dans CE projet Supabase (cela ne dit rien de la base PostgreSQL locale).
-- * Une table contenant des données n'est pas automatiquement publiable.
-- * Toute exposition publique devra être limitée à des vues agrégées validées,
--   avec RLS/privilèges vérifiés et sans données personnelles.
-- * Ne pas activer RLS ou accorder des droits avant audit des politiques et rôles.
