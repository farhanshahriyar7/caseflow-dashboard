# Case Desk sign-in and role access

## What to build
- Make `/` the Bangla-first email/password sign-in screen; add password recovery and keep public account creation disabled.
- Move the existing Doctor/Admin role-preview screen to `/demo` without presenting demo data as real activity or access.
- Protect the workspace behind Cloud Auth and route signed-in Doctors and Admins to role-specific dashboard entry points.
- Save each person's practitioner profile in an owner-only profile record; keep Doctor/Admin roles in a separate protected role table.
- Assign the two previously specified email accounts their fixed roles server-side; do not place passwords in app code or database setup.

## Technical details
- Use the generated Cloud Auth client and managed protected-route layout; validate role membership through RLS-protected role rows.
- Use a signup trigger for profile creation and the fixed email-to-role mapping; disable public signup, leaving account creation to the project owner.
- Preserve the existing case workspace state/provider for signed-in navigation; keep demo role switching independent and local.
- Add focused tests for role-based routing and public demo access; run the affected tests and verify the sign-in and demo screens.
