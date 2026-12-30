-- ARSNH : extension des formats de supports pédagogiques
-- Formats bureautiques courants, OpenDocument, texte et CSV.
update storage.buckets
set allowed_mime_types = array[
  'application/pdf',
  'application/msword',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'application/vnd.ms-excel',
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'application/vnd.ms-powerpoint',
  'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'application/vnd.oasis.opendocument.text',
  'application/vnd.oasis.opendocument.spreadsheet',
  'application/vnd.oasis.opendocument.presentation',
  'text/plain',
  'text/csv',
  'image/jpeg',
  'image/png',
  'image/webp'
],
file_size_limit = 20971520,
public = false
where id = 'arsnh-course-materials';

-- Autoriser chaque utilisateur à supprimer uniquement ses propres notifications.
drop policy if exists "arsnh notifications own delete" on public.arsnh_notifications;
create policy "arsnh notifications own delete" on public.arsnh_notifications
 for delete to authenticated using(recipient_id=auth.uid());
grant delete on public.arsnh_notifications to authenticated;

-- Autoriser la Direction générale à supprimer les annonces erronées ou obsolètes.
drop policy if exists "arsnh announcements admin delete" on public.arsnh_announcements;
create policy "arsnh announcements admin delete" on public.arsnh_announcements
 for delete to authenticated using(public.arsnh_is_admin());
grant delete on public.arsnh_announcements to authenticated;
