-- ARSNH — Harmonisation des rôles historiques et de la numérotation des attestations
-- Migration additive et transactionnelle.
-- À exécuter dans Supabase SQL Editor après sauvegarde.
-- Source d'autorité des rôles : public.arsnh_access_roles.
-- Les tables et journaux historiques sont conservés.

begin;

-- 1) Vérifier que les rôles du nouveau système existent.
do $$
begin
  if to_regclass('public.arsnh_access_roles') is null then
    raise exception 'La table public.arsnh_access_roles est absente. Exécuter d’abord les migrations pédagogiques.';
  end if;
  if to_regclass('public.certificate_counters') is null then
    raise exception 'La table public.certificate_counters est absente.';
  end if;
  if to_regclass('public.certificates') is null then
    raise exception 'La table public.certificates est absente.';
  end if;
end;
$$;

-- 1b) Importer les comptes historiques admin/responsable dans la table centrale.
-- Les rôles déjà présents dans arsn h_access_roles restent prioritaires.
insert into public.arsnh_access_roles(user_id, role, department_id, active)
select
  p.id,
  p.role,
  case when p.role = 'admin' then null else p.department_id end,
  p.active
from public.profiles p
where p.role in ('admin', 'department_manager')
on conflict (user_id) do nothing;

-- 2) Vérifier l'unicité des numéros historiques avant toute modification.
do $$
begin
  if exists (
    select 1
    from public.certificates
    where certificate_number is not null
    group by certificate_number
    having count(*) > 1
  ) then
    raise exception 'Migration arrêtée : des numéros d’attestation sont en double. Corriger ces doublons avant de continuer.';
  end if;
end;
$$;

-- 3) Les anciennes fonctions d'autorisation lisent désormais la table centrale des rôles.
-- Les signatures restent identiques pour préserver les politiques RLS historiques.
create or replace function public.is_arsnh_admin()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $function$
  select exists (
    select 1
    from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role = 'admin'
      and r.active = true
  );
$function$;

create or replace function public.is_active_department_manager()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $function$
  select exists (
    select 1
    from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role = 'department_manager'
      and r.active = true
      and r.department_id is not null
  );
$function$;

create or replace function public.my_department_id()
returns uuid
language sql
stable
security definer
set search_path = pg_catalog, public
set row_security = off
as $function$
  select r.department_id
  from public.arsnh_access_roles r
  where r.user_id = auth.uid()
    and r.role = 'department_manager'
    and r.active = true
    and r.department_id is not null
  limit 1;
$function$;

revoke all on function public.is_arsnh_admin() from public, anon;
revoke all on function public.is_active_department_manager() from public, anon;
revoke all on function public.my_department_id() from public, anon;
grant execute on function public.is_arsnh_admin() to authenticated;
grant execute on function public.is_active_department_manager() to authenticated;
grant execute on function public.my_department_id() to authenticated;

-- 4) Un seul générateur annuel : certificate_counters.
-- La valeur de départ tient compte à la fois du compteur enregistré et du
-- plus grand suffixe déjà présent dans certificates pour l'année concernée.
-- La mise à jour ON CONFLICT est atomique et protège contre les allocations concurrentes.
create or replace function public.arsnh_next_certificate_number(p_issue_date date default current_date)
returns text
language plpgsql
volatile
security definer
set search_path = pg_catalog, public
set row_security = off
as $function$
declare
  v_year integer := extract(year from coalesce(p_issue_date, current_date))::integer;
  v_existing_max integer := 0;
  v_next integer;
begin
  select coalesce(max(split_part(c.certificate_number, '-', 3)::integer), 0)
    into v_existing_max
  from public.certificates c
  where c.certificate_number ~ ('^ARSNH-' || v_year::text || '-[0-9]+$');

  insert into public.certificate_counters(year, last_number)
  values (v_year, v_existing_max + 1)
  on conflict (year)
  do update
    set last_number = greatest(
      public.certificate_counters.last_number,
      excluded.last_number - 1
    ) + 1
  returning last_number into v_next;

  return 'ARSNH-' || v_year::text || '-' || lpad(v_next::text, 6, '0');
end;
$function$;

revoke all on function public.arsnh_next_certificate_number(date) from public, anon, authenticated;

-- 5) Remplacer les deux anciens générateurs par le même mécanisme.
-- Le trigger historique process_certificate_update reste en place.
create or replace function public.process_certificate_update()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $function$
begin
  new.updated_at := now();

  if new.status = 'approved'
     and old.status is distinct from 'approved' then
    new.issue_date := coalesce(new.issue_date, current_date);

    if new.certificate_number is null
       or btrim(new.certificate_number) = '' then
      new.certificate_number := public.arsnh_next_certificate_number(new.issue_date);
    end if;

    new.validated_by := auth.uid();
    new.validated_at := now();
  end if;

  return new;
end;
$function$;

create or replace function public.assign_arsnh_certificate_number()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $function$
begin
  if new.status = 'approved'
     and (new.certificate_number is null or btrim(new.certificate_number) = '') then
    new.issue_date := coalesce(new.issue_date, current_date);
    new.certificate_number := public.arsnh_next_certificate_number(new.issue_date);
  end if;

  return new;
end;
$function$;

-- 6) Le numéro attribué est aussi conservé dans les compteurs.
-- Ne pas réinitialiser arsnh_certificate_number_seq : elle est conservée comme
-- séquence historique, mais n'est plus appelée par les fonctions de délivrance.

-- 7) Sécuriser l'exécution des fonctions de trigger : elles ne sont pas des RPC publiques.
revoke all on function public.process_certificate_update() from public, anon, authenticated;
revoke all on function public.assign_arsnh_certificate_number() from public, anon, authenticated;
revoke all on function public.log_certificate_changes() from public, anon, authenticated;

commit;

-- Contrôles après exécution :
-- select public.is_arsnh_admin();
-- select year, last_number from public.certificate_counters order by year desc;
-- select certificate_number, status from public.certificates order by created_at desc limit 20;
-- Vérifier que le compte administrateur conserve role='admin' et active=true
-- dans public.arsnh_access_roles.
