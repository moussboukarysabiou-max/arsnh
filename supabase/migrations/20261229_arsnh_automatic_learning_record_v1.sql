-- ARSNH — Dossier pédagogique automatique v1
-- Consolide les consultations réelles, validations et résultats déjà enregistrés.
-- Les consultations ne valent jamais validation académique.
begin;

create or replace function public.arsnh_get_my_pedagogical_record()
returns jsonb
language plpgsql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare
  v_user uuid := auth.uid();
  v_result jsonb;
begin
  if v_user is null then
    raise exception 'Authentification requise';
  end if;

  select jsonb_build_object(
    'modules',
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'content_id', coalesce(cr.content_id, m.module_code),
          'module_code', m.module_code,
          'title', coalesce(cr.title, m.title),
          'course_code', c.course_code,
          'course_title', c.title,
          'enrollment_status', e.status,
          'consulted', exists (
            select 1
            from public.arsnh_learning_events le
            where le.enrollment_id = e.id
              and le.module_id = m.id
              and le.event_type in ('lesson_opened','lesson_section_viewed')
          ),
          'consultation_count', (
            select count(*)
            from public.arsnh_learning_events le
            where le.enrollment_id = e.id
              and le.module_id = m.id
              and le.event_type in ('lesson_opened','lesson_section_viewed')
          ),
          'last_consulted_at', (
            select max(le.created_at)
            from public.arsnh_learning_events le
            where le.enrollment_id = e.id
              and le.module_id = m.id
              and le.event_type in ('lesson_opened','lesson_section_viewed')
          ),
          'validated', coalesce(mv.validated, false),
          'validated_at', mv.validated_at,
          'assessment_attempted', exists (
            select 1
            from public.arsnh_assessment_attempts aa
            where aa.enrollment_id = e.id
              and aa.assessment_code = m.module_code || '-EVAL-001'
          ),
          'assessment_passed', exists (
            select 1
            from public.arsnh_assessment_attempts aa
            where aa.enrollment_id = e.id
              and aa.assessment_code = m.module_code || '-EVAL-001'
              and aa.passed = true
          ),
          'best_score', (
            select max(aa.score)
            from public.arsnh_assessment_attempts aa
            where aa.enrollment_id = e.id
              and aa.assessment_code = m.module_code || '-EVAL-001'
          )
        )
        order by c.course_code, m.sequence_no
      ),
      '[]'::jsonb
    )
  )
  into v_result
  from public.arsnh_enrollments e
  join public.arsnh_courses c on c.id = e.course_id
  join public.arsnh_course_modules m on m.course_id = c.id
  left join public.arsnh_content_registry cr
    on cr.content_id = m.module_code
  left join public.arsnh_module_validations mv
    on mv.enrollment_id = e.id
   and mv.module_id = m.id
  where e.learner_id = v_user
    and e.status in ('active','completed')
    and (
      m.published = true
      or exists (
        select 1 from public.arsnh_learning_events le
        where le.enrollment_id = e.id and le.module_id = m.id
      )
      or mv.id is not null
      or exists (
        select 1 from public.arsnh_assessment_attempts aa
        where aa.enrollment_id = e.id
          and aa.assessment_code = m.module_code || '-EVAL-001'
      )
    );

  return coalesce(v_result, jsonb_build_object('modules','[]'::jsonb));
end;
$$;

revoke all on function public.arsnh_get_my_pedagogical_record() from public, anon;
grant execute on function public.arsnh_get_my_pedagogical_record() to authenticated;

commit;

-- Contrôle après exécution :
-- select to_regprocedure('public.arsnh_get_my_pedagogical_record()');
