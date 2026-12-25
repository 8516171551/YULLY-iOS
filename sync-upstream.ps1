$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $root
try {
    git fetch origin
    if ($LASTEXITCODE -ne 0) { throw 'git fetch failed' }
    git diff --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Tracked local edits exist; commit or stash them before syncing.' }
    git diff --cached --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Staged local edits exist; commit or stash them before syncing.' }
    git merge --ff-only origin/main
    if ($LASTEXITCODE -ne 0) { throw 'Could not fast-forward. The branch diverged from upstream.' }
    git log -1 --format='YULLY-iOS synced: %H%n%s (%ad)' --date=iso-strict
} finally {
    Pop-Location
}
