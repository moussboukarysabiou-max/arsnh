-- ARSNH — Monétisation des assistants IA (V1)
-- À exécuter UNE SEULE FOIS dans Supabase > SQL Editor.
-- Cette migration crée le portefeuille de crédits et la validation manuelle des paiements.
-- Elle ne modifie pas les attestations et ne connecte aucun fournisseur de paiement.
-- PRÉREQUIS : public.is_arsnh_admin() existe et identifie les administrateurs ARSNH.

begin;

create table if not exists public.arsnh_ai_packages (
  id uuid primary key default gen_random_uuid(),
  package_key text not null unique,
  name text not null,
  price_xof integer not null check (price_xof > 0),
  credits integer not null check (credits > 0),
  description text not null default '',
  active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.arsnh_ai_wallets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  balance integer not null default 0 check (balance >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.arsnh_ai_topups (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  package_id uuid not null references public.arsnh_ai_packages(id),
  amount_xof integer not null check (amount_xof > 0),
  credits integer not null check (credits > 0),
  payment_method text not null check (payment_method in ('orange_money_bf','nita','amanata')),
  transaction_reference text not null,
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  admin_note text,
  verified_by uuid references auth.users(id),
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  unique (payment_method, transaction_reference)
);

create table if not exists public.arsnh_ai_credit_ledger (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  delta integer not null check (delta <> 0),
  event_type text not null check (event_type in ('purchase','consumption','refund','admin_adjustment')),
  tool_key text,
  topup_id uuid references public.arsnh_ai_topups(id),
  description text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists arsn_ai_topups_status_created_idx on public.arsnh_ai_topups(status, created_at desc);
create index if not exists arsn_ai_ledger_user_created_idx on public.arsnh_ai_credit_ledger(user_id, created_at desc);

alter table public.arsnh_ai_packages enable row level security;
alter table public.arsnh_ai_wallets enable row level security;
alter table public.arsnh_ai_topups enable row level security;
alter table public.arsnh_ai_credit_ledger enable row level security;

drop policy if exists "ARSNH public read active AI packages" on public.arsnh_ai_packages;
create policy "ARSNH public read active AI packages" on public.arsnh_ai_packages
for select to anon, authenticated using (active = true or public.is_arsnh_admin());

drop policy if exists "ARSNH admin manage AI packages" on public.arsnh_ai_packages;
create policy "ARSNH admin manage AI packages" on public.arsnh_ai_packages
for all to authenticated using (public.is_arsnh_admin()) with check (public.is_arsnh_admin());

drop policy if exists "ARSNH user read own AI wallet" on public.arsnh_ai_wallets;
create policy "ARSNH user read own AI wallet" on public.arsnh_ai_wallets
for select to authenticated using (auth.uid() = user_id or public.is_arsnh_admin());

drop policy if exists "ARSNH admin read all AI wallets" on public.arsnh_ai_wallets;
create policy "ARSNH admin read all AI wallets" on public.arsnh_ai_wallets
for all to authenticated using (public.is_arsnh_admin()) with check (public.is_arsnh_admin());

drop policy if exists "ARSNH user read own AI topups" on public.arsnh_ai_topups;
create policy "ARSNH user read own AI topups" on public.arsnh_ai_topups
for select to authenticated using (auth.uid() = user_id or public.is_arsnh_admin());

drop policy if exists "ARSNH admin manage AI topups" on public.arsnh_ai_topups;
create policy "ARSNH admin manage AI topups" on public.arsnh_ai_topups
for all to authenticated using (public.is_arsnh_admin()) with check (public.is_arsnh_admin());

drop policy if exists "ARSNH user read own AI ledger" on public.arsnh_ai_credit_ledger;
create policy "ARSNH user read own AI ledger" on public.arsnh_ai_credit_ledger
for select to authenticated using (auth.uid() = user_id or public.is_arsnh_admin());

revoke all on public.arsnh_ai_packages, public.arsnh_ai_wallets, public.arsnh_ai_topups, public.arsnh_ai_credit_ledger from anon, authenticated;
grant select on public.arsnh_ai_packages to anon, authenticated;
grant select on public.arsnh_ai_wallets, public.arsnh_ai_topups, public.arsnh_ai_credit_ledger to authenticated;

create or replace function public.arsnh_ai_my_wallet()
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare v_uid uuid := auth.uid(); v_balance integer;
begin
 if v_uid is null then raise exception 'Connexion requise.'; end if;
 select balance into v_balance from public.arsnh_ai_wallets where user_id=v_uid;
 return jsonb_build_object('balance',coalesce(v_balance,0));
end;
$$;

create or replace function public.arsnh_ai_create_topup(
 p_package_key text,
 p_payment_method text,
 p_transaction_reference text
)
returns uuid
language plpgsql
security definer
set search_path = public, auth
as $$
declare v_uid uuid := auth.uid(); v_pkg public.arsnh_ai_packages%rowtype; v_id uuid;
begin
 if v_uid is null then raise exception 'Connectez-vous avant de demander un rechargement.'; end if;
 if length(trim(coalesce(p_transaction_reference,''))) < 5 then raise exception 'Référence de transaction invalide.'; end if;
 if p_payment_method not in ('orange_money_bf','nita','amanata') then raise exception 'Moyen de paiement non pris en charge.'; end if;
 select * into v_pkg from public.arsnh_ai_packages where package_key=p_package_key and active=true;
 if not found then raise exception 'Forfait indisponible.'; end if;
 insert into public.arsnh_ai_topups(user_id,package_id,amount_xof,credits,payment_method,transaction_reference)
 values(v_uid,v_pkg.id,v_pkg.price_xof,v_pkg.credits,p_payment_method,trim(p_transaction_reference))
 returning id into v_id;
 return v_id;
exception when unique_violation then
 raise exception 'Cette référence de transaction a déjà été soumise.';
end;
$$;

create or replace function public.arsnh_ai_admin_validate_topup(
 p_topup_id uuid,
 p_approve boolean,
 p_admin_note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare v_req public.arsnh_ai_topups%rowtype;
begin
 if auth.uid() is null or not public.is_arsnh_admin() then raise exception 'Accès administrateur requis.'; end if;
 select * into v_req from public.arsnh_ai_topups where id=p_topup_id for update;
 if not found then raise exception 'Demande introuvable.'; end if;
 if v_req.status <> 'pending' then raise exception 'Cette demande a déjà été traitée.'; end if;
 if p_approve then
   insert into public.arsnh_ai_wallets(user_id,balance,updated_at)
   values(v_req.user_id,v_req.credits,now())
   on conflict(user_id) do update set balance=public.arsnh_ai_wallets.balance+excluded.balance,updated_at=now();
   insert into public.arsnh_ai_credit_ledger(user_id,delta,event_type,topup_id,description)
   values(v_req.user_id,v_req.credits,'purchase',v_req.id,'Rechargement validé par ARSNH');
   update public.arsnh_ai_topups set status='verified',admin_note=p_admin_note,verified_by=auth.uid(),verified_at=now() where id=v_req.id;
 else
   update public.arsnh_ai_topups set status='rejected',admin_note=p_admin_note,verified_by=auth.uid(),verified_at=now() where id=v_req.id;
 end if;
 return jsonb_build_object('success',true,'status',case when p_approve then 'verified' else 'rejected' end);
end;
$$;

create or replace function public.arsnh_ai_consume_credits(p_tool_key text,p_units integer default 1)
returns jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
declare v_uid uuid := auth.uid(); v_balance integer;
begin
 if v_uid is null then raise exception 'Connexion requise.'; end if;
 if p_units is null or p_units < 1 or p_units > 10 then raise exception 'Nombre de crédits invalide.'; end if;
 if p_tool_key not in ('cv','project','document','interview','data_analysis','presentation') then raise exception 'Outil non reconnu.'; end if;
 update public.arsnh_ai_wallets set balance=balance-p_units,updated_at=now()
 where user_id=v_uid and balance>=p_units returning balance into v_balance;
 if not found then raise exception 'Crédits insuffisants. Rechargez votre portefeuille.'; end if;
 insert into public.arsnh_ai_credit_ledger(user_id,delta,event_type,tool_key,description)
 values(v_uid,-p_units,'consumption',p_tool_key,'Utilisation assistant IA : '||p_tool_key);
 return jsonb_build_object('success',true,'balance',v_balance,'consumed',p_units);
end;
$$;

revoke all on function public.arsnh_ai_my_wallet() from public;
revoke all on function public.arsnh_ai_create_topup(text,text,text) from public;
revoke all on function public.arsnh_ai_admin_validate_topup(uuid,boolean,text) from public;
revoke all on function public.arsnh_ai_consume_credits(text,integer) from public;
grant execute on function public.arsnh_ai_my_wallet() to authenticated;
grant execute on function public.arsnh_ai_create_topup(text,text,text) to authenticated;
grant execute on function public.arsnh_ai_admin_validate_topup(uuid,boolean,text) to authenticated;
grant execute on function public.arsnh_ai_consume_credits(text,integer) to authenticated;

commit;

-- FORFAITS : aucun tarif n'est activé automatiquement.
-- Après validation de votre grille tarifaire, insérer les forfaits dans arsn​​h_ai_packages.
-- Exemple (à adapter) :
-- insert into public.arsnh_ai_packages(package_key,name,price_xof,credits,description,sort_order)
-- values ('decouverte','Découverte',1000,5,'5 utilisations IA',1);
