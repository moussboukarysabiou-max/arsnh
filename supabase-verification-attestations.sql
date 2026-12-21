-- ARSNH — Migration de numérotation et de vérification des attestations
-- À exécuter dans Supabase > SQL Editor, après sauvegarde de la base.
-- Le déclencheur attribue un numéro uniquement à l'approbation,
-- et seulement si aucun numéro n'existe déjà.

create sequence if not exists public.arsnh_certificate_number_seq
  start with 1 increment by 1;

create or replace function public.assign_arsnh_certificate_number()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.status = 'approved'
     and (new.certificate_number is null or btrim(new.certificate_number::text) = '') then
    new.certificate_number :=
      'ARSNH-' || to_char(coalesce(new.issue_date::date, current_date), 'YYYY')
      || '-' || lpad(nextval('public.arsnh_certificate_number_seq')::text, 5, '0');
  end if;
  return new;
end;
$$;

drop trigger if exists trg_assign_arsnh_certificate_number on public.certificates;
create trigger trg_assign_arsnh_certificate_number
before insert or update of status, certificate_number, issue_date
on public.certificates
for each row
execute function public.assign_arsnh_certificate_number();

create or replace function public.verify_arsnh_certificate(certificate_ref text)
returns table (
  certificate_number text,
  beneficiary_name text,
  title text,
  certificate_type text,
  issue_date date,
  department_name text,
  status text
)
language sql
security definer
stable
set search_path = public
as $$
  select c.certificate_number::text,
         c.beneficiary_name::text,
         c.title::text,
         c.certificate_type::text,
         c.issue_date::date,
         coalesce(d.name, 'Non précisé')::text,
         c.status::text
  from public.certificates c
  left join public.departments d on d.id = c.department_id
  where c.certificate_number::text = trim(certificate_ref)
    and c.status in ('approved', 'revoked')
  limit 1;
$$;

revoke all on function public.verify_arsnh_certificate(text) from public;
grant execute on function public.verify_arsnh_certificate(text) to anon, authenticated;

-- Recalage de la séquence sur les numéros déjà délivrés, pour éviter une collision.
select setval(
  'public.arsnh_certificate_number_seq',
  greatest(
    coalesce((
      select max((regexp_match(certificate_number::text, '-([0-9]+)
))[1]::bigint)
      from public.certificates
      where certificate_number::text ~ '^ARSNH-[0-9]{4}-[0-9]+

    ), 0),
    1
  ),
  coalesce((
    select max((regexp_match(certificate_number::text, '-([0-9]+)
))[1]::bigint) > 0
    from public.certificates
    where certificate_number::text ~ '^ARSNH-[0-9]{4}-[0-9]+

  ), false)
);

-- Numérote aussi les attestations déjà approuvées qui n'auraient pas de numéro.
update public.certificates
set status = 'approved'
where status = 'approved'
  and (certificate_number is null or btrim(certificate_number::text) = '');

-- Empêche les utilisateurs publics d'appeler le mécanisme interne de numérotation.
revoke all on function public.assign_arsnh_certificate_number() from public, anon, authenticated;
