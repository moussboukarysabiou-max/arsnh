-- ARSNH WORKSPACE — Diagnostic Supabase en lecture seule
-- À exécuter dans Supabase > SQL Editor > New query.
-- Ce script ne crée, ne modifie et ne supprime aucun objet ni aucune donnée.
-- Il ne lit aucun contenu personnel de projet et n'affiche aucun email.

-- 1. Inventaire des tables publiques et état RLS.
select
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relkind in ('r','p')
order by c.relname;

-- 2. Colonnes des tables publiques (structure uniquement).
select
  table_name,
  ordinal_position,
  column_name,
  data_type,
  is_nullable,
  column_default
from information_schema.columns
where table_schema = 'public'
order by table_name, ordinal_position;

-- 3. Politiques RLS existantes (aucune donnée métier).
select
  schemaname, tablename, policyname, permissive, roles, cmd,
  qual as using_expression, with_check
from pg_policies
where schemaname = 'public'
order by tablename, policyname;

-- 4. Fonctions liées aux rôles, profils, recherche, projets et stockage.
select
  p.proname as function_name,
  pg_get_function_identity_arguments(p.oid) as arguments,
  p.prosecdef as security_definer,
  p.provolatile as volatility,
  p.proconfig as function_settings
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and (
    p.proname ilike '%arsnh%'
    or p.proname ilike '%profile%'
    or p.proname ilike '%project%'
    or p.proname ilike '%research%'
    or p.proname ilike '%role%'
  )
order by p.proname;

-- 5. Buckets de stockage et paramètres d'accès (pas les fichiers).
select id, name, public, file_size_limit, allowed_mime_types
from storage.buckets
order by name;

-- 6. Politiques de stockage (permissions déclarées).
select schemaname, tablename, policyname, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'storage'
order by tablename, policyname;

-- 7. Vérification ciblée des objets de base déjà documentés.
select
  to_regclass('public.arsnh_access_roles') as arsn h_access_roles,
  to_regclass('public.profiles') as profiles,
  to_regclass('public.departments') as departments,
  to_regclass('public.research_projects') as research_projects,
  to_regclass('public.arsnh_research_projects') as arsn h_research_projects;

-- FIN — diagnostic strictement en lecture seule.
