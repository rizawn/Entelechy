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
    # Now and then the engine itself crashes in its first import (0xC0000005 in Godot 4.7.2). What was imported
    # stays, so a second run finishes the work. An error it reports is no crash and is not tried again.
    foreach ($try in 1..3) {
        # Start-Process, because cmd.exe takes a path with blanks apart.
        $run = Start-Process -FilePath (Find-Godot) -ArgumentList "--headless --path `"$game`" --import" -NoNewWindow -PassThru -RedirectStandardOutput $log -RedirectStandardError "$log.err"
        $null = $run.Handle # keeps the exit code readable
        $run.WaitForExit()
        if ($run.ExitCode -ne -1073741819) { break }
        Write-Host "The engine crashed while importing (run $try)."
    }
    if ($run.ExitCode -or (Select-String -LiteralPath $log, "$log.err" -Pattern '^(SCRIPT )?ERROR' -Quiet)) { Write-Host "FAILED: import, see $log and $log.err"; exit 1 }
}
Write-Host 'READY'
exit 0
