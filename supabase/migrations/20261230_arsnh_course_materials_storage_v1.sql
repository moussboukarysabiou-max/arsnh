-- ARSNH : dépôt sécurisé des supports pédagogiques PDF, Word, Excel et images
create table if not exists public.arsnh_course_materials (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.arsnh_courses(id) on delete cascade,
  module_id uuid not null references public.arsnh_course_modules(id) on delete cascade,
  title text not null,
  original_filename text not null,
  object_path text not null unique,
  mime_type text not null,
  file_size bigint not null check (file_size > 0 and file_size <= 20971520),
  uploaded_by uuid not null default auth.uid(),
  created_at timestamptz not null default now()
);

create index if not exists arsn_h_course_materials_module_idx
  on public.arsnh_course_materials(module_id, created_at desc);

alter table public.arsnh_course_materials enable row level security;

drop policy if exists "arsnh_course_materials_admin_all" on public.arsnh_course_materials;
create policy "arsnh_course_materials_admin_all"
on public.arsnh_course_materials
for all to authenticated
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

drop policy if exists "arsnh_course_materials_learner_read" on public.arsnh_course_materials;
create policy "arsnh_course_materials_learner_read"
on public.arsnh_course_materials
for select to authenticated
using (
  exists (
    select 1
    from public.arsnh_course_modules m
    join public.arsnh_enrollments e on e.course_id = m.course_id
    where m.id = arsn_h_course_materials.module_id
      and m.published = true
      and e.learner_id = auth.uid()
      and e.status = 'active'
  )
);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'arsnh-course-materials',
  'arsnh-course-materials',
  false,
  20971520,
  array[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'image/jpeg',
    'image/png',
    'image/webp'
  ]
)
on conflict (id) do update
set public = false,
    file_size_limit = 20971520,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "arsnh_course_materials_storage_admin_insert" on storage.objects;
create policy "arsnh_course_materials_storage_admin_insert"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'arsnh-course-materials'
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role in ('admin','department_manager')
      and r.active = true
  )
);

drop policy if exists "arsnh_course_materials_storage_admin_delete" on storage.objects;
create policy "arsnh_course_materials_storage_admin_delete"
on storage.objects for delete to authenticated
using (
  bucket_id = 'arsnh-course-materials'
  and exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role in ('admin','department_manager')
      and r.active = true
  )
);

drop policy if exists "arsnh_course_materials_storage_read" on storage.objects;
create policy "arsnh_course_materials_storage_read"
on storage.objects for select to authenticated
using (
  bucket_id = 'arsnh-course-materials'
  and (
    exists (
      select 1 from public.arsnh_access_roles r
      where r.user_id = auth.uid()
        and r.role in ('admin','department_manager')
        and r.active = true
    )
    or exists (
      select 1
      from public.arsnh_course_materials cm
      join public.arsnh_course_modules m on m.id = cm.module_id
      join public.arsnh_enrollments e on e.course_id = cm.course_id
      where cm.object_path = name
        and m.published = true
        and e.learner_id = auth.uid()
        and e.status = 'active'
    )
  )
);
