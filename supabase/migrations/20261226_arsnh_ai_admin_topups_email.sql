-- ARSNH — Liste administrative sécurisée des rechargements IA
-- À exécuter dans Supabase > SQL Editor après monetisation-ia-v1.sql.
-- Cette RPC expose les e-mails uniquement à un administrateur authentifié.

begin;

create or replace function public.arsnh_ai_admin_list_topups(p_limit integer default 200)
returns table (
  id uuid,
  user_id uuid,
  user_email text,
  package_id uuid,
  amount_xof integer,
  credits integer,
  payment_method text,
  transaction_reference text,
  status text,
  admin_note text,
  created_at timestamptz,
  verified_at timestamptz
)
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.is_arsnh_admin() then
    raise exception 'Accès administrateur requis.';
  end if;

  return query
  select t.id, t.user_id, coalesce(u.email, ''), t.package_id,
         t.amount_xof, t.credits, t.payment_method,
         t.transaction_reference, t.status, t.admin_note,
         t.created_at, t.verified_at
  from public.arsnh_ai_topups t
  left join auth.users u on u.id = t.user_id
  order by t.created_at desc
  limit greatest(1, least(coalesce(p_limit, 200), 500));
end;
$$;

revoke all on function public.arsnh_ai_admin_list_topups(integer) from public, anon;
grant execute on function public.arsnh_ai_admin_list_topups(integer) to authenticated;

commit;
