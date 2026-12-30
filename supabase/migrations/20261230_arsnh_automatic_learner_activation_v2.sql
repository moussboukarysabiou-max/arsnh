-- ARSNH — Activation automatique des comptes apprenants
-- Les nouveaux comptes reçoivent immédiatement le rôle learner actif.
-- La confirmation de l'adresse e-mail reste exigée par Supabase Auth.
-- Les anciennes demandes en attente sont régularisées uniquement lorsqu'un rôle learner
-- actif peut être attribué sans écraser un rôle institutionnel existant.

begin;

-- Régulariser les anciennes demandes d'inscription apprenant en attente.
insert into public.arsnh_access_roles (user_id, role, active)
select ar.user_id, 'learner', true
from public.arsnh_account_requests ar
where ar.status = 'pending'
on conflict (user_id) do update
set active = true, updated_at = now()
where public.arsnh_access_roles.role = 'learner';

update public.arsnh_account_requests ar
set status = 'approved'
where ar.status = 'pending'
  and exists (
    select 1
    from public.arsnh_access_roles r
    where r.user_id = ar.user_id
      and r.role = 'learner'
      and r.active = true
  );

-- Provisionnement automatique pour les prochaines créations de comptes.
create or replace function public.arsnh_provision_new_learner()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_name text;
  v_admin record;
begin
  v_name := coalesce(
    nullif(trim(new.raw_user_meta_data->>'full_name'), ''),
    split_part(coalesce(new.email, ''), '@', 1),
    'Nouvel apprenant'
  );

  insert into public.arsnh_access_roles (user_id, role, active)
  values (new.id, 'learner', true)
  on conflict (user_id) do nothing;

  insert into public.arsnh_account_requests (user_id, full_name, email, status)
  values (new.id, v_name, coalesce(new.email, ''), 'approved')
  on conflict (user_id) do nothing;

  -- Notification informative à la Direction ; aucune approbation n'est requise.
  for v_admin in
    select user_id
    from public.arsnh_access_roles
    where role = 'admin' and active = true
  loop
    insert into public.arsnh_notifications
      (recipient_id, event_type, title, body, target_url)
    values
      (v_admin.user_id, 'account_created', 'Nouveau compte apprenant créé',
       v_name || ' a créé un compte ARSNH. Son rôle apprenant est attribué automatiquement ; la confirmation de son e-mail reste nécessaire avant la connexion.',
       '/arsnh/espace-pedagogique.html');
  end loop;

  return new;
end;
$$;

revoke all on function public.arsnh_provision_new_learner() from public, anon, authenticated;

drop trigger if exists arsn_h_provision_new_learner on auth.users;
create trigger arsn_h_provision_new_learner
after insert on auth.users
for each row execute function public.arsnh_provision_new_learner();

commit;
