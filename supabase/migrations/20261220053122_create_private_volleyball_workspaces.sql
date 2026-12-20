create table public.volleyball_workspaces (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null check (jsonb_typeof(payload)='object' and jsonb_typeof(payload->'teams')='array' and jsonb_typeof(payload->'matches')='array'),
  revision bigint not null default 1 check (revision > 0),
  updated_at timestamptz not null default now()
);
alter table public.volleyball_workspaces enable row level security;
revoke all on table public.volleyball_workspaces from anon, authenticated;
grant select, insert, update on table public.volleyball_workspaces to authenticated;
create policy "read own workspace" on public.volleyball_workspaces for select to authenticated using ((select auth.uid()) = user_id);
create policy "insert own workspace" on public.volleyball_workspaces for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "update own workspace" on public.volleyball_workspaces for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
