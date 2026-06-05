#!/bin/bash
if [ ! -f /tmp/dbos_loan_001_id.txt ] || [ ! -f /tmp/dbos_mort_001_id.txt ]; then
  echo "ERROR: Run 02_trigger_single_workflows.sh first"
  exit 1
fi

LOAN_ID=$(cat /tmp/dbos_loan_001_id.txt)
MORT_ID=$(cat /tmp/dbos_mort_001_id.txt)

echo "=== Approve Loan Stage 1 (ID: $LOAN_ID) ==="
curl -s -X POST "http://localhost:7070/api/approve/$LOAN_ID/stage1?decision=APPROVED" | jq

echo ""
echo "=== Approve Mortgage Stage 1 - Underwriter (ID: $MORT_ID) ==="
curl -s -X POST "http://localhost:7070/api/approve/$MORT_ID/stage1?decision=APPROVED" | jq

echo ""
echo "=== Approve Mortgage Stage 2 - Senior Credit Officer (ID: $MORT_ID) ==="
echo "=== Run this AFTER risk assessment step completes ==="
curl -s -X POST "http://localhost:7070/api/approve/$MORT_ID/stage2?decision=APPROVED" | jq