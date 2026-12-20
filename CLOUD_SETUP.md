# Volleyball cloud setup
The Supabase project is in the Seoul region (ap-northeast-2). The migration in `supabase/migrations/` creates one private JSONB workspace per authenticated user. The browser uses the public publishable key; no secret key is committed.

## Auth configuration
In [Supabase URL Configuration](https://supabase.com/dashboard/project/cellqyzxuwmvvbmfmlog/auth/url-configuration), set Site URL to https://osgooosgooo45-star.github.io/sorry.html/index.html and add exactly that URL to Redirect URLs. Keep email verification enabled. The default email sender may only deliver to project team addresses; configure SMTP before opening registration to the public.

## Use
Open **Онлайн бүртгэл / Sync** in the sidebar, sign in or register, then choose to open your online workspace. On first use, explicitly choose whether to copy device data (including photos) or start empty. The device's original local workspace is retained. Subsequent edits are automatically queued for upload. On other devices, sign in to the same account and open or refresh the online workspace. On a conflicting revision, uploads stop; download the unsynced JSON backup rather than overwriting remote data.

Keep backups. Do not enter private information or identifiable player photos without permission. This is a private per-account snapshot system, not shared team access or realtime multi-user editing. Browser storage can be cleared and is not a substitute for secure cloud backups. Use sign-out on shared devices; locally cached workspace data remains in the browser.

## Verification
JavaScript syntax checked; simulated tests cover revision guards, cloud save success/failure, and conflicts. RLS enabled and anon table access revoked; Supabase security advisor returned no findings. Real email confirmation, multi-device browser synchronization, and iPhone/PWA use still need a manual end-to-end test.
