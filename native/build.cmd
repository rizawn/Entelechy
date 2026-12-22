@echo off
rem Entelechy 0.1.5 native build + test. Kitware CMake, Ninja Multi-Config, MSVC. Local only.
rem Usage: native\build.cmd [path-to-godot-console-exe]
setlocal
set "ROOT=%~dp0.."
set "CMAKE=C:\Program Files\CMake\bin\cmake.exe"
set "CTEST=C:\Program Files\CMake\bin\ctest.exe"
set "GODOT=%~1"
if "%GODOT%"=="" set "GODOT=C:\Users\Riza Wahyu Nugraha\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
call "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat" || exit /b 1
"%CMAKE%" -S "%ROOT%" -B "%ROOT%\build\native" -G "Ninja Multi-Config" -DCMAKE_MAKE_PROGRAM=C:/mingw64/bin/ninja.exe -DCMAKE_C_COMPILER=cl -DCMAKE_CXX_COMPILER=cl -DGODOT_EXE="%GODOT%" || exit /b 1
for %%C in (Debug Release) do (
  "%CMAKE%" --build "%ROOT%\build\native" --config %%C || exit /b 1
  "%CTEST%" --test-dir "%ROOT%\build\native" -C %%C --output-on-failure || exit /b 1
)
echo ENTELECHY 0.1.5 BUILD+TEST ALL OK
