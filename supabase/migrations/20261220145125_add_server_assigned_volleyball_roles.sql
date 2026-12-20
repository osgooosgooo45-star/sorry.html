create table public.volleyball_site_roles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 role text not null check (role in ('admin','coach','scorer','viewer')),
 assigned_at timestamptz not null default now()
);
alter table public.volleyball_site_roles enable row level security;
revoke all on public.volleyball_site_roles from anon, authenticated;
grant select on public.volleyball_site_roles to authenticated;
create policy "read own assigned role" on public.volleyball_site_roles for select to authenticated using ((select auth.uid())=user_id);