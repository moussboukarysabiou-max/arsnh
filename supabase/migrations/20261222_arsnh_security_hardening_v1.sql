-- ARSNH — Renforcement de sécurité v1
-- À exécuter après 20261222_arsnh_learning_security.sql.
-- Verrouille les résultats et validations en écriture directe côté client.
-- Les corrections contrôlées seront fournies ultérieurement par des RPC auditées.

begin;

-- Défense en profondeur : aucun accès anonyme ou public aux tables pédagogiques.
revoke all on public.arsnh_access_roles, public.arsnh_courses,
  public.arsnh_course_modules, public.arsnh_enrollments,
  public.arsnh_learning_events, public.arsnh_module_validations,
  public.arsnh_assessment_attempts, public.arsnh_audit_logs
from anon, public;

-- 1) Les tentatives d'évaluation deviennent immuables depuis le client.
drop policy if exists "arsnh department attempts update" on public.arsnh_assessment_attempts;
drop policy if exists "arsnh department attempts insert" on public.arsnh_assessment_attempts;
drop policy if exists "arsnh admin attempts delete" on public.arsnh_assessment_attempts;
revoke insert, update, delete on public.arsnh_assessment_attempts from authenticated;
grant select on public.arsnh_assessment_attempts to authenticated;

-- 2) Les validations de modules ne peuvent plus être modifiées/supprimées
-- directement par le navigateur. Une validation erronée devra être corrigée
-- par une procédure serveur avec motif et journalisation.
drop policy if exists "arsnh department validations update" on public.arsnh_module_validations;
drop policy if exists "arsnh admin validations delete" on public.arsnh_module_validations;
revoke insert, update, delete on public.arsnh_module_validations from authenticated;
grant select on public.arsnh_module_validations to authenticated;

-- 3) L'inscription ne peut pas être déplacée vers un autre apprenant ou cours.
create or replace function public.arsnh_guard_enrollment_identity()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
begin
  if new.id is distinct from old.id
     or new.learner_id is distinct from old.learner_id
     or new.course_id is distinct from old.course_id
     or new.enrolled_at is distinct from old.enrolled_at then
    raise exception 'Identité et rattachement de l’inscription non modifiables';
  end if;

  if new.status is distinct from old.status then
    if not (
      (old.status = 'pending' and new.status in ('active','suspended','withdrawn'))
      or (old.status = 'active' and new.status in ('suspended','withdrawn'))
      or (old.status = 'suspended' and new.status in ('active','withdrawn'))
    ) then
      raise exception 'Transition de statut d’inscription non autorisée';
    end if;
    new.validated_by := auth.uid();
    new.validated_at := now();
  else
    new.validated_by := old.validated_by;
    new.validated_at := old.validated_at;
  end if;

  return new;
end;
$$;

drop trigger if exists arsn_h_guard_enrollment_identity on public.arsnh_enrollments;
create trigger arsn_h_guard_enrollment_identity
before update on public.arsnh_enrollments
for each row execute function public.arsnh_guard_enrollment_identity();

-- 4) Les rattachements d'une formation à un département sont immuables.
create or replace function public.arsnh_guard_course_department()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
begin
  if old.department_id is not null
     and new.department_id is distinct from old.department_id then
    raise exception 'Le département d’une formation déjà affectée ne peut pas être changé';
  end if;
  return new;
end;
$$;

drop trigger if exists arsn_h_guard_course_department on public.arsnh_courses;
create trigger arsn_h_guard_course_department
before update on public.arsnh_courses
for each row execute function public.arsnh_guard_course_department();

-- 5) Les traces d'activité sont append-only : aucune modification/suppression
-- via les rôles applicatifs.
revoke update, delete on public.arsnh_learning_events from authenticated;

-- 6) Journalisation automatique des opérations sensibles.
create or replace function public.arsnh_write_audit_log()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare
  v_actor uuid;
  v_target text;
  v_before jsonb;
  v_after jsonb;
begin
  v_actor := auth.uid();

  if TG_OP = 'INSERT' then
    v_after := to_jsonb(NEW);
    v_target := coalesce(v_after->>'id', v_after->>'user_id', 'unknown');
  elsif TG_OP = 'UPDATE' then
    v_before := to_jsonb(OLD);
    v_after := to_jsonb(NEW);
    v_target := coalesce(v_after->>'id', v_after->>'user_id', 'unknown');
  elsif TG_OP = 'DELETE' then
    v_before := to_jsonb(OLD);
    v_target := coalesce(v_before->>'id', v_before->>'user_id', 'unknown');
  end if;

  insert into public.arsnh_audit_logs
    (actor_id, action, target_table, target_id, details)
  values
    (
      v_actor,
      TG_TABLE_NAME || ':' || lower(TG_OP),
      TG_TABLE_NAME,
      v_target,
      jsonb_build_object('before', v_before, 'after', v_after)
    );

  if TG_OP = 'DELETE' then return OLD; end if;
  return NEW;
end;
$$;

drop trigger if exists arsn_h_audit_roles on public.arsnh_access_roles;
create trigger arsn_h_audit_roles
after insert or update or delete on public.arsnh_access_roles
for each row execute function public.arsnh_write_audit_log();

drop trigger if exists arsn_h_audit_courses on public.arsnh_courses;
create trigger arsn_h_audit_courses
after insert or update or delete on public.arsnh_courses
for each row execute function public.arsnh_write_audit_log();

drop trigger if exists arsn_h_audit_modules on public.arsnh_course_modules;
create trigger arsn_h_audit_modules
after insert or update or delete on public.arsnh_course_modules
for each row execute function public.arsnh_write_audit_log();

drop trigger if exists arsn_h_audit_enrollments on public.arsnh_enrollments;
create trigger arsn_h_audit_enrollments
after insert or update or delete on public.arsnh_enrollments
for each row execute function public.arsnh_write_audit_log();

drop trigger if exists arsn_h_audit_validations on public.arsnh_module_validations;
create trigger arsn_h_audit_validations
after insert or update or delete on public.arsnh_module_validations
for each row execute function public.arsnh_write_audit_log();

drop trigger if exists arsn_h_audit_attempts on public.arsnh_assessment_attempts;
create trigger arsn_h_audit_attempts
after insert or update or delete on public.arsnh_assessment_attempts
for each row execute function public.arsnh_write_audit_log();

-- Le journal est alimenté par les triggers SECURITY DEFINER, pas par le navigateur.
-- Même un administrateur connecté ne peut pas fabriquer ou réécrire une entrée.
revoke insert, update, delete on public.arsnh_audit_logs from authenticated;
grant select on public.arsnh_audit_logs to authenticated;


-- 7) Les fonctions de déclencheur ne sont pas des fonctions d'API.
-- Leur exécution par les triggers reste possible; aucun rôle applicatif
-- ne doit pouvoir les invoquer directement.
revoke all on function public.arsnh_guard_enrollment_identity() from public, anon, authenticated;
revoke all on function public.arsnh_guard_course_department() from public, anon, authenticated;
revoke all on function public.arsnh_write_audit_log() from public, anon, authenticated;

commit;

-- Contrôle post-migration conseillé :
-- select table_name, privilege_type
-- from information_schema.role_table_grants
-- where grantee = 'authenticated'
--   and table_schema = 'public'
--   and table_name in ('arsnh_assessment_attempts','arsnh_module_validations',
--                      'arsnh_learning_events','arsnh_audit_logs')
-- order by table_name, privilege_type;
