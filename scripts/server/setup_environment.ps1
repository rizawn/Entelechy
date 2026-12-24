<#
.SYNOPSIS
Brings a fresh clone to the point where it can be tested: LFS files, native library, imported assets.
Installs no programs; check_environment.ps1 says what is missing. Safe to repeat.
Exit codes: 0 ready, 1 a step failed, 2 a tool is missing.
#>
param([switch]$Reimport)
. (Join-Path $PSScriptRoot 'common.ps1')
$root = Get-RepoRoot; $game = Join-Path $root 'entelechy'
$ps = (Get-Process -Id $PID).Path
& $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'check_environment.ps1')
if ($LASTEXITCODE) { exit $LASTEXITCODE }

if (@(& git -C $root lfs ls-files | Where-Object { $_ -match '^\w+ - ' })) {
    & git -C $root lfs pull
    if ($LASTEXITCODE) { Write-Host 'FAILED: git lfs pull'; exit 1 }
}
if (-not (Test-Path -LiteralPath (Join-Path $game 'bin\mechanical_bridge.dll'))) {
    & $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'build_native.ps1')
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
}
if ($Reimport -or -not (Test-Path -LiteralPath (Join-Path $game '.godot\imported'))) {
    # Written before the first import: Godot 4.7.2 crashes when it meets the library late.
    New-Item -ItemType Directory -Force -Path (Join-Path $game '.godot') | Out-Null
    [IO.File]::WriteAllText((Join-Path $game '.godot\extension_list.cfg'), 'res://mechanical_bridge.gdextension')
    $log = Join-Path (Get-CacheRoot) 'logs\import.log'
    New-Item -ItemType Directory -Force -Path (Split-Path $log) | Out-Null
    & cmd.exe /d /c "`"`"$(Find-Godot)`" --headless --path `"$game`" --import > `"$log`" 2>&1`""
    if ($LASTEXITCODE -or (Select-String -LiteralPath $log -Pattern '^(SCRIPT )?ERROR' -Quiet)) { Write-Host "FAILED: import, see $log"; exit 1 }
}
Write-Host 'READY'
exit 0
