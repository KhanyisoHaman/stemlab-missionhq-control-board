param(
    [switch]$NoOpen,
    [string]$OutputPath,
    [string]$MissionHQRoot,
    [string]$TeamBoardPath,
    [string]$TeamLogDirectory,
    [switch]$ForPages
)

$ErrorActionPreference = 'Stop'
if (-not $TeamBoardPath) { throw 'TeamBoardPath is required for every control-board snapshot.' }

$boardRepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$repoRoot = $null
if ($MissionHQRoot) {
    $repoRoot = (Resolve-Path -LiteralPath $MissionHQRoot).Path
} elseif (Test-Path -LiteralPath (Join-Path $boardRepoRoot 'workflow\logs\PM_LOG.md')) {
    $repoRoot = $boardRepoRoot
} elseif ($env:STEMLAB_MISSION_HQ_ROOT -and (Test-Path -LiteralPath (Join-Path $env:STEMLAB_MISSION_HQ_ROOT 'workflow\logs\PM_LOG.md'))) {
    $repoRoot = (Resolve-Path -LiteralPath $env:STEMLAB_MISSION_HQ_ROOT).Path
} elseif (Test-Path -LiteralPath 'C:\STEMLab Codex\Mission_HQ_Prototype\workflow\logs\PM_LOG.md') {
    $repoRoot = 'C:\STEMLab Codex\Mission_HQ_Prototype'
} else {
    throw 'Mission HQ source folder not found. Pass -MissionHQRoot with the local Mission HQ checkout path.'
}
$sources = [System.Collections.Generic.List[object]]::new()
foreach ($relativeFolder in @('workflow/logs', 'logs')) {
    $sourceDirectory = Join-Path $repoRoot $relativeFolder
    if (-not (Test-Path -LiteralPath $sourceDirectory -PathType Container)) { continue }
    foreach ($sourceFile in @(Get-ChildItem -LiteralPath $sourceDirectory -File -Filter '*.md' | Sort-Object Name)) {
        $role = switch -Regex ($sourceFile.Name) {
            '^PM_LOG\.md$' { 'Project Manager'; break }
            '^FRONTEND_DEV_LOG\.md$' { 'Frontend'; break }
            '^BACKEND_DEV_LOG\.md$' { 'Backend'; break }
            '^INTEGRATION_LOG\.md$' { 'Integration'; break }
            '^QA_LOG\.md$' { 'QA'; break }
            '^EMAIL_TEMPLATE_LOG\.md$' { 'Email Template Designer'; break }
            default {
                $label = [System.IO.Path]::GetFileNameWithoutExtension($sourceFile.Name) -replace '^(DEV_LOG_?)', ''
                $label = ($label -replace '[_-]+', ' ').Trim()
                "Mission HQ history: $label"
            }
        }
        $sources.Add(@{
            Role = $role
            Path = $sourceFile.FullName.Substring($repoRoot.TrimEnd('\').Length).TrimStart('\').Replace('\', '/')
        })
    }
}
$sources = @($sources.ToArray())

function ConvertTo-SafeText([string]$Text) {
    $value = $Text -replace '(?i)[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}', '[email omitted]'
    $value = $value -replace '(?i)\bClickUp\s+#?[A-Z0-9]{6,}\b', '[task reference omitted]'
    $value = $value -replace '(?i)https?://(?:app\.)?clickup\.com/t/[A-Z0-9]+', '[task reference omitted]'
    $value = $value -replace '(?i)\b123nx3k[a-z0-9]+\b', '[task reference omitted]'
    $value = $value -replace '(?i)(password|passphrase|secret|token|credential|\.env|\bPIN\b)\s*[:=].*', '$1: [sensitive content omitted]'
    $value = $value -replace '(?i)\b(?:PIN|OTP|one-time code)\s*[:=]?\s*\d{4,}\b', '[sensitive code omitted]'
    $value = $value -replace '(?<!\d)(?:\+?27|0)\s?(?:\d[\s-]?){9}(?!\d)', '[phone omitted]'
    $value = $value -replace '(?<!\d)\d{13}(?!\d)', '[ID number omitted]'
    return $value.Trim()
}

function Get-SortTimestamp([datetime]$Value) {
    $epoch = [datetime]'1970-01-01T00:00:00Z'
    return [long](($Value.ToUniversalTime() - $epoch).TotalSeconds)
}

function Get-ExplicitStatus([string[]]$Lines) {
    $statusLines = @($Lines | Where-Object { $_ -match '^\s*(?:[-*]\s*)?(?:\*\*)?Status(?:\*\*)?:\s*(.+)$' })
    if ($statusLines.Count -eq 0) { return @{ Lane = 'History'; Value = 'Historical entry; current status not recorded' } }

    $values = @($statusLines | ForEach-Object {
        if ($_ -match '^\s*(?:[-*]\s*)?(?:\*\*)?Status(?:\*\*)?:\s*(.+)$') { $Matches[1].Trim().TrimEnd('.') }
    } | Select-Object -Unique)
    if ($values.Count -ne 1) { return @{ Lane = 'Needs sorting'; Value = 'Conflicting status labels in source' } }

    $value = $values[0]
    switch -Regex ($value) {
        '^(not started|to do|todo|backlog|queued|ready)$' { return @{ Lane = 'To do'; Value = $value } }
        '^(in progress|active|started)$' { return @{ Lane = 'In progress'; Value = $value } }
        '^(done|complete|completed)$' { return @{ Lane = 'Done'; Value = $value } }
        '^(blocked|paused|deferred)$' { return @{ Lane = 'Blocked'; Value = $value } }
        '^(review|in review|qa|testing)$' { return @{ Lane = 'Review'; Value = $value } }
        default { return @{ Lane = 'Needs sorting'; Value = $value } }
    }
}

function Get-ExplicitPercent([string[]]$Lines) {
    $values = [System.Collections.Generic.List[int]]::new()
    foreach ($line in $Lines) {
        if ($line -match '^\s*(?:[-*]\s*)?(?:\*\*)?(?:completion(?:\s+percentage|\s+percent)?|progress(?:\s+percentage|\s+percent)?|percent\s+complete)\s*(?:\*\*)?\s*[:=]\s*(\d{1,3})\s*%\s*$') {
            $number = [int]$Matches[1]
            if ($number -ge 0 -and $number -le 100) { $values.Add($number) }
        }
    }
    $unique = @($values.ToArray() | Select-Object -Unique)
    if ($unique.Count -eq 1) { return $unique[0] }
    return $null
}

function Get-CategoryForTitle([string]$Title) {
    if ($Title -match '(?i)DuneForge|holiday camp|camp plan') { return 'Education and camps' }
    if ($Title -match '(?i)learner|trainer|admin|class access|sign-in|login|change history') { return 'Learner, trainer and admin experience' }
    if ($Title -match '(?i)roster|migration|data|import|database') { return 'Platform and data' }
    if ($Title -match '(?i)integration|reliability|port|checkout blocker') { return 'Integration and reliability' }
    if ($Title -match '(?i)review|QA|audit|test|verification|design/layout') { return 'QA and release' }
    if ($Title -match '(?i)SCORM|Moodle|platform|upload|bootcamp|course') { return 'Platform operations' }
    if ($Title -match '(?i)brand|design system|visual') { return 'Brand and design' }
    if ($Title -match '(?i)curriculum|content|lesson|education|session') { return 'Product and curriculum' }
    return 'Operations'
}
function Get-CategoryForProgramme([string]$Programme, [string]$Title) {
    $value = $Programme.Trim()
    if ($value -in @('STEMLab Ops', 'STEM Club', 'Holiday Camps', 'Mission HQ', 'Schools', 'CAD4ALL', 'Brand', 'Platforms', 'Growth', 'Experiments')) {
        return $value
    }
    return Get-CategoryForTitle $Title
}
function Get-TagsForTitle([string]$Title) {
    $tags = [System.Collections.Generic.List[string]]::new()
    if ($Title -match '(?i)DuneForge|holiday camp|camp plan') { $tags.Add('Holiday camp') }
    if ($Title -match '(?i)SCORM') { $tags.Add('SCORM') }
    if ($Title -match '(?i)Moodle') { $tags.Add('Moodle') }
    if ($Title -match '(?i)learner') { $tags.Add('Learner') }
    if ($Title -match '(?i)admin') { $tags.Add('Admin') }
    if ($Title -match '(?i)roster|migration|data') { $tags.Add('Data') }
    if ($Title -match '(?i)QA|review|audit') { $tags.Add('Review') }
    if ($Title -match '(?i)Mission HQ|Section [A-J]') { $tags.Add('Mission HQ') }
    if ($Title -match '(?i)Brand|Design') { $tags.Add('Design') }
    if ($Title -match '(?i)#\d+') { $tags.Add(($Matches[0]).Trim()) }
    return @($tags.ToArray() | Select-Object -Unique)
}
function Get-SessionForOwner([string]$Owner) {
    $map = @{
        'Project Manager' = 'Mission HQ Product Owner'
        'Mission HQ Project Manager' = 'Mission HQ Product Owner'
        'Frontend' = 'Frontend Developer'
        'Backend' = 'Backend Developer'
        'QA' = 'QA Reviewer'
        'Integration' = 'Lead Integrator'
        'Brand and Design Lead' = 'STEMLab Design Lead'
    }
    if ($map.ContainsKey($Owner)) { return $map[$Owner] }
    return $Owner
}
function Convert-TeamStatus([string]$Status) {
    switch -Regex ($Status.Trim()) {
        '^(not started|to do|todo|backlog|queued|ready)$' { return 'To do' }
        '^(in progress|active|started)$' { return 'In progress' }
        '^(done|complete|completed|live)$' { return 'Done' }
        '^(blocked|paused|deferred)\b' { return 'Blocked' }
        '^(review|in review|QA|testing|needs audit)$' { return 'Review' }
        '^(waiting|on hold)$' { return 'Waiting' }
        default { return 'Needs sorting' }
    }
}
function Get-SectionRecords($Source, [string]$FullPath) {
    $raw = [System.IO.File]::ReadAllText($FullPath, [System.Text.Encoding]::UTF8)
    $lines = $raw -split "`r?`n"
    $file = Get-Item -LiteralPath $FullPath
    $fileUri = ([System.Uri]$FullPath).AbsoluteUri
    $records = [System.Collections.Generic.List[object]]::new()
    $title = $null
    $startLine = 0
    $body = [System.Collections.Generic.List[string]]::new()

    $flush = {
        if ($null -eq $title) { return }
        $cleanBody = @($body | ForEach-Object { ConvertTo-SafeText $_ } | Where-Object { $_ -ne '' })
        $all = @($title) + $cleanBody
        $status = Get-ExplicitStatus $all
        $percentComplete = Get-ExplicitPercent $all
        $id = ''
        $joined = $title + "`n" + ($body -join "`n")
        if ($joined -match '(?i)\b(?:ID|TASK|WORKFLOW(?: MESSAGE)?)\s*:\s*([A-Z][A-Z0-9_-]{2,})') { $id = $Matches[1].ToUpperInvariant() }
        if (-not $id -and $title -match '(?i)\b([A-Z]{2,}(?:-[A-Z0-9]+){1,})\b') { $id = $Matches[1].ToUpperInvariant() }

        $subtasks = @()
        foreach ($line in $body) {
            if ($line -match '^\s*(?:[-*+]\s*)?\[([ xX])\]\s+(.+)$') {
                $subtasks += @{ Text = (ConvertTo-SafeText $Matches[2]); Complete = ($Matches[1] -match '[xX]') }
            } elseif ($line -match '^\s*(?:[-*+]\s*)?Subtask:\s*(.+)$') {
                $subtasks += @{ Text = (ConvertTo-SafeText $Matches[1]); Complete = $false }
            }
        }

        $headingDate = ''
        if ($title -match '\b(20\d{2}-\d{2}-\d{2})\b') { $headingDate = $Matches[1] }
        $sourceDate = if ($headingDate) { [datetime]::ParseExact($headingDate, 'yyyy-MM-dd', $null).ToString('yyyy-MM-dd HH:mm') } else { $file.LastWriteTime.ToString('yyyy-MM-dd HH:mm') }
        $sourceUri = if ($ForPages) { "$sourceRepositoryUrl/blob/$sourceBranch/$($Source.Path)#L$startLine" } else { $fileUri }
        $records.Add(@{
            Id = $id
            Title = (ConvertTo-SafeText ($title -replace '^#{2,4}\s+', ''))
            Role = $Source.Role
            SourcePath = $Source.Path
            SourceUri = $sourceUri
            Line = $startLine
            FileUpdated = $file.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
            FileUpdatedTicks = Get-SortTimestamp $file.LastWriteTimeUtc
            EntryDate = $sourceDate
            EntryDateKind = if ($headingDate) { 'Date from heading' } else { 'File updated time' }
            # Role logs are dated history; current status is sourced from the Team Board.
            Lane = 'History'
            SourceStatus = $status.Value
            PercentComplete = $percentComplete
            Notes = $cleanBody
            Subtasks = $subtasks
        })
    }

    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^##\s+(.+)$') {
            & $flush
            $title = $lines[$i]
            $startLine = $i + 1
            $body = [System.Collections.Generic.List[string]]::new()
        } elseif ($null -ne $title) {
            $body.Add($lines[$i])
        }
    }
    & $flush
    return $records.ToArray()
}

