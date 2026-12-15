@echo off
setlocal
cd /d "%~dp0"
title Flaky Test Diagnoser
set "MAVEN_BIN=C:\Users\HP\tools\apache-maven-3.10.0\bin"
if exist "%MAVEN_BIN%\mvn.cmd" set "PATH=%MAVEN_BIN%;%PATH%"

if not exist ".venv\Scripts\python.exe" (
    echo ERROR: Python virtual environment not found.
    pause
    exit /b 1
)

if not exist "app\main.py" (
    echo ERROR: app\main.py not found.
    pause
    exit /b 1
)

echo Starting Flaky Test Diagnoser...
start "Flaky Test Diagnoser Server" "%CD%\.venv\Scripts\python.exe" -m uvicorn app.main:app --host 127.0.0.1 --port 8000

timeout /t 5 /nobreak >nul
start "" "http://127.0.0.1:8000"
exit /b
