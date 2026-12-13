@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
  echo Install the backend dependencies using the README first.
  exit /b 1
)
start "VidyaAI API" /D "%~dp0backend" cmd /k run_backend.bat
start "VidyaAI Dashboard" /D "%~dp0dashboard" cmd /k npm start
