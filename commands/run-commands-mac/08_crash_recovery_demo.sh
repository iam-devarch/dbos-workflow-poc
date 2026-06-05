#!/bin/bash
# ============================================================
# MAC — CRASH RECOVERY DEMO
# ============================================================

echo "=== STEP 1: Fire workflows on Node 2 (7071) ==="
RESP=$(curl -s -X POST "http://localhost:7071/api/loadtest?orders=3&loans=3&mortgages=2")
echo $RESP | jq '{launched: .launched, workflowIds: .workflowIds}'
echo $RESP | jq '[.workflowIds[]]' > /tmp/dbos_crash_demo_ids.json

echo ""
echo "=== STEP 2: Waiting 5 seconds for steps to start ==="
sleep 5

echo ""
echo "=== STEP 3: KILL NODE 2 NOW ==="
echo "  Go to the terminal running './run.sh 7071' and press Ctrl+C"
echo ""
read -p "Press ENTER here once Node 2 is killed..."

echo ""
echo "=== STEP 4: Statuses (Node 1 picks up orphaned workflows) ==="
ALL_IDS=$(cat /tmp/dbos_crash_demo_ids.json | jq -r '.[]')
for ID in $ALL_IDS; do
  STATUS=$(curl -s "http://localhost:7070/api/status/$ID" | jq -r '.status')
  echo "  $ID → $STATUS"
done

echo ""
echo "=== STEP 5: Restart Node 2: ./run.sh 7071 ==="
