-- ARSNH — Attestations individuelles et stockage privé
-- À exécuter dans Supabase SQL Editor avant d'activer la rubrique dans le portail.

begin;

create table if not exists public.arsnh_certificates (
  id uuid primary key default gen_random_uuid(),
  learner_id uuid not null references auth.users(id) on delete restrict,
  enrollment_id uuid not null references public.arsnh_enrollments(id) on delete restrict,
  certificate_code text not null unique,
  title text not null,
  file_path text not null unique,
  issued_at timestamptz not null default now(),
  issued_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  constraint arsn_h_certificates_code_nonempty check (length(trim(certificate_code)) > 0),
  constraint arsn_h_certificates_title_nonempty check (length(trim(title)) > 0),
  constraint arsn_h_certificates_path_nonempty check (length(trim(file_path)) > 0)
);

create index if not exists arsn_h_certificates_learner_idx
  on public.arsnh_certificates (learner_id, issued_at desc);
create index if not exists arsn_h_certificates_enrollment_idx
  on public.arsnh_certificates (enrollment_id);

alter table public.arsnh_certificates enable row level security;

drop policy if exists "ARSNH learners read own certificates" on public.arsnh_certificates;
create policy "ARSNH learners read own certificates"
on public.arsnh_certificates for select to authenticated
using (learner_id = auth.uid());

drop policy if exists "ARSNH admins read all certificates" on public.arsnh_certificates;
create policy "ARSNH admins read all certificates"
on public.arsnh_certificates for select to authenticated
using (
  exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
  )
);

drop policy if exists "ARSNH admins issue certificates" on public.arsnh_certificates;
create policy "ARSNH admins issue certificates"
on public.arsnh_certificates for insert to authenticated
with check (
  issued_by = auth.uid()
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
  )
  and exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id
      and e.learner_id = arsnh_certificates.learner_id
      and e.status = 'active'
  )
);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('arsnh-certificates', 'arsnh-certificates', false, 10485760, array['application/pdf'])
on conflict (id) do update
set public = false,
    file_size_limit = 10485760,
    allowed_mime_types = array['application/pdf'];

drop policy if exists "ARSNH admins upload certificates" on storage.objects;
create policy "ARSNH admins upload certificates"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'arsnh-certificates'
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
  )
);

drop policy if exists "ARSNH admins update certificates" on storage.objects;
create policy "ARSNH admins update certificates"
on storage.objects for update to authenticated
using (
  bucket_id = 'arsnh-certificates'
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
  )
)
with check (
  bucket_id = 'arsnh-certificates'
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
  )
);

drop policy if exists "ARSNH users read authorized certificate files" on storage.objects;
create policy "ARSNH users read authorized certificate files"
on storage.objects for select to authenticated
using (
  bucket_id = 'arsnh-certificates'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or exists (
      select 1 from public.arsnh_access_roles r
      where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
    )
  )
);


-- Contrôle serveur de l'éligibilité : impossible d'insérer une attestation
-- si le parcours n'est pas terminé selon la fonction officielle de progression.
create or replace function public.arsnh_guard_certificate_issue()
returns trigger
language plpgsql
security definer
set search_path = public
as $
declare
  progress record;
  enrollment_row record;
begin
  if not exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
  ) then
    raise exception 'Seule la Direction générale peut délivrer une attestation.';
  end if;

  select e.id, e.learner_id, e.status
    into enrollment_row
  from public.arsnh_enrollments e
  where e.id = new.enrollment_id;

  if enrollment_row.id is null
     or enrollment_row.learner_id <> new.learner_id
     or enrollment_row.status <> 'active' then
    raise exception 'Inscription active introuvable pour cet apprenant.';
  end if;

  select * into progress
  from public.arsnh_get_course_progress(new.enrollment_id);

  if progress.eligible_for_completion is distinct from true then
    raise exception 'Attestation refusée : le parcours ou les examens obligatoires ne sont pas validés.';
  end if;

  if split_part(new.file_path, '/', 1) <> new.learner_id::text then
    raise exception 'Le fichier doit être rangé dans le dossier privé de cet apprenant.';
  end if;

  return new;
end;
$;

drop trigger if exists arsn_h_certificate_eligibility_guard on public.arsnh_certificates;
create trigger arsn_h_certificate_eligibility_guard
before insert on public.arsnh_certificates
for each row execute function public.arsnh_guard_certificate_issue();

revoke all on function public.arsnh_guard_certificate_issue() from public;

commit;

-- Contrôle attendu : la table existe et le bucket reste privé.
select
  to_regclass('public.arsnh_certificates') as table_attestations,
  (select public from storage.buckets where id = 'arsnh-certificates') as bucket_public;
