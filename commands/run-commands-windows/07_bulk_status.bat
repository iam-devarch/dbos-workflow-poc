@echo off
REM ============================================================
REM WINDOWS — BULK STATUS — check all load test workflow statuses
REM Run after 05_load_test.bat
REM ============================================================

IF NOT EXIST "%TEMP%\dbos_load_test_ids.json" (
    echo ERROR: Run 05_load_test.bat first to generate workflow IDs.
    pause
    exit /b 1
)

echo === Workflow Statuses ===
powershell -Command "$ids = Get-Content '%TEMP%\dbos_load_test_ids.json' | ConvertFrom-Json; foreach ($id in $ids) { $resp = curl -s \"http://localhost:7070/api/status/$id\"; $status = ($resp | ConvertFrom-Json).status; Write-Host \"  $id -> $status\" }"

pause
