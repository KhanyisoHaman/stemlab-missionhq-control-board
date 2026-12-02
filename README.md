# STEMLab Mission HQ Control Board

A local, read-only Kanban view of Mission HQ's shared workflow logs.

## What it shows

- Task cards grouped only when the logs share an explicit task ID.
- Kanban lanes based on clear Status labels. Unclear labels stay in Needs sorting.
- Expandable cards with source notes and any checklist subtasks explicitly recorded in the logs.
- Search, role filters, source links, and file freshness timestamps.
- STEMLab logo and Mission HQ colors, with a layout that adjusts from desktop to phone width.

The original Markdown files are read only. The generated board is saved under %LOCALAPPDATA%\STEMLab\MissionHQControlBoard\index.html; no server or port is started.

## Start

Open PowerShell in this folder and run:
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\local-control-board\Start-Control-Board.ps1 -MissionHQRoot "C:\path\to\Mission_HQ_Prototype"

MissionHQRoot should point to a local Mission HQ checkout. The board reads only:

- workflow/logs/PM_LOG.md
- workflow/logs/FRONTEND_DEV_LOG.md
- workflow/logs/BACKEND_DEV_LOG.md
- workflow/logs/INTEGRATION_LOG.md
- workflow/logs/QA_LOG.md

Run the command again to refresh the board from the latest local log files.