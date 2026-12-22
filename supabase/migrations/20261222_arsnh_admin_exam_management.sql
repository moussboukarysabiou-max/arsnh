-- ARSNH — Administration sécurisée des examens
-- À exécuter après learning_security, security_hardening_v1 et assessments_and_grading.
begin;

create or replace function public.arsnh_admin_save_assessment(
  p_course_id uuid,
  p_assessment_code text,
  p_title text,
  p_instructions text,
  p_duration_minutes integer,
  p_max_attempts integer,
  p_passing_score numeric,
  p_questions jsonb
)
returns uuid
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare
  v_assessment_id uuid;
  v_q jsonb;
  v_opt jsonb;
  v_question_id uuid;
  v_option_id uuid;
  v_correct_id uuid;
  v_seq integer := 0;
  v_opt_seq integer;
  v_correct_count integer;
begin
  if not public.arsnh_is_admin() then
    raise exception 'Accès réservé à la Direction générale';
  end if;
  if p_assessment_code is null or length(trim(p_assessment_code)) < 2
     or p_title is null or length(trim(p_title)) < 3 then
    raise exception 'Code et titre obligatoires';
  end if;
  if p_duration_minutes not between 1 and 600
     or p_max_attempts not between 1 and 20
     or p_passing_score not between 0 and 100 then
    raise exception 'Paramètres de durée, tentatives ou seuil invalides';
  end if;
  if jsonb_typeof(p_questions) <> 'array' or jsonb_array_length(p_questions) = 0 then
    raise exception 'Ajoutez au moins une question';
  end if;

  insert into public.arsnh_assessments
    (course_id,assessment_code,title,instructions,duration_minutes,max_attempts,passing_score,published)
  values
    (p_course_id,trim(p_assessment_code),trim(p_title),p_instructions,p_duration_minutes,p_max_attempts,p_passing_score,false)
  on conflict (course_id,assessment_code) do update
    set title=excluded.title,instructions=excluded.instructions,
        duration_minutes=excluded.duration_minutes,max_attempts=excluded.max_attempts,
        passing_score=excluded.passing_score,published=false,updated_at=now()
  returning id into v_assessment_id;

  delete from public.arsnh_assessment_questions
  where assessment_id=v_assessment_id;

  for v_q in select value from jsonb_array_elements(p_questions)
  loop
    v_seq := v_seq + 1;
    if coalesce(length(trim(v_q->>'prompt')),0) < 5
       or jsonb_typeof(v_q->'options') <> 'array'
       or jsonb_array_length(v_q->'options') < 2 then
      raise exception 'Chaque question doit avoir un énoncé et au moins deux options';
    end if;

    insert into public.arsnh_assessment_questions
      (assessment_id,prompt,question_type,points,sequence_no,published)
    values
      (v_assessment_id,trim(v_q->>'prompt'),'single_choice',
       greatest(coalesce((v_q->>'points')::numeric,1),0.01),v_seq,true)
    returning id into v_question_id;

    v_opt_seq := 0;
    v_correct_count := 0;
    v_correct_id := null;
    for v_opt in select value from jsonb_array_elements(v_q->'options')
    loop
      v_opt_seq := v_opt_seq + 1;
      if coalesce(length(trim(v_opt->>'text')),0) = 0 then
        raise exception 'Une option de réponse est vide';
      end if;
      insert into public.arsnh_assessment_options(question_id,option_text,sequence_no)
      values(v_question_id,trim(v_opt->>'text'),v_opt_seq)
      returning id into v_option_id;
      if coalesce((v_opt->>'correct')::boolean,false) then
        v_correct_count := v_correct_count + 1;
        v_correct_id := v_option_id;
      end if;
    end loop;
    if v_correct_count <> 1 then
      raise exception 'Chaque question doit avoir exactement une bonne réponse';
    end if;
    insert into public.arsnh_assessment_answer_keys(question_id,option_id)
    values(v_question_id,v_correct_id);
  end loop;

  return v_assessment_id;
end;
$$;

create or replace function public.arsnh_admin_publish_assessment(p_assessment_id uuid,p_publish boolean)
returns void
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare v_bad integer;
begin
  if not public.arsnh_is_admin() then
    raise exception 'Accès réservé à la Direction générale';
  end if;
  if p_publish then
    select count(*) into v_bad
    from public.arsnh_assessment_questions q
    left join public.arsnh_assessment_answer_keys k on k.question_id=q.id
    where q.assessment_id=p_assessment_id
      and (k.question_id is null or
        (select count(*) from public.arsnh_assessment_options o where o.question_id=q.id)<2);
    if not exists(select 1 from public.arsnh_assessments where id=p_assessment_id) then
      raise exception 'Examen introuvable';
    end if;
    if not exists(select 1 from public.arsnh_assessment_questions where assessment_id=p_assessment_id) or v_bad>0 then
      raise exception 'Publication impossible : questions, options ou corrigés incomplets';
    end if;
  end if;
  update public.arsnh_assessments set published=p_publish,updated_at=now()
  where id=p_assessment_id;
  if not found then raise exception 'Examen introuvable'; end if;
end;
$$;

revoke all on function public.arsnh_admin_save_assessment(uuid,text,text,text,integer,integer,numeric,jsonb) from public,anon;
revoke all on function public.arsnh_admin_publish_assessment(uuid,boolean) from public,anon;
grant execute on function public.arsnh_admin_save_assessment(uuid,text,text,text,integer,integer,numeric,jsonb) to authenticated;
grant execute on function public.arsnh_admin_publish_assessment(uuid,boolean) to authenticated;

commit;
