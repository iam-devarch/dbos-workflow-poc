@echo off
REM ============================================================
REM WINDOWS — START 4 NODES
REM Open 4 separate Command Prompt or PowerShell windows.
REM Run one command per window from the project root folder.
REM
REM Prerequisites (install once):
REM   winget install Microsoft.OpenJDK.23
REM   winget install Apache.Maven
REM   winget install Docker.DockerDesktop
REM   winget install jqlang.jq
REM   (restart terminal after each install)
REM ============================================================

REM Window 1 — Node 1
REM run.bat 7070

REM Window 2 — Node 2
REM run.bat 7071

REM Window 3 — Node 3
REM run.bat 7072

REM Window 4 — Node 4
REM run.bat 7073

echo Open 4 Command Prompt windows and run the commands above from the project root.
echo All 4 nodes share the same Postgres. DBOS coordinates workflows across them.
pause
