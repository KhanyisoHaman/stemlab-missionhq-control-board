## 2026-11-11 - Make the local reseed repeatable
Generate a local-only Admin credential, run scoped reset/seed/export commands from the repository root, validate the account rows and ensure this project’s PocketBase process is healthy afterward.
Why, if not obvious: The demo needs a reproducible way to reseed without leaving the app unavailable or committing secrets.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The script briefly restarts this project’s PocketBase. Admin credentials stay in ignored local files and the login CSV is not committed.




## 2026-11-11 - Match the current locked-term curriculum shape
Adjust the seed preflight to require four terms, nine available Term 1 sessions and locked Terms 2–4 while allowing their existing planned session content to remain in the curriculum JSON.
Why, if not obvious: The current year curriculum already contains locked future-term sessions, and dummy progress should seed only against Term 1 without rejecting valid locked content.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: This changes only the seed validation rule; curriculum content and learner-facing screens remain unchanged.



## 2026-11-11 - Remove school-specific login examples
Update the learner school selector and Admin school example to use the seeded fictional schools.
Why, if not obvious: Part 3 must remove school-specific pilot references so the demo can be shown to multiple schools.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The login options will show Resolute Primary, Horizon Grove Primary and Cedar Ridge Preparatory; visual styling is unchanged.



## 2026-11-11 - Validate the generated Admin test login
Add the seeded Admin account to the four-column login export and validate its password plus every school, Trainer, Learner PIN and Grade/section assignment before replacing the export file.
Why, if not obvious: QA needs a working Admin test account and the CSV must reflect the actual seeded data.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The Admin password is generated locally and stored with the ignored login export; it is not committed to Git.





## 2026-11-11 - Add a scoped demo reseed and seed safeguards
Add a reset command that removes only the previous demo schools and their dependent records, then seed safeguards that prevent duplicate demo schools while preserving unrelated school data.
Why, if not obvious: The reseed must clear the QA badge while preserving unrelated schools and the existing personal Admin account.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The seed script will restart PocketBase temporarily and replace the known demo-school records and progress; it preserves the pre-existing personal Admin account.





## 2026-11-11 - Expand fictional Foundation Phase seed definitions
Replace the Brackenfell-era three-school Grade 1 seed with three fictional `.education` schools and 30 full-name Learners each across Grades 1, 2 and 3, assigned to matching A/B/C class sections and varied Term 1 progress.
Why, if not obvious: The demo needs realistic Grade 1–3 analytics and class values compatible with the Trainer audit workflow.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: Seeded names, schools, domains and class groups change; reseeding will clear the old seeded QA badge/progress for these demo schools.





## 2026-11-11 - Start Part 3 Foundation Phase demo data
Expand the fictional school, Trainer and Learner seed set for Grades 1–3, align class sections to Grade 1A/1B style, add progress variety and a seeded Admin login export, and remove Brackenfell pilot branding from the demo experience.
Why, if not obvious: Part 3 needs a believable Foundation Phase demo with useful cross-school analytics and test access.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: This changes seeded demo accounts, their progress, fictional school names/domains, the login export, and the login school selector labels; the agreed front-end visual system is unchanged.
