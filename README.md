# STEMLab Mission HQ Control Board

A read-only Kanban view of five allowlisted Mission HQ workflow logs. The local board never starts a server or changes the Mission HQ source files.

## What it shows

- Task cards grouped only when the logs share an explicit task ID.
- Kanban lanes based only on clear Status labels. Unclear labels stay in Needs sorting.
- Expandable cards with comments, source notes, and checklist subtasks recorded in the logs.
- Search, role filters, source links, and file freshness timestamps.
- STEMLab branding and a responsive layout for desktop and phone widths.

The source files are always read only:

- workflow/logs/PM_LOG.md
- workflow/logs/FRONTEND_DEV_LOG.md
- workflow/logs/BACKEND_DEV_LOG.md
- workflow/logs/INTEGRATION_LOG.md
- workflow/logs/QA_LOG.md

## Open a local copy

Run in PowerShell:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\local-control-board\Start-Control-Board.ps1 -MissionHQRoot "C:\path\to\Mission_HQ_Prototype"

The generated file opens from %LOCALAPPDATA%\STEMLab\MissionHQControlBoard\index.html. No network listener or Mission HQ port is used.

## Refresh the public GitHub Pages board

The public site publishes docs\index.html from the codex/alpha-local-control-board branch:

https://khanyisohaman.github.io/stemlab-missionhq-control-board/

To regenerate the page from the current local Mission HQ checkout and publish an update:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\local-control-board\Start-Control-Board.ps1 -MissionHQRoot "C:\path\to\Mission_HQ_Prototype" -ForPages -NoOpen
    git add .\docs\index.html
    git commit -m "Refresh Mission HQ board"
    git push origin codex/alpha-local-control-board

The public page contains the task titles and notes found in the five allowlisted logs. It links back to the corresponding source files in Mission HQ. The Mission HQ repository remains private, so visitors without access to that repository cannot open those source links.