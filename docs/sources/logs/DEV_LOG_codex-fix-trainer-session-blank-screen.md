## 2026-11-13 - Stop Trainer session pages from crashing
What changed: Defined previous and next sessions from the selected session position, with safe disabled states at the first and last sessions.
Why: Opening any Trainer session detail page could throw a render-time error because pagination referenced undefined values, leaving the screen blank.
Anything Khanyiso needs to know or confirm: This is a functional fix; it does not change the page layout or styling.