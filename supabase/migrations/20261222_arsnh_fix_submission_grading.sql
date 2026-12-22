-- ARSNH — Correctif de soumission des évaluations
-- Remplace la fonction déployée qui utilisait l'ancien nom k.correct_option_id.
begin;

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

commit;

-- Vérification : la fonction doit exister.
select to_regprocedure('public.arsnh_submit_assessment(uuid,text,jsonb)') as fonction_corrigee;
