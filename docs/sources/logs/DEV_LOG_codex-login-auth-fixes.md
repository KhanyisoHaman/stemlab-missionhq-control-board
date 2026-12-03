## 2026-11-11 - Fix the three role sign-in paths
What changed: Removed the unsupported `created` sort from progress reads and made the PocketBase password-auth callback self-contained so it no longer fails when invoked for Trainer or Admin sign-in.
Why: These runtime errors stopped valid accounts from reaching their dashboards.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: Learner and Trainer reached their real dashboards in the app; Khanyiso confirmed Admin sign-in and I verified the Administrator dashboard rendered. Its overview currently shows an error and zero totals; I have not investigated or changed that screen because it is outside Step 1. No visual changes were made.

## 2026-11-11 - Diagnose and correct Learner, Trainer and Admin sign-in
What changed: Traced the three login failures to the Learner progress helper sorting base collections by a missing `created` field and the Trainer/Admin auth hook referencing top-level constants and a helper that are unavailable when PocketBase invokes the callback.
Why: Step 1 requires all three roles to reach their real dashboards before QA resumes.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: No visual changes are planned. I will stop for confirmation once each role reaches its dashboard.
