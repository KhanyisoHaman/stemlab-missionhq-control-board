param(
    [switch]$NoOpen,
    [string]$OutputPath,
    [string]$MissionHQRoot,
    [switch]$ForPages
)

$ErrorActionPreference = 'Stop'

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
$sources = @(
    @{ Role = 'Project Manager'; Path = 'workflow/logs/PM_LOG.md' },
    @{ Role = 'Frontend'; Path = 'workflow/logs/FRONTEND_DEV_LOG.md' },
    @{ Role = 'Backend'; Path = 'workflow/logs/BACKEND_DEV_LOG.md' },
    @{ Role = 'Integration'; Path = 'workflow/logs/INTEGRATION_LOG.md' },
    @{ Role = 'QA'; Path = 'workflow/logs/QA_LOG.md' }
)

function ConvertTo-SafeText([string]$Text) {
    $value = $Text -replace '(?i)[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}', '[email omitted]'
    $value = $value -replace '(?i)(password|passphrase|secret|token|credential|\.env|\bPIN\b)\s*[:=].*', '$1: [sensitive content omitted]'
    $value = $value -replace '(?i)\b(?:PIN|OTP|one-time code)\s*[:=]?\s*\d{4,}\b', '[sensitive code omitted]'
    return $value.Trim()
}

function Get-ExplicitStatus([string[]]$Lines) {
    $statusLines = @($Lines | Where-Object { $_ -match '^\s*(?:[-*]\s*)?(?:\*\*)?Status(?:\*\*)?:\s*(.+)$' })
    if ($statusLines.Count -eq 0) { return @{ Lane = 'Needs sorting'; Value = '' } }

    $values = @($statusLines | ForEach-Object {
        if ($_ -match '^\s*(?:[-*]\s*)?(?:\*\*)?Status(?:\*\*)?:\s*(.+)$') { $Matches[1].Trim().TrimEnd('.') }
    } | Select-Object -Unique)
    if ($values.Count -ne 1) { return @{ Lane = 'Needs sorting'; Value = 'Conflicting status labels in source' } }

    $value = $values[0]
    switch -Regex ($value) {
        '^(to do|todo|backlog|queued|ready)$' { return @{ Lane = 'To do'; Value = $value } }
        '^(in progress|active|started)$' { return @{ Lane = 'In progress'; Value = $value } }
        '^(done|complete|completed)$' { return @{ Lane = 'Done'; Value = $value } }
        '^(blocked|paused|deferred)$' { return @{ Lane = 'Blocked'; Value = $value } }
        '^(review|in review|qa|testing)$' { return @{ Lane = 'Review'; Value = $value } }
        default { return @{ Lane = 'Needs sorting'; Value = $value } }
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
            FileUpdatedTicks = $file.LastWriteTimeUtc.Ticks
            EntryDate = $sourceDate
            EntryDateKind = if ($headingDate) { 'Date from heading' } else { 'File updated time' }
            Lane = $status.Lane
            SourceStatus = $status.Value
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
        FileUpdatedTicks = $file.LastWriteTimeUtc.Ticks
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
    if ($statuses.Count -gt 1) { $lane = 'Needs sorting' }
    $cards.Add(@{
        Key = $group.Name
        Id = $group.Name
        Title = $groupItems[0]['Title']
        Lane = $lane
        SourceStatus = ($statuses -join ' / ')
        Entries = $groupItems
        LatestTicks = (($groupItems | ForEach-Object { [long]$_['FileUpdatedTicks'] } | Measure-Object -Maximum).Maximum)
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
    })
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
$html = $template.Replace('/*BOARD_DATA*/{}', $payload)
$html = $html.Replace('/*LOGO_DATA*/', $logoData)

$outputDir = Join-Path $env:LOCALAPPDATA 'STEMLab\MissionHQControlBoard'
$pagesOutputPath = [System.IO.Path]::GetFullPath((Join-Path $boardRepoRoot 'docs\index.html'))
if ($ForPages) {
    if ($OutputPath -and [System.IO.Path]::GetFullPath($OutputPath) -ne $pagesOutputPath) {
        throw 'Pages output is fixed at docs\index.html in the board repository.'
    }
    $outputPath = $pagesOutputPath
} elseif ($OutputPath) {
    $outputPath = [System.IO.Path]::GetFullPath($OutputPath)
} else {
    $outputPath = Join-Path $outputDir 'index.html'
}
foreach ($protectedRoot in @($repoRoot, $boardRepoRoot)) {
    $repoPrefix = $protectedRoot.TrimEnd('\') + '\'
    if ($outputPath.StartsWith($repoPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        if (-not ($ForPages -and $outputPath -eq $pagesOutputPath)) {
            throw 'Local generated board files must stay outside both repositories.'
        }
    }
}
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $outputPath) | Out-Null
[System.IO.File]::WriteAllText($outputPath, $html, [System.Text.UTF8Encoding]::new($false))
Write-Output "Board created at: $outputPath"
Write-Output "Source root: $repoRoot"
Write-Output "Allowlisted source files: $($activity.Count)"
Write-Output "Task cards: $($cards.Count)"
if (-not $NoOpen) { Start-Process $outputPath }
