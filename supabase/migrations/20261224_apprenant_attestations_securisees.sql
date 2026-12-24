-- ARSNH — Accès apprenant sécurisé à ses attestations délivrées
-- À exécuter dans Supabase > SQL Editor.
create or replace function public.get_my_issued_attestations()
returns table (
  certificate_id uuid,
  certificate_number text,
  training_title text,
  learner_name text,
  certificate_type text,
  issue_date date,
  certificate_status text,
  department_name text
)
language sql
stable
security definer
set search_path = public
as $$
  select
    c.id,
    c.certificate_number,
    r.training_title,
    c.beneficiary_name,
    c.certificate_type,
    c.issue_date,
    c.status,
    d.name
  from public.attestation_requests r
  join public.certificates c on c.id = r.certificate_id
  left join public.departments d on d.id = c.department_id
  where r.user_id = auth.uid()
    and r.request_status = 'issued'
    and r.academic_status = 'eligible'
    and r.payment_status = 'verified'
    and r.certificate_id is not null
    and r.certificate_number is not null
    and c.status in ('approved','revoked')
  order by c.issue_date desc nulls last, r.issued_at desc;
$$;

revoke all on function public.get_my_issued_attestations() from public;
grant execute on function public.get_my_issued_attestations() to authenticated;

-- Vérification publique d'une référence : fonction utilisée par le QR code.
-- La fonction métier verify_arsnh_training_certificate(text) est déjà installée.

-- RPC publique limitée aux champs nécessaires à l'authentification d'un document.
-- Le vérificateur web appelle exactement cette fonction.
create or replace function public.verify_arsnh_certificate(certificate_ref text)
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
    c.certificate_number,
    c.beneficiary_name,
    c.title,
    c.certificate_type,
    d.name,
    c.issue_date,
    c.status
  from public.certificates c
  left join public.departments d on d.id = c.department_id
  where upper(trim(c.certificate_number)) = upper(trim(certificate_ref))
    and c.status in ('approved','revoked')
  limit 1;
$$;

revoke all on function public.verify_arsnh_certificate(text) from public;
grant execute on function public.verify_arsnh_certificate(text) to anon, authenticated;
