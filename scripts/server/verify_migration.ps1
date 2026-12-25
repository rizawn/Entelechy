<#
.SYNOPSIS
Checks a moved workspace: tools, files really on the disk, git, LFS, old paths, native build, tests.
A missing tool (MISSING) and something that does not work (FAILED) are told apart.
Exit codes: 0 verified, 1 something failed, 2 only tools are missing.
#>
param([switch]$Full) # -Full: all suites instead of a short selection
. (Join-Path $PSScriptRoot 'common.ps1')
$root = Get-RepoRoot; $script:bad = 0; $script:absent = 0
$ps = (Get-Process -Id $PID).Path
function Report([string]$Name, [bool]$Ok, [string]$Detail = '') {
    if (-not $Ok) { $script:bad++ }
    Write-Host ('{0,-8} {1} {2}' -f $(if ($Ok) { 'ok' } else { 'FAILED' }), $Name, $Detail)
}
function Invoke-Step([string]$Name, [string]$File, [string[]]$More = @()) {
    & $ps -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $File) @More | Out-Host
    if ($LASTEXITCODE -eq 2) { $script:absent++; Write-Host "MISSING  $Name"; return $false }
    Report $Name ($LASTEXITCODE -eq 0); return ($LASTEXITCODE -eq 0)
}
[void](Invoke-Step 'tools' 'check_environment.ps1')

# 0x1000 offline, 0x40000 recall on open, 0x400000 recall on access: a name without its content.
$files = @(Get-ChildItem -LiteralPath $root -Recurse -Force -File)
$cloud = @($files | Where-Object { [int]$_.Attributes -band 0x441000 })
Report 'files on this disk' ($cloud.Count -eq 0) "$($files.Count) files, $($cloud.Count) only in the cloud"
# OneDrive names a conflict copy after the PC: "name-PCNAME.ext".
$twins = @($files | Where-Object { $_.BaseName -like "*-$env:COMPUTERNAME*" })
Report 'no conflict copies' ($twins.Count -eq 0) ($twins.FullName -join ', ')

$ErrorActionPreference = 'Continue'
$out = & git -C $root fsck --no-progress --no-dangling 2>&1; Report 'git objects' ($LASTEXITCODE -eq 0) "$($out | Select-Object -First 3)"
$out = & git -C $root lfs fsck 2>&1; Report 'LFS files' ($LASTEXITCODE -eq 0) "$($out | Select-Object -Last 1)"
$lost = @(& git -C $root worktree list --porcelain | Where-Object { $_ -match '^prunable' })
Report 'worktrees' ($lost.Count -eq 0) "$(@(& git -C $root worktree list).Count) known"
# Documents may name the old PC, programs may not.
$old = @(& git -C $root grep -l -I -i -E 'C:[\\/]+Users[\\/]' -- '*.cmd' '*.ps1' '*.py' '*.gd' '*.cfg' '*.txt' '*.godot' '*.gdextension' '*.json' 2>$null)
Report 'no user folders in programs' ($old.Count -eq 0) ($old -join ', ')
$ErrorActionPreference = 'Stop'

if (Invoke-Step 'native build and tests' 'build_native.ps1') {
    if (Invoke-Step 'assets imported' 'setup_environment.ps1') {
        $more = if ($Full) { @() } else { @('-Suite', 'test_foundation.gd,test_native.gd,test_save.gd,test_era3_dc.gd') }
        [void](Invoke-Step 'game tests' 'run_tests.ps1' $more)
    }
}
Write-Host ''
if ($script:bad) { Write-Host "NOT VERIFIED: $script:bad failed, $script:absent missing"; exit 1 }
if ($script:absent) { Write-Host "INCOMPLETE: $script:absent missing"; exit 2 }
Write-Host 'MIGRATION CHECKS PASSED'
exit 0
