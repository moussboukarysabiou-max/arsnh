-- ARSNH — Migration v3 : unicité des arbitrages et minimisation de l'audit
-- À exécuter après les migrations systematic_reviews_v1 et security_v2.
-- Cette migration refuse explicitement de masquer des arbitrages historiques en doublon.

begin;

-- 1) Contrôle préalable : un seul arbitrage final par référence et étape.
do $$
begin
  if exists (
    select 1
    from public.arsnh_review_adjudications
    group by record_id, stage
    having count(*) > 1
  ) then
    raise exception
      'Migration interrompue : plusieurs arbitrages existent pour une même référence et une même étape. Examiner et résoudre les doublons avant de relancer.';
  end if;
end;
$$;

create unique index if not exists arsn_h_review_adjudication_once
  on public.arsnh_review_adjudications(record_id, stage);

-- 2) Réduire les données personnelles et le contenu scientifique copiés dans le journal.
-- Le journal conserve l'acteur, l'action, la table et l'identifiant, pas le contenu complet des lignes.
create or replace function public.arsnh_review_write_audit()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_project uuid;
  v_id text;
begin
  if TG_OP = 'DELETE' then
    v_project := coalesce(to_jsonb(old)->>'project_id', to_jsonb(old)->>'id')::uuid;
    v_id := coalesce(to_jsonb(old)->>'id', to_jsonb(old)->>'record_id', to_jsonb(old)->>'user_id');
  else
    v_project := coalesce(to_jsonb(new)->>'project_id', to_jsonb(new)->>'id')::uuid;
    v_id := coalesce(to_jsonb(new)->>'id', to_jsonb(new)->>'record_id', to_jsonb(new)->>'user_id');
  end if;

  if v_project is null then
    raise exception 'Impossible de déterminer le projet pour la journalisation';
  end if;

  insert into public.arsnh_review_audit(
    project_id, actor_id, action, entity_table, entity_id, details
  )
  values (
    v_project,
    auth.uid(),
    TG_OP,
    TG_TABLE_NAME,
    v_id,
    jsonb_build_object('operation', TG_OP)
  );

  if TG_OP = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

revoke all on function public.arsnh_review_write_audit() from public, anon;

commit;
