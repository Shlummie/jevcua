@echo off
setlocal
if not exist "%~dp0.venv\Scripts\python.exe" (
  echo Run setup.ps1 first.
  exit /b 1
)
"%~dp0.venv\Scripts\python.exe" "%~dp0jevcua.py" %*
exit /b %errorlevel%