$records = [System.Collections.Generic.List[object]]::new()
$activity = [System.Collections.Generic.List[object]]::new()
$sourceBranch = (& git -C $repoRoot branch --show-current 2>$null | Select-Object -First 1)
$sourceCommit = (& git -C $repoRoot rev-parse --short HEAD 2>$null | Select-Object -First 1)
if (-not $sourceBranch) { $sourceBranch = 'unknown branch' }
if (-not $sourceCommit) { $sourceCommit = 'unknown revision' }
$sourceRepositoryUrl = (& git -C $repoRoot remote get-url origin 2>$null | Select-Object -First 1)
if ($sourceRepositoryUrl -match '^git@github\.com:(.+)$') {
    $sourceRepositoryUrl = "https://github.com/$($Matches[1])"
}
$sourceRepositoryUrl = $sourceRepositoryUrl -replace '\.git$', ''
if ($ForPages -and $sourceRepositoryUrl -notmatch '^https://github\.com/[^/]+/[^/]+$') {
    throw 'Pages output requires a GitHub HTTPS origin for the Mission HQ source repository.'
}
foreach ($source in $sources) {
    $fullPath = [System.IO.Path]::GetFullPath((Join-Path $repoRoot $source.Path))
    if (-not $fullPath.StartsWith($repoRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Source path escaped the repository: $($source.Path)"
    }
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) { continue }
    $items = @(Get-SectionRecords $source $fullPath)
    foreach ($item in $items) { $records.Add($item) }
    $file = Get-Item -LiteralPath $fullPath
    $activity.Add(@{
        Role = $source.Role
        SourcePath = $source.Path
        SourceUri = if ($ForPages) { "$sourceRepositoryUrl/blob/$sourceBranch/$($source.Path)" } else { ([System.Uri]$fullPath).AbsoluteUri }
        FileUpdated = $file.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
        FileUpdatedTicks = Get-SortTimestamp $file.LastWriteTimeUtc
        EntryCount = $items.Count
    })
}

