alter table public.volleyball_live_scores add column home_logo text check (home_logo is null or (length(home_logo)<=180000 and home_logo ~ '^data:image/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$')), add column away_logo text check (away_logo is null or (length(away_logo)<=180000 and away_logo ~ '^data:image/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$'));
grant select(home_logo,away_logo) on public.volleyball_live_scores to anon,authenticated;
create function volleyball_private.mfa_satisfied() returns boolean language sql stable security definer set search_path='' as $$
select auth.uid() is not null and (coalesce(auth.jwt()->>'aal','')='aal2' or not exists(select 1 from auth.mfa_factors f where f.user_id=auth.uid() and f.status='verified'))
$$;
revoke all on function volleyball_private.mfa_satisfied() from public,anon,authenticated;
grant execute on function volleyball_private.mfa_satisfied() to authenticated;
create policy "workspace verified mfa when enrolled" on public.volleyball_workspaces as restrictive for all to authenticated using ((select volleyball_private.mfa_satisfied())) with check ((select volleyball_private.mfa_satisfied()));
create policy "backup verified mfa when enrolled" on public.volleyball_workspace_backups as restrictive for select to authenticated using ((select volleyball_private.mfa_satisfied()));
create policy "audit verified mfa when enrolled" on public.volleyball_workspace_audit as restrictive for select to authenticated using ((select volleyball_private.mfa_satisfied()));
create policy "live insert verified mfa" on public.volleyball_live_scores as restrictive for insert to authenticated with check ((select volleyball_private.mfa_satisfied()));
create policy "live update verified mfa" on public.volleyball_live_scores as restrictive for update to authenticated using ((select volleyball_private.mfa_satisfied())) with check ((select volleyball_private.mfa_satisfied()));
create policy "live delete verified mfa" on public.volleyball_live_scores as restrictive for delete to authenticated using ((select volleyball_private.mfa_satisfied()));
create policy "league insert verified mfa" on public.volleyball_public_leagues as restrictive for insert to authenticated with check ((select volleyball_private.mfa_satisfied()));
create policy "league update verified mfa" on public.volleyball_public_leagues as restrictive for update to authenticated using ((select volleyball_private.mfa_satisfied())) with check ((select volleyball_private.mfa_satisfied()));
create policy "league delete verified mfa" on public.volleyball_public_leagues as restrictive for delete to authenticated using ((select volleyball_private.mfa_satisfied()));