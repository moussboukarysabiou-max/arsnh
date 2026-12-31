-- ARSNH Evidence Intelligence — confirmed-account team invitations v9
begin;
create or replace function public.arsnh_review_add_member(p_project uuid,p_email text,p_role text)
returns jsonb language plpgsql security definer
set search_path=pg_catalog,public,auth set row_security=off
as $function$
declare v_user_id uuid; v_email text;
begin
 if auth.uid() is null then raise exception 'Authentification requise.' using errcode='42501'; end if;
 if not public.arsnh_review_has_role(p_project,array['owner']::text[]) then
  raise exception 'Seul le propriétaire du projet peut gérer les accès.' using errcode='42501';
 end if;
 v_email:=lower(btrim(coalesce(p_email,'')));
 if v_email='' or position('@' in v_email)<2 then raise exception 'Adresse e-mail invalide.' using errcode='22023'; end if;
 if p_role not in ('reviewer','adjudicator','read_only') then
  raise exception 'Rôle invalide.' using errcode='22023';
 end if;
 select u.id into v_user_id from auth.users u
 where lower(u.email)=v_email and u.email_confirmed_at is not null limit 1;
 if v_user_id is null then raise exception 'Aucun compte ARSNH confirmé ne correspond à cette adresse.' using errcode='P0002'; end if;
 if v_user_id=auth.uid() then raise exception 'Le propriétaire est déjà membre du projet.' using errcode='22023'; end if;
 insert into public.arsnh_review_members(project_id,user_id,member_role,active,added_by)
 values(p_project,v_user_id,p_role,true,auth.uid())
 on conflict(project_id,user_id) do update
 set member_role=excluded.member_role,active=true,added_by=excluded.added_by,added_at=now();
 insert into public.arsnh_notifications(recipient_id,event_type,title,body,target_url)
 values(v_user_id,'arsnh_review_project_invitation','Accès à un projet de revue ARSNH',
 'Vous avez été ajouté à un projet de revue scientifique ARSNH avec le rôle : '||p_role||'. Connectez-vous pour y accéder.',
 '/arsnh/arsnh-evidence-africa.html');
 return jsonb_build_object('success',true,'user_id',v_user_id,'role',p_role);
end;$function$;
revoke all on function public.arsnh_review_add_member(uuid,text,text) from public,anon;
grant execute on function public.arsnh_review_add_member(uuid,text,text) to authenticated;
commit;
