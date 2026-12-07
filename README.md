# STEMLab Mission HQ Control Board

A read-only, searchable board for current STEMLab work and dated log history. Current task status comes from the shared Team Board. Mission HQ role logs and monthly Team logs are dated history unless the current Board identifies the item as live.

## What it shows

- The main board shows six status lanes: To do, In progress, Review, Waiting, Done and Blocked. “Needs sorting” items are kept on Backlog instead of crowding the active board.
- The Backlog page contains items needing status sorting and dated History records; old notes never replace a current status.
- Dated history from all Markdown files in Mission HQ `logs/` and `workflow/logs/`, and the monthly STEMLab Team logs.
- Category colours, task search, role and category filters, and assignee/session filters.
- Task and subtask detail modals, source notes, source links and file timestamps.
- Completion percentages only when a source records one. The board does not infer progress.
- A responsive layout, PWA install support, offline fallback and a refresh control.

## Read-only sources

The generator reads, but does not edit:

- Every `*.md` file under Mission HQ `logs/` and `workflow/logs/`.
- Every monthly `*.md` file under `00_AI System/Team/Log/`.
- `00_AI System/Team/BOARD.md` (required via `TeamBoardPath` for every snapshot).

The current Board determines current status. Entries without an explicit current status appear in History. Email addresses, ClickUp references, phone numbers, 13-digit identity numbers and labelled secrets/codes are redacted. Personal enquiry rows are omitted.

## Local preview

Run in PowerShell:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\local-control-board\Start-Control-Board.ps1 -MissionHQRoot "C:\path\to\Mission_HQ_Prototype" -TeamBoardPath "C:\path\to\STEMLab\00_AI System\Team\BOARD.md" -TeamLogDirectory "C:\path\to\STEMLab\00_AI System\Team\Log"

The generator creates `%LOCALAPPDATA%\STEMLab\MissionHQControlBoard\index.html`, `backlog.html` and `history.html`; the main board links to the full backlog page. It copies the PWA manifest, service worker and app assets beside them. It starts no network listener and uses no Mission HQ service port. A `file://` preview cannot install a PWA; install support is available from the HTTPS GitHub Pages URL.

## Install the board

Open the public Pages URL in Chrome or Edge and use **Install app** when it appears in the board. On iPhone, open the Pages URL in Safari and choose **Share > Add to Home Screen**. The **Refresh board** control checks for a newer hosted board and reloads it. The service worker keeps the last opened board available offline.

## Public GitHub Pages

The public site publishes `docs/index.html` and `docs/backlog.html` from branch `codex/alpha-local-control-board`. Dated History records appear in the Backlog page.

https://khanyisohaman.github.io/stemlab-missionhq-control-board/

Generate a local Pages candidate with:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\local-control-board\Start-Control-Board.ps1 -MissionHQRoot "C:\path\to\Mission_HQ_Prototype" -TeamBoardPath "C:\path\to\STEMLab\00_AI System\Team\BOARD.md" -TeamLogDirectory "C:\path\to\STEMLab\00_AI System\Team\Log" -ForPages -NoOpen

Pages generation writes `docs/index.html`, `docs/backlog.html`, `docs/history.html`, `docs/work-items.md` and `docs/work-log.md`. Review the generated output before the first release. Four local weekday automations check at 10:00, 12:00, 15:00 and 16:30 SAST. After the initial PWA release is present on the remote branch, they publish only changed generated board snapshots. They stop when the worktree has unrelated changes, a privacy scan fails or the remote is unavailable.

The source repositories remain private. The public board contains the redacted data snapshots needed to show tasks and dated history; original source links require access to the source repositories.
