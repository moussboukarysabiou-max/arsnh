-- ARSNH — Socle sécurisé de formation et de suivi pédagogique
-- Migration additive. À exécuter UNE SEULE FOIS après examen du préflight RLS.
-- N'altère pas les tables historiques profiles, departments ou certificates.

begin;

create table if not exists public.arsnh_access_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','department_manager','instructor','learner')),
  department_id uuid,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.arsnh_courses (
  id uuid primary key default gen_random_uuid(),
  course_code text not null unique,
  title text not null,
  description text,
  department_id uuid,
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
  status text not null default 'pending'
    check (status in ('pending','active','completed','suspended','withdrawn')),
  enrolled_at timestamptz not null default now(),
  validated_at timestamptz,
  validated_by uuid references auth.users(id),
  unique(course_id,learner_id)
);

-- Journal d'activité : les événements de consultation ne prouvent jamais,
-- à eux seuls, l'acquisition d'une compétence ou la réussite d'une formation.
create table if not exists public.arsnh_learning_events (
  id bigint generated always as identity primary key,
  enrollment_id uuid not null references public.arsnh_enrollments(id) on delete cascade,
  learner_id uuid not null references auth.users(id) on delete restrict,
  module_id uuid not null references public.arsnh_course_modules(id) on delete restrict,
  event_type text not null check (event_type in
    ('lesson_opened','lesson_section_viewed','exercise_started','exercise_submitted')),
  event_data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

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

-- Les scores ne sont pas modifiables par l'apprenant.
-- La correction automatisée devra passer par une fonction serveur dédiée
-- après validation de la banque de questions et de son barème.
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

create index if not exists arsn_h_enrollments_learner_idx
  on public.arsnh_enrollments(learner_id);
create index if not exists arsn_h_events_learner_idx
  on public.arsnh_learning_events(learner_id,created_at desc);
create index if not exists arsn_h_attempts_learner_idx
  on public.arsnh_assessment_attempts(learner_id,submitted_at desc);
create index if not exists arsn_h_validations_learner_idx
  on public.arsnh_module_validations(learner_id);

-- Fonctions SECURITY DEFINER détenues par le rôle propriétaire de la migration.
-- Elles évitent la récursion RLS lors de la lecture de la table des rôles.
create or replace function public.arsnh_is_admin()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
  select exists (
    select 1
    from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role = 'admin'
      and r.active = true
  );
$$;

create or replace function public.arsnh_has_role(required_role text)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
  select exists (
    select 1
    from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.active = true
      and (r.role = required_role or r.role = 'admin')
  );
$$;

create or replace function public.arsnh_manages_department(target_department uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
  select public.arsnh_is_admin() or exists (
    select 1
    from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role = 'department_manager'
      and r.active = true
      and r.department_id = target_department
  );
$$;

create or replace function public.arsnh_can_manage_course(target_course uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
  select public.arsnh_is_admin() or exists (
    select 1
    from public.arsnh_courses c
    join public.arsnh_access_roles r
      on r.department_id = c.department_id
    where c.id = target_course
      and r.user_id = auth.uid()
      and r.role = 'department_manager'
      and r.active = true
  );
$$;

revoke all on function public.arsnh_is_admin() from public;
revoke all on function public.arsnh_has_role(text) from public;
revoke all on function public.arsnh_manages_department(uuid) from public;
revoke all on function public.arsnh_can_manage_course(uuid) from public;
grant execute on function public.arsnh_is_admin() to authenticated;
grant execute on function public.arsnh_has_role(text) to authenticated;
grant execute on function public.arsnh_manages_department(uuid) to authenticated;
grant execute on function public.arsnh_can_manage_course(uuid) to authenticated;

alter table public.arsnh_access_roles enable row level security;
alter table public.arsnh_courses enable row level security;
alter table public.arsnh_course_modules enable row level security;
alter table public.arsnh_enrollments enable row level security;
alter table public.arsnh_learning_events enable row level security;
alter table public.arsnh_module_validations enable row level security;
alter table public.arsnh_assessment_attempts enable row level security;
alter table public.arsnh_audit_logs enable row level security;

-- Rôles : chacun lit son propre rôle ; seul l'administrateur les gère.
drop policy if exists "arsnh roles self read or admin" on public.arsnh_access_roles;
create policy "arsnh roles self read or admin"
on public.arsnh_access_roles for select to authenticated
using (user_id = auth.uid() or public.arsnh_is_admin());
drop policy if exists "arsnh roles admin manage" on public.arsnh_access_roles;
create policy "arsnh roles admin manage"
on public.arsnh_access_roles for all to authenticated
using (public.arsnh_is_admin())
with check (public.arsnh_is_admin());

-- Formations : catalogue publié visible ; administration limitée au département.
drop policy if exists "arsnh published courses read" on public.arsnh_courses;
create policy "arsnh published courses read"
on public.arsnh_courses for select to authenticated
using (published = true or public.arsnh_manages_department(department_id));
drop policy if exists "arsnh department courses insert" on public.arsnh_courses;
create policy "arsnh department courses insert"
on public.arsnh_courses for insert to authenticated
with check (public.arsnh_manages_department(department_id));
drop policy if exists "arsnh department courses update" on public.arsnh_courses;
create policy "arsnh department courses update"
on public.arsnh_courses for update to authenticated
using (public.arsnh_manages_department(department_id))
with check (public.arsnh_manages_department(department_id));
drop policy if exists "arsnh department courses delete" on public.arsnh_courses;
create policy "arsnh department courses delete"
on public.arsnh_courses for delete to authenticated
using (public.arsnh_manages_department(department_id));

-- Modules : la publication du module ne suffit pas si la formation n'est pas publiée.
drop policy if exists "arsnh published modules read" on public.arsnh_course_modules;
create policy "arsnh published modules read"
on public.arsnh_course_modules for select to authenticated
using (
  (published = true and exists (
    select 1 from public.arsnh_courses c
    where c.id = course_id and c.published = true
  ))
  or public.arsnh_can_manage_course(course_id)
);
drop policy if exists "arsnh department modules insert" on public.arsnh_course_modules;
create policy "arsnh department modules insert"
on public.arsnh_course_modules for insert to authenticated
with check (public.arsnh_can_manage_course(course_id));
drop policy if exists "arsnh department modules update" on public.arsnh_course_modules;
create policy "arsnh department modules update"
on public.arsnh_course_modules for update to authenticated
using (public.arsnh_can_manage_course(course_id))
with check (public.arsnh_can_manage_course(course_id));
drop policy if exists "arsnh department modules delete" on public.arsnh_course_modules;
create policy "arsnh department modules delete"
on public.arsnh_course_modules for delete to authenticated
using (public.arsnh_can_manage_course(course_id));

-- Inscriptions : l'apprenant peut demander une inscription à une formation publiée.
-- Le statut reste pending jusqu'à validation par l'administration / le département.
drop policy if exists "arsnh learner own enrollment read" on public.arsnh_enrollments;
create policy "arsnh learner own enrollment read"
on public.arsnh_enrollments for select to authenticated
using (learner_id = auth.uid() or public.arsnh_can_manage_course(course_id));
drop policy if exists "arsnh learner enroll self" on public.arsnh_enrollments;
create policy "arsnh learner enroll self"
on public.arsnh_enrollments for insert to authenticated
with check (
  learner_id = auth.uid()
  and status = 'pending'
  and exists (
    select 1 from public.arsnh_courses c
    where c.id = course_id and c.published = true
  )
);
drop policy if exists "arsnh department enrollment update" on public.arsnh_enrollments;
create policy "arsnh department enrollment update"
on public.arsnh_enrollments for update to authenticated
using (public.arsnh_can_manage_course(course_id))
with check (public.arsnh_can_manage_course(course_id));
drop policy if exists "arsnh admin enrollment delete" on public.arsnh_enrollments;
create policy "arsnh admin enrollment delete"
on public.arsnh_enrollments for delete to authenticated
using (public.arsnh_is_admin());

-- Événements : l'apprenant ne peut écrire que pour son inscription active
-- ET pour un module appartenant à la formation de cette inscription.
drop policy if exists "arsnh learner own events read" on public.arsnh_learning_events;
create policy "arsnh learner own events read"
on public.arsnh_learning_events for select to authenticated
using (
  learner_id = auth.uid()
  or exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and public.arsnh_can_manage_course(e.course_id)
  )
);
drop policy if exists "arsnh learner own events insert" on public.arsnh_learning_events;
create policy "arsnh learner own events insert"
on public.arsnh_learning_events for insert to authenticated
with check (
  learner_id = auth.uid()
  and exists (
    select 1
    from public.arsnh_enrollments e
    join public.arsnh_course_modules m on m.course_id = e.course_id
    join public.arsnh_courses c on c.id = e.course_id
    where e.id = enrollment_id
      and e.learner_id = auth.uid()
      and e.status = 'active'
      and m.id = module_id
      and m.published = true
      and c.published = true
  )
);

-- Validations : apprenant en lecture seule ; validation par le responsable du département.
drop policy if exists "arsnh learner own validations read" on public.arsnh_module_validations;
create policy "arsnh learner own validations read"
on public.arsnh_module_validations for select to authenticated
using (
  learner_id = auth.uid()
  or exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and public.arsnh_can_manage_course(e.course_id)
  )
);
drop policy if exists "arsnh department validations insert" on public.arsnh_module_validations;
create policy "arsnh department validations insert"
on public.arsnh_module_validations for insert to authenticated
with check (
  reviewer_id = auth.uid()
  and exists (
    select 1 from public.arsnh_enrollments e
    join public.arsnh_course_modules m on m.course_id = e.course_id
    where e.id = enrollment_id
      and e.learner_id = public.arsnh_module_validations.learner_id
      and m.id = module_id
      and public.arsnh_can_manage_course(e.course_id)
  )
);
drop policy if exists "arsnh department validations update" on public.arsnh_module_validations;
create policy "arsnh department validations update"
on public.arsnh_module_validations for update to authenticated
using (
  exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and public.arsnh_can_manage_course(e.course_id)
  )
)
with check (
  reviewer_id = auth.uid()
  and exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and public.arsnh_can_manage_course(e.course_id)
  )
);
drop policy if exists "arsnh admin validations delete" on public.arsnh_module_validations;
create policy "arsnh admin validations delete"
on public.arsnh_module_validations for delete to authenticated
using (public.arsnh_is_admin());

