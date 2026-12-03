## 2026-11-10 - Persist learner progress and trainer badge awards in PocketBase
What changed: Learner sessions now save to `term_progress`, curriculum unlocks to `robot_unlocks`, and Trainer badge awards to `badge_awards`; the Learner and Trainer views now read their scoped PocketBase records. Robot appearance selection remains a local preference because the existing schema stores unlocks but has no selected-part field.
Why: Mission completion, earned badges and robot-part unlocks should survive reloads and be shared with the Trainer dashboard.
Anything Khanyiso needs to know or confirm: No layout, styling or animation changed. This completes Step 1 only; please review the branch and confirm before I begin Step 2.

## 2026-11-10 - Add authenticated PocketBase session completion
What changed: Added a Learner-authenticated route that validates Term 1 sessions in order, saves completion and robot-part unlock records, and logs the completion event. Existing collection write rules remain Trainer-only.
Why: Learners need persistent mission progress without granting their account broad write access to progress collections.
Anything Khanyiso needs to know or confirm: Backend behavior only; no visual changes. The route still needs client wiring and a build check before Step 1 is complete.

## 2026-11-10 - Start PocketBase learner-state persistence work
What changed: Created an isolated branch for connecting learner progress, badge awards and robot-part unlocks to the existing PocketBase collections.
Why: This is the first step in replacing browser-only storage for learner state.
Anything Khanyiso needs to know or confirm: The scope is data persistence only; no screen layout, styling or animation changes are planned. Step 1 requires your confirmation before I continue to Step 2.
