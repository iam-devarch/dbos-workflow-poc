@echo off
REM ============================================================
REM WINDOWS — CRASH RECOVERY DEMO
REM Proves DBOS resumes orphaned workflows on surviving nodes
REM ============================================================

echo === STEP 1: Fire workflows on Node 2 (7071) ===
curl -s -X POST "http://localhost:7071/api/loadtest?orders=3&loans=3&mortgages=2" > %TEMP%\dbos_crash_demo.json
type %TEMP%\dbos_crash_demo.json | jq "{launched: .launched, workflowIds: .workflowIds}"

echo.
echo === STEP 2: Waiting 5 seconds for steps to start ===
timeout /t 5 /nobreak

echo.
echo === STEP 3: KILL NODE 2 NOW ===
echo   Go to the Command Prompt running "run.bat 7071" and press Ctrl+C
echo.
pause

echo.
echo === STEP 4: Statuses — Node 1 picks up orphaned workflows ===
powershell -Command "$ids = (Get-Content '%TEMP%\dbos_crash_demo.json' | ConvertFrom-Json).workflowIds; foreach ($id in $ids) { $resp = curl -s \"http://localhost:7070/api/status/$id\"; $status = ($resp | ConvertFrom-Json).status; Write-Host \"  $id -> $status\" }"

echo.
echo === STEP 5: Restart Node 2 ===
echo   Open a new Command Prompt in the project root and run: run.bat 7071
pause
