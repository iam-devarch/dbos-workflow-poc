#!/bin/bash
# ============================================================
# MAC — HEALTH CHECK — verify all 4 nodes are up
# Requires: brew install jq
# ============================================================

echo "=== Node 1 (7070) ===" && curl -s http://localhost:7070/api/health | jq
echo "=== Node 2 (7071) ===" && curl -s http://localhost:7071/api/health | jq
echo "=== Node 3 (7072) ===" && curl -s http://localhost:7072/api/health | jq
echo "=== Node 4 (7073) ===" && curl -s http://localhost:7073/api/health | jq
