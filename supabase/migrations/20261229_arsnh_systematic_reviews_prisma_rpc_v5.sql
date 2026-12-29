-- ARSNH — RPC PRISMA consolidé v1
-- Comptages agrégés uniquement : aucune décision individuelle n'est exposée.
-- À appliquer après les migrations v1 à v4 dans un environnement testé.
begin;

create or replace function public.arsnh_review_prisma_summary(p_project uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare
  v_result jsonb;
begin
  if auth.uid() is null then
    raise exception 'Authentification requise' using errcode='42501';
  end if;

  if not exists (
    select 1 from public.arsnh_review_members m
    where m.project_id=p_project and m.user_id=auth.uid() and m.active=true
  ) then
    raise exception 'Accès refusé à ce projet' using errcode='42501';
  end if;

  with rec as (
    select r.id, r.record_status, r.duplicate_group_id
    from public.arsnh_review_records r
    where r.project_id=p_project
  ),
  stages as (
    select s.record_id, s.stage,
           count(*) as n_decisions,
           count(*) filter (where s.decision='include') as n_include,
           count(*) filter (where s.decision='exclude') as n_exclude,
           count(*) filter (where s.decision='uncertain') as n_uncertain
    from public.arsnh_review_screenings s
    where s.project_id=p_project
    group by s.record_id,s.stage
  ),
  resolved as (
    select r.id, st.stage,
      case
        when a.final_decision is not null then a.final_decision
        when st.n_decisions >= 2 and st.n_include=st.n_decisions then 'include'
        when st.n_decisions >= 2 and st.n_exclude=st.n_decisions then 'exclude'
        else 'unresolved'
      end as resolved_decision
    from rec r
    join stages st on st.record_id=r.id
    left join public.arsnh_review_adjudications a
      on a.record_id=r.id and a.project_id=p_project and a.stage=st.stage
  )
  select jsonb_build_object(
    'records_identified',(select count(*) from rec),
    'records_with_doi',(select count(*) from rec r join public.arsnh_review_records x on x.id=r.id where x.doi is not null and length(trim(x.doi))>0),
    'records_marked_duplicate',(select count(*) from rec where duplicate_group_id is not null or record_status='deduplicated'),
    'title_abstract_submitted',(select count(distinct record_id) from stages where stage='title_abstract'),
    'title_abstract_included',(select count(*) from resolved where stage='title_abstract' and resolved_decision='include'),
    'title_abstract_excluded',(select count(*) from resolved where stage='title_abstract' and resolved_decision='exclude'),
    'title_abstract_unresolved',(select count(*) from resolved where stage='title_abstract' and resolved_decision='unresolved'),
    'full_text_submitted',(select count(distinct record_id) from stages where stage='full_text'),
    'full_text_included',(select count(*) from resolved where stage='full_text' and resolved_decision='include'),
    'full_text_excluded',(select count(*) from resolved where stage='full_text' and resolved_decision='exclude'),
    'full_text_unresolved',(select count(*) from resolved where stage='full_text' and resolved_decision='unresolved'),
    'adjudications',(select count(*) from public.arsnh_review_adjudications where project_id=p_project),
    'generated_at',now()
  ) into v_result;

  return v_result;
end;
$$;

revoke all on function public.arsnh_review_prisma_summary(uuid) from public, anon;
grant execute on function public.arsnh_review_prisma_summary(uuid) to authenticated;

commit;
