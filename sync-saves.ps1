# GTA 6 save sync (Larp / Americas Launcher) -> private GitHub repo
# Copies the save folder into this repo, commits and pushes.
# Skips while the game is running, unless -Force is passed.

param([switch]$Force)

$ErrorActionPreference = 'Stop'

$Source = Join-Path $env:LOCALAPPDATA 'CNF-Larp-Community\data\7952987A\saves'
$Repo   = Split-Path -Parent $MyInvocation.MyCommand.Path
$Target = Join-Path $Repo 'saves'
$Log    = Join-Path $Repo 'sync.log'

function Write-Log([string]$Message) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -LiteralPath $Log -Value $line -Encoding utf8
    Write-Host $line
}

if (-not (Test-Path -LiteralPath $Source)) {
    Write-Log "source not found: $Source"
    exit 1
}

if (-not $Force) {
    $game = Get-Process -Name larp, game_scarlett_master -ErrorAction SilentlyContinue
    if ($game) {
        Write-Log 'game is running - skipped (run with -Force to copy anyway)'
        exit 0
    }
}

# Mirror the save folder (deletes slots that no longer exist in game).
New-Item -ItemType Directory -Path $Target -Force | Out-Null
$null = robocopy $Source $Target /MIR /NFL /NDL /NJH /NJS /NP
if ($LASTEXITCODE -ge 8) {
    Write-Log "robocopy failed with exit code $LASTEXITCODE"
    exit 1
}

# Human-readable summary of the save slots.
$slots = Get-ChildItem -LiteralPath $Target -Recurse -Directory -Filter 'SARC*' -ErrorAction SilentlyContinue |
    Sort-Object Name
$lines = @(
    '# GTA 6 saves',
    '',
    "Last sync: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  (local time)",
    '',
    '| Slot | Saved at | Size |',
    '| --- | --- | --- |'
)
foreach ($slot in $slots) {
    $size = (Get-ChildItem -LiteralPath $slot.FullName -Recurse -File -ErrorAction SilentlyContinue |
        Measure-Object Length -Sum).Sum
    $lines += '| {0} | {1} | {2:N0} KB |' -f $slot.Name, $slot.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'), ($size / 1KB)
}
$lines += ''
$lines += "Source folder: ``$Source``"
$lines | Set-Content -LiteralPath (Join-Path $Repo 'SAVES.md') -Encoding utf8

Push-Location $Repo
try {
    $changes = git status --porcelain
    if (-not $changes) {
        Write-Log 'no changes - nothing to commit'
        exit 0
    }

    git add -A | Out-Null
    $stamp = Get-Date -Format 'yyyy-MM-dd HH:mm'
    git commit -q -m "saves: $stamp ($($slots.Count) slots)" | Out-Null

    git push -q origin main 2>&1 | ForEach-Object { Write-Log $_ }
    if ($LASTEXITCODE -ne 0) {
        Write-Log "push failed with exit code $LASTEXITCODE"
        exit 1
    }

    Write-Log "synced $($slots.Count) slots to origin/main"
}
finally {
    Pop-Location
}