-- Évaluations : apprenant en lecture seule ; saisie/correction réservée aux responsables habilités.
drop policy if exists "arsnh learner own attempts read" on public.arsnh_assessment_attempts;
create policy "arsnh learner own attempts read"
on public.arsnh_assessment_attempts for select to authenticated
using (
  learner_id = auth.uid()
  or exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and public.arsnh_can_manage_course(e.course_id)
  )
);
drop policy if exists "arsnh department attempts insert" on public.arsnh_assessment_attempts;
create policy "arsnh department attempts insert"
on public.arsnh_assessment_attempts for insert to authenticated
with check (
  graded_by = auth.uid()
  and exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id
      and e.learner_id = public.arsnh_assessment_attempts.learner_id
      and public.arsnh_can_manage_course(e.course_id)
  )
);
drop policy if exists "arsnh department attempts update" on public.arsnh_assessment_attempts;
create policy "arsnh department attempts update"
on public.arsnh_assessment_attempts for update to authenticated
using (
  exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and public.arsnh_can_manage_course(e.course_id)
  )
)
with check (
  graded_by = auth.uid()
  and exists (
    select 1 from public.arsnh_enrollments e
    where e.id = enrollment_id and public.arsnh_can_manage_course(e.course_id)
  )
);
drop policy if exists "arsnh admin attempts delete" on public.arsnh_assessment_attempts;
create policy "arsnh admin attempts delete"
on public.arsnh_assessment_attempts for delete to authenticated
using (public.arsnh_is_admin());

