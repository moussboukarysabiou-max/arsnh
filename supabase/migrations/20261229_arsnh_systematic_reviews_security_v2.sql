-- ARSNH — Correctifs de sécurité et d'intégrité du gestionnaire de revues
-- Migration additive à exécuter APRÈS 20261229_arsnh_systematic_reviews_v1.sql.
-- Aucun accès anon ; aucun secret privilégié.

begin;

-- 1) Le créateur devient automatiquement propriétaire du projet.
create or replace function public.arsnh_review_bootstrap_owner()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  insert into public.arsnh_review_members(project_id,user_id,member_role,active,added_by)
  values(new.id,new.created_by,'owner',true,new.created_by)
  on conflict(project_id,user_id) do update
    set member_role='owner',active=true;
  return new;
end;
$$;

drop trigger if exists arsn_h_review_project_owner_bootstrap on public.arsnh_review_projects;
create trigger arsn_h_review_project_owner_bootstrap
after insert on public.arsnh_review_projects
for each row execute function public.arsnh_review_bootstrap_owner();

-- 2) Un évaluateur ne lit que ses propres décisions.
-- Owner et adjudicator conservent la visibilité nécessaire à la supervision/arbitrage.
drop policy if exists arsn_h_review_screenings_read on public.arsnh_review_screenings;
create policy arsn_h_review_screenings_read on public.arsnh_review_screenings
for select to authenticated
using (
  reviewer_id=auth.uid()
  or public.arsnh_review_has_role(project_id,array['owner','adjudicator'])
);

-- 3) Vérifier systématiquement que l'enregistrement et le projet concordent.
create or replace function public.arsnh_review_validate_child_project()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare actual_project uuid;
begin
  select project_id into actual_project
  from public.arsnh_review_records
  where id=new.record_id;

  if actual_project is null or actual_project <> new.project_id then
    raise exception 'record_id et project_id ne correspondent pas';
  end if;
  return new;
end;
$$;

drop trigger if exists arsn_h_review_screening_project_check on public.arsnh_review_screenings;
create trigger arsn_h_review_screening_project_check
before insert or update of record_id,project_id on public.arsnh_review_screenings
for each row execute function public.arsnh_review_validate_child_project();

drop trigger if exists arsn_h_review_adjudication_project_check on public.arsnh_review_adjudications;
create trigger arsn_h_review_adjudication_project_check
before insert or update of record_id,project_id on public.arsnh_review_adjudications
for each row execute function public.arsnh_review_validate_child_project();

-- 4) Horodatage automatique des modifications.
create or replace function public.arsnh_review_touch_updated_at()
returns trigger language plpgsql
set search_path = pg_catalog, public as $$
begin
  new.updated_at=now();
  return new;
end;
$$;

drop trigger if exists arsn_h_review_projects_touch on public.arsnh_review_projects;
create trigger arsn_h_review_projects_touch before update on public.arsnh_review_projects
for each row execute function public.arsnh_review_touch_updated_at();

drop trigger if exists arsn_h_review_records_touch on public.arsnh_review_records;
create trigger arsn_h_review_records_touch before update on public.arsnh_review_records
for each row execute function public.arsnh_review_touch_updated_at();

-- 5) Journalisation automatique append-only des insertions et modifications.
create or replace function public.arsnh_review_write_audit()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_project uuid;
  v_id text;
begin
  if TG_OP='DELETE' then
    v_project=coalesce(to_jsonb(old)->>'project_id',to_jsonb(old)->>'id')::uuid;
    v_id=coalesce(to_jsonb(old)->>'id',to_jsonb(old)->>'record_id',to_jsonb(old)->>'user_id');
  else
    v_project=coalesce(to_jsonb(new)->>'project_id',to_jsonb(new)->>'id')::uuid;
    v_id=coalesce(to_jsonb(new)->>'id',to_jsonb(new)->>'record_id',to_jsonb(new)->>'user_id');
  end if;

  insert into public.arsnh_review_audit(project_id,actor_id,action,entity_table,entity_id,details)
  values(
    v_project,
    auth.uid(),
    TG_OP,
    TG_TABLE_NAME,
    v_id,
    jsonb_build_object(
      'operation',TG_OP,
      'new',case when TG_OP in ('INSERT','UPDATE') then to_jsonb(new) else null end,
      'old',case when TG_OP in ('UPDATE','DELETE') then to_jsonb(old) else null end
    )
  );
  if TG_OP='DELETE' then return old; else return new; end if;
end;
$$;

drop trigger if exists arsn_h_review_audit_projects on public.arsnh_review_projects;
create trigger arsn_h_review_audit_projects after insert or update or delete on public.arsnh_review_projects
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_review_audit_members on public.arsnh_review_members;
create trigger arsn_h_review_audit_members after insert or update or delete on public.arsnh_review_members
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_review_audit_searches on public.arsnh_review_searches;
create trigger arsn_h_review_audit_searches after insert on public.arsnh_review_searches
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_review_audit_records on public.arsnh_review_records;
create trigger arsn_h_review_audit_records after insert or update or delete on public.arsnh_review_records
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_review_audit_screenings on public.arsnh_review_screenings;
create trigger arsn_h_review_audit_screenings after insert or update or delete on public.arsnh_review_screenings
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_review_audit_adjudications on public.arsnh_review_adjudications;
create trigger arsn_h_review_audit_adjudications after insert on public.arsnh_review_adjudications
for each row execute function public.arsnh_review_write_audit();

-- Les fonctions internes ne sont pas exposées aux rôles anon/public.
revoke all on function public.arsnh_review_bootstrap_owner() from public,anon;
revoke all on function public.arsnh_review_validate_child_project() from public,anon;
revoke all on function public.arsnh_review_touch_updated_at() from public,anon;
revoke all on function public.arsnh_review_write_audit() from public,anon;

commit;
