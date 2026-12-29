-- ARSNH — Demandes de compte et notifications persistantes/Web Push
-- Migration additive : les comptes déjà présents et leurs rôles restent inchangés.
begin;
create table if not exists public.arsnh_account_requests (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null unique references auth.users(id) on delete cascade,
 full_name text not null, email text not null,
 status text not null default 'pending' check(status in ('pending','approved','rejected')),
 requested_at timestamptz not null default now(), reviewed_at timestamptz,
 reviewed_by uuid references auth.users(id), review_note text
);
create index if not exists arsn_h_account_requests_status_idx on public.arsnh_account_requests(status,requested_at desc);
create table if not exists public.arsnh_notifications (
 id uuid primary key default gen_random_uuid(),
 recipient_id uuid not null references auth.users(id) on delete cascade,
 event_type text not null, title text not null, body text not null,
 target_url text not null default '/arsnh/espace-pedagogique.html',
 read_at timestamptz, created_at timestamptz not null default now()
);
create index if not exists arsn_h_notifications_recipient_idx on public.arsnh_notifications(recipient_id,created_at desc);
create table if not exists public.arsnh_push_subscriptions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 endpoint text not null unique, subscription jsonb not null,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.arsnh_push_public_config (
 id boolean primary key default true check(id),
 vapid_public_key text not null, updated_at timestamptz not null default now()
);
alter table public.arsnh_account_requests enable row level security;
alter table public.arsnh_notifications enable row level security;
alter table public.arsnh_push_subscriptions enable row level security;
alter table public.arsnh_push_public_config enable row level security;
drop policy if exists "arsnh account requests own read or admin" on public.arsnh_account_requests;
create policy "arsnh account requests own read or admin" on public.arsnh_account_requests
 for select to authenticated using(user_id=auth.uid() or public.arsnh_is_admin());
drop policy if exists "arsnh account requests admin update" on public.arsnh_account_requests;
create policy "arsnh account requests admin update" on public.arsnh_account_requests
 for update to authenticated using(public.arsnh_is_admin()) with check(public.arsnh_is_admin());
drop policy if exists "arsnh notifications own read" on public.arsnh_notifications;
create policy "arsnh notifications own read" on public.arsnh_notifications
 for select to authenticated using(recipient_id=auth.uid());
drop policy if exists "arsnh notifications own update" on public.arsnh_notifications;
create policy "arsnh notifications own update" on public.arsnh_notifications
 for update to authenticated using(recipient_id=auth.uid()) with check(recipient_id=auth.uid());
drop policy if exists "arsnh push subscriptions own manage" on public.arsnh_push_subscriptions;
create policy "arsnh push subscriptions own manage" on public.arsnh_push_subscriptions
 for all to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists "arsnh VAPID public key readable" on public.arsnh_push_public_config;
create policy "arsnh VAPID public key readable" on public.arsnh_push_public_config
 for select to authenticated using(true);
grant select,update on public.arsnh_account_requests to authenticated;
grant select,update on public.arsnh_notifications to authenticated;
grant select,insert,update,delete on public.arsnh_push_subscriptions to authenticated;
grant select on public.arsnh_push_public_config to authenticated;

-- Nouveaux comptes : demande en attente. Les rôles existants ne sont pas modifiés.
create or replace function public.arsnh_provision_new_learner()
returns trigger language plpgsql security definer
set search_path=pg_catalog,public as $$
declare v_name text; v_admin record;
begin
 v_name:=coalesce(nullif(trim(new.raw_user_meta_data->>'full_name'),''),split_part(coalesce(new.email,''),'@',1),'Nouvel apprenant');
 insert into public.arsnh_account_requests(user_id,full_name,email)
 values(new.id,v_name,coalesce(new.email,'')) on conflict(user_id) do nothing;
 for v_admin in select user_id from public.arsnh_access_roles where role='admin' and active=true loop
  insert into public.arsnh_notifications(recipient_id,event_type,title,body,target_url)
  values(v_admin.user_id,'account_request','Nouvelle demande de compte',
   v_name||' demande la création d’un compte apprenant.','/arsnh/espace-pedagogique.html');
 end loop;
 return new;
end; $$;
revoke all on function public.arsnh_provision_new_learner() from public,anon,authenticated;
drop trigger if exists arsn_h_provision_new_learner on auth.users;
create trigger arsn_h_provision_new_learner after insert on auth.users
for each row execute function public.arsnh_provision_new_learner();

create or replace function public.arsnh_review_account_request(p_request_id uuid,p_decision text,p_note text default null)
returns jsonb language plpgsql security definer
set search_path=pg_catalog,public set row_security=off as $$
declare v_req public.arsnh_account_requests%rowtype;
begin
 if auth.uid() is null or not public.arsnh_is_admin() then raise exception 'Accès réservé à la Direction générale.'; end if;
 if p_decision not in ('approved','rejected') then raise exception 'Décision invalide.'; end if;
 select * into v_req from public.arsnh_account_requests where id=p_request_id for update;
 if not found then raise exception 'Demande introuvable.'; end if;
 if v_req.status<>'pending' then raise exception 'Cette demande a déjà été traitée.'; end if;
 update public.arsnh_account_requests set status=p_decision,reviewed_at=now(),reviewed_by=auth.uid(),
  review_note=nullif(trim(coalesce(p_note,'')),'') where id=p_request_id;
 if p_decision='approved' then
  insert into public.arsnh_access_roles(user_id,role,department_id,active) values(v_req.user_id,'learner',null,true)
  on conflict(user_id) do update set role='learner',department_id=null,active=true,updated_at=now();
 else
  update public.arsnh_access_roles set active=false,updated_at=now()
  where user_id=v_req.user_id and role='learner';
 end if;
 insert into public.arsnh_notifications(recipient_id,event_type,title,body,target_url)
 values(v_req.user_id,'account_'||p_decision,
  case when p_decision='approved' then 'Compte approuvé' else 'Demande de compte refusée' end,
  case when p_decision='approved' then 'Votre compte apprenant ARSNH est approuvé. Vous pouvez vous connecter.'
   else 'Votre demande de compte ARSNH n’a pas été approuvée. Contactez la Direction pour plus d’informations.' end,
  '/arsnh/espace-pedagogique.html');
 insert into public.arsnh_audit_logs(actor_id,action,target_table,target_id,details)
 values(auth.uid(),'account_request_'||p_decision,'arsnh_account_requests',p_request_id::text,
  jsonb_build_object('user_id',v_req.user_id,'note',p_note));
 return jsonb_build_object('success',true,'status',p_decision,'user_id',v_req.user_id);
end; $$;
revoke all on function public.arsnh_review_account_request(uuid,text,text) from public,anon;
grant execute on function public.arsnh_review_account_request(uuid,text,text) to authenticated;
commit;
