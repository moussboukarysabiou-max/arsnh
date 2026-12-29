-- ARSNH — Sécurisation du justificatif de paiement des attestations
-- Version 1.0 | Migration ciblée et réexécutable
-- Dépôt privé, liaison serveur à la demande et consultation Direction uniquement.

begin;

alter table public.attestation_requests
  add column if not exists proof_object_path text;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'arsnh-attestation-proofs',
  'arsnh-attestation-proofs',
  false,
  5242880,
  array['application/pdf','image/jpeg','image/png']
)
on conflict (id) do update
set public = false,
    file_size_limit = 5242880,
    allowed_mime_types = array['application/pdf','image/jpeg','image/png'];

-- Un apprenant peut déposer un fichier uniquement dans son propre dossier.
drop policy if exists "ARSNH learners upload own attestation proofs" on storage.objects;
create policy "ARSNH learners upload own attestation proofs"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'arsnh-attestation-proofs'
  and (storage.foldername(name))[1] = auth.uid()::text
);

-- La Direction active peut lire les justificatifs pour contrôler les transactions.
drop policy if exists "ARSNH admins read attestation proofs" on storage.objects;
create policy "ARSNH admins read attestation proofs"
on storage.objects for select to authenticated
using (
  bucket_id = 'arsnh-attestation-proofs'
  and exists (
    select 1
    from public.arsnh_access_roles r
    where r.user_id = auth.uid()
      and r.role = 'admin'
      and r.active = true
  )
);

create or replace function public.attach_attestation_payment_proof(
  p_request_id uuid,
  p_object_path text
)
returns void
language plpgsql
security definer
set search_path = public, storage
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Connexion requise.';
  end if;

  if p_object_path is null
     or length(trim(p_object_path)) = 0
     or split_part(p_object_path, '/', 1) <> v_user_id::text
     or split_part(p_object_path, '/', 2) not like p_request_id::text || '-%' then
    raise exception 'Chemin de justificatif invalide.';
  end if;

  if not exists (
    select 1
    from public.attestation_requests ar
    where ar.id = p_request_id
      and ar.user_id = v_user_id
      and ar.request_status <> 'issued'
  ) then
    raise exception 'Demande introuvable ou déjà clôturée.';
  end if;

  if not exists (
    select 1
    from storage.objects o
    where o.bucket_id = 'arsnh-attestation-proofs'
      and o.name = p_object_path
  ) then
    raise exception 'Le fichier justificatif n''a pas été retrouvé dans le stockage privé.';
  end if;

  update public.attestation_requests
  set proof_object_path = p_object_path,
      updated_at = now()
  where id = p_request_id
    and user_id = v_user_id;
end;
$$;

revoke all on function public.attach_attestation_payment_proof(uuid,text) from public;
grant execute on function public.attach_attestation_payment_proof(uuid,text) to authenticated;

commit;

-- Contrôle post-migration : doit retourner la colonne, le bucket privé et la fonction.
select
  exists (
    select 1 from information_schema.columns
    where table_schema='public'
      and table_name='attestation_requests'
      and column_name='proof_object_path'
  ) as proof_column_present,
  exists (
    select 1 from storage.buckets
    where id='arsnh-attestation-proofs' and public=false
  ) as private_proof_bucket_present,
  to_regprocedure('public.attach_attestation_payment_proof(uuid,text)') is not null
    as attach_function_present;
