-- ARSNH : fonction publique de vérification des attestations
-- À exécuter une seule fois dans Supabase > SQL Editor.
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
         c.issue_date,
         coalesce(d.name,'Non précisé')::text,
         c.status::text
  from public.certificates c
  left join public.departments d on d.id = c.department_id
  where c.certificate_number::text = trim(certificate_ref)
    and c.status in ('approved','revoked')
  limit 1;
$$;
revoke all on function public.verify_arsnh_certificate(text) from public;
grant execute on function public.verify_arsnh_certificate(text) to anon, authenticated;
