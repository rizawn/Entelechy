<#
.SYNOPSIS
Compiles the C17 core and the bridge with MSVC, runs the native tests in Debug and Release and
copies the Release library to entelechy/bin. Builds in the cache folder, outside OneDrive.
Exit codes: 0 all passed, 1 build or test failed, 2 a tool is missing.
#>
param(
    [string]$Godot = '',
    [string]$Source = '',
    [string]$Name = 'native',
    [switch]$Clean,
    [switch]$NoInstall
)
. (Join-Path $PSScriptRoot 'common.ps1')
$root = Get-RepoRoot
if (-not $Source) { $Source = $root }
$Source = (Resolve-Path -LiteralPath $Source).ProviderPath
if (-not $Godot) { $Godot = Find-Godot }
$cmake = Find-CMake; $ninja = Find-Ninja; $vc = Find-VcVars
$missing = @()
if (-not $cmake) { $missing += 'CMake 3.25 or newer' }
if (-not $ninja) { $missing += 'Ninja' }
if (-not $vc) { $missing += 'MSVC x64 build tools' }
if ($missing) { Write-Host "MISSING: $($missing -join ', ')"; exit 2 }
if (-not $Godot) { Write-Host "NOTE: no Godot $script:GodotVersion found, the runtime tests of the bridge are left out" }

$build = Join-Path (Get-CacheRoot) "build\$Name"
if ($Clean -and (Test-Path -LiteralPath $build)) { Remove-Item -LiteralPath $build -Recurse -Force }
New-Item -ItemType Directory -Force -Path $build | Out-Null
$ctest = Join-Path (Split-Path $cmake) 'ctest.exe'
$jobs = Get-Jobs
$slash = { param($p) $p -replace '\\', '/' }
Write-Host "cmake   $cmake`nninja   $ninja`nvcvars  $vc`ngodot   $Godot`nbuild   $build`njobs    $jobs"

$cmd = Join-Path $build 'build.cmd'
# Written after the last test. cmd can lose an exit code ("exit /b" behind "||"), a file it cannot.
$marker = Join-Path $build 'passed.txt'
if (Test-Path -LiteralPath $marker) { Remove-Item -LiteralPath $marker -Force }
@"
@echo off
set "PATH=%PATH%;${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer"
call "$vc" >nul || exit 2
"$cmake" -S "$(& $slash $Source)" -B "$(& $slash $build)" -G "Ninja Multi-Config" -DCMAKE_MAKE_PROGRAM="$(& $slash $ninja)" -DCMAKE_C_COMPILER=cl -DCMAKE_CXX_COMPILER=cl -DGODOT_EXE="$(& $slash $Godot)" || exit 1
for %%C in (Debug Release) do (
  "$cmake" --build "$build" --config %%C --parallel $jobs || exit 1
  "$ctest" --test-dir "$build" -C %%C -j $jobs --output-on-failure || exit 1
)
echo done> "$marker"
exit 0
"@ | Set-Content -LiteralPath $cmd -Encoding Default
$sw = [Diagnostics.Stopwatch]::StartNew()
& cmd.exe /d /c "`"$cmd`""
$code = $LASTEXITCODE
Write-Host ("seconds {0:N1}" -f $sw.Elapsed.TotalSeconds)
if ($code -ne 0 -or -not (Test-Path -LiteralPath $marker)) { Write-Host "FAILED, exit $code"; exit ([math]::Max(1, $code)) }

$dll = Join-Path $build 'Release\mechanical_bridge.dll'
if (-not $NoInstall -and (Test-Path -LiteralPath $dll)) {
    $bin = Join-Path $root 'entelechy\bin'
    New-Item -ItemType Directory -Force -Path $bin | Out-Null
    Copy-Item -LiteralPath $dll -Destination $bin -Force
    Write-Host "installed $((Get-FileHash (Join-Path $bin 'mechanical_bridge.dll')).Hash)"
}
Write-Host 'ENTELECHY BUILD+TEST ALL OK'
exit 0
