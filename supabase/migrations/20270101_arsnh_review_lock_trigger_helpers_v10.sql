-- ARSNH Evidence Intelligence — restrict direct execution of trigger helpers v10
begin;
revoke all on function public.arsnh_review_bootstrap_owner() from public,anon,authenticated;
revoke all on function public.arsnh_review_prevent_screening_mutation() from public,anon,authenticated;
revoke all on function public.arsnh_review_touch_updated_at() from public,anon,authenticated;
revoke all on function public.arsnh_review_validate_child_project() from public,anon,authenticated;
revoke all on function public.arsnh_review_write_audit() from public,anon,authenticated;
grant execute on function public.arsnh_review_create_project(text,text) to authenticated;
grant execute on function public.arsnh_review_prisma_summary(uuid) to authenticated;
grant execute on function public.arsnh_review_deduplicate_doi(uuid) to authenticated;
grant execute on function public.arsnh_review_add_member(uuid,text,text) to authenticated;
commit;
