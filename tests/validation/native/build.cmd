@echo off
rem VAL-F build: Kitware CMake + Ninja Multi-Config inside MSVC env. Local only.
setlocal
set "HERE=%~dp0"
set "CMAKE=C:\Program Files\CMake\bin\cmake.exe"
set "CTEST=C:\Program Files\CMake\bin\ctest.exe"
set "GODOT=C:\Users\Riza Wahyu Nugraha\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
call "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat" || exit /b 1
"%CMAKE%" -S "%HERE%." -B "%HERE%build\msvc" -G "Ninja Multi-Config" -DCMAKE_MAKE_PROGRAM=C:/mingw64/bin/ninja.exe -DCMAKE_C_COMPILER=cl -DCMAKE_CXX_COMPILER=cl -DGODOT_EXE="%GODOT%" || exit /b 1
for %%C in (Debug Release) do (
  "%CMAKE%" --build "%HERE%build\msvc" --config %%C || exit /b 1
  "%CTEST%" --test-dir "%HERE%build\msvc" -C %%C --output-on-failure || exit /b 1
)
echo VAL-F BUILD+TEST ALL OK
