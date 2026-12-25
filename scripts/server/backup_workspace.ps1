<#
.SYNOPSIS
Copies everything git does not have elsewhere to a dated folder outside OneDrive: all branches and tags
as a bundle, LFS files, uncommitted changes, untracked files, and the saves of the game.
Deletes nothing, and old backups stay. Exit codes: 0 written and checked, 1 failed.
#>
param([string]$Destination = '')
. (Join-Path $PSScriptRoot 'common.ps1')
$root = Get-RepoRoot
$base = if ($Destination) { $Destination } else { Join-Path (Split-Path (Get-CacheRoot)) 'EntelechyBackup' }
$dir = Join-Path $base (Get-Date -Format 'yyyyMMdd-HHmmss')
New-Item -ItemType Directory -Force -Path $dir | Out-Null

& git -C $root bundle create "$dir\all-refs.bundle" --all --quiet
if ($LASTEXITCODE) { Write-Host 'FAILED: bundle'; exit 1 }
$ErrorActionPreference = 'Continue'; & git -C $root bundle verify --quiet "$dir\all-refs.bundle" 2>$null; $ErrorActionPreference = 'Stop'
if ($LASTEXITCODE) { Write-Host 'FAILED: the bundle does not verify'; exit 1 }

# LFS files never change once written, so one shared folder is enough.
& robocopy "$root\.git\lfs\objects" (Join-Path $base 'lfs-objects') /E /MT:4 /R:1 /W:1 /NFL /NDL /NP /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) { Write-Host 'FAILED: LFS files'; exit 1 }

& git -C $root status --porcelain=v1 --branch | Set-Content -LiteralPath "$dir\status.txt" -Encoding UTF8
& git -C $root rev-parse HEAD | Add-Content -LiteralPath "$dir\status.txt" -Encoding UTF8
$n = 0
$changed = @(& git -C $root -c core.quotepath=false diff --name-only --diff-filter=d HEAD) + @(& git -C $root -c core.quotepath=false ls-files --others --exclude-standard)
foreach ($f in $changed) {
    $to = Join-Path "$dir\changed" $f
    New-Item -ItemType Directory -Force -Path (Split-Path $to) | Out-Null
    Copy-Item -LiteralPath (Join-Path $root $f) -Destination $to
    if ((Get-FileHash -LiteralPath $to).Hash -ne (Get-FileHash -LiteralPath (Join-Path $root $f)).Hash) { Write-Host "FAILED: $f"; exit 1 }
    $n++
}
$user = Join-Path $env:APPDATA 'Godot\app_userdata\Entelechy'
$saves = Test-Path -LiteralPath $user
if ($saves) { Copy-Item -LiteralPath $user -Destination "$dir\userdata" -Recurse }
Write-Host "BACKUP OK $dir`nchanged files $n, saves $(if ($saves) { 'copied' } else { 'none on this PC' })"
exit 0
