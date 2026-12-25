# Shared helpers of the server scripts. Dot-source it; it changes nothing by itself.
# Every location is looked up. To force one, set ENTELECHY_CACHE, ENTELECHY_GODOT,
# ENTELECHY_CMAKE, ENTELECHY_NINJA or ENTELECHY_VCVARS.
$ErrorActionPreference = 'Stop'
$script:GodotVersion = '4.7.2'

function Get-RepoRoot { (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).ProviderPath }

# Generated files stay out of the repository and out of OneDrive.
function Get-CacheRoot {
    if ($env:ENTELECHY_CACHE) { $c = @($env:ENTELECHY_CACHE) }
    else { $c = @('C:\IzoLabs\EntelechyCache', (Join-Path $env:USERPROFILE '.entelechy-cache')) }
    foreach ($d in $c) {
        try { New-Item -ItemType Directory -Force -Path $d | Out-Null; return $d } catch { }
    }
    throw 'No writable cache folder. Set ENTELECHY_CACHE.'
}

function Find-First([string[]]$Paths) {
    foreach ($p in $Paths) {
        if (-not $p) { continue }
        $hit = Get-Item -Path $p -ErrorAction SilentlyContinue | Where-Object { -not $_.PSIsContainer } |
            Sort-Object FullName -Descending | Select-Object -First 1
        if ($hit) { return $hit.FullName }
    }
    return $null
}

function Find-OnPath([string]$Name) {
    $c = Get-Command $Name -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c) { return $c.Source }
}

function Find-CMake {
    foreach ($p in @($env:ENTELECHY_CMAKE, "$env:ProgramFiles\CMake\bin\cmake.exe", (Find-OnPath 'cmake.exe'),
            "$env:ProgramFiles\JetBrains\CLion*\bin\cmake\win\x64\bin\cmake.exe",
            "${env:ProgramFiles(x86)}\Microsoft Visual Studio\*\*\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe",
            "$env:ProgramFiles\Microsoft Visual Studio\*\*\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe")) {
        $f = Find-First @($p)
        # CMakeLists.txt asks for 3.25; the copy inside Build Tools 2019 is 3.20.
        if ($f -and ((& $f --version | Select-Object -First 1) -match '(\d+\.\d+)') -and [version]$Matches[1] -ge [version]'3.25') { return $f }
    }
}

function Find-Ninja {
    Find-First @($env:ENTELECHY_NINJA, 'C:\mingw64\bin\ninja.exe', (Find-OnPath 'ninja.exe'),
        "$env:ProgramFiles\JetBrains\CLion*\bin\ninja\win\x64\ninja.exe",
        "${env:ProgramFiles(x86)}\Microsoft Visual Studio\*\*\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe",
        "$env:ProgramFiles\Microsoft Visual Studio\*\*\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe")
}

function Find-VcVars {
    if ($env:ENTELECHY_VCVARS) { return (Find-First @($env:ENTELECHY_VCVARS)) }
    $w = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path -LiteralPath $w) {
        $i = & $w -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
        if ($i) { return (Find-First @("$i\VC\Auxiliary\Build\vcvars64.bat")) }
    }
}

# The console build: the other one returns before the game has ended.
function Find-Godot {
    $n = "Godot_v$script:GodotVersion-stable_win64"
    Find-First @($env:ENTELECHY_GODOT, "$(Get-CacheRoot)\tools\${n}_console.exe",
        "$env:USERPROFILE\Downloads\$n.exe\${n}_console.exe", "$env:USERPROFILE\Downloads\$n\${n}_console.exe")
}

# About 1.5 GB for each compiler process, never more than the processors there are.
function Get-Jobs {
    $free = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
    [math]::Max(1, [math]::Min([Environment]::ProcessorCount, [int][math]::Floor($free / 1.5)))
}
