#!/bin/bash
# ============================================================
# MAC — BULK STATUS — check all load test workflow statuses
# ============================================================

if [ ! -f /tmp/dbos_load_test_ids.json ]; then
  echo "ERROR: Run 05_load_test.sh first"
  exit 1
fi

ALL_IDS=$(cat /tmp/dbos_load_test_ids.json | jq -r '.[]')

echo "=== Workflow Statuses ==="
for ID in $ALL_IDS; do
  STATUS=$(curl -s "http://localhost:7070/api/status/$ID" | jq -r '.status')
  echo "  $ID → $STATUS"
done
