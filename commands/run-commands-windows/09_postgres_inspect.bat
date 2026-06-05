@echo off
REM ============================================================
REM WINDOWS — POSTGRES INSPECT — query DBOS system tables
REM Shows all workflow state as plain SQL — no black box
REM ============================================================

echo === All workflows (last 50) ===
docker exec -it dbos-postgres psql -U postgres -d dbos_poc -c "SELECT workflow_uuid, name, status, to_timestamp(created_at/1000) AS created_at FROM dbos.workflow_status ORDER BY created_at DESC LIMIT 50;"

echo.
echo === Workflow counts by status ===
docker exec -it dbos-postgres psql -U postgres -d dbos_poc -c "SELECT status, COUNT(*) as total FROM dbos.workflow_status GROUP BY status ORDER BY total DESC;"

echo.
echo === Step-level checkpoints (last 20) ===
docker exec -it dbos-postgres psql -U postgres -d dbos_poc -c "SELECT workflow_uuid, function_id, function_name FROM dbos.operation_outputs ORDER BY workflow_uuid, function_id LIMIT 20;"

echo.
echo === Business orders table ===
docker exec -it dbos-postgres psql -U postgres -d dbos_poc -c "SELECT * FROM orders LIMIT 20;"

pause
