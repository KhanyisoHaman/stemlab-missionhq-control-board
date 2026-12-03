## 2026-11-11 - Build individual and CSV learner onboarding
What changed: I am adding a Learners area with an individual enrolment form, a downloadable CSV template, full-file validation and preview, and a generated login-details download after a successful import. The template uses learner name, numeric grade, matching class section (such as 1A), and optional mascot.
Why, if not obvious: Requiring the class-section value up front prevents blank or malformed placement from entering the roster.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: Trainers will see generated school-domain emails and four-digit PINs once after creating the accounts. Those credentials should be saved and shared with the intended learners.
## 2026-11-11 - Add school-scoped learner enrolment endpoint
What changed: I am adding a Trainer-only PocketBase route for creating one or many Learner accounts in the Trainer’s school. It will validate the whole batch before saving, assign a school-domain email and numeric PIN, create records transactionally, and log one learner-added action.
Why, if not obvious: A server-side route can generate consistent school accounts and avoid partially importing a CSV with invalid rows.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The route will return generated learner emails and PINs once for the Trainer to save/share. No existing learner accounts are modified by this endpoint.
## 2026-11-11 - Normalize placement as grade sections
What changed: Next, I am replacing the old demo-group label with a grade-section placement such as Grade 1A, Grade 1B or Grade 2A. Filters, award groups, Learner profile details and Trainer assignment controls will all use that same value.
Why, if not obvious: “STEM Starters Demo” is a pilot grouping label, not a classroom, so it cannot support the grade/class filters the Trainer needs.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: Existing demo learners with the legacy placeholder will display as needing class placement until a Trainer assigns a real section; their progress and badges stay unchanged.
## 2026-11-11 - Start Trainer roster and learner import updates
What changed: Started a dedicated branch for cleaning the Learner profile and Trainer roster layouts, normalizing classes as grade sections such as Grade 1A, improving Trainer text contrast and action history, and adding individual plus CSV learner enrolment.
Why, if not obvious: The current roster mixes demo group labels with real class sections and has no safe, repeatable learner onboarding flow.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: This work changes Learner profile placement labels and Trainer roster/enrolment screens. CSV upload will validate all required columns and rows before creating any learners; no learner records will be changed during the initial build.