-- Journal d'audit : consultation et ajout réservés à l'administrateur.
drop policy if exists "arsnh admin audit read" on public.arsnh_audit_logs;
create policy "arsnh admin audit read"
on public.arsnh_audit_logs for select to authenticated
using (public.arsnh_is_admin());
drop policy if exists "arsnh admin audit insert" on public.arsnh_audit_logs;
create policy "arsnh admin audit insert"
on public.arsnh_audit_logs for insert to authenticated
with check (actor_id = auth.uid() and public.arsnh_is_admin());

grant select, insert, update, delete on public.arsnh_access_roles to authenticated;
grant select, insert, update, delete on public.arsnh_courses to authenticated;
grant select, insert, update, delete on public.arsnh_course_modules to authenticated;
grant select, insert, update, delete on public.arsnh_enrollments to authenticated;
grant select, insert on public.arsnh_learning_events to authenticated;
grant select, insert, update, delete on public.arsnh_module_validations to authenticated;
grant select, insert, update, delete on public.arsnh_assessment_attempts to authenticated;
grant select, insert on public.arsnh_audit_logs to authenticated;
grant usage, select on sequence public.arsnh_learning_events_id_seq,
  public.arsnh_audit_logs_id_seq to authenticated;

-- Attribution du rôle administrateur au compte dont l'adresse a été vérifiée
-- dans Authentication > Users et dans la requête SQL de contrôle.
insert into public.arsnh_access_roles(user_id,role,active)
select id,'admin',true
from auth.users
where lower(email) = lower('moussboukarysabiou@gmail.com')
on conflict (user_id) do update
set role = 'admin', department_id = null, active = true, updated_at = now();

commit;

-- Contrôle après exécution :
-- select r.user_id, u.email, r.role, r.active
-- from public.arsnh_access_roles r
-- join auth.users u on u.id = r.user_id
-- where lower(u.email) = lower('moussboukarysabiou@gmail.com');
--
-- Cette migration ne sécurise PAS automatiquement les tables historiques
-- profiles/departments/certificates. Leur politique doit être examinée séparément.
-- Les scores d'examen ne doivent être produits qu'au moyen d'une RPC serveur
-- dédiée, après conception et validation des évaluations.
