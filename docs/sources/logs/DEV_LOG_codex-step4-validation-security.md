## 2026-11-11 - Use PocketBase v0.41 auth hook for login throttling
What changed: Replaced the unavailable pre-auth hook with the supported password-auth request hook. It records Trainer/Admin attempts before credential validation, rejects the sixth attempt within ten minutes, and clears the shared IP counter after a successful login.
Why: The first server startup surfaced a hook API mismatch in the installed PocketBase version; this implementation follows the hooks present in v0.41.1 and matches the Learner PIN limit.
Anything Khanyiso needs to know or confirm: The earlier custom hook failed to load and has been replaced. PocketBase restarted successfully and loaded this corrected version without an auth hook error. Full end-to-end QA remains scheduled for Step 6.
## 2026-11-11 - Add validation, 404 and auth/session protections
What changed: Added client-side sign-in validation, generic authentication errors, a 404 page using the current login panel style, a shared five-attempt/ten-minute throttle for failed Trainer/Admin password sign-ins, and automatic sign-out when the PocketBase token expires or is rejected.
Why: Covers the Step 4 validation, 404, login rate-limit and session-expiry requirements while preserving existing Learner, Trainer and Admin layouts.
Anything Khanyiso needs to know or confirm: The hook uses the same local SQLite counter as Learner PIN throttling and does not store credentials. The frontend build passes and PocketBase loads the auth hook; full end-to-end QA remains for Step 6.
## 2026-11-11 - Begin Step 4 hardening
What changed: Started the validation/error, 404, login throttling and session-expiry work on this branch. The visible validation and 404 treatment has been approved to reuse current styles without changing existing screen layouts or animations.
Why: This is the next numbered item in Continuation Brief v1.1 after Admin frontend work.
Anything Khanyiso needs to know or confirm: Implementation is in progress. Learner PIN protection remains in place while Trainer/Admin protections are added.
## 2026-11-11 - Start Step 4 validation and security work
What changed: Opened a dedicated branch from the Admin frontend for validation and error handling, the 404 page, Trainer/Admin login rate limiting, and session expiry.
Why: Continuation Brief v1.1 separates Step 4 hardening from the Admin dashboard work in Step 3.
Anything Khanyiso needs to know or confirm: Visible validation messages and the 404 page are approved for the existing visual style, with no changes to Learner, Trainer or Admin layouts or animations. Further work is pending implementation.