# Merge records only when the source explicitly supplies a shared task ID.
$cards = [System.Collections.Generic.List[object]]::new()
$groups = @($records.ToArray() | Where-Object { $_['Id'] } | Group-Object { $_['Id'] })
foreach ($group in $groups) {
    $groupItems = @($group.Group)
    $lanes = @($groupItems | ForEach-Object { $_['Lane'] } | Select-Object -Unique)
    $lane = if ($lanes.Count -eq 1) { $lanes[0] } else { 'Needs sorting' }
    $statuses = @($groupItems | ForEach-Object { $_['SourceStatus'] } | Where-Object { $_ } | Select-Object -Unique)
    if ($statuses.Count -gt 1) { $lane = 'History' }
    $percentages = @($groupItems | Where-Object { $null -ne $_['PercentComplete'] } | ForEach-Object { [int]$_['PercentComplete'] } | Select-Object -Unique)
    $percentComplete = if ($percentages.Count -eq 1) { $percentages[0] } else { $null }
    $cards.Add(@{
        Key = $group.Name
        Id = $group.Name
        Title = $groupItems[0]['Title']
        Lane = $lane
        SourceStatus = ($statuses -join ' / ')
        Entries = $groupItems
        LatestTicks = (($groupItems | ForEach-Object { [long]$_['FileUpdatedTicks'] } | Measure-Object -Maximum).Maximum)
        PercentComplete = $percentComplete
    })
}
foreach ($item in @($records.ToArray() | Where-Object { -not $_['Id'] })) {
    $key = "$($item['SourcePath'])#$($item['Line'])"
    $cards.Add(@{
        Key = $key
        Id = ''
        Title = $item['Title']
        Lane = $item['Lane']
        SourceStatus = $item['SourceStatus']
        Entries = @($item)
        LatestTicks = $item['FileUpdatedTicks']
        PercentComplete = $item['PercentComplete']
    })
}

