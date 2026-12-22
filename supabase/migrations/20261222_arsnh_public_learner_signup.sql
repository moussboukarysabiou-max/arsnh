-- ARSNH — Création sécurisée des comptes apprenants
-- À exécuter dans Supabase SQL Editor après la migration learning_security.
begin;

create or replace function public.arsnh_provision_new_learner()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  insert into public.arsnh_access_roles (user_id, role, active)
  values (new.id, 'learner', true)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

revoke all on function public.arsnh_provision_new_learner() from public, anon, authenticated;

drop trigger if exists arsn_h_provision_new_learner on auth.users;
create trigger arsn_h_provision_new_learner
after insert on auth.users
for each row execute function public.arsnh_provision_new_learner();

commit;
