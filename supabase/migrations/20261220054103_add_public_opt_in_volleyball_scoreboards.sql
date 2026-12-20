create table public.volleyball_live_scores (
  token uuid primary key,
  owner_id uuid not null references auth.users(id) on delete cascade,
  home_name text not null check (char_length(home_name) between 1 and 120),
  away_name text not null check (char_length(away_name) between 1 and 120),
  home_points integer not null check (home_points >= 0),
  away_points integer not null check (away_points >= 0),
  home_sets integer not null check (home_sets >= 0),
  away_sets integer not null check (away_sets >= 0),
  set_no integer not null check (set_no >= 1),
  completed boolean not null default false,
  updated_at timestamptz not null default now()
);
alter table public.volleyball_live_scores enable row level security;
revoke all on public.volleyball_live_scores from anon, authenticated;
grant select (token,home_name,away_name,home_points,away_points,home_sets,away_sets,set_no,completed,updated_at) on public.volleyball_live_scores to anon,authenticated;
grant insert,update,delete on public.volleyball_live_scores to authenticated;
create policy "read deliberately published scores" on public.volleyball_live_scores for select to anon,authenticated using (true);
create policy "publish own score" on public.volleyball_live_scores for insert to authenticated with check ((select auth.uid())=owner_id);
create policy "update own score" on public.volleyball_live_scores for update to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
create policy "unpublish own score" on public.volleyball_live_scores for delete to authenticated using ((select auth.uid())=owner_id);
create index volleyball_live_scores_owner_idx on public.volleyball_live_scores(owner_id);