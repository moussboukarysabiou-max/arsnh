-- ARSNH — Diagnostic Supabase en lecture seule
-- À coller dans Supabase > SQL Editor > New query, puis Run.
-- Ce script ne crée, ne modifie et ne supprime aucun objet ni aucune donnée.
-- Il n'affiche aucun mot de passe, token ou secret.

-- 1. Tables ARSNH présentes et activation RLS
select
  n.nspname as schema_name,
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relkind in ('r','p')
  and c.relname like 'arsnh_%'
order by c.relname;

-- 2. Politiques RLS actives sur les tables ARSNH
select
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual as using_expression,
  with_check
from pg_policies
where schemaname = 'public'
  and tablename like 'arsnh_%'
order by tablename, policyname;

-- 3. Fonctions ARSNH et paramètres de sécurité
select
  n.nspname as schema_name,
  p.proname as function_name,
  pg_get_function_identity_arguments(p.oid) as arguments,
  p.prosecdef as security_definer,
  p.provolatile as volatility,
  pg_get_userbyid(p.proowner) as owner,
  p.proconfig as function_settings
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname like 'arsnh_%'
order by p.proname;

-- 4. Privilèges effectifs déclarés sur les tables ARSNH
select
  table_schema,
  table_name,
  grantee,
  privilege_type
from information_schema.role_table_grants
where table_schema = 'public'
  and table_name like 'arsnh_%'
  and grantee in ('anon','authenticated','service_role')
order by table_name, grantee, privilege_type;

-- 5. Triggers installés sur les tables ARSNH
select
  event_object_schema as schema_name,
  event_object_table as table_name,
  trigger_name,
  action_timing,
  event_manipulation,
  action_statement
from information_schema.triggers
where event_object_schema = 'public'
  and event_object_table like 'arsnh_%'
order by event_object_table, trigger_name;

-- 6. Objets essentiels : présence des tables et fonctions
select
  to_regclass('public.arsnh_access_roles') as access_roles,
  to_regclass('public.arsnh_courses') as courses,
  to_regclass('public.arsnh_course_modules') as course_modules,
  to_regclass('public.arsnh_enrollments') as enrollments,
  to_regclass('public.arsnh_learning_events') as learning_events,
  to_regclass('public.arsnh_module_validations') as module_validations,
  to_regclass('public.arsnh_assessment_attempts') as assessment_attempts,
  to_regclass('public.arsnh_assessments') as assessments,
  to_regclass('public.arsnh_certificates') as certificates,
  to_regclass('public.arsnh_audit_logs') as audit_logs,
  to_regprocedure('public.arsnh_submit_assessment(uuid,text,jsonb)') as submit_assessment,
  to_regprocedure('public.arsnh_get_course_progress(uuid)') as get_course_progress,
  to_regprocedure('public.arsnh_is_admin()') as is_admin;

-- 7. Répartition des rôles applicatifs (identifiants anonymisés par comptage)
-- Ne renvoie aucun email ni nom de personne.
select role, active, count(*) as account_count
from public.arsnh_access_roles
group by role, active
order by role, active;

-- 8. Vérifier la présence du registre de migrations sans supposer qu'il existe.
-- Certaines configurations Supabase n'exposent pas cette table au SQL Editor.
-- to_regclass() renvoie NULL si la relation est absente : aucune erreur n'est levée.
select
  to_regclass('supabase_migrations.schema_migrations') is not null
    as migration_registry_available,
  to_regclass('supabase_migrations.schema_migrations')::text
    as migration_registry_relation;

-- FIN DU DIAGNOSTIC : toutes les requêtes ci-dessus sont en lecture seule.
