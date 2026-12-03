# Email Template Designer Log

## 2026-11-16 — PART4-J-EMAIL-DESIGN-001

- PM assigned the shared Mission HQ email base and J1 forgot-password code only, on `codex/mission-email-base-j1`.
- Created editable base HTML, J1 HTML content, plain-text companion, one-value support configuration, and a browser-ready synthetic design review preview under `email-templates/`.
- Design decisions: STEMLab cream background, navy title block, bold ink outline, orange code panel and cyan secondary guidance, matching the actual Mission HQ palette and sticker-card approach. Used the current STEMLab master wordmark. System-safe type stacks approximate the app's Fredoka/Inter pairing because email clients cannot be relied on to load project fonts.
- Copy includes the code placeholder, 10-minute expiry, single-use rule, and ignore-if-not-requested guidance. Preview code is synthetic (`123456`). No children's names or data are used.
- Brand-guide limitation: no separate STEMLab brand-guidelines PDF was present in this repository. The design follows the actual frontend tokens in `src/styles.css`, logo asset, and the STEMLab brand-voice guidance available in this workspace.
- Verification: targeted source assertions passed for table layout, inline styles, required J1 wording, plain-text parity, synthetic preview code, mobile viewport, logo asset, and absence of em dashes. `git diff --check` and `npm run build` passed. A headless Chrome/Edge screenshot attempt returned exit code 13, so no rendered screenshot is claimed. Mailpit HTML/plain-text, dark-mode behavior, and real email-client checks are pending the Backend Mailpit setup.
- **Design approval required:** base + J1 preview are presented to Khanyiso as a new design. No other template or journey work may begin before approval.
- Next owner: PM to present the design and request Khanyiso's approval.

## 2026-11-16 — CEO DESIGN DIRECTION REVISION

- Khanyiso rejected the initial visual direction and clarified that the email design must match the Mission HQ trainer/admin experience: pale mint surroundings, warm cream panels, navy headings and controls, rounded corners, and restrained soft shadows.
- Reworked the shared base, J1 code panel, and synthetic preview to remove the heavy black outlines, hard-offset shadows, dark navy title banner, and orange code card. The email now uses a pale mint fallback background, a warm cream rounded card, a soft border/lift, and a pale cyan code panel.
- Retained table-based layout and inline styles for email client compatibility. The J1 code remains the visual focus; no unnecessary action button was added to an OTP-only message.
- Verification: `npm run build` and `git diff --check` pass. The browser preview is available at `http://127.0.0.1:5174/email-templates/previews/j1-design-preview.html`, but sandbox socket restrictions prevented a direct HTTP fetch from this process and no rendered screenshot is claimed. Mailpit, dark mode, and real email-client rendering remain unverified.
- **Approval required:** Khanyiso must review and approve the revised base + J1 design before remaining email templates or journeys begin.

## 2026-11-16 — CEO DESIGN APPROVAL

- Khanyiso approved the corrected Mission HQ visual direction for the shared base and J1 password-code email.
- Approval covers the design only. It does not approve the remaining J2–J11 templates or any email journey.
- Next assignment: integrate the approved base/J1 into the local Mailpit review candidate and verify the rendered email using synthetic content. Keep PocketBase SMTP pointed to loopback only; leave production settings untouched.

## 2026-11-16 — EMAIL-TEMPLATE-DESIGNER-SETUP

- PM setup assignment: add the Email Template Designer persona prompt and its role log, and register the persona in the workflow documentation.
- Scope: workflow and persona setup only. No email templates, Mailpit configuration, application code, or email journeys are part of this setup task.
- Communication test `COMMS-EMAIL-DESIGNER-001`: passed as a synthetic routing/acknowledgement check on 2026-11-16. No template design or product behavior was tested. Do not begin real template work until the PM assigns it.
- Approval gate: Khanyiso must approve the shared base layout and first email as a design change before remaining templates or email journeys are built.
- Next owner: PM. The communication test is complete; wait for a separate design assignment. The first approved work will be limited to the shared base layout and J1, with Khanyiso's design approval required before any other email template or journey work.

## 2026-11-16 — PART4-J-EMAIL-TEMPLATE-SUITE

- PM assigned the remaining J2–J11 design files on `codex/part4-email-template-suite`, using the CEO-approved base/J1 direction. Scope excludes application changes, PocketBase wiring, email journeys, SMTP configuration, and delivery claims.
- Added HTML fragments and plain-text companions for J2 invitation, J3 reset-password confirmation, J4 profile-password confirmation, J5 old-address notification, J6 new-address notification, J7 Super Admin sign-in code, J8 Admin password reset, J9 account paused, J10 account reactivated, and J11 school deletion scheduled.
- J2/J8 share a navy rounded table-button CTA, restrained shadow, and visible plain-link fallback. Single-use link and 72-hour expiry copy appears in both. J1/J7 code copy carries 10-minute expiry and one-use rules. No learner or child data is included.
- Support contact is consistently rendered as `{{support_email}}`; the authoritative address remains only in `email-templates/config.json`. README index records subjects, preheaders, per-template variables, escaping/URL rules, and preview/rendering constraints.
- Assumption for PM review: J11 tells the Super Admin to open Mission HQ Admin and choose Restore before the permanent-removal date. Confirm that this is the approved product recovery path before integration.
- Focused source assertions passed for J1–J11 HTML/text pairs, table and inline-style presence, no em/en dashes in user-facing message files, support-email single source, README index coverage, J2/J8 CTA consistency, J7 six-digit/one-use/10-minute/unexpected-request wording, and J11 restore instruction. PM confirmed `git diff --check` is passing. The application build was not run because this isolated template-only worktree has no `node_modules`; PM will verify the app build from the existing dependency checkout.
- This assignment does not claim Mailpit, real-client, or SMTP verification; Integration/QA should render synthetic J1–J11 messages in Mailpit when the backend Mailpit work is available.
- Next owner: PM for wording and variable review, then Integration/QA per workflow.
