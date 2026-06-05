@echo off
IF NOT EXIST "%TEMP%\dbos_loan_001_id.txt" (
    echo ERROR: Run 02_trigger_single_workflows.bat first
    pause & exit /b 1
)
SET /p LOAN_ID=<%TEMP%\dbos_loan_001_id.txt
SET /p MORT_ID=<%TEMP%\dbos_mort_001_id.txt

echo === Approve Loan Stage 1 (%LOAN_ID%) ===
curl -s -X POST "http://localhost:7070/api/approve/%LOAN_ID%/stage1?decision=APPROVED" | jq

echo.
echo === Approve Mortgage Stage 1 - Underwriter (%MORT_ID%) ===
curl -s -X POST "http://localhost:7070/api/approve/%MORT_ID%/stage1?decision=APPROVED" | jq

echo.
echo === Approve Mortgage Stage 2 - Senior Credit Officer (%MORT_ID%) ===
echo === Run this AFTER risk assessment step completes ===
curl -s -X POST "http://localhost:7070/api/approve/%MORT_ID%/stage2?decision=APPROVED" | jq
pause