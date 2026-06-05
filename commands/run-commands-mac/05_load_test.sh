#!/bin/bash
# ============================================================
# MAC — LOAD TEST — 60 concurrent workflows across 4 nodes
# 5 orders + 5 loans + 5 mortgages per node = 15 per node
# ============================================================

echo "=== Firing load test on Node 1 (7070) ==="
RESP1=$(curl -s -X POST "http://localhost:7070/api/loadtest?orders=5&loans=5&mortgages=5")
echo $RESP1 | jq '{launched: .launched}'

echo ""
echo "=== Firing load test on Node 2 (7071) ==="
RESP2=$(curl -s -X POST "http://localhost:7071/api/loadtest?orders=5&loans=5&mortgages=5")
echo $RESP2 | jq '{launched: .launched}'

echo ""
echo "=== Firing load test on Node 3 (7072) ==="
RESP3=$(curl -s -X POST "http://localhost:7072/api/loadtest?orders=5&loans=5&mortgages=5")
echo $RESP3 | jq '{launched: .launched}'

echo ""
echo "=== Firing load test on Node 4 (7073) ==="
RESP4=$(curl -s -X POST "http://localhost:7073/api/loadtest?orders=5&loans=5&mortgages=5")
echo $RESP4 | jq '{launched: .launched}'

# Save all IDs for bulk approve/status scripts
ALL_IDS=$(echo "$RESP1 $RESP2 $RESP3 $RESP4" | jq -s '[.[].workflowIds[]]')
echo $ALL_IDS > /tmp/dbos_load_test_ids.json
echo ""
echo "Total launched: $(echo $ALL_IDS | jq 'length')"
echo "IDs saved to /tmp/dbos_load_test_ids.json"
