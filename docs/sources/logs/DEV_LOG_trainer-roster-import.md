## 2026-11-11 - Small-screen roster spacing
Keep progress statistics aligned with learner details at phone and tablet widths, and darken secondary Trainer panel copy for consistent readability.
Why: The roster should stay orderly when the placement editor wraps on narrower screens.
Anything Khanyiso needs to know or confirm: No new screens are added in this adjustment.
## 2026-11-11 - Profile and Trainer layout refinement
Tidy the Learner placement card, align the Trainer roster and placement controls, darken supporting text, remove the Trainer header rule, and make enrollment forms and credential tables adapt to smaller screens.
Why: The supplied screenshots showed the profile placement split awkwardly, controls crowding roster rows, faint labels and a stray line at the top.
Anything Khanyiso needs to know or confirm: The Learner profile and Trainer dashboard/roster/enrollment layouts are affected; please review this branch before merging.
## 2026-11-11 - Learner placement and enrollment interface
Show grade plus section (for example, Grade 1A) beneath Learner names, present actual Trainer actions without login events, and provide single-entry and validated CSV learner onboarding with a downloadable template and one-time credentials export.
Why: Schools organize learners by grade sections and Trainers need a guided, complete enrollment workflow.
Anything Khanyiso needs to know or confirm: CSV requires learner name, numeric grade, and a matching class section; mascot defaults to Fox when omitted.
## 2026-11-11 - Learner enrollment persistence
Add a Trainer-only PocketBase route that validates and creates individual or CSV-submitted learners in the Trainer’s school, assigns matching grade sections, generates school-domain accounts and records the enrollment action.
Why: Learner additions need to be secure, persistent and attributable in Trainer history.
Anything Khanyiso needs to know or confirm: The new `learners_added` event type requires PocketBase to restart so the migration and route load.
## 2026-11-11 - CSV download and activity polish
Clarify Trainer action labels and class sections, and correct the learner credential CSV download expression flagged during the build.
Why: Trainers need readable class names and a usable one-time credential export for newly enrolled learners.
Anything Khanyiso needs to know or confirm: Login events remain stored for analytics but are excluded from the Trainer recent-changes panel.
## 2026-11-11 - Profile and Trainer screen polish
Show the learner’s class under their name, improve roster spacing and readable secondary text, remove the Trainer header rule, and make the recent activity list describe learner actions only.
Why: The screenshots showed cramped placement controls, low contrast and an unwanted top rule.
Anything Khanyiso needs to know or confirm: This updates Learner profile header and Trainer dashboard/roster styling; please review before merging.
## 2026-11-11 - Trainer roster and learner intake
Correct Trainer activity, class-section assignment, roster readability, and validated individual or CSV learner enrollment.
Why: Trainers need real class sections such as Grade 1A and a safe way to add complete learner records.
Anything Khanyiso needs to know or confirm: These changes adjust Learner profile and Trainer roster/enrollment layouts; please review the result before merging.