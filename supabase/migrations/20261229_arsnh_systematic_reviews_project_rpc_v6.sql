-- ARSNH — Création sécurisée des projets par RPC v6
-- L'identité est dérivée exclusivement de auth.uid(). RLS reste activé.

begin;

create or replace function public.arsnh_review_create_project(
  p_title text,
  p_research_question text default null
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $function$
declare
  v_user_id uuid;
  v_project public.arsnh_review_projects;
begin
  v_user_id := auth.uid();

  if v_user_id is null then
    raise exception using
      errcode = '28000',
      message = 'Session Supabase absente ou expirée. Reconnectez-vous.';
  end if;

  if nullif(btrim(p_title), '') is null then
    raise exception using
      errcode = '22023',
      message = 'Le titre du projet est obligatoire.';
  end if;

  insert into public.arsnh_review_projects (
    title, research_question, created_by
  )
  values (
    btrim(p_title),
    nullif(btrim(coalesce(p_research_question, '')), ''),
    v_user_id
  )
  returning * into v_project;

  return to_jsonb(v_project);
end;
$function$;

alter function public.arsnh_review_create_project(text, text) owner to postgres;

revoke all on function public.arsnh_review_create_project(text, text)
  from public, anon;
grant execute on function public.arsnh_review_create_project(text, text)
  to authenticated;

comment on function public.arsnh_review_create_project(text, text) is
'Crée un projet avec created_by dérivé exclusivement de auth.uid(); le trigger initialise le propriétaire et le journal d’audit.';

commit;

select
  p.proname as function_name,
  p.prosecdef as security_definer,
  pg_get_userbyid(p.proowner) as function_owner
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname = 'arsnh_review_create_project';
