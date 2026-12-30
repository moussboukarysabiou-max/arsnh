-- ARSNH — Diffusion des annonces générales à tous les appareils Web Push abonnés
-- Migration additive : conserve les notifications ciblées et complète uniquement
-- les destinataires qui possèdent au moins un abonnement push actif.
begin;

create or replace function public.arsnh_notify_push_subscribers(
  p_title text,
  p_body text,
  p_target_url text default '/arsnh/espace-pedagogique.html'
)
returns integer
language plpgsql
security definer
set search_path = pg_catalog, public
set row_security = off
as $$
declare
  v_inserted integer := 0;
  v_url text := coalesce(nullif(trim(p_target_url), ''), '/arsnh/espace-pedagogique.html');
begin
  if auth.uid() is null or not public.arsnh_is_admin() then
    raise exception 'Diffusion réservée à la Direction générale.';
  end if;

  if nullif(trim(coalesce(p_title, '')), '') is null
     or length(trim(p_title)) > 180
     or nullif(trim(coalesce(p_body, '')), '') is null
     or length(trim(p_body)) > 5000 then
    raise exception 'Titre ou message invalide.';
  end if;

  if not (v_url like '/%' or v_url like 'https://%') then
    raise exception 'Le lien doit commencer par / ou https://.';
  end if;

  -- Une notification déjà créée par le mécanisme historique pour le même
  -- destinataire et le même contenu n'est pas dupliquée.
  insert into public.arsnh_notifications
    (recipient_id, event_type, title, body, target_url)
  select distinct
    s.user_id,
    'general_announcement_push',
    trim(p_title),
    trim(p_body),
    v_url
  from public.arsnh_push_subscriptions s
  where not exists (
    select 1
    from public.arsnh_notifications n
    where n.recipient_id = s.user_id
      and n.title = trim(p_title)
      and n.body = trim(p_body)
      and n.created_at >= now() - interval '5 minutes'
  );

  get diagnostics v_inserted = row_count;
  return v_inserted;
end;
$$;

revoke all on function public.arsnh_notify_push_subscribers(text, text, text)
  from public, anon;
grant execute on function public.arsnh_notify_push_subscribers(text, text, text)
  to authenticated;

commit;
