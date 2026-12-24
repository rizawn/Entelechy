<#
.SYNOPSIS
Runs the headless suites of entelechy/tests/run_tests.gd, several at a time. Every suite gets its own
user data folder, so no suite sees another one and no real save is touched.
Exit codes: 0 all passed, 1 a test failed, hung or gave no result, 2 a tool or the library is missing.
#>
param(
    [string[]]$Suite = @(),
    [int]$Jobs = 0,
    [int]$TimeoutMinutes = 30
)
. (Join-Path $PSScriptRoot 'common.ps1')
$root = Get-RepoRoot
$godot = Find-Godot
if (-not $godot) { Write-Host "MISSING: Godot $script:GodotVersion"; exit 2 }
$exe = $godot -replace '_console\.exe$', '.exe'
if (-not (Test-Path -LiteralPath (Join-Path $root 'entelechy\bin\mechanical_bridge.dll'))) { Write-Host 'MISSING: mechanical_bridge.dll, run build_native.ps1'; exit 2 }
if (-not (Test-Path -LiteralPath (Join-Path $root 'entelechy\.godot\imported'))) { Write-Host 'MISSING: imported assets, run setup_environment.ps1'; exit 2 }

# The list comes from the runner itself: a new suite cannot be forgotten here.
$all = [regex]::Matches((Get-Content -Raw -LiteralPath (Join-Path $root 'entelechy\tests\run_tests.gd')), 'res://tests/(test_\w+\.gd)"') |
    ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique
$names = @(if ($Suite) { $Suite -split ',' } else { $all }) # -File hands a list over as one text
$unknown = @($names | Where-Object { $_ -notin $all })
if ($unknown) { Write-Host "UNKNOWN SUITE: $($unknown -join ', ')"; exit 2 }
if ($Jobs -lt 1) { $Jobs = [math]::Max(1, [math]::Min([int]([Environment]::ProcessorCount / 2), (Get-Jobs))) }
$out = Join-Path (Get-CacheRoot) ('tests\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force -Path $out | Out-Null
Write-Host "suites $($names.Count), at once $Jobs, logs $out"

# The long suites go in parts of whole tests, side by side; together the parts are the suite.
$parts = @{ 'test_audit.gd' = 5; 'test_audit_parts.gd' = 5; 'test_audit_water.gd' = 4; 'test_audit_stress.gd' = 3 }
$queue = New-Object System.Collections.Queue
foreach ($n in $names) { if ($parts[$n]) { 1..$parts[$n] | ForEach-Object { $queue.Enqueue("$n $_/$($parts[$n])") } } else { $queue.Enqueue($n) } }
$running = @(); $done = @(); $clock = [Diagnostics.Stopwatch]::StartNew()
while ($queue.Count -or $running.Count) {
    while ($queue.Count -and $running.Count -lt $Jobs) {
        $n = $queue.Dequeue(); $dir = Join-Path $out ($n -replace '\.gd$', '' -replace '\.gd (\d+)/\d+$', '_$1')
        $only = $n -replace ' ', ' --part='
        New-Item -ItemType Directory -Force -Path "$dir\Roaming", "$dir\Local" | Out-Null
        $i = New-Object Diagnostics.ProcessStartInfo $exe
        $i.Arguments = "--headless --path `"$root\entelechy`" --log-file `"$dir\log.txt`" -s res://tests/run_tests.gd -- --filter=$only"
        $i.UseShellExecute = $false; $i.CreateNoWindow = $true
        $i.EnvironmentVariables['APPDATA'] = "$dir\Roaming"; $i.EnvironmentVariables['LOCALAPPDATA'] = "$dir\Local"
        $running += [pscustomobject]@{ Name = $n; Dir = $dir; P = [Diagnostics.Process]::Start($i); T = [Diagnostics.Stopwatch]::StartNew(); Peak = 0; Hung = $false }
    }
    Start-Sleep -Milliseconds 250
    $still = @()
    foreach ($r in $running) {
        if (-not $r.P.HasExited) {
            try { $r.P.Refresh(); $r.Peak = [math]::Max($r.Peak, $r.P.PeakWorkingSet64) } catch { }
            if ($r.T.Elapsed.TotalMinutes -lt $TimeoutMinutes) { $still += $r; continue }
            $r.Hung = $true; $r.P.Kill(); $r.P.WaitForExit()
        }
        $log = Join-Path $r.Dir 'log.txt'
        $m = if (Test-Path -LiteralPath $log) { Select-String -LiteralPath $log -Pattern 'RESULT: (\d+) passed, (\d+) failed' | Select-Object -Last 1 }
        $pass = 0; $fail = 0
        if ($m) { $pass = [int]$m.Matches[0].Groups[1].Value; $fail = [int]$m.Matches[0].Groups[2].Value }
        $state = if ($r.Hung) { 'TIMEOUT' } elseif (-not $m) { 'NO RESULT' } elseif ($fail -or $r.P.ExitCode -ne 0) { 'FAILED' } elseif (-not $pass) { 'EMPTY' } else { 'passed' }
        $d = [pscustomobject]@{ Suite = $r.Name; State = $state; Passed = $pass; Failed = $fail; Seconds = [math]::Round($r.T.Elapsed.TotalSeconds, 1); PeakMB = [int]($r.Peak / 1MB); Exit = $r.P.ExitCode }
        $done += $d
        Write-Host ('{0,-9} {1,-26} {2,4} passed {3,3} failed {4,7} s {5,6} MB' -f $d.State, $d.Suite, $d.Passed, $d.Failed, $d.Seconds, $d.PeakMB)
        if ($state -ne 'passed' -and (Test-Path -LiteralPath $log)) {
            Select-String -LiteralPath $log -Pattern '^FAIL|^        - ' | Select-Object -First 20 | ForEach-Object { Write-Host "    $($_.Line)" }
        }
    }
    $running = $still
}
$done | Sort-Object Suite | Export-Csv -NoTypeInformation -LiteralPath (Join-Path $out 'summary.csv')
$bad = @($done | Where-Object State -ne 'passed')
Write-Host ('RESULT: {0} passed, {1} failed, {2} of {3} suites clean, {4:N0} s' -f ($done | Measure-Object Passed -Sum).Sum, ($done | Measure-Object Failed -Sum).Sum, ($done.Count - $bad.Count), $done.Count, $clock.Elapsed.TotalSeconds)
if ($bad) { exit 1 }
exit 0
