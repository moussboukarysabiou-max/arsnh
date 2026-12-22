-- ARSNH — Gestion des examens, correction automatique et résultats
-- Migration additive. À exécuter après les migrations learning_security et security_hardening_v1.
begin;

create table if not exists public.arsnh_assessments (
  id uuid primary key default gen_random_uuid(),
  course_id uuid not null references public.arsnh_courses(id) on delete cascade,
  assessment_code text not null,
  title text not null,
  instructions text,
  duration_minutes integer not null default 60 check (duration_minutes between 1 and 600),
  max_attempts integer not null default 2 check (max_attempts between 1 and 20),
  passing_score numeric(5,2) not null default 70 check (passing_score between 0 and 100),
  published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(course_id, assessment_code)
);

create table if not exists public.arsnh_assessment_questions (
  id uuid primary key default gen_random_uuid(),
  assessment_id uuid not null references public.arsnh_assessments(id) on delete cascade,
  prompt text not null,
  question_type text not null default 'single_choice' check (question_type = 'single_choice'),
  points numeric(7,2) not null default 1 check (points > 0),
  sequence_no integer not null,
  published boolean not null default false,
  created_at timestamptz not null default now(),
  unique(assessment_id, sequence_no),
  unique(id, assessment_id)
);

create table if not exists public.arsnh_assessment_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.arsnh_assessment_questions(id) on delete cascade,
  option_text text not null,
  sequence_no integer not null,
  created_at timestamptz not null default now(),
  unique(question_id, sequence_no),
  unique(id, question_id)
);

-- Le corrigé est isolé : aucune lecture directe depuis le navigateur.
create table if not exists public.arsnh_assessment_answer_keys (
  question_id uuid primary key references public.arsnh_assessment_questions(id) on delete cascade,
  option_id uuid not null,
  created_at timestamptz not null default now(),
  foreign key (option_id, question_id)
    references public.arsnh_assessment_options(id, question_id) on delete cascade
);

create index if not exists arsn_h_assessments_course_idx
  on public.arsnh_assessments(course_id, published);
create index if not exists arsn_h_questions_assessment_idx
  on public.arsnh_assessment_questions(assessment_id, published, sequence_no);
create index if not exists arsn_h_options_question_idx
  on public.arsnh_assessment_options(question_id, sequence_no);

alter table public.arsnh_assessments enable row level security;
alter table public.arsnh_assessment_questions enable row level security;
alter table public.arsnh_assessment_options enable row level security;
alter table public.arsnh_assessment_answer_keys enable row level security;

drop policy if exists "arsnh assessment learner read" on public.arsnh_assessments;
create policy "arsnh assessment learner read"
on public.arsnh_assessments for select to authenticated
using (
  (published = true and exists (
    select 1 from public.arsnh_courses c
    where c.id = course_id and c.published = true
  ))
  or public.arsnh_can_manage_course(course_id)
);

drop policy if exists "arsnh assessment manager insert" on public.arsnh_assessments;
create policy "arsnh assessment manager insert"
on public.arsnh_assessments for insert to authenticated
with check (public.arsnh_can_manage_course(course_id));
drop policy if exists "arsnh assessment manager update" on public.arsnh_assessments;
create policy "arsnh assessment manager update"
on public.arsnh_assessments for update to authenticated
using (public.arsnh_can_manage_course(course_id))
with check (public.arsnh_can_manage_course(course_id));
drop policy if exists "arsnh assessment manager delete" on public.arsnh_assessments;
create policy "arsnh assessment manager delete"
on public.arsnh_assessments for delete to authenticated
using (public.arsnh_can_manage_course(course_id));

drop policy if exists "arsnh questions learner read" on public.arsnh_assessment_questions;
create policy "arsnh questions learner read"
on public.arsnh_assessment_questions for select to authenticated
using (
  (published = true and exists (
    select 1 from public.arsnh_assessments a
    join public.arsnh_courses c on c.id = a.course_id
    where a.id = assessment_id and a.published = true and c.published = true
  ))
  or exists (
    select 1 from public.arsnh_assessments a
    where a.id = assessment_id and public.arsnh_can_manage_course(a.course_id)
  )
);
drop policy if exists "arsnh questions manager insert" on public.arsnh_assessment_questions;
create policy "arsnh questions manager insert"
on public.arsnh_assessment_questions for insert to authenticated
with check (exists (select 1 from public.arsnh_assessments a where a.id = assessment_id and public.arsnh_can_manage_course(a.course_id)));
drop policy if exists "arsnh questions manager update" on public.arsnh_assessment_questions;
create policy "arsnh questions manager update"
on public.arsnh_assessment_questions for update to authenticated
using (exists (select 1 from public.arsnh_assessments a where a.id = assessment_id and public.arsnh_can_manage_course(a.course_id)))
with check (exists (select 1 from public.arsnh_assessments a where a.id = assessment_id and public.arsnh_can_manage_course(a.course_id)));
drop policy if exists "arsnh questions manager delete" on public.arsnh_assessment_questions;
create policy "arsnh questions manager delete"
on public.arsnh_assessment_questions for delete to authenticated
using (exists (select 1 from public.arsnh_assessments a where a.id = assessment_id and public.arsnh_can_manage_course(a.course_id)));

