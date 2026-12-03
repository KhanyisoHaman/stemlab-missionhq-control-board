## 2026-11-12 - Verify and resolve the blank localhost page
Read the open Chrome console, identified the CSP-blocked Vite React Fast Refresh preamble, pinned its reported SHA-256 in the local dev-server policy, and reloaded the app. The Learner sign-in screen rendered, PocketBase showed connected, and the console had no application errors; the production build also passed.
Why, if not obvious: The previous CSP change prevented React from mounting, leaving the page entirely white.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The development CSP allows only the exact preamble hash Chrome reported; the preview policy remains strict. No visual changes were made.

## 2026-11-12 - Allow the pinned React refresh preamble in dev
Added Chrome's exact SHA-256 for Vite's inline React Fast Refresh preamble to the development-server CSP only; the preview/production CSP stays unchanged. Vite will reload the config and the page can be refreshed to verify React mounts.
Why, if not obvious: The console identified this policy violation as the cause of the white screen.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: No visual changes; this only restores local development rendering.

## 2026-11-12 - Restore local Vite React refresh under CSP
Diagnose and fix the blank localhost page: the Vite React refresh preamble is blocked by the local dev-server Content Security Policy, preventing React from mounting. Keep the production-preview policy strict and verify the page renders after the dev server reloads.
Why, if not obvious: Khanyiso reported a white page after the CSP hardening change.
Anything Khanyiso needs to know or confirm, including if this touches how anything looks or is laid out: The local Vite development policy will allow only the exact inline React refresh preamble hash reported by Chrome; production preview remains restricted. No visual redesign is intended.
