-- ARSNH — Fondation sécurisée du suivi pédagogique
-- Migration additive : ne modifie ni ne supprime les tables existantes.
-- À exécuter dans Supabase SQL Editor après vérification de l'adresse du compte administrateur.
begin;

create table if not exists public.arsnh_access_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','department_manager','instructor','learner')),
  department_id uuid null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.arsnh_courses (
  id uuid primary key default gen_random_uuid(),
  course_code text not null unique,
  title text not null,
  description text,
  department_id uuid null,
  passing_score numeric(5,2) not null default 70 check (passing_score between 0 and 100),
  required_modules integer not null default 1 check (required_modules > 0),
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.arsnh_course_modules (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.arsnh_courses(id) on delete cascade,
  module_code text not null,
  title text not null,
  sequence_no integer not null,
  published boolean not null default false,
  estimated_minutes integer not null default 30 check (estimated_minutes > 0),
  created_at timestamptz not null default now(),
  unique(course_id,module_code),
  unique(course_id,sequence_no)
);

create table if not exists public.arsnh_enrollments (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.arsnh_courses(id) on delete restrict,
  learner_id uuid not null references auth.users(id) on delete restrict,
  status text not null default 'pending' check (status in ('pending','active','completed','suspended','withdrawn')),
  enrolled_at timestamptz not null default now(),
  validated_at timestamptz,
  validated_by uuid references auth.users(id),
  unique(course_id,learner_id)
);

-- Événements déclaratifs de consultation : ils documentent l'activité,
-- mais ne constituent jamais à eux seuls une preuve de compétence ou de réussite.
create table if not exists public.arsnh_learning_events (
  id bigint generated always as identity primary key,
  enrollment_id uuid not null references public.arsnh_enrollments(id) on delete cascade,
  learner_id uuid not null references auth.users(id) on delete restrict,
  module_id uuid not null references public.arsnh_course_modules(id) on delete restrict,
  event_type text not null check (event_type in ('lesson_opened','lesson_section_viewed','exercise_started','exercise_submitted')),
  event_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Validation de module réalisée par un responsable habilité, jamais par l'apprenant.
create table if not exists public.arsnh_module_validations (
  id uuid primary key default gen_random_uuid(),
  enrollment_id uuid not null references public.arsnh_enrollments(id) on delete cascade,
  module_id uuid not null references public.arsnh_course_modules(id) on delete restrict,
  learner_id uuid not null references auth.users(id) on delete restrict,
  validated boolean not null default false,
  reviewer_id uuid not null references auth.users(id) on delete restrict,
  reviewer_note text,
  validated_at timestamptz not null default now(),
  unique(enrollment_id,module_id)
);

-- Les notes sont conservées côté serveur. Aucun droit d'insertion direct n'est accordé
-- aux apprenants : une future fonction RPC sécurisée devra calculer les scores côté serveur.
create table if not exists public.arsnh_assessment_attempts (
  id uuid primary key default gen_random_uuid(),
  enrollment_id uuid not null references public.arsnh_enrollments(id) on delete cascade,
  learner_id uuid not null references auth.users(id) on delete restrict,
  assessment_code text not null,
  attempt_no integer not null check (attempt_no > 0),
  score numeric(5,2) not null check (score between 0 and 100),
  passed boolean not null,
  submitted_at timestamptz not null default now(),
  graded_by uuid references auth.users(id),
  unique(enrollment_id,assessment_code,attempt_no)
);

create table if not exists public.arsnh_audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  target_table text not null,
  target_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists arsn_h_enrollments_learner_idx on public.arsnh_enrollments(learner_id);
create index if not exists arsn_h_events_learner_idx on public.arsnh_learning_events(learner_id,created_at desc);
create index if not exists arsn_h_attempts_learner_idx on public.arsnh_assessment_attempts(learner_id,submitted_at desc);
create index if not exists arsn_h_validations_learner_idx on public.arsnh_module_validations(learner_id);

create or replace function public.arsnh_has_role(required_role text)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.active = true
      and (r.role = required_role or r.role = 'admin')
  );
$$;

create or replace function public.arsnh_is_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.arsnh_access_roles r
    where r.user_id = auth.uid() and r.role = 'admin' and r.active = true
  );
$$;

revoke all on function public.arsnh_has_role(text) from public;
revoke all on function public.arsnh_is_admin() from public;
grant execute on function public.arsnh_has_role(text) to authenticated;
grant execute on function public.arsnh_is_admin() to authenticated;

alter table public.arsnh_access_roles enable row level security;
alter table public.arsnh_courses enable row level security;
alter table public.arsnh_course_modules enable row level security;
alter table public.arsnh_enrollments enable row level security;
alter table public.arsnh_learning_events enable row level security;
alter table public.arsnh_module_validations enable row level security;
alter table public.arsnh_assessment_attempts enable row level security;
alter table public.arsnh_audit_logs enable row level security;

drop policy if exists "arsnh roles self read or admin" on public.arsnh_access_roles;
create policy "arsnh roles self read or admin" on public.arsnh_access_roles
for select to authenticated using (user_id = auth.uid() or public.arsnh_is_admin());
drop policy if exists "arsnh roles admin manage" on public.arsnh_access_roles;
create policy "arsnh roles admin manage" on public.arsnh_access_roles
for all to authenticated using (public.arsnh_is_admin()) with check (public.arsnh_is_admin());

