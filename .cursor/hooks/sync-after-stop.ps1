# Sync with origin after agent "stop" hook.
# Cursor has no hook for UI "Keep all"; "stop" runs at end of agent turn (may be before you accept diff).
# Uncommitted changes: skip (commit first after Keep all).
#
# Env AKTIVO_SYNC_MODE (optional):
#   current (default) - pull --rebase + push current branch if upstream exists
#   master            - only if branch is master or main

$ErrorActionPreference = 'Continue'

$null = [Console]::In.ReadToEnd()

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) { exit 0 }

Push-Location $repoRoot
try {
    if (git status --porcelain) {
        [Console]::Error.WriteLine('[sync-after-stop] skip: dirty working tree')
        exit 0
    }

    $branch = git rev-parse --abbrev-ref HEAD 2>$null
    if (-not $branch) { exit 0 }

    $mode = $env:AKTIVO_SYNC_MODE
    if (-not $mode) { $mode = 'current' }

    if ($mode -eq 'master') {
        if ($branch -ne 'master' -and $branch -ne 'main') {
            [Console]::Error.WriteLine("[sync-after-stop] skip: branch $branch (need master/main)")
            exit 0
        }
    }

    $hasUpstream = git rev-parse --abbrev-ref '@{u}' 2>$null
    if (-not $hasUpstream) {
        [Console]::Error.WriteLine('[sync-after-stop] skip: no upstream; run: git push -u origin HEAD')
        exit 0
    }

    git pull --rebase 2>&1 | ForEach-Object { [Console]::Error.WriteLine($_) }
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine('[sync-after-stop] pull --rebase failed')
        exit 0
    }

    git push 2>&1 | ForEach-Object { [Console]::Error.WriteLine($_) }
    if ($LASTEXITCODE -ne 0) {
        [Console]::Error.WriteLine('[sync-after-stop] push failed')
        exit 0
    }

    [Console]::Error.WriteLine('[sync-after-stop] ok: pull --rebase and push')
}
finally {
    Pop-Location
}

exit 0
