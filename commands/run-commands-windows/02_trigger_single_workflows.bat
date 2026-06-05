@echo off
echo === Trigger Order on Node 1 ===
curl -s -X POST "http://localhost:7070/api/orders" | jq

echo.
echo === Trigger Loan on Node 2 ===
curl -s -X POST "http://localhost:7071/api/loans" > %TEMP%\loan_resp.json
type %TEMP%\loan_resp.json | jq
powershell -Command "(Get-Content '%TEMP%\loan_resp.json' | ConvertFrom-Json).workflowId" > %TEMP%\dbos_loan_001_id.txt
echo Loan workflow ID saved. Use it in 04_approve_workflows.bat
type %TEMP%\dbos_loan_001_id.txt

echo.
echo === Trigger Mortgage on Node 3 ===
curl -s -X POST "http://localhost:7072/api/mortgages" > %TEMP%\mort_resp.json
type %TEMP%\mort_resp.json | jq
powershell -Command "(Get-Content '%TEMP%\mort_resp.json' | ConvertFrom-Json).workflowId" > %TEMP%\dbos_mort_001_id.txt
echo Mortgage workflow ID saved. Use it in 04_approve_workflows.bat
type %TEMP%\dbos_mort_001_id.txt
pause