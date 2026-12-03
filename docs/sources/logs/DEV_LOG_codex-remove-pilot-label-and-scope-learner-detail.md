# DEV_LOG_codex-remove-pilot-label-and-scope-learner-detail

## 2026-11-16 — Remove stale pilot label and scope Trainer learner details

- Removed the Brackenfell pilot copy from the non-admin login screen; replaced it with “STEMLAB · MISSION HQ”. Admin access wording remains unchanged.
- Wrote `LEARNER_DETAIL_PANEL_SCOPE_v1.0.md` with the Trainer roster interaction, detail content, placement and badge actions, accessibility expectations, acceptance criteria, sequencing, and out-of-scope boundaries.
- Checked the current data and authorization shape: roster already reads Grade/Class, progress, and awards; PocketBase currently blocks Trainers from changing Grade/Class. The scope therefore requires a narrowly authorized, school-scoped backend operation and does not weaken collection rules.
- Verification: `npm run build` passed. Source search confirms the obsolete Brackenfell label is absent from `src/main.jsx`; reviewed the scope against the current roster mapping and PocketBase update rules. Signed-in browser QA has not been performed.
- Status: label fix and feature scope are ready for review. The learner panel itself is not implemented in this task. QA has not approved the code change; no merge to `main` is authorized.
