@echo off
REM ============================================================
REM WINDOWS — BULK APPROVE all loans and mortgages from load test
REM Run after 05_load_test.bat
REM
REM NOTE: Windows CMD does not support bash-style for loops with
REM string prefix matching. This script uses PowerShell inline
REM to process the JSON IDs correctly.
REM ============================================================

IF NOT EXIST "%TEMP%\dbos_load_test_ids.json" (
    echo ERROR: Run 05_load_test.bat first to generate workflow IDs.
    pause
    exit /b 1
)

echo === Approving Stage 1 for all LOAN and MORT workflows ===
powershell -Command "$ids = Get-Content '%TEMP%\dbos_load_test_ids.json' | ConvertFrom-Json; foreach ($id in $ids) { if ($id -like 'LOAN*' -or $id -like 'MORT*') { Write-Host \"  Stage 1 -> $id\"; curl -s -X POST \"http://localhost:7070/api/approve/$id/stage1?decision=APPROVED\" | Out-Null } }"

echo.
echo === Approving Stage 2 for all MORT workflows ===
powershell -Command "$ids = Get-Content '%TEMP%\dbos_load_test_ids.json' | ConvertFrom-Json; foreach ($id in $ids) { if ($id -like 'MORT*') { Write-Host \"  Stage 2 -> $id\"; curl -s -X POST \"http://localhost:7070/api/approve/$id/stage2?decision=APPROVED\" | Out-Null } }"

echo.
echo Done. Run 07_bulk_status.bat to check results.
pause
