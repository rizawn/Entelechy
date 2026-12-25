<#
.SYNOPSIS
Lists the machine and the tools this project needs. Changes nothing.
Exit codes: 0 everything required is there, 2 something required is missing.
#>
. (Join-Path $PSScriptRoot 'common.ps1')
$root = Get-RepoRoot
$script:missing = @()
function Show-Tool([string]$Name, $Where, [string]$Version, [bool]$Required = $true) {
    $state = if ($Where) { 'ok' } elseif ($Required) { $script:missing += $Name; 'MISSING' } else { 'absent' }
    Write-Host ('{0,-8} {1,-20} {2,-28} {3}' -f $state, $Name, $Version, $Where)
}
function Get-First([scriptblock]$Run) { try { (& $Run | Select-Object -First 1) -replace '^[^\d]*', '' } catch { '' } }

$os = Get-CimInstance Win32_OperatingSystem; $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
Write-Host "$($os.Caption) $($os.Version), $($cpu.Name.Trim()), $($cpu.NumberOfCores) cores, $($cpu.NumberOfLogicalProcessors) threads"
Write-Host ('memory {0:N1} GB, free {1:N1} GB' -f ($os.TotalVisibleMemorySize / 1MB), ($os.FreePhysicalMemory / 1MB))
Get-CimInstance Win32_VideoController | ForEach-Object { Write-Host "graphics $($_.Name), driver $($_.DriverVersion)" }
$drive = Get-PSDrive -Name (Split-Path -Qualifier (Get-CacheRoot)).TrimEnd(':')
Write-Host ('disk {0}: {1:N1} GB free' -f $drive.Name, ($drive.Free / 1GB))
if ($drive.Free -lt 5GB) { Write-Host 'WARNING: less than 5 GB free' }
Write-Host "cache $(Get-CacheRoot)`nroot  $root`n"

$git = Find-OnPath 'git.exe'; $cmake = Find-CMake; $ninja = Find-Ninja; $vc = Find-VcVars; $godot = Find-Godot
Show-Tool 'Git' $git (Get-First { & $git --version })
Show-Tool 'Git LFS' (Find-OnPath 'git-lfs.exe') (Get-First { & $git lfs version })
Show-Tool 'CMake >= 3.25' $cmake (Get-First { & $cmake --version })
Show-Tool 'Ninja' $ninja (Get-First { & $ninja --version })
Show-Tool 'MSVC x64' $vc ''
Show-Tool "Godot $script:GodotVersion" $godot (Get-First { & $godot --version })
$tpl = Find-First @("$env:APPDATA\Godot\export_templates\$script:GodotVersion.stable\windows_release_x86_64.exe")
Show-Tool 'Export templates' $tpl ''
$py = Find-OnPath 'python.exe'; Show-Tool 'Python' $py (Get-First { & $py --version })
$node = Find-OnPath 'node.exe'; Show-Tool 'Node.js (Forma)' $node (Get-First { & $node --version })
Show-Tool 'SCons' (Find-OnPath 'scons.exe') 'no SCons file in the project' $false
Show-Tool 'Krita' (Find-First @("$env:ProgramFiles\Krita*\bin\krita.exe")) '' $false
Show-Tool 'Material Maker' (Find-OnPath 'material_maker.exe') '' $false
Write-Host ''
if ($script:missing) { Write-Host "MISSING: $($script:missing -join ', ')"; exit 2 }
Write-Host 'ENVIRONMENT COMPLETE'
exit 0
