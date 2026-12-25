@echo off
rem VAL-F build: the early check of MSVC and the extension interface. Tools as in native\build.cmd.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\..\..\scripts\server\build_native.ps1" -Source "%~dp0." -Name validation -NoInstall
exit /b %ERRORLEVEL%
