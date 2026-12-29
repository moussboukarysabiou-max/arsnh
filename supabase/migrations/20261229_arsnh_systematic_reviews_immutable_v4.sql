-- ARSNH — v4 : décisions de sélection immuables après soumission
-- À exécuter après v1, v2 et v3 dans un environnement préalablement testé.
begin;

create or replace function public.arsnh_review_prevent_screening_mutation()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  raise exception 'Une décision soumise est immuable. Pour corriger une erreur, utiliser une procédure de rectification documentée.';
end;
$$;

drop trigger if exists arsn_h_review_screening_immutable on public.arsnh_review_screenings;
create trigger arsn_h_review_screening_immutable
before update or delete on public.arsnh_review_screenings
for each row execute function public.arsnh_review_prevent_screening_mutation();

revoke update, delete on public.arsnh_review_screenings from authenticated;
grant select, insert on public.arsnh_review_screenings to authenticated;
revoke all on function public.arsnh_review_prevent_screening_mutation() from public, anon;

commit;
