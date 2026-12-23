-- ARSNH — Diagnostic final de la plateforme d'attestations
-- Lecture seule : ne modifie aucune table, politique, fonction ou donnée.
-- Exécuter dans Supabase > SQL Editor > Run, puis copier le tableau de résultats.

with checks as (
  select
    1 as ordre,
    'RLS sur public.certificates'::text as controle,
    case
      when to_regclass('public.certificates') is null then 'TABLE ABSENTE'
      when (select c.relrowsecurity from pg_class c where c.oid = 'public.certificates'::regclass) then 'ACTIVÉE'
      else 'DÉSACTIVÉE — À CORRIGER'
    end as resultat
  union all
  select 2, 'Politiques RLS certificates',
    coalesce((select string_agg(policyname || ' [' || cmd || '; ' || array_to_string(roles, ',') || ']', ' | ' order by policyname)
      from pg_policies where schemaname='public' and tablename='certificates'), 'AUCUNE POLITIQUE')
  union all
  select 3, 'Déclencheurs sur certificates',
    coalesce((select string_agg(tgname || ' [' || pg_get_triggerdef(oid) || ']', ' | ' order by tgname)
      from pg_trigger where tgrelid=to_regclass('public.certificates') and not tgisinternal), 'AUCUN DÉCLENCHEUR')
  union all
  select 4, 'Fonction verify_arsnh_certificate',
    coalesce((select 'PRÉSENTE; SECURITY DEFINER=' || p.prosecdef::text ||
      '; EXECUTE anon=' || has_function_privilege('anon',p.oid,'EXECUTE')::text ||
      '; authenticated=' || has_function_privilege('authenticated',p.oid,'EXECUTE')::text
      from pg_proc p join pg_namespace n on n.oid=p.pronamespace
      where n.nspname='public' and p.proname='verify_arsnh_certificate' limit 1), 'ABSENTE')
  union all
  select 5, 'Rôle administrateur actif',
    case when to_regclass('public.arsnh_access_roles') is null then 'TABLE arsnh_access_roles ABSENTE'
      else 'ADMIN ACTIF(S) : ' || (select count(*)::text from public.arsnh_access_roles where role='admin' and active=true) end
  union all
  select 6, 'Responsables de département actifs',
    case when to_regclass('public.arsnh_access_roles') is null then 'TABLE arsnh_access_roles ABSENTE'
      else 'RESPONSABLE(S) ACTIF(S) : ' || (select count(*)::text from public.arsnh_access_roles where role='department_manager' and active=true) end
  union all
  select 7, 'Séquence de numérotation',
    case when to_regclass('public.arsnh_certificate_number_seq') is null then 'ABSENTE'
      else 'PRÉSENTE' end
  union all
  select 8, 'Fonction de numérotation',
    case when to_regprocedure('public.assign_arsnh_certificate_number()') is null then 'ABSENTE'
      else 'PRÉSENTE' end
)
select controle, resultat from checks order by ordre;
