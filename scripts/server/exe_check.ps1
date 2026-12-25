# Plays a world in the exported game with real key presses, closes it, starts it again and
# compares the saves (compare_saves.py). The release exe takes no script, so keys are the only way in.
#   .\exe_check.ps1 -Exe <Entelechy.exe> -World <a world at work, for example era3_phases\9.json>
# Do not touch keyboard and mouse meanwhile: the game pauses when its window loses the focus.
# It plays in a user folder of its own. Exit: 0 good, 1 a check failed, 2 something is missing.
param(
    [Parameter(Mandatory)][string]$Exe,
    [Parameter(Mandatory)][string]$World,
    [int]$Seconds = 120,
    [switch]$Idle, # the world has no material left: do not ask for production
    [string[]]$GameArgs = @()
)
. (Join-Path $PSScriptRoot 'common.ps1')
foreach ($p in $Exe, $World) { if (-not (Test-Path -LiteralPath $p)) { Write-Host "missing: $p"; exit 2 } }
$python = Find-OnPath 'python.exe'
if (-not $python) { Write-Host 'missing: python'; exit 2 }
$dir = Join-Path (Get-CacheRoot) ('qa\exe-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$user = "$dir\Roaming\Godot\app_userdata\Entelechy"
New-Item -ItemType Directory -Force "$user\saves", "$dir\Local" | Out-Null
$save = "$user\saves\world.json"
Copy-Item -LiteralPath $World $save
Copy-Item -LiteralPath $World "$dir\0.json"
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Win {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int L, T, R, B; }
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint id);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint kind);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  public static void Key(byte vk) { byte s = (byte)MapVirtualKey(vk, 0); keybd_event(vk, s, 0, UIntPtr.Zero); System.Threading.Thread.Sleep(80); keybd_event(vk, s, 2, UIntPtr.Zero); }
}
'@
[Win]::SetProcessDPIAware() | Out-Null

function Wait-For([scriptblock]$Test, [int]$Limit, [string]$What) {
    $end = (Get-Date).AddSeconds($Limit)
    while (-not (& $Test)) {
        if ($game.HasExited) { throw "the game ended while waiting for: $What (exit code $($game.ExitCode))" }
        if ((Get-Date) -gt $end) { throw "waited $Limit s for: $What" }
        Start-Sleep -Milliseconds 300
    }
}
function Get-FrontName { $id = [uint32]0; [Win]::GetWindowThreadProcessId([Win]::GetForegroundWindow(), [ref]$id) | Out-Null; (Get-Process -Id $id -ErrorAction SilentlyContinue).ProcessName }
function Test-Front { $game.Refresh(); $game.MainWindowHandle -ne 0 -and [Win]::GetForegroundWindow() -eq $game.MainWindowHandle }
# Keys go to the game or nowhere.
function Send-Key([byte]$Vk) {
    if (-not (Test-Front)) { throw 'the window of the game is not in front; no key was sent' }
    [Win]::Key($Vk)
}
function Start-Game([int]$Run) {
    $a, $l = $env:APPDATA, $env:LOCALAPPDATA
    $env:APPDATA = "$dir\Roaming"; $env:LOCALAPPDATA = "$dir\Local"
    try {
        $o = @{ FilePath = $Exe; WorkingDirectory = (Split-Path $Exe); PassThru = $true }
        if ($GameArgs) { $o.ArgumentList = $GameArgs }
        $script:game = Start-Process @o
        $null = $game.Handle # keeps the exit code readable
    } finally { $env:APPDATA = $a; $env:LOCALAPPDATA = $l }
    # The game writes its own log at once; Godot's is complete only after the game has ended.
    $script:log = "$user\logs\entelechy.log"
    $script:engine = "$user\logs\godot.log"
    if (Test-Path $log) { Move-Item $log "$log.before" -Force }
    Wait-For { $game.Refresh(); $game.MainWindowHandle -ne 0 } 60 'the window'
    Wait-For { (Test-Path $log) -and (Select-String -LiteralPath $log 'native mechanics ready' -Quiet) } 60 'the menu'
    Start-Sleep 4
    if (-not (Test-Front)) {
        [Win]::keybd_event(0x12, 0, 0, [UIntPtr]::Zero); [Win]::SetForegroundWindow($game.MainWindowHandle) | Out-Null
        [Win]::keybd_event(0x12, 0, 2, [UIntPtr]::Zero); Start-Sleep 1
    }
    Send-Key 0x0D # Continue has the focus
    Wait-For { Select-String -LiteralPath $log 'world ready' -Quiet } 240 'the world'
    Write-Host "start $Run : $((Select-String -LiteralPath $log 'world ready').Line -join ' | ')"
}
function Save-World([string]$Name) {
    $was = (Get-Item $save).LastWriteTimeUtc
    Send-Key 0x74 # F5
    Wait-For { (Test-Path $save) -and (Get-Item $save).LastWriteTimeUtc -gt $was } 30 'the save'
    Start-Sleep 1
    Copy-Item $save "$dir\$Name.json"
}
function Invoke-Play {
    $end = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $end) {
        if ($game.HasExited) { throw "the game ended by itself, exit code $($game.ExitCode)" }
        if (-not (Test-Front)) { throw "the window lost the focus to '$(Get-FrontName)' after $([int]($Seconds - ($end - (Get-Date)).TotalSeconds)) s, so the game paused" }
        Start-Sleep 1
    }
}
function Save-Picture([string]$Name) {
    $r = New-Object Win+Rect
    [Win]::GetWindowRect($game.MainWindowHandle, [ref]$r) | Out-Null
    $b = New-Object Drawing.Bitmap ($r.R - $r.L), ($r.B - $r.T)
    $g = [Drawing.Graphics]::FromImage($b)
    $g.CopyFromScreen($r.L, $r.T, 0, 0, $b.Size)
    $b.Save("$dir\$Name.png"); $g.Dispose(); $b.Dispose()
}
function Stop-Game([int]$Run) {
    # The first close stops at the pause menu when something changed since the save, the second leaves.
    for ($i = 0; $i -lt 3 -and -not $game.HasExited; $i++) { $game.CloseMainWindow() | Out-Null; $null = $game.WaitForExit(6000) }
    if (-not $game.HasExited) { throw 'the window does not close' }
    Copy-Item $log "$dir\entelechy-$Run.log"; Copy-Item $engine "$dir\godot-$Run.log"
    Write-Host "drawn by: $((Select-String -LiteralPath $engine 'Using Device').Line)"
    $bad = @(Select-String -LiteralPath $log, $engine '\[ERROR\]|SCRIPT ERROR|device lost|0x887a')
    Write-Host "end $Run : exit code $($game.ExitCode), errors in play $($bad.Count)"
    if ($bad) { $script:errors += $bad.Count; $bad | Select-Object -First 5 | ForEach-Object { Write-Host "  $($_.Line)" } }
}

$errors = 0
try {
    Start-Game 1; Invoke-Play; Save-Picture 'first_start'; Save-World 1; Stop-Game 1
    Start-Game 2; Save-World 2; Invoke-Play; Save-Picture 'second_start'; Save-World 3; Stop-Game 2
} catch {
    Write-Host "EXE FAIL $_"
    if ($game -and -not $game.HasExited) { $game.Kill() }
    Write-Host "files: $dir"; exit 1
}
& $python (Join-Path $PSScriptRoot 'compare_saves.py') $dir $(if ($Idle) { 'idle' })
$code = $LASTEXITCODE
Write-Host "files: $dir"
if ($code -ne 0 -or $errors) { exit 1 }
