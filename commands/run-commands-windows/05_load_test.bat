@echo off
REM ============================================================
REM WINDOWS — LOAD TEST — 60 concurrent workflows across 4 nodes
REM 5 orders + 5 loans + 5 mortgages per node = 15 per node
REM ============================================================

echo === Firing load test on Node 1 (7070) ===
curl -s -X POST "http://localhost:7070/api/loadtest?orders=5&loans=5&mortgages=5" > %TEMP%\resp1.json
type %TEMP%\resp1.json | jq "{launched: .launched}"

echo.
echo === Firing load test on Node 2 (7071) ===
curl -s -X POST "http://localhost:7071/api/loadtest?orders=5&loans=5&mortgages=5" > %TEMP%\resp2.json
type %TEMP%\resp2.json | jq "{launched: .launched}"

echo.
echo === Firing load test on Node 3 (7072) ===
curl -s -X POST "http://localhost:7072/api/loadtest?orders=5&loans=5&mortgages=5" > %TEMP%\resp3.json
type %TEMP%\resp3.json | jq "{launched: .launched}"

echo.
echo === Firing load test on Node 4 (7073) ===
curl -s -X POST "http://localhost:7073/api/loadtest?orders=5&loans=5&mortgages=5" > %TEMP%\resp4.json
type %TEMP%\resp4.json | jq "{launched: .launched}"

REM Merge all workflow IDs into one file for use by bulk approve/status scripts
jq -s "[.[].workflowIds[]]" %TEMP%\resp1.json %TEMP%\resp2.json %TEMP%\resp3.json %TEMP%\resp4.json > %TEMP%\dbos_load_test_ids.json

echo.
echo All IDs saved to %TEMP%\dbos_load_test_ids.json
echo Total launched:
type %TEMP%\dbos_load_test_ids.json | jq "length"

pause