drop policy if exists "arsnh options learner read" on public.arsnh_assessment_options;
create policy "arsnh options learner read"
on public.arsnh_assessment_options for select to authenticated
using (
  exists (
    select 1 from public.arsnh_assessment_questions q
    join public.arsnh_assessments a on a.id = q.assessment_id
    join public.arsnh_courses c on c.id = a.course_id
    where q.id = question_id and q.published = true and a.published = true and c.published = true
  )
  or exists (
    select 1 from public.arsnh_assessment_questions q
    join public.arsnh_assessments a on a.id = q.assessment_id
    where q.id = question_id and public.arsnh_can_manage_course(a.course_id)
  )
);
drop policy if exists "arsnh options manager insert" on public.arsnh_assessment_options;
create policy "arsnh options manager insert"
on public.arsnh_assessment_options for insert to authenticated
with check (exists (select 1 from public.arsnh_assessment_questions q join public.arsnh_assessments a on a.id=q.assessment_id where q.id=question_id and public.arsnh_can_manage_course(a.course_id)));
drop policy if exists "arsnh options manager update" on public.arsnh_assessment_options;
create policy "arsnh options manager update"
on public.arsnh_assessment_options for update to authenticated
using (exists (select 1 from public.arsnh_assessment_questions q join public.arsnh_assessments a on a.id=q.assessment_id where q.id=question_id and public.arsnh_can_manage_course(a.course_id)))
with check (exists (select 1 from public.arsnh_assessment_questions q join public.arsnh_assessments a on a.id=q.assessment_id where q.id=question_id and public.arsnh_can_manage_course(a.course_id)));
drop policy if exists "arsnh options manager delete" on public.arsnh_assessment_options;
create policy "arsnh options manager delete"
on public.arsnh_assessment_options for delete to authenticated
using (exists (select 1 from public.arsnh_assessment_questions q join public.arsnh_assessments a on a.id=q.assessment_id where q.id=question_id and public.arsnh_can_manage_course(a.course_id)));

-- Pas de policy et aucun privilège de table pour les answer keys.
revoke all on public.arsnh_assessment_answer_keys from public, anon, authenticated;
grant select, insert, update, delete on public.arsnh_assessments,
  public.arsnh_assessment_questions, public.arsnh_assessment_options to authenticated;
revoke all on public.arsnh_assessments, public.arsnh_assessment_questions,
  public.arsnh_assessment_options from anon, public;

-- Les tentatives restent en lecture seule pour l'application cliente.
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
revoke insert, update, delete on public.arsnh_assessment_attempts from anon, public, authenticated;
grant select on public.arsnh_assessment_attempts to authenticated;

create or replace function public.arsnh_submit_assessment(
  p_enrollment_id uuid,
  p_assessment_code text,
  p_answers jsonb
)
returns table(score numeric, passed boolean, attempt_no integer)
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare
  v_user uuid := auth.uid();
  v_enrollment public.arsnh_enrollments%rowtype;
  v_assessment public.arsnh_assessments%rowtype;
  v_question_count integer;
  v_answer_count integer;
  v_attempt integer;
  v_total numeric;
  v_earned numeric;
  v_score numeric(5,2);
  v_passed boolean;