$teamBoardRows = [System.Collections.Generic.List[object]]::new()
if ($TeamBoardPath) {
    $teamBoardFullPath = (Resolve-Path -LiteralPath $TeamBoardPath).Path
    if (-not (Test-Path -LiteralPath $teamBoardFullPath -PathType Leaf)) { throw 'TeamBoardPath must name an existing Markdown board file.' }
    $teamBoardFile = Get-Item -LiteralPath $teamBoardFullPath
    $teamBoardRaw = [System.IO.File]::ReadAllText($teamBoardFullPath, [System.Text.Encoding]::UTF8)
    $teamBoardLines = $teamBoardRaw -split '\r?\n'
    if (-not $TeamLogDirectory) { $TeamLogDirectory = Join-Path (Split-Path -Parent $teamBoardFullPath) 'Log' }
    $teamSection = ''
    $teamRowsIncluded = 0
    $cutoff = (Get-Date).Date.AddDays(-14)
    $localTeamUri = ([System.Uri]$teamBoardFullPath).AbsoluteUri
    $boardRepoUrl = (& git -C $boardRepoRoot remote get-url github 2>$null | Select-Object -First 1)
    if (-not $boardRepoUrl) { $boardRepoUrl = (& git -C $boardRepoRoot remote get-url origin 2>$null | Select-Object -First 1) }
    if ($boardRepoUrl -match '^git@github\.com:(.+)$') { $boardRepoUrl = "https://github.com/$($Matches[1])" }
    $boardRepoUrl = $boardRepoUrl -replace '\.git$', ''
    if ($ForPages -and $boardRepoUrl -notmatch '^https://github\.com/[^/]+/[^/]+$') {
        throw 'Pages output requires a GitHub HTTPS URL for the control-board repository.'
    }
    $boardRepoBranch = (& git -C $boardRepoRoot branch --show-current 2>$null | Select-Object -First 1)
    if (-not $boardRepoBranch) { $boardRepoBranch = 'codex/alpha-local-control-board' }
    for ($i=0; $i -lt $teamBoardLines.Count; $i++) {
        if ($teamBoardLines[$i] -match '^##\s+(.+)$') { $teamSection = $Matches[1].Trim(); continue }
        $line = $teamBoardLines[$i]
        if ($line -notmatch '^\|\s*.+\s*\|$' -or $line -match '^\|\s*(Item|Task)\s*\|') { continue }
        if ($teamSection -notmatch '^(Open|Done(?:\s|$))') { continue }
        $parts = @($line.Trim().TrimStart('|').TrimEnd('|').Split('|') | ForEach-Object { $_.Trim() })
        if ($parts.Count -lt 5) { continue }
        $title = ConvertTo-SafeText $parts[0]
        $owner = ConvertTo-SafeText $parts[1]
        $rawStatus = ConvertTo-SafeText $parts[2]
        $waitingOn = ConvertTo-SafeText $parts[3]
        $updatedPart = $parts | Where-Object { $_ -match '^20\d{2}-\d{2}-\d{2}$' } | Select-Object -First 1
        if (-not $title -or -not $updatedPart) { continue }
        $updated = [datetime]::ParseExact($updatedPart, 'yyyy-MM-dd', $null)
        $lane = Convert-TeamStatus $rawStatus
        if ($teamSection -match '^Done(?:\s|$)' -and $rawStatus -match '^20\d{2}-\d{2}-\d{2}$') { $lane = 'Done' }
        if ($lane -eq 'Done' -and $updated -lt $cutoff) { continue }
        if ($title -match '(?i)\b(parent|school|learner|student)\s+(enquiry|query)|\b(?:L\.M\.|S\.S\.)') { continue }
        $slug = ($title.ToLowerInvariant() -replace '[^a-z0-9]+','-').Trim('-')
        if (-not $slug) { $slug = 'item-' + ($i + 1) }
        $sourceUri = if ($ForPages -and $boardRepoUrl) { "$boardRepoUrl/blob/$boardRepoBranch/docs/work-items.md#task-$slug" } else { "$localTeamUri#L$($i + 1)" }
        $notes = @()
        if ($waitingOn -and $waitingOn -notin @('-', 'None', 'N/A')) { $notes += "Waiting on: $waitingOn" }
        $notes += "Team Board status: $rawStatus"
        $entry = @{
            Id = ''
            Title = $title
            Role = $owner
            SourcePath = '00_AI System/Team/BOARD.md'
            SourceUri = $sourceUri
            Line = $i + 1
            FileUpdated = $teamBoardFile.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
            FileUpdatedTicks = Get-SortTimestamp $teamBoardFile.LastWriteTimeUtc
            EntryDate = $updated.ToString('yyyy-MM-dd')
            EntryDateKind = 'Team Board updated date'
            Lane = $lane
            SourceStatus = $rawStatus
            Notes = @($notes)
            Subtasks = @()
        }
        $card = @{
            Key = "TEAM-$slug"
            Id = ''
            Title = $title
            Lane = $lane
            SourceStatus = $rawStatus
            Entries = @($entry)
            LatestTicks = Get-SortTimestamp $updated
            Assignee = $owner
            Session = Get-SessionForOwner $owner
            Category = Get-CategoryForTitle $title
            Tags = @(Get-TagsForTitle $title)
            PercentComplete = $null
            Description = $null
            WaitingOn = $waitingOn
        }
        $cards.Add($card)
        $teamBoardRows.Add(@{ Title=$title; Owner=$owner; Session=$card.Session; Status=$rawStatus; Lane=$lane; WaitingOn=$waitingOn; Updated=$updatedPart; Slug=$slug; SourceLine=($i + 1) })
        $teamRowsIncluded++
    }
    if ($teamRowsIncluded -gt 0) {
        $activity.Add(@{
            Role = 'STEMLab Team Board'
            SourcePath = '00_AI System/Team/BOARD.md'
            SourceUri = if ($ForPages -and $boardRepoUrl) { "$boardRepoUrl/blob/$boardRepoBranch/docs/work-items.md" } else { $localTeamUri }
            FileUpdated = $teamBoardFile.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
            FileUpdatedTicks = Get-SortTimestamp $teamBoardFile.LastWriteTimeUtc
            EntryCount = $teamRowsIncluded
        })
    }
}

