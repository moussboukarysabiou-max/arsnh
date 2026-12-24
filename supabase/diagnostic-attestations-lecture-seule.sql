-- ARSNH — Diagnostic final de la plateforme d'attestations
-- VERSION CORRIGÉE — lecture seule : aucune donnée ni aucun objet n'est modifié.
-- Exécuter dans Supabase > SQL Editor > New query > Run.
-- Copier les résultats pour permettre la validation finale.
 
-- 1. Présence des tables et état RLS
select
  t.table_name,
  case when c.oid is null then 'TABLE ABSENTE'
       when c.relrowsecurity then 'RLS ACTIVÉE'
       else 'RLS DÉSACTIVÉE' end as securite_rls,
  case when c.oid is null then '—'
       when c.relforcerowsecurity then 'FORCÉE'
       else 'NON FORCÉE' end as rls_forcee
from (values
 ('attestation_requests'),
 ('certificates'),
 ('departments'),
 ('arsnh_access_roles')
) as t(table_name)
left join pg_class c on c.oid = to_regclass('public.' || t.table_name)
order by t.table_name;

-- 2. Politiques RLS des tables de la plateforme
select schemaname, tablename, policyname, permissive, roles, cmd,
       qual as using_expression, with_check
from pg_policies
where schemaname='public'
  and tablename in ('attestation_requests','certificates','departments','arsnh_access_roles')
order by tablename, policyname;

-- 3. Fonctions essentielles : présence, sécurité et droits EXECUTE
with wanted(function_name) as (
  values
    ('submit_attestation_request'),
    ('issue_attestation_request'),
    ('get_my_issued_attestations'),
    ('verify_arsnh_certificate_public'),
    ('is_arsnh_admin')
)
select
  w.function_name,
  case when p.oid is null then 'ABSENTE' else 'PRÉSENTE' end as presence,
  coalesce(p.prosecdef::text, '—') as security_definer,
  case when p.oid is null then '—' else has_function_privilege('anon',p.oid,'EXECUTE')::text end as execute_anon,
  case when p.oid is null then '—' else has_function_privilege('authenticated',p.oid,'EXECUTE')::text end as execute_authenticated,
  coalesce(pg_get_function_identity_arguments(p.oid), '—') as arguments
from wanted w
left join lateral (
  select p0.*
  from pg_proc p0
  join pg_namespace n on n.oid=p0.pronamespace
  where n.nspname='public' and p0.proname=w.function_name
  order by p0.oid
  limit 1
) p on true
order by w.function_name;

-- 4. Décompte des rôles applicatifs (sans exposer emails ni identifiants)
select
  case when to_regclass('public.arsnh_access_roles') is null
       then 'TABLE arsn h_access_roles absente' else 'TABLE PRÉSENTE' end as controle,
  case when to_regclass('public.arsnh_access_roles') is null then null
       else (select count(*) from public.arsnh_access_roles where role='admin' and active=true) end as admins_actifs,
  case when to_regclass('public.arsnh_access_roles') is null then null
       else (select count(*) from public.arsnh_access_roles where role='department_manager' and active=true) end as responsables_actifs;

-- 5. Déclencheurs non internes sur certificates
select tgname as trigger_name, pg_get_triggerdef(oid) as definition
from pg_trigger
where tgrelid=to_regclass('public.certificates') and not tgisinternal
order by tgname;

-- 6. Objets de numérotation des attestations
select
  to_regclass('public.arsnh_certificate_number_seq') as sequence_attestation,
  to_regprocedure('public.assign_arsnh_certificate_number()') as fonction_numerotation;

-- FIN — diagnostic strictement en lecture seule.
