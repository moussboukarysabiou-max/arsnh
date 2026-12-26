-- ARSNH — Liste administrative sécurisée des rechargements IA
-- Version robuste : JSONB évite les incompatibilités de types SQL.

begin;

drop function if exists public.arsnh_ai_admin_list_topups(integer);

create function public.arsnh_ai_admin_list_topups(p_limit integer default 200)
returns setof jsonb
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if auth.uid() is null or not public.is_arsnh_admin() then
    raise exception 'Accès administrateur requis.';
  end if;

  return query
  select to_jsonb(t) || jsonb_build_object(
    'user_email', coalesce(u.email, '')
  )
  from public.arsnh_ai_topups as t
  left join auth.users as u on u.id = t.user_id
  order by t.created_at desc
  limit greatest(1, least(coalesce(p_limit, 200), 500));
end;
$$;

revoke all on function public.arsnh_ai_admin_list_topups(integer)
from public, anon;

grant execute on function public.arsnh_ai_admin_list_topups(integer)
to authenticated;

notify pgrst, 'reload schema';

commit;
