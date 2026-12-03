## 2026-11-10 - Trim learner mascot choices to six
What changed: Reduced the learner mascot picker to six illustrated animals and added a PocketBase migration to update the accepted choices and existing records.
Why: This matches the requested six-or-nine choice and keeps every saved mascot valid.
Anything Khanyiso needs to know or confirm: The learner profile now presents a 3-by-2 mascot grid; please confirm that layout and the six choices before merge.

## 2026-11-10 - Prevent audio from restarting after sign out
What changed: Invalidated pending narration callbacks during sign-out so they cannot restart background music after the learner exits.
Why: Keeps audio stopped when leaving the signed-in experience.
Anything Khanyiso needs to know or confirm: No layout changes; please include this behavior in your branch review.

## 2026-11-10 - Add narration and music controls with animal mascots
What changed: Added play/pause and volume controls for music, a separate narration volume control, music pausing while narration speaks, and six generated animal profile pictures saved to PocketBase.
Why: Learners need independent audio controls and an editable personal mascot.
Anything Khanyiso needs to know or confirm: Header audio controls and the learner profile layout changed; PocketBase migrations were added and the local server restarted. Please confirm these features work before merge.