$teamLogRows = [System.Collections.Generic.List[object]]::new()
if ($TeamLogDirectory -and (Test-Path -LiteralPath $TeamLogDirectory -PathType Container)) {
    foreach ($teamLogFile in @(Get-ChildItem -LiteralPath $TeamLogDirectory -File -Filter '*.md' | Sort-Object Name)) {
        $teamLogRaw = [System.IO.File]::ReadAllText($teamLogFile.FullName, [System.Text.Encoding]::UTF8)
        $teamLogLines = $teamLogRaw -split '\r?\n'
        $teamLogUri = ([System.Uri]$teamLogFile.FullName).AbsoluteUri
        $teamLogEntryCount = 0
        for ($lineIndex = 0; $lineIndex -lt $teamLogLines.Count; $lineIndex++) {
            $line = $teamLogLines[$lineIndex]
            if ($line -notmatch '^- 20\d{2}-\d{2}-\d{2}\s+\|') { continue }
            $parts = @($line -split '\s*\|\s*')
            if ($parts.Count -lt 9) { continue }
            $dateText = ($parts[0] -replace '^- ', '').Trim()
            $clockText = $parts[1].Trim()
            $logRole = ConvertTo-SafeText $parts[2]
            $programme = ConvertTo-SafeText $parts[4]
            $asked = ConvertTo-SafeText $parts[5]
            $done = ConvertTo-SafeText $parts[6]
            $reference = ConvertTo-SafeText $parts[7]
            $waiting = ConvertTo-SafeText $parts[8]
            if (-not $asked) { continue }
            if ($asked -match '(?i)\b(parent|school|learner|student|candidate)\s+(enquiry|query)') { continue }
            $slug = (($dateText + '-' + $lineIndex + '-' + $asked).ToLowerInvariant() -replace '[^a-z0-9]+','-').Trim('-')
            if (-not $slug) { $slug = 'entry-' + $lineIndex }
            $dateTimeText = $dateText
            if ($clockText -match '^(\d{2}:\d{2})') { $dateTimeText += ' ' + $Matches[1] }
            $logDateTime = [datetime]::MinValue
            [void][datetime]::TryParseExact($dateTimeText, @('yyyy-MM-dd HH:mm','yyyy-MM-dd'), [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::AssumeLocal, [ref]$logDateTime)
            $programmeCategory = Get-CategoryForProgramme $programme $asked
            $sourcePath = "00_AI System/Team/Log/$($teamLogFile.Name)"
            $snapshotUri = if ($ForPages -and $boardRepoUrl) { "$boardRepoUrl/blob/$boardRepoBranch/docs/work-log.md#entry-$slug" } else { "$teamLogUri#L$($lineIndex + 1)" }
            $notes = @()
            if ($done) { $notes += "Logged outcome: $done" }
            if ($reference) { $notes += "Evidence reference: $reference" }
            if ($waiting -and $waiting -notin @('-', 'None', 'N/A')) { $notes += "Waiting on: $waiting" }
            $entry = @{
                Id = ''
                Title = $asked
                Role = $logRole
                SourcePath = $sourcePath
                SourceUri = $snapshotUri
                Line = $lineIndex + 1
                FileUpdated = $teamLogFile.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
                FileUpdatedTicks = Get-SortTimestamp $teamLogFile.LastWriteTimeUtc
                EntryDate = "$dateText · $clockText"
                EntryDateKind = 'Team log timestamp, SAST'
                Lane = 'History'
                SourceStatus = 'Logged outcome; current status comes from Team Board'
                Notes = @($notes)
                Subtasks = @()
            }
            $cardTicks = if ($logDateTime -ne [datetime]::MinValue) { (Get-SortTimestamp $logDateTime) } else { $teamLogFile.LastWriteTimeUtc.Ticks }
            $cards.Add(@{
                Key = "TEAMLOG-$slug"
                Id = ''
                Title = $asked
                Lane = 'History'
                SourceStatus = 'Logged outcome; current status comes from Team Board'
                Entries = @($entry)
                LatestTicks = $cardTicks
                Assignee = 'Not recorded'
                Session = 'Not recorded'
                Category = $programmeCategory
                Tags = @($programmeCategory)
                PercentComplete = $null
                Description = $null
                WaitingOn = $waiting
            })
            $teamLogRows.Add(@{
                Slug = $slug
                Date = $dateText
                Clock = $clockText
                Role = $logRole
                Programme = $programmeCategory
                Asked = $asked
                Done = $done
                Reference = $reference
                WaitingOn = $waiting
                SourcePath = $sourcePath
                SourceLine = $lineIndex + 1
            })
            $teamLogEntryCount++
        }
        $activity.Add(@{
            Role = "Team log · $($teamLogFile.BaseName)"
            SourcePath = "00_AI System/Team/Log/$($teamLogFile.Name)"
            SourceUri = if ($ForPages -and $boardRepoUrl) { "$boardRepoUrl/blob/$boardRepoBranch/docs/work-log.md" } else { $teamLogUri }
            FileUpdated = $teamLogFile.LastWriteTime.ToString('yyyy-MM-dd HH:mm')
            FileUpdatedTicks = Get-SortTimestamp $teamLogFile.LastWriteTimeUtc
            EntryCount = $teamLogEntryCount
        })
    }
}

$normalizedTeamRows = [System.Collections.Generic.List[object]]::new()
foreach ($group in @($teamBoardRows.ToArray() | Group-Object { $_['Slug'] })) {
    $rows = @($group.Group)
    $statuses = @($rows | ForEach-Object { $_.Status } | Select-Object -Unique)
    $conflict = $statuses.Count -gt 1
    $lane = if ($conflict) { 'Needs sorting' } else { $rows[0].Lane }
    $status = if ($conflict) { 'Needs sorting / owner confirmation' } else { $rows[0].Status }
    $waiting = if ($conflict) {
        'Conflicting Team Board rows list statuses: ' + ($statuses -join ' / ') + '; owner confirmation required.'
    } else {
        (@($rows | ForEach-Object { $_.WaitingOn } | Where-Object { $_ -and $_ -notin @('-', 'None', 'N/A') } | Select-Object -Unique) -join ' / ')
    }
    $normalizedTeamRows.Add(@{
        Title = $rows[0].Title
        Owner = (@($rows | ForEach-Object { $_.Owner } | Select-Object -Unique) -join ' / ')
        Session = (@($rows | ForEach-Object { $_.Session } | Select-Object -Unique) -join ' / ')
        Status = $status
        Lane = $lane
        WaitingOn = $waiting
        Updated = (@($rows | ForEach-Object { $_.Updated } | Select-Object -Unique) -join ' / ')
        Slug = $group.Name
        SourceLine = (@($rows | ForEach-Object { $_.SourceLine }) -join ', ')
    })
    if ($rows.Count -gt 1) {
        $cardKey = "TEAM-$($group.Name)"
        $duplicateCards = @($cards | Where-Object { $_.Key -eq $cardKey })
        if ($duplicateCards.Count -gt 0) {
            $entries = @($duplicateCards | ForEach-Object { $_.Entries })
            foreach ($entry in $entries) { $entry.Lane = $lane }
            $ownerList = @($rows | ForEach-Object { $_.Owner } | Select-Object -Unique)
            $sessionList = @($rows | ForEach-Object { $_.Session } | Select-Object -Unique)
            for ($cardIndex = $cards.Count - 1; $cardIndex -ge 0; $cardIndex--) {
                if ($cards[$cardIndex].Key -eq $cardKey) { $cards.RemoveAt($cardIndex) }
            }
            $cards.Add(@{
                Key = $cardKey
                Id = ''
                Title = $rows[0].Title
                Lane = $lane
                SourceStatus = ($statuses -join ' / ')
                Entries = $entries
                LatestTicks = (($duplicateCards | ForEach-Object { [long]$_.LatestTicks } | Measure-Object -Maximum).Maximum)
                Assignee = ($ownerList -join ' / ')
                Session = ($sessionList -join ' / ')
                Category = Get-CategoryForTitle $rows[0].Title
                Tags = @(Get-TagsForTitle $rows[0].Title)
                PercentComplete = $null
                Description = $null
                WaitingOn = $waiting
            })
        }
    }
}
$teamBoardRows = $normalizedTeamRows

foreach ($card in $cards) {
    if ($card.ContainsKey('Category')) { continue }
    $card['Category'] = Get-CategoryForTitle $card['Title']
    $card['Tags'] = @(Get-TagsForTitle $card['Title'])
    $owners = @($card['Entries'] | ForEach-Object { $_['Role'] } | Select-Object -Unique)
    if ($card['Lane'] -eq 'History') {
        $card['Assignee'] = 'Not recorded'
        $card['Session'] = 'Not recorded'
    } else {
        $card['Assignee'] = if ($owners.Count -eq 1) { $owners[0] } else { ($owners -join ' / ') }
        $sessions = @($owners | ForEach-Object { Get-SessionForOwner $_ } | Select-Object -Unique)
        $card['Session'] = $sessions -join ' / '
    }
    if (-not $card.ContainsKey('PercentComplete')) { $card['PercentComplete'] = $null }
    $card['Description'] = ''
}
if ($ForPages -and $teamBoardRows.Count -gt 0) {
    $workItemsPath = Join-Path $boardRepoRoot 'docs\work-items.md'
    $workItems = [System.Collections.Generic.List[string]]::new()
    $workItems.Add('# Current STEMLab work items')
    $workItems.Add('')
    $workItems.Add("Snapshot generated $(Get-Date -Format 'yyyy-MM-dd HH:mm') from the read-only Team Board. Recent completed items are limited to the last 14 days; older open items are retained. Personal enquiry rows are omitted.")
    $workItems.Add('')
    foreach ($row in $teamBoardRows) {
        $workItems.Add('<a id="task-' + $row.Slug + '"></a>')
        $workItems.Add('## ' + [System.Net.WebUtility]::HtmlEncode($row.Title))
        $workItems.Add('')
        $workItems.Add('- Owner: ' + [System.Net.WebUtility]::HtmlEncode($row.Owner))
        $workItems.Add('- Session: ' + [System.Net.WebUtility]::HtmlEncode($row.Session))
        $workItems.Add('- Status: ' + [System.Net.WebUtility]::HtmlEncode($row.Status))
        $workItems.Add('- Updated: ' + $row.Updated)
        if ($row.WaitingOn -and $row.WaitingOn -notin @('-', 'None', 'N/A')) { $workItems.Add('- Waiting on: ' + [System.Net.WebUtility]::HtmlEncode($row.WaitingOn)) }
        $workItems.Add('- Source: 00_AI System/Team/BOARD.md, line ' + $row.SourceLine)
        $workItems.Add('')
    }
    [System.IO.File]::WriteAllText($workItemsPath, ($workItems -join [Environment]::NewLine), [System.Text.UTF8Encoding]::new($false))
}

if ($ForPages -and $teamLogRows.Count -gt 0) {
    $workLogPath = Join-Path $boardRepoRoot 'docs\work-log.md'
    $workLog = [System.Collections.Generic.List[string]]::new()
    $workLog.Add('# Team work log snapshot')
    $workLog.Add('')
    $workLog.Add("Generated $(Get-Date -Format 'yyyy-MM-dd HH:mm') from the read-only monthly Team logs. This is dated activity history; current status is shown only when recorded on the Team Board.")
    $workLog.Add('')
    foreach ($row in $teamLogRows) {
        $workLog.Add('<a id="entry-' + $row.Slug + '"></a>')
        $workLog.Add('## ' + [System.Net.WebUtility]::HtmlEncode($row.Asked))
        $workLog.Add('')
        $workLog.Add('- Date and time: ' + [System.Net.WebUtility]::HtmlEncode($row.Date + ' ' + $row.Clock))
        $workLog.Add('- Role: ' + [System.Net.WebUtility]::HtmlEncode($row.Role))
        $workLog.Add('- Programme: ' + [System.Net.WebUtility]::HtmlEncode($row.Programme))
        if ($row.Done) { $workLog.Add('- Logged outcome: ' + [System.Net.WebUtility]::HtmlEncode($row.Done)) }
        if ($row.Reference) { $workLog.Add('- Evidence reference: ' + [System.Net.WebUtility]::HtmlEncode($row.Reference)) }
        if ($row.WaitingOn -and $row.WaitingOn -notin @('-', 'None', 'N/A')) { $workLog.Add('- Waiting on: ' + [System.Net.WebUtility]::HtmlEncode($row.WaitingOn)) }
        $workLog.Add('- Original source: ' + [System.Net.WebUtility]::HtmlEncode($row.SourcePath) + ', line ' + $row.SourceLine)
        $workLog.Add('')
    }
    [System.IO.File]::WriteAllText($workLogPath, ($workLog -join [Environment]::NewLine), [System.Text.UTF8Encoding]::new($false))
}

$templatePath = Join-Path $PSScriptRoot 'board-template.html'
$template = [System.IO.File]::ReadAllText($templatePath, [System.Text.Encoding]::UTF8)
$logoPath = Join-Path $PSScriptRoot 'assets\stemlab-logo.png'
if (-not (Test-Path -LiteralPath $logoPath -PathType Leaf)) { throw "STEMLab logo not found: $logoPath" }
$logoData = [Convert]::ToBase64String([System.IO.File]::ReadAllBytes($logoPath))
$displayRepositoryRoot = if ($ForPages) { $sourceRepositoryUrl } else { $repoRoot }
$payload = @{
    GeneratedAt = (Get-Date).ToString('yyyy-MM-dd HH:mm')
    RepositoryRoot = $displayRepositoryRoot
    SourceBranch = $sourceBranch
    SourceCommit = $sourceCommit
    Sources = @($activity.ToArray() | Sort-Object FileUpdatedTicks -Descending)
    Cards = @($cards.ToArray() | Sort-Object LatestTicks -Descending)
} | ConvertTo-Json -Depth 12 -Compress
$payload = $payload.Replace('<', '\u003c').Replace('>', '\u003e').Replace('&', '\u0026')
$html = $template.Replace('/*BOARD_VIEW*/"board"', '"board"')
$html = $html.Replace('/*BOARD_DATA*/{}', $payload)
$html = $html.Replace('/*LOGO_DATA*/', $logoData)
$backlogHtml = $template.Replace('/*BOARD_VIEW*/"board"', '"backlog"')
$backlogHtml = $backlogHtml.Replace('/*BOARD_DATA*/{}', $payload)
$backlogHtml = $backlogHtml.Replace('/*LOGO_DATA*/', $logoData)
$historyHtml = $template.Replace('/*BOARD_VIEW*/"board"', '"history"')
$historyHtml = $historyHtml.Replace('/*BOARD_DATA*/{}', $payload)
$historyHtml = $historyHtml.Replace('/*LOGO_DATA*/', $logoData)

$outputDir = Join-Path $env:LOCALAPPDATA 'STEMLab\MissionHQControlBoard'
$pagesOutputPath = [System.IO.Path]::GetFullPath((Join-Path $boardRepoRoot 'docs\index.html'))
$pagesBacklogPath = [System.IO.Path]::GetFullPath((Join-Path $boardRepoRoot 'docs\backlog.html'))
$pagesHistoryPath = [System.IO.Path]::GetFullPath((Join-Path $boardRepoRoot 'docs\history.html'))
if ($ForPages) {
    if ($OutputPath -and [System.IO.Path]::GetFullPath($OutputPath) -ne $pagesOutputPath) {
        throw 'Pages output is fixed at docs\index.html, docs\backlog.html and docs\history.html in the board repository.'
    }
    $outputPath = $pagesOutputPath
    $backlogOutputPath = $pagesBacklogPath
    $historyOutputPath = $pagesHistoryPath
} elseif ($OutputPath) {
    $outputPath = [System.IO.Path]::GetFullPath($OutputPath)
    $backlogOutputPath = Join-Path (Split-Path -Parent $outputPath) 'backlog.html'
    $historyOutputPath = Join-Path (Split-Path -Parent $outputPath) 'history.html'
} else {
    $outputPath = Join-Path $outputDir 'index.html'
    $backlogOutputPath = Join-Path $outputDir 'backlog.html'
    $historyOutputPath = Join-Path $outputDir 'history.html'
}
foreach ($protectedRoot in @($repoRoot, $boardRepoRoot)) {
    $repoPrefix = $protectedRoot.TrimEnd('\') + '\'
    foreach ($candidateOutput in @($outputPath, $backlogOutputPath, $historyOutputPath)) {
        if ($candidateOutput.StartsWith($repoPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
            if (-not ($ForPages -and $candidateOutput -in @($pagesOutputPath, $pagesBacklogPath, $pagesHistoryPath))) {
                throw 'Local generated board files must stay outside both repositories.'
            }
        }
    }
}
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $outputPath) | Out-Null
[System.IO.File]::WriteAllText($outputPath, $html, [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText($backlogOutputPath, $backlogHtml, [System.Text.UTF8Encoding]::new($false))
[System.IO.File]::WriteAllText($historyOutputPath, $historyHtml, [System.Text.UTF8Encoding]::new($false))

$pwaSourceRoot = Join-Path $boardRepoRoot 'docs'
$outputRoot = Split-Path -Parent $outputPath
foreach ($pwaFile in @('manifest.webmanifest', 'service-worker.js')) {
    $sourceFile = Join-Path $pwaSourceRoot $pwaFile
    if (Test-Path -LiteralPath $sourceFile -PathType Leaf) {
        $targetFile = Join-Path $outputRoot $pwaFile
        if ([System.IO.Path]::GetFullPath($sourceFile) -ne [System.IO.Path]::GetFullPath($targetFile)) {
            Copy-Item -LiteralPath $sourceFile -Destination $targetFile -Force
        }
    }
}
$pwaAssetSource = Join-Path $pwaSourceRoot 'assets'
$pwaAssetTarget = Join-Path $outputRoot 'assets'
if (Test-Path -LiteralPath $pwaAssetSource -PathType Container) {
    New-Item -ItemType Directory -Force -Path $pwaAssetTarget | Out-Null
    Get-ChildItem -LiteralPath $pwaAssetSource -File -Filter 'app-icon-*.png' | ForEach-Object {
        $targetFile = Join-Path $pwaAssetTarget $_.Name
        if ([System.IO.Path]::GetFullPath($_.FullName) -ne [System.IO.Path]::GetFullPath($targetFile)) {
            Copy-Item -LiteralPath $_.FullName -Destination $targetFile -Force
        }
    }
}

$pwaFontSource = Join-Path $pwaAssetSource 'fonts'
if (Test-Path -LiteralPath $pwaFontSource -PathType Container) {
    $pwaFontTarget = Join-Path $pwaAssetTarget 'fonts'
    New-Item -ItemType Directory -Force -Path $pwaFontTarget | Out-Null
    Get-ChildItem -LiteralPath $pwaFontSource -File | ForEach-Object {
        $targetFile = Join-Path $pwaFontTarget $_.Name
        if ([System.IO.Path]::GetFullPath($_.FullName) -ne [System.IO.Path]::GetFullPath($targetFile)) {
            Copy-Item -LiteralPath $_.FullName -Destination $targetFile -Force
        }
    }
}
Write-Output "Board created at: $outputPath"
Write-Output "Backlog created at: $backlogOutputPath"
Write-Output "History created at: $historyOutputPath"
Write-Output "Source root: $repoRoot"
Write-Output "Allowlisted source files: $($activity.Count)"
Write-Output "Task cards: $($cards.Count)"
if (-not $NoOpen) { Start-Process $outputPath }
