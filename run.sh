#!/bin/bash
# ============================================================
# MAC / LINUX — Start DBOS POC node
# Usage: ./run.sh [PORT]
# Default port: 7070
# Examples:
#   ./run.sh        → starts on 7070
#   ./run.sh 7071   → starts on 7071
#   ./run.sh 7072   → starts on 7072
#   ./run.sh 7073   → starts on 7073
# ============================================================

PORT=${1:-7070}

export PGUSER=postgres
export PGPASSWORD=dbos
export DBOS_SYSTEM_JDBC_URL=jdbc:postgresql://localhost:5432/dbos_poc
export DBOS_CONDUCTOR_KEY="REPLACE_WITH_YOUR_KEY"

echo "Starting DBOS POC node on port $PORT ..."
mvn spring-boot:run -Dspring-boot.run.arguments="--server.port=$PORT"
