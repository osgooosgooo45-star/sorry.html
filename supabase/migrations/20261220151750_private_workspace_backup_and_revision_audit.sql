create table public.volleyball_workspace_backups (
 user_id uuid not null references auth.users(id) on delete cascade,
 backup_day date not null,
 revision bigint not null,
 payload jsonb not null,
 created_at timestamptz not null default now(),
 primary key(user_id,backup_day)
);
alter table public.volleyball_workspace_backups enable row level security;
revoke all on public.volleyball_workspace_backups from public,anon,authenticated;
grant select on public.volleyball_workspace_backups to authenticated;
create policy "admin reads own backup" on public.volleyball_workspace_backups for select to authenticated using (user_id=(select auth.uid()) and exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create table public.volleyball_workspace_audit (
 id bigint generated always as identity primary key,
 user_id uuid not null references auth.users(id) on delete cascade,
 revision bigint not null,
 changed_at timestamptz not null default now(),
 match_changes jsonb not null default '[]'::jsonb
);
alter table public.volleyball_workspace_audit enable row level security;
revoke all on public.volleyball_workspace_audit from public,anon,authenticated;
grant select on public.volleyball_workspace_audit to authenticated;
create policy "admin reads own audit" on public.volleyball_workspace_audit for select to authenticated using (user_id=(select auth.uid()) and exists(select 1 from public.volleyball_site_roles r where r.user_id=(select auth.uid()) and r.role='admin'));
create index volleyball_audit_owner_time on public.volleyball_workspace_audit(user_id,changed_at desc);
create function volleyball_private.capture_workspace_revision() returns trigger language plpgsql security definer set search_path='' as $$
declare changes jsonb;
begin
 if new.payload is not distinct from old.payload then return new; end if;
 insert into public.volleyball_workspace_backups(user_id,backup_day,revision,payload)
 values(old.user_id,(now() at time zone 'UTC')::date,old.revision,old.payload) on conflict(user_id,backup_day) do nothing;
 select coalesce(jsonb_agg(x),'[]'::jsonb) into changes from (
 select coalesce(a.value->>'id',b.value->>'id') as match_id,
 case when a.value is null then 'added' when b.value is null then 'deleted' else 'changed' end as operation,
 jsonb_build_array(a.value->'homeSets',a.value->'awaySets',a.value->'curHome',a.value->'curAway') as previous_score,
 jsonb_build_array(b.value->'homeSets',b.value->'awaySets',b.value->'curHome',b.value->'curAway') as new_score
 from jsonb_array_elements(coalesce(old.payload->'matches','[]'::jsonb)) a
 full join jsonb_array_elements(coalesce(new.payload->'matches','[]'::jsonb)) b on a.value->>'id'=b.value->>'id'
 where a.value is distinct from b.value limit 100
 ) x;
 insert into public.volleyball_workspace_audit(user_id,revision,match_changes) values(new.user_id,new.revision,changes);
 return new;
end; $$;
revoke all on function volleyball_private.capture_workspace_revision() from public,anon,authenticated;
create trigger volleyball_workspace_revision_history before update on public.volleyball_workspaces for each row execute function volleyball_private.capture_workspace_revision();
insert into public.volleyball_workspace_backups(user_id,backup_day,revision,payload)
select user_id,(now() at time zone 'UTC')::date,revision,payload from public.volleyball_workspaces on conflict do nothing;