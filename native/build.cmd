@echo off
rem Entelechy native build + test. The tools are looked up by scripts\server\build_native.ps1.
rem Usage: native\build.cmd [path-to-godot-console-exe]
if "%~1"=="" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\server\build_native.ps1"
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\server\build_native.ps1" -Godot "%~1"
)
exit /b %ERRORLEVEL%
