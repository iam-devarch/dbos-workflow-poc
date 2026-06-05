#!/bin/bash
# ============================================================
# MAC — BULK APPROVE all loans and mortgages from load test
# Run after 05_load_test.sh
# ============================================================

if [ ! -f /tmp/dbos_load_test_ids.json ]; then
  echo "ERROR: Run 05_load_test.sh first"
  exit 1
fi

ALL_IDS=$(cat /tmp/dbos_load_test_ids.json | jq -r '.[]')

echo "=== Approving Stage 1 for all LOAN and MORT workflows ==="
for ID in $ALL_IDS; do
  if [[ $ID == LOAN* ]] || [[ $ID == MORT* ]]; then
    echo "  Stage 1 → $ID"
    curl -s -X POST "http://localhost:7070/api/approve/$ID/stage1?decision=APPROVED" > /dev/null
  fi
done

echo ""
echo "=== Approving Stage 2 for all MORT workflows ==="
for ID in $ALL_IDS; do
  if [[ $ID == MORT* ]]; then
    echo "  Stage 2 → $ID"
    curl -s -X POST "http://localhost:7070/api/approve/$ID/stage2?decision=APPROVED" > /dev/null
  fi
done

echo ""
echo "Done. Run 07_bulk_status.sh to check results."
