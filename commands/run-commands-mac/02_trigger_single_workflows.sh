#!/bin/bash
echo "=== Trigger Order on Node 1 ==="
curl -s -X POST "http://localhost:7070/api/orders" | jq

echo ""
echo "=== Trigger Loan on Node 2 ==="
LOAN_RESP=$(curl -s -X POST "http://localhost:7071/api/loans")
echo $LOAN_RESP | jq
LOAN_WF_ID=$(echo $LOAN_RESP | jq -r '.workflowId')
echo ">>> Use this ID for approvals: $LOAN_WF_ID"
echo $LOAN_WF_ID > /tmp/dbos_loan_001_id.txt

echo ""
echo "=== Trigger Mortgage on Node 3 ==="
MORT_RESP=$(curl -s -X POST "http://localhost:7072/api/mortgages")
echo $MORT_RESP | jq
MORT_WF_ID=$(echo $MORT_RESP | jq -r '.workflowId')
echo ">>> Use this ID for approvals: $MORT_WF_ID"
echo $MORT_WF_ID > /tmp/dbos_mort_001_id.txt