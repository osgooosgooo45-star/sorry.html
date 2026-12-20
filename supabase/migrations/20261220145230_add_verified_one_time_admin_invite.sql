create schema volleyball_private;
revoke all on schema volleyball_private from public;
grant usage on schema volleyball_private to authenticated;
create table volleyball_private.admin_invites (
 email text primary key check (email=lower(email)),
 created_at timestamptz not null default now()
);
alter table volleyball_private.admin_invites enable row level security;
revoke all on volleyball_private.admin_invites from public, anon, authenticated;
create function volleyball_private.claim_my_role() returns text
language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid(); verified_email text; claimed_email text; assigned_role text;
begin
 if uid is null then return 'member'; end if;
 select lower(u.email) into verified_email from auth.users u where u.id=uid and u.email_confirmed_at is not null;
 if verified_email is not null then
   delete from volleyball_private.admin_invites i where i.email=verified_email returning i.email into claimed_email;
   if claimed_email is not null then
     insert into public.volleyball_site_roles(user_id,role) values(uid,'admin')
     on conflict(user_id) do update set role='admin',assigned_at=now();
   end if;
 end if;
 select r.role into assigned_role from public.volleyball_site_roles r where r.user_id=uid;
 return coalesce(assigned_role,'member');
end;
$$;
revoke all on function volleyball_private.claim_my_role() from public, anon, authenticated;
grant execute on function volleyball_private.claim_my_role() to authenticated;
create function public.volleyball_my_role() returns text
language sql security invoker set search_path = '' as $$
 select volleyball_private.claim_my_role();
$$;
revoke all on function public.volleyball_my_role() from public, anon, authenticated;
grant execute on function public.volleyball_my_role() to authenticated;