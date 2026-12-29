-- ARSNH — Correctifs de sécurité et initialisation des propriétaires v2
-- À exécuter après 20261229_arsnh_systematic_reviews_v1.sql
begin;

-- Chaque projet créé attribue automatiquement le rôle owner à son créateur.
create or replace function public.arsnh_review_assign_project_owner()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  insert into public.arsnh_review_members(project_id,user_id,member_role,active,added_by)
  values(new.id,new.created_by,'owner',true,new.created_by)
  on conflict(project_id,user_id) do update
    set member_role='owner', active=true;
  return new;
end;
$$;
revoke all on function public.arsnh_review_assign_project_owner() from public,anon,authenticated;
drop trigger if exists arsn_h_review_project_owner_init on public.arsnh_review_projects;
create trigger arsn_h_review_project_owner_init
after insert on public.arsnh_review_projects
for each row execute function public.arsnh_review_assign_project_owner();

-- Les décisions de sélection sont immuables après insertion :
-- une correction doit être arbitrée et documentée, pas écraser l'avis initial.
drop policy if exists arsn_h_review_screenings_update on public.arsnh_review_screenings;
revoke update, delete on public.arsnh_review_screenings from authenticated;

-- Journalisation append-only des opérations de création et modifications.
create or replace function public.arsnh_review_write_audit()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_project uuid;
  v_id text;
  v_action text;
  v_details jsonb;
begin
  if tg_op='DELETE' then
    v_project := old.project_id;
    v_id := coalesce(to_jsonb(old)->>'id', to_jsonb(old)->>'user_id', to_jsonb(old)->>'record_id');
    v_action := 'delete';
    v_details := jsonb_build_object('old',to_jsonb(old));
  elsif tg_op='UPDATE' then
    v_project := new.project_id;
    v_id := coalesce(to_jsonb(new)->>'id', to_jsonb(new)->>'user_id', to_jsonb(new)->>'record_id');
    v_action := 'update';
    v_details := jsonb_build_object('old',to_jsonb(old),'new',to_jsonb(new));
  else
    v_project := new.project_id;
    v_id := coalesce(to_jsonb(new)->>'id', to_jsonb(new)->>'user_id', to_jsonb(new)->>'record_id');
    v_action := 'insert';
    v_details := jsonb_build_object('new',to_jsonb(new));
  end if;

  insert into public.arsnh_review_audit(project_id,actor_id,action,entity_table,entity_id,details)
  values(v_project,auth.uid(),v_action,tg_table_name,v_id,v_details);
  if tg_op='DELETE' then return old; else return new; end if;
end;
$$;
revoke all on function public.arsnh_review_write_audit() from public,anon,authenticated;

drop trigger if exists arsn_h_audit_review_records on public.arsnh_review_records;
create trigger arsn_h_audit_review_records after insert or update or delete on public.arsnh_review_records
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_audit_review_members on public.arsnh_review_members;
create trigger arsn_h_audit_review_members after insert or update or delete on public.arsnh_review_members
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_audit_review_adjudications on public.arsnh_review_adjudications;
create trigger arsn_h_audit_review_adjudications after insert on public.arsnh_review_adjudications
for each row execute function public.arsnh_review_write_audit();

commit;
