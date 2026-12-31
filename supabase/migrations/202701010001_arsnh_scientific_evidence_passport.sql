-- ARSNH Evidence Intelligence — Passeport de preuve scientifique
-- Migration initiale : 2027-01-01
-- Note : cette migration a été appliquée directement au projet Supabase ARSNH
-- et les objets ont été vérifiés après exécution. Conserver ce fichier comme
-- référence versionnée. Ne pas la rejouer sans vérifier l'état de la base.

begin;

create table if not exists public.arsnh_review_claims (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  claim_text text not null check (length(btrim(claim_text)) >= 12),
  claim_type text not null default 'result'
    check (claim_type in ('background','method','result','interpretation','limitation','recommendation')),
  validation_status text not null default 'draft'
    check (validation_status in ('draft','under_review','approved','rejected')),
  created_by uuid not null references auth.users(id),
  validated_by uuid references auth.users(id),
  validated_at timestamptz,
  validation_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.arsnh_review_claim_sources (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.arsnh_review_projects(id) on delete cascade,
  claim_id uuid not null references public.arsnh_review_claims(id) on delete cascade,
  record_id uuid not null references public.arsnh_review_records(id) on delete restrict,
  source_locator text not null check (length(btrim(source_locator)) >= 2),
  excerpt text,
  evidence_relation text not null default 'supports'
    check (evidence_relation in ('supports','contradicts','contextualizes')),
  human_verified boolean not null default false,
  verified_by uuid references auth.users(id),
  verified_at timestamptz,
  added_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create index if not exists arsn_h_review_claims_project_idx
  on public.arsnh_review_claims(project_id, created_at desc);
create index if not exists arsn_h_review_claim_sources_claim_idx
  on public.arsnh_review_claim_sources(project_id, claim_id, created_at);
create index if not exists arsn_h_review_claim_sources_record_idx
  on public.arsnh_review_claim_sources(project_id, record_id);

alter table public.arsnh_review_claims enable row level security;
alter table public.arsnh_review_claim_sources enable row level security;

drop policy if exists arsn_h_review_claims_read on public.arsnh_review_claims;
create policy arsn_h_review_claims_read on public.arsnh_review_claims
for select to authenticated using (public.arsnh_review_is_member(project_id));
drop policy if exists arsn_h_review_claims_insert on public.arsnh_review_claims;
create policy arsn_h_review_claims_insert on public.arsnh_review_claims
for insert to authenticated with check (
  public.arsnh_review_has_role(project_id, array['owner','reviewer']::text[])
  and created_by = auth.uid()
);
drop policy if exists arsn_h_review_claims_update on public.arsnh_review_claims;
create policy arsn_h_review_claims_update on public.arsnh_review_claims
for update to authenticated using (
  public.arsnh_review_has_role(project_id, array['owner','reviewer','adjudicator']::text[])
) with check (
  public.arsnh_review_has_role(project_id, array['owner','reviewer','adjudicator']::text[])
);

drop policy if exists arsn_h_review_claim_sources_read on public.arsnh_review_claim_sources;
create policy arsn_h_review_claim_sources_read on public.arsnh_review_claim_sources
for select to authenticated using (public.arsnh_review_is_member(project_id));
drop policy if exists arsn_h_review_claim_sources_insert on public.arsnh_review_claim_sources;
create policy arsn_h_review_claim_sources_insert on public.arsnh_review_claim_sources
for insert to authenticated with check (
  public.arsnh_review_has_role(project_id, array['owner','reviewer']::text[])
  and added_by = auth.uid()
);
drop policy if exists arsn_h_review_claim_sources_update on public.arsnh_review_claim_sources;
create policy arsn_h_review_claim_sources_update on public.arsnh_review_claim_sources
for update to authenticated using (
  public.arsnh_review_has_role(project_id, array['owner','reviewer','adjudicator']::text[])
) with check (
  public.arsnh_review_has_role(project_id, array['owner','reviewer','adjudicator']::text[])
);

create or replace function public.arsnh_review_validate_claim_source()
returns trigger language plpgsql security definer
set search_path = pg_catalog, public
as $$
declare v_claim_project uuid; v_record_project uuid;
begin
  select project_id into v_claim_project from public.arsnh_review_claims where id = new.claim_id;
  select project_id into v_record_project from public.arsnh_review_records where id = new.record_id;
  if v_claim_project is null or v_record_project is null
     or v_claim_project <> new.project_id or v_record_project <> new.project_id then
    raise exception 'Claim, source and record must belong to the same review project.';
  end if;
  if new.human_verified then
    if not public.arsnh_review_has_role(new.project_id, array['owner','adjudicator']::text[]) then
      raise exception 'Only the owner or adjudicator may verify evidence.';
    end if;
    new.verified_by := auth.uid();
    new.verified_at := now();
  else
    new.verified_by := null;
    new.verified_at := null;
  end if;
  return new;
end;
$$;

drop trigger if exists arsn_h_review_claim_source_check on public.arsnh_review_claim_sources;
create trigger arsn_h_review_claim_source_check
before insert or update of project_id, claim_id, record_id, human_verified
on public.arsnh_review_claim_sources
for each row execute function public.arsnh_review_validate_claim_source();

create or replace function public.arsnh_review_claim_touch()
returns trigger language plpgsql set search_path = pg_catalog, public
as $$ begin new.updated_at = now(); return new; end; $$;

drop trigger if exists arsn_h_review_claim_touch on public.arsnh_review_claims;
create trigger arsn_h_review_claim_touch before update on public.arsnh_review_claims
for each row execute function public.arsnh_review_claim_touch();

drop trigger if exists arsn_h_review_audit_claims on public.arsnh_review_claims;
create trigger arsn_h_review_audit_claims after insert or update or delete on public.arsnh_review_claims
for each row execute function public.arsnh_review_write_audit();
drop trigger if exists arsn_h_review_audit_claim_sources on public.arsnh_review_claim_sources;
create trigger arsn_h_review_audit_claim_sources after insert or update or delete on public.arsnh_review_claim_sources
for each row execute function public.arsnh_review_write_audit();


-- Protection serveur : seuls owner/adjudicator peuvent approuver ou rejeter.
create or replace function public.arsnh_review_guard_claim_validation()
returns trigger language plpgsql security definer
set search_path = pg_catalog, public
as $
begin
  if tg_op = 'INSERT' then
    if new.validation_status not in ('draft','under_review') then
      if not public.arsnh_review_has_role(new.project_id, array['owner','adjudicator']::text[]) then
        raise exception 'Only the owner or adjudicator may approve or reject a claim.';
      end if;
      new.validated_by := auth.uid();
      new.validated_at := now();
    end if;
  elsif new.validation_status is distinct from old.validation_status
     or new.validated_by is distinct from old.validated_by
     or new.validated_at is distinct from old.validated_at then
    if not public.arsnh_review_has_role(new.project_id, array['owner','adjudicator']::text[]) then
      raise exception 'Only the owner or adjudicator may change claim validation.';
    end if;
    if new.validation_status in ('approved','rejected') then
      new.validated_by := auth.uid();
      new.validated_at := now();
    end if;
  end if;
  return new;
end;
$;

drop trigger if exists arsn_h_review_claim_validation_guard on public.arsnh_review_claims;
create trigger arsn_h_review_claim_validation_guard
before insert or update on public.arsnh_review_claims
for each row execute function public.arsnh_review_guard_claim_validation();

commit;
