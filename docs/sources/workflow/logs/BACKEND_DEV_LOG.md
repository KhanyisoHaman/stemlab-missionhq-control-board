# Backend Developer Log

## 2026-11-16 — TRAINER-LEARNER-DETAIL-001 backend handoff

- Implemented `POST /api/stemlab/trainer/learner-placement`: active authenticated Trainer only; learner must be in the Trainer’s own school; Grade 1–3 and matching class (`1A`–`3Z`) validated; only `grade` and `class_group` are changed. Same-value updates are idempotent and produce no audit event.
- Response contract: `{ learner: { id, display_name, grade, class_group }, changed }`.
- Implemented `POST /api/stemlab/trainer/award-badge`: active same-school Trainer only; badge ID must exist in curriculum; response `{ award: { id, learner, badge_id, awarded_at }, already_awarded }`. Repeated requests return the existing award and do not create another event.
- PocketBase direct `badge_awards` collection creation is now disabled for clients; Trainer award writes go through the scoped route. Migration adds a unique `(learner, badge_id)` index after a duplicate-count preflight and adds the placement audit event type. If duplicates exist, migration fails with a message and does not delete or rewrite awards.
- Before migration: read-only aggregate found 0 duplicate learner/badge pairs and 0 excess records in the local database. Migration applied successfully to a temporary copy; active user database was not mutated.
- Changed files: `pb_hooks/trainer_tools.pb.js`, `pb_migrations/1794324006_trainer_learner_detail_rules.js`, `workflow/logs/BACKEND_DEV_LOG.md`, and `DEV_LOG_codex-trainer-learner-detail-panel.md`.
- Verification commands: `node --check pb_hooks/trainer_tools.pb.js`; `node --check pb_migrations/1794324006_trainer_learner_detail_rules.js`; `pocketbase.exe migrate up --dir <temporary-copy> --hooksDir <project>/pb_hooks --migrationsDir <project>/pb_migrations` (applied migration 1794324006 successfully).
- Functional check environment: isolated PocketBase at `http://127.0.0.1:8091`, backed by a temporary copy of `pb_data` and the migrated project hooks; the active service/data at port 8090 was not touched. PowerShell `Invoke-RestMethod` assertions passed: placement update 200/changed, mismatched placement 400, cross-school learner 404, first award 201, repeat award 200/same award ID/`already_awarded=true`, direct badge collection create 403. Test fixtures/account actions were confined to the temporary copy; credentials and learner data were not printed or logged.
- Next owner: Frontend Developer to integrate both endpoint contracts; then Integration Lead.

## 2026-11-13 - COMMS-SETUP-002
Received and acknowledged the PM's no-code routing test, confirmed PocketBase/backend scope and this persona's log path, then acknowledged PM's receipt. No application files changed.

Append dated task summaries and handoffs here. Record task ID, branch/commits, API/data/security changes, migration or setup details, verification evidence, limitations, and next owner. Keep detailed code history in `DEV_LOG_<branch-name>.md`.

## 2026-11-16 — MAILPIT-J1-LOCAL-001 local SMTP capture

- Installed official Mailpit v1.33.1 Windows amd64 release under the candidate checkout at `tools/mailpit.exe` (untracked local tool; not committed). The downloaded official release archive SHA-256 matched GitHub release metadata: `0bcf8f1e7c21005b30c206064ff2f37dac602ef66774e558379d326f5673d652`. Extracted binary SHA-256: `0E3184AAA2AC102F016C1872FB79A77A15B310FC4A22EEC48C5DDC48D8CEA461`.
- Mailpit runs as PID 31276, explicitly bound to loopback only: UI `127.0.0.1:8025`, SMTP `127.0.0.1:1025`. Listener inspection confirmed both addresses and owning PID; HTTP UI returned 200.
- Sent one synthetic J1-style password-reset OTP email using test-only identities (`mission-hq-test@example.test` to `qa-mailpit@example.test`) and fixed test code `123456`; no real learner data was used. Mailpit API reports exactly one inbox message: ID `6TYzkX1aawZjnA9NdRsorJ`, subject `Mission HQ password reset code`, created `2026-11-16 15:07:39 +02:00`. Detail endpoint confirmed the OTP, recipient, 10-minute expiry copy, and one-time-use copy.
- No PocketBase instance, active `pb_data`, production SMTP configuration, or application configuration was changed. No commit created. The sandbox initially denied local socket access; verification succeeded in the approved elevated read-only loopback check.
- Next owner: Project Manager for receipt and workflow logging.

## 2026-11-16 — PART4-J-EMAIL-QA-003 / MAILPIT-J1-MIME-002

- Priority QA fix for the local synthetic test assembly only. The earlier capture (`6TYzkX1aawZjnA9NdRsorJ`) had an empty parsed HTML field and markup in parsed text, so it did not prove the approved email's MIME layout.
- Re-rendered the approved base, J1 HTML fragment, and J1 text template from `codex/part4-email-approval-candidate`; substituted the shared support value from `email-templates/config.json` (`khanyiso@stemlab.co.za`). Used synthetic destination `qa-mailpit@example.test` and test OTP `654321`.
- Sent explicit RFC 5322 `multipart/alternative` MIME through Mailpit SMTP on loopback. New Mailpit capture/queue ID: `2tMiDdXcagKHU1gJybtfxw`; subject `Mission HQ password reset code — MIME verification`.
- API detail verification passed: `HTML` contains the HTML document and OTP; `Text` contains the OTP and contains no raw HTML tags; shared support address appears in both parts; 10-minute expiry, one-time-use, and “ignore this email” safety copy appear in both parts.
- Inbox total is 2 because the earlier QA-rejected synthetic capture remains alongside the new passing capture. No real learner data was used. No approved source templates were edited. No PocketBase instance, active `pb_data`, or production SMTP settings were accessed or changed.
- Next owner: QA to verify the new capture and close/reopen the issue as appropriate; then Project Manager.
