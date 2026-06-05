@echo off
IF NOT EXIST "%TEMP%\dbos_loan_001_id.txt" (
    echo ERROR: Run 02_trigger_single_workflows.bat first
    pause & exit /b 1
)
SET /p LOAN_ID=<%TEMP%\dbos_loan_001_id.txt
SET /p MORT_ID=<%TEMP%\dbos_mort_001_id.txt

echo === Status: Loan (%LOAN_ID%) ===
curl -s "http://localhost:7070/api/status/%LOAN_ID%" | jq

echo.
echo === Status: Mortgage (%MORT_ID%) ===
curl -s "http://localhost:7070/api/status/%MORT_ID%" | jq
pause