begin
  if v_user is null then raise exception 'Authentification requise'; end if;
  if jsonb_typeof(p_answers) <> 'array' then raise exception 'Format des réponses invalide'; end if;

  select * into v_enrollment
  from public.arsnh_enrollments
  where id = p_enrollment_id
  for update;
  if not found or v_enrollment.learner_id <> v_user or v_enrollment.status <> 'active' then
    raise exception 'Inscription active introuvable pour cet apprenant';
  end if;

  select * into v_assessment
  from public.arsnh_assessments
  where course_id = v_enrollment.course_id
    and assessment_code = p_assessment_code
    and published = true;
  if not found then raise exception 'Examen publié introuvable'; end if;

  select count(*) into v_question_count
  from public.arsnh_assessment_questions q
  where q.assessment_id = v_assessment.id and q.published = true;
  select count(*) into v_answer_count from jsonb_array_elements(p_answers);
  if v_question_count = 0 or v_answer_count <> v_question_count then
    raise exception 'Toutes les questions publiées doivent recevoir une réponse';
  end if;
  if (select count(distinct x.question_id) from jsonb_to_recordset(p_answers) as x(question_id uuid, option_id uuid)) <> v_question_count then
    raise exception 'Réponses dupliquées ou questions invalides';
  end if;
  if exists (
    select 1
    from jsonb_to_recordset(p_answers) as x(question_id uuid, option_id uuid)
    left join public.arsnh_assessment_questions q
      on q.id = x.question_id and q.assessment_id = v_assessment.id and q.published = true
    left join public.arsnh_assessment_options o
      on o.id = x.option_id and o.question_id = x.question_id
    where q.id is null or o.id is null
  ) then raise exception 'Une réponse ne correspond pas à une option valide'; end if;

  select count(*) + 1 into v_attempt
  from public.arsnh_assessment_attempts
  where enrollment_id = p_enrollment_id and assessment_code = p_assessment_code;
  if v_attempt > v_assessment.max_attempts then raise exception 'Nombre maximal de tentatives atteint'; end if;

  select sum(q.points),
         sum(case when k.option_id = x.option_id then q.points else 0 end)
  into v_total, v_earned
  from jsonb_to_recordset(p_answers) as x(question_id uuid, option_id uuid)
  join public.arsnh_assessment_questions q on q.id = x.question_id
  join public.arsnh_assessment_answer_keys k on k.question_id = q.id;
  if coalesce(v_total,0) <= 0 then raise exception 'Barème de correction indisponible'; end if;

  v_score := round((v_earned / v_total) * 100, 2);
  v_passed := v_score >= v_assessment.passing_score;

  insert into public.arsnh_assessment_attempts
    (enrollment_id, learner_id, assessment_code, attempt_no, score, passed, submitted_at, graded_by)
  values
    (p_enrollment_id, v_user, p_assessment_code, v_attempt, v_score, v_passed, now(), null);

  return query select v_score, v_passed, v_attempt;
end;
$$;

revoke all on function public.arsnh_submit_assessment(uuid,text,jsonb) from public, anon;
grant execute on function public.arsnh_submit_assessment(uuid,text,jsonb) to authenticated;

create or replace function public.arsnh_get_course_progress(p_enrollment_id uuid)
returns table(
  validated_modules integer,
  required_modules integer,
  passed_assessments integer,
  published_assessments integer,
  progress_percent numeric,
  eligible_for_completion boolean
)
language plpgsql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare
  v_enrollment public.arsnh_enrollments%rowtype;
  v_validated integer;
  v_required integer;
  v_passed integer;
  v_published integer;
  v_percent numeric;
begin
  select * into v_enrollment from public.arsnh_enrollments where id=p_enrollment_id;
  if not found then raise exception 'Inscription introuvable'; end if;
  if v_enrollment.learner_id <> auth.uid() and not public.arsnh_can_manage_course(v_enrollment.course_id) then
    raise exception 'Accès non autorisé';
  end if;

  select count(*) into v_required from public.arsnh_course_modules
  where course_id=v_enrollment.course_id and published=true;
  select count(*) into v_validated from public.arsnh_module_validations
  where enrollment_id=p_enrollment_id and validated=true;
  select count(*) into v_published from public.arsnh_assessments
  where course_id=v_enrollment.course_id and published=true;
  select count(distinct a.assessment_code) into v_passed
  from public.arsnh_assessment_attempts a
  where a.enrollment_id=p_enrollment_id and a.passed=true;
  v_percent := case when (v_required+v_published)=0 then 0
    else round(100.0*(v_validated+v_passed)/(v_required+v_published),2) end;

  return query select v_validated,v_required,v_passed,v_published,v_percent,
    (v_validated >= v_required and v_passed >= v_published);
end;
$$;

revoke all on function public.arsnh_get_course_progress(uuid) from public, anon;
grant execute on function public.arsnh_get_course_progress(uuid) to authenticated;

commit;

-- Contrôle après exécution :
-- select to_regclass('public.arsnh_assessments'), to_regclass('public.arsnh_assessment_questions'),
--        to_regprocedure('public.arsnh_submit_assessment(uuid,text,jsonb)'),
--        to_regprocedure('public.arsnh_get_course_progress(uuid)');
