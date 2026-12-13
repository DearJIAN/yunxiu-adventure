@echo off
setlocal
set "ENGINE=%GODOT_EXE%"
if not defined ENGINE set "ENGINE=D:\TOOLS\Godat\Godot_v4.7.2-stable_win64.exe"
if not exist "%ENGINE%" for %%I in (godot.exe) do set "ENGINE=%%~$PATH:I"
if not exist "%ENGINE%" (
  echo Godot 4.7 not found. Set GODOT_EXE or open project.godot in the editor.
  if /i not "%~1"=="--check" pause
  exit /b 1
)
pushd "%~dp0" || exit /b 1
set "CONSOLE=%ENGINE:.exe=_console.exe%"
if not exist "%CONSOLE%" set "CONSOLE=%ENGINE%"
if not exist ".godot\acceptance" mkdir ".godot\acceptance"
echo Checking local assets...
start "" /wait /b "%CONSOLE%" --headless --path . --import > ".godot\acceptance\startup.log" 2>&1
if errorlevel 1 goto failed
findstr /R /C:"^ERROR:" /C:"^SCRIPT ERROR:" ".godot\acceptance\startup.log" >nul && goto failed
if /i "%~1"=="--check" goto done
start "" "%ENGINE%" --path .
:done
popd
exit /b 0
:failed
type ".godot\acceptance\startup.log"
popd
if /i not "%~1"=="--check" pause
exit /b 1
