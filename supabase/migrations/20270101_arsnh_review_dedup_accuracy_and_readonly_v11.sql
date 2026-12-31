-- ARSNH Evidence Intelligence — idempotent DOI duplicate marking and member read access v11
begin;
create or replace function public.arsnh_review_deduplicate_doi(p_project uuid)
returns jsonb language plpgsql security definer
set search_path=pg_catalog,public set row_security=off
as $function$
declare v_rows integer:=0; v_groups integer:=0;
begin
 if auth.uid() is null then raise exception 'Authentification requise' using errcode='42501'; end if;
 if not public.arsnh_review_has_role(p_project,array['owner']::text[]) then
  raise exception 'Seul le propriétaire du projet peut lancer la déduplication' using errcode='42501';
 end if;
 with ranked as (
  select r.id,first_value(r.id) over(partition by lower(btrim(r.doi)) order by r.created_at,r.id) canonical_id,
   row_number() over(partition by lower(btrim(r.doi)) order by r.created_at,r.id) rn,
   count(*) over(partition by lower(btrim(r.doi))) doi_count
  from public.arsnh_review_records r where r.project_id=p_project and nullif(btrim(r.doi),'') is not null
 ), duplicates as(select id,canonical_id from ranked where doi_count>1 and rn>1)
 update public.arsnh_review_records r set duplicate_group_id=d.canonical_id,record_status='deduplicated'
 from duplicates d where r.id=d.id
 and (r.duplicate_group_id is distinct from d.canonical_id or r.record_status is distinct from 'deduplicated');
 get diagnostics v_rows=row_count;
 select count(*) into v_groups from(
  select lower(btrim(doi)) from public.arsnh_review_records
  where project_id=p_project and nullif(btrim(doi),'') is not null
  group by lower(btrim(doi)) having count(*)>1
 ) g;
 return jsonb_build_object('project_id',p_project,'duplicate_groups',v_groups,'records_marked',v_rows,
  'method','normalized_doi_exact_match','executed_at',now());
end;$function$;
drop policy if exists arsn_h_review_screenings_read on public.arsnh_review_screenings;
create policy arsn_h_review_screenings_read on public.arsnh_review_screenings
for select to authenticated using(public.arsnh_review_is_member(project_id));
revoke all on function public.arsnh_review_deduplicate_doi(uuid) from public,anon;
grant execute on function public.arsnh_review_deduplicate_doi(uuid) to authenticated;
commit;