drop policy if exists "arsnh published courses read" on public.arsnh_courses;
create policy "arsnh published courses read" on public.arsnh_courses
for select to authenticated using (published = true or public.arsnh_is_admin());
drop policy if exists "arsnh admin courses manage" on public.arsnh_courses;
create policy "arsnh admin courses manage" on public.arsnh_courses
for all to authenticated using (public.arsnh_is_admin()) with check (public.arsnh_is_admin());

drop policy if exists "arsnh published modules read" on public.arsnh_course_modules;
create policy "arsnh published modules read" on public.arsnh_course_modules
for select to authenticated using (
  published = true or public.arsnh_is_admin()
);
drop policy if exists "arsnh admin modules manage" on public.arsnh_course_modules;
create policy "arsnh admin modules manage" on public.arsnh_course_modules
for all to authenticated using (public.arsnh_is_admin()) with check (public.arsnh_is_admin());

drop policy if exists "arsnh learner enroll self" on public.arsnh_enrollments;
create policy "arsnh learner enroll self" on public.arsnh_enrollments
for insert to authenticated with check (learner_id = auth.uid() and status = 'pending');
drop policy if exists "arsnh learner own enrollment read" on public.arsnh_enrollments;
create policy "arsnh learner own enrollment read" on public.arsnh_enrollments
for select to authenticated using (learner_id = auth.uid() or public.arsnh_is_admin());
drop policy if exists "arsnh admin enrollment manage" on public.arsnh_enrollments;
create policy "arsnh admin enrollment manage" on public.arsnh_enrollments
for all to authenticated using (public.arsnh_is_admin()) with check (public.arsnh_is_admin());

drop policy if exists "arsnh learner own events read" on public.arsnh_learning_events;
create policy "arsnh learner own events read" on public.arsnh_learning_events
for select to authenticated using (learner_id = auth.uid() or public.arsnh_is_admin());
drop policy if exists "arsnh learner own events insert" on public.arsnh_learning_events;
create policy "arsnh learner own events insert" on public.arsnh_learning_events
for insert to authenticated with check (
  learner_id = auth.uid()
  and exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and e.learner_id = auth.uid() and e.status = 'active'
  )
  and exists (
    select 1 from public.arsnh_course_modules m
    where m.id = module_id and m.published = true
  )
);
drop policy if exists "arsnh admin events read" on public.arsnh_learning_events;
create policy "arsnh admin events read" on public.arsnh_learning_events
for all to authenticated using (public.arsnh_is_admin()) with check (public.arsnh_is_admin());

drop policy if exists "arsnh learner own validations read" on public.arsnh_module_validations;
create policy "arsnh learner own validations read" on public.arsnh_module_validations
for select to authenticated using (learner_id = auth.uid() or public.arsnh_is_admin());
drop policy if exists "arsnh admin validations manage" on public.arsnh_module_validations;
create policy "arsnh admin validations manage" on public.arsnh_module_validations
for all to authenticated using (public.arsnh_is_admin()) with check (public.arsnh_is_admin());

drop policy if exists "arsnh learner own attempts read" on public.arsnh_assessment_attempts;
create policy "arsnh learner own attempts read" on public.arsnh_assessment_attempts
for select to authenticated using (learner_id = auth.uid() or public.arsnh_is_admin());
drop policy if exists "arsnh admin attempts manage" on public.arsnh_assessment_attempts;
create policy "arsnh admin attempts manage" on public.arsnh_assessment_attempts
for all to authenticated using (public.arsnh_is_admin()) with check (public.arsnh_is_admin());

drop policy if exists "arsnh admin audit read" on public.arsnh_audit_logs;
create policy "arsnh admin audit read" on public.arsnh_audit_logs
for select to authenticated using (public.arsnh_is_admin());
drop policy if exists "arsnh admin audit insert" on public.arsnh_audit_logs;
create policy "arsnh admin audit insert" on public.arsnh_audit_logs
for insert to authenticated with check (actor_id = auth.uid() and public.arsnh_is_admin());

grant select on public.arsnh_courses, public.arsnh_course_modules to authenticated;
grant select, insert on public.arsnh_enrollments to authenticated;
grant select, insert on public.arsnh_learning_events to authenticated;
grant select on public.arsnh_module_validations, public.arsnh_assessment_attempts to authenticated;
grant select, insert on public.arsnh_audit_logs to authenticated;
grant select on public.arsnh_access_roles to authenticated;
grant usage, select on sequence public.arsnh_learning_events_id_seq, public.arsnh_audit_logs_id_seq to authenticated;

-- Amorçage conditionnel du compte administrateur connu de l'ARSNH.
-- Si le compte Auth utilisé pour l'administration a une autre adresse, ne pas
-- attribuer ce rôle à un autre compte : corriger l'adresse après vérification dans Auth.
insert into public.arsnh_access_roles(user_id,role,active)
select id,'admin',true
from auth.users
where lower(email) = lower('moussboukarysabiou@gmail.com')
on conflict (user_id) do update set role='admin', active=true, updated_at=now();

commit;

-- IMPORTANT :
-- 1) Cette migration ne modifie pas les tables profiles/departments/certificates existantes.
-- 2) La sécurité des attestations existantes doit faire l'objet d'un audit RLS distinct.
-- 3) Les événements de consultation ne prouvent pas à eux seuls qu'un cours a été étudié.
-- 4) Les notes ne sont pas saisissables par les apprenants. Une fonction RPC de correction
--    côté serveur et une banque d'épreuves validée sont nécessaires avant toute certification.
