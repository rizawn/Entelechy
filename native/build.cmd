@echo off
rem Entelechy native build + test. Kitware CMake, Ninja Multi-Config, MSVC. Local only.
rem Usage: native\build.cmd [path-to-godot-console-exe]
setlocal
set "ROOT=%~dp0.."
rem Outside Documents: MinGW ninja silently does nothing when it may not write there.
set "BUILD=%TEMP%\entelechy-build"
set "CMAKE=C:\Program Files\CMake\bin\cmake.exe"
set "CTEST=C:\Program Files\CMake\bin\ctest.exe"
set "GODOT=%~1"
if "%GODOT%"=="" set "GODOT=C:\Users\Riza Wahyu Nugraha\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
call "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat" || exit /b 1
"%CMAKE%" -S "%ROOT%" -B "%BUILD%" -G "Ninja Multi-Config" -DCMAKE_MAKE_PROGRAM=C:/mingw64/bin/ninja.exe -DCMAKE_C_COMPILER=cl -DCMAKE_CXX_COMPILER=cl -DGODOT_EXE="%GODOT%" || exit /b 1
for %%C in (Debug Release) do (
  "%CMAKE%" --build "%BUILD%" --config %%C || exit /b 1
  "%CTEST%" --test-dir "%BUILD%" -C %%C -j 4 --output-on-failure || exit /b 1
)
copy /y "%BUILD%\Release\mechanical_bridge.dll" "%ROOT%\entelechy\bin\" >nul || exit /b 1
echo ENTELECHY BUILD+TEST ALL OK
