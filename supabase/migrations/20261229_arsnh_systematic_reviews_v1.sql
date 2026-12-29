-- ARSNH — Gestion sécurisée des revues systématiques v1
-- Migration additive. À exécuter après le socle ARSNH learning_security.
-- Ne contient aucune clé de service et n'accorde aucun accès anonyme.

begin;

create table if not exists public.arsnh_review_projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  research_question text,
  protocol_version text not null default '0.1',
  status text not null default 'draft'
    check (status in ('draft','registered','searching','screening','extraction','risk_of_bias','synthesis','completed','archived')),
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.arsnh_review_members (
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete restrict,
  member_role text not null check (member_role in ('owner','reviewer','adjudicator','read_only')),
  active boolean not null default true,
  added_by uuid not null references auth.users(id) on delete restrict,
  added_at timestamptz not null default now(),
  primary key(project_id,user_id)
);

create table if not exists public.arsnh_review_searches (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  database_name text not null,
  platform text,
  exact_query text not null,
  filters jsonb not null default '{}'::jsonb,
  searched_at timestamptz not null,
  results_count integer not null check (results_count >= 0),
  export_filename text,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table if not exists public.arsnh_review_records (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  title text not null,
  authors text,
  publication_year integer check (publication_year between 1800 and 2200),
  doi text,
  pmid text,
  source_database text,
  abstract text,
  full_text_uri text,
  record_status text not null default 'identified'
    check (record_status in ('identified','deduplicated','screening','full_text','included','excluded','unretrievable')),
  duplicate_group_id uuid,
  cohort_parent_id text,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists arsn_h_review_record_doi_unique
  on public.arsnh_review_records(project_id, lower(doi))
  where doi is not null and length(trim(doi)) > 0;

create index if not exists arsn_h_review_records_project_status
  on public.arsnh_review_records(project_id,record_status);

create table if not exists public.arsnh_review_screenings (
  id uuid primary key default gen_random_uuid(),
  record_id uuid not null references public.arsnh_review_records(id) on delete cascade,
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  reviewer_id uuid not null references auth.users(id) on delete restrict,
  stage text not null check (stage in ('title_abstract','full_text')),
  decision text not null check (decision in ('include','exclude','uncertain')),
  exclusion_reason text,
  rationale text,
  submitted_at timestamptz not null default now(),
  unique(record_id,reviewer_id,stage),
  check ((decision <> 'exclude') or (exclusion_reason is not null and length(trim(exclusion_reason)) > 0))
);

create table if not exists public.arsnh_review_adjudications (
  id uuid primary key default gen_random_uuid(),
  record_id uuid not null references public.arsnh_review_records(id) on delete cascade,
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  adjudicator_id uuid not null references auth.users(id) on delete restrict,
  stage text not null check (stage in ('title_abstract','full_text')),
  final_decision text not null check (final_decision in ('include','exclude')),
  exclusion_reason text,
  rationale text not null,
  adjudicated_at timestamptz not null default now(),
  check ((final_decision <> 'exclude') or (exclusion_reason is not null and length(trim(exclusion_reason)) > 0))
);

create table if not exists public.arsnh_review_audit (
  id bigint generated always as identity primary key,
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_table text not null,
  entity_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.arsnh_review_is_member(p_project uuid)
returns boolean language sql stable security definer
set search_path = pg_catalog, public set row_security = off as $$
 select exists(select 1 from public.arsnh_review_members m
   where m.project_id=p_project and m.user_id=auth.uid() and m.active);
$$;

create or replace function public.arsnh_review_has_role(p_project uuid,p_roles text[])
returns boolean language sql stable security definer
set search_path = pg_catalog, public set row_security = off as $$
 select exists(select 1 from public.arsnh_review_members m
   where m.project_id=p_project and m.user_id=auth.uid()
     and m.active and m.member_role=any(p_roles));
$$;

create or replace function public.arsnh_review_record_project(p_record uuid)
returns uuid language sql stable security definer
set search_path = pg_catalog, public set row_security = off as $$
 select r.project_id from public.arsnh_review_records r where r.id=p_record;
$$;

revoke all on function public.arsnh_review_is_member(uuid) from public,anon;
revoke all on function public.arsnh_review_has_role(uuid,text[]) from public,anon;
revoke all on function public.arsnh_review_record_project(uuid) from public,anon;
grant execute on function public.arsnh_review_is_member(uuid) to authenticated;
grant execute on function public.arsnh_review_has_role(uuid,text[]) to authenticated;
grant execute on function public.arsnh_review_record_project(uuid) to authenticated;

alter table public.arsnh_review_projects enable row level security;
alter table public.arsnh_review_members enable row level security;
alter table public.arsnh_review_searches enable row level security;
alter table public.arsnh_review_records enable row level security;
alter table public.arsnh_review_screenings enable row level security;
alter table public.arsnh_review_adjudications enable row level security;
alter table public.arsnh_review_audit enable row level security;

drop policy if exists arsn_h_review_projects_read on public.arsnh_review_projects;
create policy arsn_h_review_projects_read on public.arsnh_review_projects
for select to authenticated using (public.arsnh_review_is_member(id));
drop policy if exists arsn_h_review_projects_create on public.arsnh_review_projects;
create policy arsn_h_review_projects_create on public.arsnh_review_projects
for insert to authenticated with check (created_by=auth.uid());
drop policy if exists arsn_h_review_projects_owner_update on public.arsnh_review_projects;
create policy arsn_h_review_projects_owner_update on public.arsnh_review_projects
for update to authenticated using (public.arsnh_review_has_role(id,array['owner']))
with check (public.arsnh_review_has_role(id,array['owner']));

drop policy if exists arsn_h_review_members_read on public.arsnh_review_members;
create policy arsn_h_review_members_read on public.arsnh_review_members
for select to authenticated using (public.arsnh_review_is_member(project_id));
drop policy if exists arsn_h_review_members_owner_manage on public.arsnh_review_members;
create policy arsn_h_review_members_owner_manage on public.arsnh_review_members
for all to authenticated using (public.arsnh_review_has_role(project_id,array['owner']))
with check (public.arsnh_review_has_role(project_id,array['owner']));

drop policy if exists arsn_h_review_searches_read on public.arsnh_review_searches;
create policy arsn_h_review_searches_read on public.arsnh_review_searches
for select to authenticated using (public.arsnh_review_is_member(project_id));
drop policy if exists arsn_h_review_searches_insert on public.arsnh_review_searches;
create policy arsn_h_review_searches_insert on public.arsnh_review_searches
for insert to authenticated with check (
 public.arsnh_review_has_role(project_id,array['owner','reviewer']) and created_by=auth.uid()
);

drop policy if exists arsn_h_review_records_read on public.arsnh_review_records;
create policy arsn_h_review_records_read on public.arsnh_review_records
for select to authenticated using (public.arsnh_review_is_member(project_id));
drop policy if exists arsn_h_review_records_insert on public.arsnh_review_records;
create policy arsn_h_review_records_insert on public.arsnh_review_records
for insert to authenticated with check (
 public.arsnh_review_has_role(project_id,array['owner','reviewer']) and created_by=auth.uid()
);
drop policy if exists arsn_h_review_records_update on public.arsnh_review_records;
create policy arsn_h_review_records_update on public.arsnh_review_records
for update to authenticated using (public.arsnh_review_has_role(project_id,array['owner']))
with check (public.arsnh_review_has_role(project_id,array['owner']));

drop policy if exists arsn_h_review_screenings_read on public.arsnh_review_screenings;
create policy arsn_h_review_screenings_read on public.arsnh_review_screenings
for select to authenticated using (public.arsnh_review_is_member(project_id));
drop policy if exists arsn_h_review_screenings_insert on public.arsnh_review_screenings;
create policy arsn_h_review_screenings_insert on public.arsnh_review_screenings
for insert to authenticated with check (
 public.arsnh_review_has_role(project_id,array['reviewer','owner'])
 and reviewer_id=auth.uid()
 and public.arsnh_review_record_project(record_id)=project_id
);
drop policy if exists arsn_h_review_screenings_update on public.arsnh_review_screenings;
create policy arsn_h_review_screenings_update on public.arsnh_review_screenings
for update to authenticated using (reviewer_id=auth.uid() and public.arsnh_review_is_member(project_id))
with check (reviewer_id=auth.uid() and public.arsnh_review_is_member(project_id));

drop policy if exists arsn_h_review_adjudications_read on public.arsnh_review_adjudications;
create policy arsn_h_review_adjudications_read on public.arsnh_review_adjudications
for select to authenticated using (public.arsnh_review_is_member(project_id));
drop policy if exists arsn_h_review_adjudications_insert on public.arsnh_review_adjudications;
create policy arsn_h_review_adjudications_insert on public.arsnh_review_adjudications
for insert to authenticated with check (
 public.arsnh_review_has_role(project_id,array['adjudicator','owner'])
 and adjudicator_id=auth.uid()
 and public.arsnh_review_record_project(record_id)=project_id
);

drop policy if exists arsn_h_review_audit_read on public.arsnh_review_audit;
create policy arsn_h_review_audit_read on public.arsnh_review_audit
for select to authenticated using (public.arsnh_review_has_role(project_id,array['owner','adjudicator']));

-- No client-side update/delete on audit; no anonymous access to the schema.
revoke all on public.arsnh_review_projects, public.arsnh_review_members,
 public.arsnh_review_searches, public.arsnh_review_records,
 public.arsnh_review_screenings, public.arsnh_review_adjudications,
 public.arsnh_review_audit from anon, public;

grant select,insert,update on public.arsnh_review_projects to authenticated;
grant select,insert,update,delete on public.arsnh_review_members to authenticated;
grant select,insert on public.arsnh_review_searches to authenticated;
grant select,insert,update on public.arsnh_review_records to authenticated;
grant select,insert,update on public.arsnh_review_screenings to authenticated;
grant select,insert on public.arsnh_review_adjudications to authenticated;
grant select on public.arsnh_review_audit to authenticated;

commit;
