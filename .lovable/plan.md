# Demo Doctor/Admin dashboards

## What to build
- Add a role preview switcher to the homepage, defaulting to the Doctor dashboard.
- Keep the existing Doctor overview and provide an Admin preview with workspace totals, practitioner assignments, and clearly labeled sample activity/access.
- Keep the switcher demo-only: no sign-in, permissions, backend, or saved role state.
- Keep the screens Bangla-first with the existing English option and visual style.
- Add focused checks for the Doctor/Admin dashboard selection and verify the preview and diagnostics.

## Technical details
- Keep the selector state local to the homepage; do not change route access or shared workspace persistence.
- Use existing Button controls, semantic tokens, and translation helper; no new dependencies or routes.
