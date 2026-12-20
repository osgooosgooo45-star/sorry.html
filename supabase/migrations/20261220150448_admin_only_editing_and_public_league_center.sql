create policy "admin workspace insert required" on public.volleyball_workspaces as restrictive for insert to authenticated with check (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create policy "admin workspace update required" on public.volleyball_workspaces as restrictive for update to authenticated using (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin')) with check (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create policy "admin workspace delete required" on public.volleyball_workspaces as restrictive for delete to authenticated using (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create policy "admin scoreboard insert required" on public.volleyball_live_scores as restrictive for insert to authenticated with check (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create policy "admin scoreboard update required" on public.volleyball_live_scores as restrictive for update to authenticated using (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin')) with check (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create policy "admin scoreboard delete required" on public.volleyball_live_scores as restrictive for delete to authenticated using (exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create table public.volleyball_public_leagues (
 token uuid primary key,
 owner_id uuid not null references auth.users(id) on delete cascade,
 name text not null check (char_length(name) between 1 and 160),
 payload jsonb not null check (jsonb_typeof(payload)='object' and payload - array['standings','fixtures','results','news'] = '{}'::jsonb and jsonb_typeof(payload->'standings')='array' and jsonb_typeof(payload->'fixtures')='array' and jsonb_typeof(payload->'results')='array' and jsonb_typeof(payload->'news')='array'),
 updated_at timestamptz not null default now()
);
alter table public.volleyball_public_leagues enable row level security;
revoke all on public.volleyball_public_leagues from public,anon,authenticated;
grant select(token,name,payload,updated_at) on public.volleyball_public_leagues to anon,authenticated;
grant insert,update,delete on public.volleyball_public_leagues to authenticated;
create policy "published league public read" on public.volleyball_public_leagues for select to anon,authenticated using (true);
create policy "admin can publish own league" on public.volleyball_public_leagues for insert to authenticated with check (owner_id=(select auth.uid()) and exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create policy "admin can update own published league" on public.volleyball_public_leagues for update to authenticated using (owner_id=(select auth.uid()) and exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin')) with check (owner_id=(select auth.uid()) and exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create policy "admin can unpublish own league" on public.volleyball_public_leagues for delete to authenticated using (owner_id=(select auth.uid()) and exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create index volleyball_public_leagues_owner_idx on public.volleyball_public_leagues(owner_id);
create function volleyball_private.assign_readonly_role(target_email text, desired_role text) returns boolean
language plpgsql security definer set search_path='' as $$
declare actor uuid:=auth.uid(); target uuid;
begin
 if actor is null or not exists(select 1 from public.volleyball_site_roles r where r.user_id=actor and r.role='admin') then return false; end if;
 if desired_role not in ('coach','scorer','viewer') then return false; end if;
 select u.id into target from auth.users u where lower(u.email)=lower(trim(target_email)) and u.email_confirmed_at is not null;
 if target is null or exists(select 1 from public.volleyball_site_roles r where r.user_id=target and r.role='admin') then return false; end if;
 insert into public.volleyball_site_roles(user_id,role) values(target,desired_role)
 on conflict(user_id) do update set role=excluded.role,assigned_at=now() where public.volleyball_site_roles.role<>'admin';
 return found;
end;$$;
revoke all on function volleyball_private.assign_readonly_role(text,text) from public,anon,authenticated;
grant execute on function volleyball_private.assign_readonly_role(text,text) to authenticated;
create function public.volleyball_assign_readonly_role(target_email text,desired_role text) returns boolean
language sql security invoker set search_path='' as $$select volleyball_private.assign_readonly_role(target_email,desired_role)$$;
revoke all on function public.volleyball_assign_readonly_role(text,text) from public,anon,authenticated;
grant execute on function public.volleyball_assign_readonly_role(text,text) to authenticated;