-- ARSNH — Diagnostic ciblé du dossier pédagogique et du circuit des attestations
-- Version 1.0 | STRICTEMENT LECTURE SEULE
-- Exécuter en une seule fois dans Supabase > SQL Editor.
-- Ce script ne crée, ne modifie et ne supprime aucun objet ni aucune donnée.
-- Objectif : préparer une migration unique et sûre pour transmettre le dossier détaillé
-- des contenus réellement suivis, le rendre visible à la Direction et l'intégrer au PDF.

-- 1. Signatures et définitions exactes des RPC existantes.
select
  p.proname as fonction,
  pg_get_function_identity_arguments(p.oid) as arguments,
  pg_get_function_result(p.oid) as retour,
  p.prosecdef as security_definer,
  pg_get_functiondef(p.oid) as definition_complete
from pg_proc p
join pg_namespace n on n.oid=p.pronamespace
where n.nspname='public'
  and p.proname in (
    'submit_attestation_request',
    'issue_attestation_request',
    'get_my_issued_attestations',
    'verify_arsnh_certificate_public',
    'arsnh_get_my_pedagogical_record'
  )
order by p.proname, p.oid;

-- 2. Colonnes exactes des tables de demandes et de certificats.
select
  c.table_name,
  c.ordinal_position,
  c.column_name,
  c.data_type,
  c.udt_name,
  c.is_nullable,
  c.column_default,
  c.character_maximum_length
from information_schema.columns c
where c.table_schema='public'
  and c.table_name in ('attestation_requests','certificates')
order by c.table_name, c.ordinal_position;

-- 3. Politiques RLS et droits sur les deux tables.
select schemaname, tablename, policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname='public'
  and tablename in ('attestation_requests','certificates')
order by tablename, policyname;

select
  table_name,
  grantee,
  privilege_type
from information_schema.role_table_grants
where table_schema='public'
  and table_name in ('attestation_requests','certificates')
  and grantee in ('anon','authenticated')
order by table_name, grantee, privilege_type;

-- 4. Structure des contenus pédagogiques et du registre central.
select
  table_name,
  column_name,
  data_type,
  udt_name,
  is_nullable
from information_schema.columns
where table_schema='public'
  and table_name in (
    'arsnh_content_registry',
    'arsnh_courses',
    'arsnh_course_modules',
    'arsnh_enrollments',
    'arsnh_learning_events',
    'arsnh_module_validations',
    'arsnh_assessment_attempts',
    'arsnh_teachings'
  )
order by table_name, ordinal_position;

-- 5. Répartition du registre central : les contenus historiques restent séparés.
select
  content_type,
  track,
  count(*) as nombre,
  count(*) filter (where published) as publies
from public.arsnh_content_registry
group by content_type, track
order by content_type, track;

-- 6. Échantillon du dossier de l'utilisateur connecté (aucune donnée d'un autre apprenant).
select public.arsnh_get_my_pedagogical_record() as dossier_pedagogique_connecte;

-- FIN DU DIAGNOSTIC — transmettre les résultats des blocs 1 à 6.
