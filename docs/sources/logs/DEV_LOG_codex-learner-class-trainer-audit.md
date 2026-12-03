## 2026-11-11 - Apply local PocketBase learner and class rules
What changed: Restarted the project’s local PocketBase service so its startup migration can apply the Learner profile field restrictions and class-placement event type.
Why, if not obvious: The UI changes alone do not enforce access boundaries; PocketBase must load the updated rule before learners and Trainers test the new workflow.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: PocketBase may briefly disconnect during restart. Refresh Mission HQ if the current Trainer session reports a connection error.
## 2026-11-11 - Polish new roster and activity layouts
What changed: I am adding the responsive presentation for grade/class filters, inline placement edits, the recent-activity timeline, and the artwork covers. The toast will use a compact navy status panel with a subtle shadow instead of a thick black border and hard offset.
Why, if not obvious: The new controls need clear hierarchy at desktop and mobile sizes, and feedback should remain visible without using the rejected chunky style.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: Trainer roster rows and programme cards will gain visual detail; the status message appearance changes across the website.
## 2026-11-11 - Add programme artwork and soften action feedback
What changed: Added image covers to the Term 1 banner, each session tile, and locked term cards using the existing campus illustrations. Replaced the heavy black-outlined toast with a restrained, accessible status message and styled Trainer filters, placement controls, and recent activity to match the current interface.
Why, if not obvious: The programme browser needs visual anchors per term and session, while status messages should not resemble the heavy controls Khanyiso rejected.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: This adds artwork treatment to programme cards and adjusts the toast and Trainer roster layout; Learner missions and locked term status remain as before.
## 2026-11-11 - Lock learner placement fields and add Trainer class controls
What changed: Added a PocketBase migration restricting learner self-edits to display name and mascot, plus a Trainer-scoped class-change event. The frontend now hides grade/class editing from learners, supports Trainer placement edits and grade/class filters, groups badge recipients by class, and shows recent activity.
Why, if not obvious: Access rules must enforce profile ownership at the API boundary, while the Trainer dashboard needs a consistent grade/class key for roster filtering and awards.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: Learner profile will display grade and class as managed details. Trainer roster gains placement controls and filters, a read-only activity list, and the programme browser gains artwork covers. No curriculum sessions or demo account data are being reseeded.
## 2026-11-11 - Start learner class and Trainer workflow improvements
What changed: Started a dedicated branch for learner-owned profile fields, teacher-controlled grade/class placement, Trainer grade/class filtering, class badge awards, recent Trainer change history, and session/term artwork tiles. Includes the requested sitewide clean button/toast direction and stronger roster text contrast.
Why, if not obvious: These changes make class grouping an explicit part of learner progress and give Trainers a visible, auditable workflow.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: This work changes Learner profile fields, Trainer roster/dashboard controls, award controls, and programme cards. It will not reseed schools/people or unlock future term content from the separate Part 3 scope.
## 2026-11-11 - Enforce learner profile ownership and class placement
What changed: Next, I am tightening PocketBase learner update permissions so learners can change only their display name and mascot, while their Trainer manages grade and class placement. The Trainer workflow will use the resulting grade/class fields consistently for filtering and class awards.
Why, if not obvious: Hiding fields in the interface alone would still let a learner alter class placement through the API.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The learner profile screen will show grade and class as Trainer-managed details; Trainer roster controls will gain grade/class filters and placement editing. No demo accounts or school data will be reseeded.
