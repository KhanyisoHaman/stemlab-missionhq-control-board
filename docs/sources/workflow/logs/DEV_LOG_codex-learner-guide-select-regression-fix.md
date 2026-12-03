# Development log — Learner sign-in guide field regression

- **Date:** 2026-11-26
- **Branch:** `codex/step0-reconcile-roster-import`
- **Cause:** The QA-reviewed Section A change that removed the Learner sign-in guide selector was on a separate branch and had not reached the checkout serving `127.0.0.1:5173`. That checkout still contained the old selector.
- **Fix:** Removed only the guide selector from the Learner sign-in form in `src/main.jsx`. Kept the profile mascot picker and existing avatar behavior unchanged.
- **Scope:** One Learner sign-in field. No other dirty files or pre-existing work changed.
- **Verification:** Checked the live Learner sign-in at `http://localhost:5173/` in Chrome. The page shows School, Learner name and Learner PIN, with no guide selector. The profile mascot picker remains in the signed-in profile flow. No database or account changes.
