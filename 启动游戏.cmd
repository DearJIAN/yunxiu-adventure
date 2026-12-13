@echo off
where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is required. Install Node.js 22 or later, then run this file again.
  pause
  exit /b 1
)
node "%~dp0start.cjs"
if errorlevel 1 pause
