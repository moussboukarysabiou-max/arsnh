-- ARSNH — Médiathèque documentaire centrale v1
-- Les documents restent privés tant qu'ils ne sont pas associés à un module et publiés.
create table if not exists public.arsnh_document_library (
  id uuid primary key default gen_random_uuid(),
  course_id uuid references public.arsnh_courses(id) on delete set null,
  module_id uuid references public.arsnh_course_modules(id) on delete set null,
  title text not null,
  original_filename text not null,
  object_path text not null unique,
  mime_type text not null default 'application/octet-stream',
  file_size bigint not null check (file_size > 0 and file_size <= 20971520),
  published boolean not null default false,
  uploaded_by uuid not null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint arsn_h_document_library_publish_target
    check (published = false or module_id is not null)
);

create index if not exists arsn_h_document_library_module_idx
  on public.arsnh_document_library(module_id, published, created_at desc);
create index if not exists arsn_h_document_library_course_idx
  on public.arsnh_document_library(course_id, created_at desc);

alter table public.arsnh_document_library enable row level security;

drop policy if exists "arsnh_document_library_admin_all" on public.arsnh_document_library;
create policy "arsnh_document_library_admin_all"
on public.arsnh_document_library for all to authenticated
using (
  exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role in ('admin','department_manager')
      and r.active = true
  )
)
with check (
  exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role in ('admin','department_manager')
      and r.active = true
  )
);

drop policy if exists "arsnh_document_library_learner_read" on public.arsnh_document_library;
create policy "arsnh_document_library_learner_read"
on public.arsnh_document_library for select to authenticated
using (
  published = true
  and exists (
    select 1
    from public.arsnh_course_modules m
    join public.arsnh_enrollments e on e.course_id = m.course_id
    where m.id = arsn_h_document_library.module_id
      and m.published = true
      and e.learner_id = auth.uid()
      and e.status = 'active'
  )
);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('arsnh-document-library','arsnh-document-library',false,20971520,null)
on conflict (id) do update
set public = false, file_size_limit = 20971520, allowed_mime_types = null;

drop policy if exists "arsnh_document_library_storage_admin_insert" on storage.objects;
create policy "arsnh_document_library_storage_admin_insert"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'arsnh-document-library'
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role in ('admin','department_manager')
      and r.active = true
  )
);

drop policy if exists "arsnh_document_library_storage_admin_delete" on storage.objects;
create policy "arsnh_document_library_storage_admin_delete"
on storage.objects for delete to authenticated
using (
  bucket_id = 'arsnh-document-library'
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role in ('admin','department_manager')
      and r.active = true
  )
);

drop policy if exists "arsnh_document_library_storage_read" on storage.objects;
create policy "arsnh_document_library_storage_read"
on storage.objects for select to authenticated
using (
  bucket_id = 'arsnh-document-library'
  and (
    exists (
      select 1 from public.arsnh_access_roles r
      where r.user_id = auth.uid()
        and r.role in ('admin','department_manager')
        and r.active = true
    )
    or exists (
      select 1
      from public.arsnh_document_library d
      join public.arsnh_course_modules m on m.id = d.module_id
      join public.arsnh_enrollments e on e.course_id = m.course_id
      where d.object_path = name
        and d.published = true
        and m.published = true
        and e.learner_id = auth.uid()
        and e.status = 'active'
    )
  )
);
