#!/bin/bash
if [ ! -f /tmp/dbos_loan_001_id.txt ] || [ ! -f /tmp/dbos_mort_001_id.txt ]; then
  echo "ERROR: Run 02_trigger_single_workflows.sh first"
  exit 1
fi

LOAN_ID=$(cat /tmp/dbos_loan_001_id.txt)
MORT_ID=$(cat /tmp/dbos_mort_001_id.txt)

echo "=== Status: Loan ==="
curl -s "http://localhost:7070/api/status/$LOAN_ID" | jq

echo ""
echo "=== Status: Mortgage ==="
curl -s "http://localhost:7070/api/status/$MORT_ID" | jq