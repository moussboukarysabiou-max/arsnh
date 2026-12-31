-- ARSNH Evidence Intelligence — DOI deduplication v8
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
         count(*) over(partition by lower(btrim(r.doi))) doi_count
  from public.arsnh_review_records r where r.project_id=p_project and nullif(btrim(r.doi),'') is not null
 ), duplicates as(select id,canonical_id from ranked where doi_count>1)
 update public.arsnh_review_records r set duplicate_group_id=d.canonical_id,
  record_status=case when d.id=d.canonical_id then r.record_status else 'deduplicated' end
 from duplicates d where r.id=d.id;
 get diagnostics v_rows=row_count;
 select count(*) into v_groups from(
  select lower(btrim(doi)) from public.arsnh_review_records
  where project_id=p_project and nullif(btrim(doi),'') is not null
  group by lower(btrim(doi)) having count(*)>1
 ) g;
 return jsonb_build_object('project_id',p_project,'duplicate_groups',v_groups,'records_marked',v_rows,
  'method','normalized_doi_exact_match','executed_at',now());
end;$function$;
revoke all on function public.arsnh_review_deduplicate_doi(uuid) from public,anon;
grant execute on function public.arsnh_review_deduplicate_doi(uuid) to authenticated;
commit;
