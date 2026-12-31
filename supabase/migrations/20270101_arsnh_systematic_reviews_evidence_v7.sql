-- ARSNH — Couche de traçabilité des extractions et évaluations critiques v7
-- Migration additive : ne modifie ni ne supprime les données des tables de revue existantes.
begin;

create table if not exists public.arsnh_review_extractions (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  record_id uuid not null references public.arsnh_review_records(id) on delete cascade,
  extractor_id uuid not null references auth.users(id) on delete restrict,
  revision_no integer not null default 1 check (revision_no > 0),
  extraction_data jsonb not null check (jsonb_typeof(extraction_data) = 'object'),
  source_locator text,
  created_at timestamptz not null default now(),
  constraint arsn_h_review_extractions_revision_unique unique (record_id, extractor_id, revision_no)
);

create table if not exists public.arsnh_review_appraisals (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  record_id uuid not null references public.arsnh_review_records(id) on delete cascade,
  evaluator_id uuid not null references auth.users(id) on delete restrict,
  framework text not null check (length(trim(framework)) > 0),
  revision_no integer not null default 1 check (revision_no > 0),
  appraisal_data jsonb not null check (jsonb_typeof(appraisal_data) = 'object'),
  overall_judgement text,
  source_locator text,
  created_at timestamptz not null default now(),
  constraint arsn_h_review_appraisals_revision_unique unique (record_id, evaluator_id, framework, revision_no)
);

create index if not exists arsn_h_review_extractions_project_idx
  on public.arsnh_review_extractions(project_id, record_id, created_at desc);
create index if not exists arsn_h_review_appraisals_project_idx
  on public.arsnh_review_appraisals(project_id, record_id, created_at desc);

alter table public.arsnh_review_extractions enable row level security;
alter table public.arsnh_review_appraisals enable row level security;

revoke all on public.arsnh_review_extractions from anon, authenticated;
revoke all on public.arsnh_review_appraisals from anon, authenticated;
grant select, insert on public.arsnh_review_extractions to authenticated;
grant select, insert on public.arsnh_review_appraisals to authenticated;

drop policy if exists arsn_h_review_extractions_read on public.arsnh_review_extractions;
create policy arsn_h_review_extractions_read
on public.arsnh_review_extractions for select to authenticated
using (public.arsnh_review_is_member(project_id));

drop policy if exists arsn_h_review_extractions_insert on public.arsnh_review_extractions;
create policy arsn_h_review_extractions_insert
on public.arsnh_review_extractions for insert to authenticated
with check (
  public.arsnh_review_has_role(project_id, array['owner','reviewer']::text[])
  and extractor_id = (select auth.uid())
  and public.arsnh_review_record_project(record_id) = project_id
);

drop policy if exists arsn_h_review_appraisals_read on public.arsnh_review_appraisals;
create policy arsn_h_review_appraisals_read
on public.arsnh_review_appraisals for select to authenticated
using (public.arsnh_review_is_member(project_id));

drop policy if exists arsn_h_review_appraisals_insert on public.arsnh_review_appraisals;
create policy arsn_h_review_appraisals_insert
on public.arsnh_review_appraisals for insert to authenticated
with check (
  public.arsnh_review_has_role(project_id, array['owner','reviewer']::text[])
  and evaluator_id = (select auth.uid())
  and public.arsnh_review_record_project(record_id) = project_id
);

drop trigger if exists arsn_h_review_extractions_project_check on public.arsnh_review_extractions;
create trigger arsn_h_review_extractions_project_check
before insert on public.arsnh_review_extractions
for each row execute function public.arsnh_review_validate_child_project();

drop trigger if exists arsn_h_review_appraisals_project_check on public.arsnh_review_appraisals;
create trigger arsn_h_review_appraisals_project_check
before insert on public.arsnh_review_appraisals
for each row execute function public.arsnh_review_validate_child_project();

drop trigger if exists arsn_h_review_audit_extractions on public.arsnh_review_extractions;
create trigger arsn_h_review_audit_extractions
after insert on public.arsnh_review_extractions
for each row execute function public.arsnh_review_write_audit();

drop trigger if exists arsn_h_review_audit_appraisals on public.arsnh_review_appraisals;
create trigger arsn_h_review_audit_appraisals
after insert on public.arsnh_review_appraisals
for each row execute function public.arsnh_review_write_audit();

comment on table public.arsnh_review_extractions is
'Versions immuables des données extraites par étude dans une revue ARSNH; chaque insertion est historisée.';
comment on table public.arsnh_review_appraisals is
'Évaluations critiques structurées et versionnées par évaluateur; chaque insertion est historisée.';

commit;
