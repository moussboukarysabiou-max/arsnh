-- ARSNH — Vérification publique des attestations par référence / QR code
-- Expose uniquement les champs nécessaires à l'authentification publique.
-- À exécuter dans Supabase > SQL Editor.

create or replace function public.verify_arsnh_certificate_public(certificate_ref text)
returns table (
  certificate_number text,
  beneficiary_name text,
  title text,
  certificate_type text,
  department_name text,
  issue_date date,
  status text
)
language sql
stable
security definer
set search_path = public
as $$
  select
    c.certificate_number::text,
    c.beneficiary_name::text,
    c.title::text,
    c.certificate_type::text,
    d.name::text,
    c.issue_date::date,
    c.status::text
  from public.certificates c
  left join public.departments d on d.id = c.department_id
  where c.certificate_number = trim(certificate_ref)
    and c.status in ('approved', 'revoked')
  limit 1;
$$;

revoke all on function public.verify_arsnh_certificate_public(text) from public;
grant execute on function public.verify_arsnh_certificate_public(text) to anon, authenticated;
