-- ARSNH — Durcissement complémentaire du journal et unicité des arbitrages
-- À exécuter après les migrations systematic_reviews_v1 et security_v2.
begin;

-- Une seule décision finale d'arbitrage par publication et étape.
create unique index if not exists arsn_h_review_adjudication_once
on public.arsnh_review_adjudications(record_id,stage);

-- Le journal conserve des métadonnées minimales, pas les abstracts,
-- les URI de texte intégral ni les justifications potentiellement sensibles.
create or replace function public.arsnh_review_write_audit()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_project uuid;
  v_id text;
  v_actor uuid;
  v_summary jsonb;
begin
  if TG_OP='DELETE' then
    v_project=coalesce(to_jsonb(old)->>'project_id',to_jsonb(old)->>'id')::uuid;
    v_id=coalesce(to_jsonb(old)->>'id',to_jsonb(old)->>'record_id',to_jsonb(old)->>'user_id');
  else
    v_project=coalesce(to_jsonb(new)->>'project_id',to_jsonb(new)->>'id')::uuid;
    v_id=coalesce(to_jsonb(new)->>'id',to_jsonb(new)->>'record_id',to_jsonb(new)->>'user_id');
  end if;

  v_actor=auth.uid();
  v_summary=jsonb_build_object('operation',TG_OP,'table',TG_TABLE_NAME);

  if TG_TABLE_NAME='arsnh_review_projects' then
    v_summary=v_summary || jsonb_build_object(
      'title',case when TG_OP='DELETE' then to_jsonb(old)->>'title' else to_jsonb(new)->>'title' end,
      'status',case when TG_OP='DELETE' then to_jsonb(old)->>'status' else to_jsonb(new)->>'status' end
    );
  elsif TG_TABLE_NAME='arsnh_review_records' then
    v_summary=v_summary || jsonb_build_object(
      'doi',case when TG_OP='DELETE' then to_jsonb(old)->>'doi' else to_jsonb(new)->>'doi' end,
      'pmid',case when TG_OP='DELETE' then to_jsonb(old)->>'pmid' else to_jsonb(new)->>'pmid' end,
      'record_status',case when TG_OP='DELETE' then to_jsonb(old)->>'record_status' else to_jsonb(new)->>'record_status' end
    );
  elsif TG_TABLE_NAME='arsnh_review_screenings' then
    v_summary=v_summary || jsonb_build_object(
      'stage',case when TG_OP='DELETE' then to_jsonb(old)->>'stage' else to_jsonb(new)->>'stage' end,
      'decision',case when TG_OP='DELETE' then to_jsonb(old)->>'decision' else to_jsonb(new)->>'decision' end
    );
  elsif TG_TABLE_NAME='arsnh_review_adjudications' then
    v_summary=v_summary || jsonb_build_object(
      'stage',case when TG_OP='DELETE' then to_jsonb(old)->>'stage' else to_jsonb(new)->>'stage' end,
      'final_decision',case when TG_OP='DELETE' then to_jsonb(old)->>'final_decision' else to_jsonb(new)->>'final_decision' end
    );
  elsif TG_TABLE_NAME='arsnh_review_members' then
    v_summary=v_summary || jsonb_build_object(
      'member_role',case when TG_OP='DELETE' then to_jsonb(old)->>'member_role' else to_jsonb(new)->>'member_role' end,
      'active',case when TG_OP='DELETE' then to_jsonb(old)->>'active' else to_jsonb(new)->>'active' end
    );
  end if;

  insert into public.arsnh_review_audit(project_id,actor_id,action,entity_table,entity_id,details)
  values(v_project,v_actor,TG_OP,TG_TABLE_NAME,v_id,v_summary);

  if TG_OP='DELETE' then return old; else return new; end if;
end;
$$;

revoke all on function public.arsnh_review_write_audit() from public,anon;
commit;
