@echo off
setlocal
set "ENGINE=D:\TOOLS\Godat\Godot_v4.7.2-stable_win64.exe"
if not exist "%ENGINE%" set "ENGINE=godot"
pushd "%~dp0"
start "" "%ENGINE%" --path .
popd
