# DBOS Workflow POC

A proof-of-concept demonstrating durable workflow execution using [DBOS Transact](https://docs.dbos.dev/java/programming-guide) with Spring Boot 3 and PostgreSQL.

## What This Demonstrates

- **Crash recovery** — workflows resume from last completed step after app restart
- **Human approval gates** — workflows pause and wait for external approval signals
- **Multi-node coordination** — multiple app instances share one Postgres and DBOS coordinates across them
- **No extra infra** — just Postgres; no Kafka, no Temporal cluster, no message broker

## Workflows

| Workflow | Steps | Approvals |
|---|---|---|
| Order Processing | 4 steps | None |
| Loan Approval | 3 steps | 1 (Manager) |
| Mortgage Approval | 4 steps | 2 (Underwriter + Senior Credit Officer) |

## Tech Stack

| Layer | Choice |
|---|---|
| Language | Java 23 |
| Framework | Spring Boot 3.3 |
| Workflow Engine | DBOS Transact 0.8.0 |
| Database | PostgreSQL 17 |
| Migrations | Flyway |
| Build | Maven 3.9+ |

## Quick Start

### Prerequisites

- Java 23
- Maven 3.9+
- Docker Desktop

### 1. Clone and configure

```bash
git clone <repo-url>
cd dbos-workflow-poc
cp .env.template .env
# Edit .env and add your DBOS_CONDUCTOR_KEY from https://console.dbos.dev
```

### 2. Start Postgres (and pgAdmin)

```bash
docker-compose up -d
```

- Postgres available at `localhost:5432`
- pgAdmin available at `http://localhost:5050` (login: `admin@dbos.dev` / `admin`)

### 3. Build

```bash
mvn clean package -DskipTests
```

### 4. Run (Mac/Linux)

```bash
# Make run.sh executable first
chmod +x run.sh

# Start nodes on different ports
./run.sh 7070   # Terminal 1
./run.sh 7071   # Terminal 2
./run.sh 7072   # Terminal 3
./run.sh 7073   # Terminal 4
```

### 4. Run (Windows — use Command Prompt, not PowerShell)

```bat
run.bat 7070   :: Window 1
run.bat 7071   :: Window 2
run.bat 7072   :: Window 3
run.bat 7073   :: Window 4
```

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/orders` | Trigger order workflow |
| POST | `/api/loans` | Trigger loan approval workflow |
| POST | `/api/mortgages` | Trigger mortgage approval workflow |
| POST | `/api/approve/{workflowId}/stage1` | Send stage 1 approval |
| POST | `/api/approve/{workflowId}/stage2` | Send stage 2 approval (mortgage only) |
| GET | `/api/status/{workflowId}` | Get workflow status |
| POST | `/api/loadtest` | Fire concurrent workflows |
| GET | `/api/health` | Health check |

## Demo Scripts

See `run-commands-mac/` for shell scripts and `run-commands-windows/` for bat scripts.

Run in order:
```
01_health_check
02_trigger_single_workflows
03_check_status
04_approve_workflows        ← wait for AWAITING_APPROVAL status first
05_load_test
06_bulk_approve
07_bulk_status
08_crash_recovery_demo
09_postgres_inspect
```

## Crash Recovery Demo

1. Trigger a workflow — note the `workflowId`
2. Watch logs until a step starts executing
3. Kill the app (`Ctrl+C`)
4. Restart the app
5. The workflow resumes from the last completed step — steps already done are **not re-executed**

## Observability

- **DBOS Console**: https://console.dbos.dev — live workflow dashboard
- **pgAdmin**: http://localhost:5050 — direct SQL access to `dbos.workflow_status` table
- **Status API**: `GET /api/status/{workflowId}`

## Environment Variables

| Variable | Description |
|---|---|
| `PGUSER` | Postgres username |
| `PGPASSWORD` | Postgres password |
| `DBOS_SYSTEM_JDBC_URL` | Full JDBC URL to Postgres |
| `DBOS_CONDUCTOR_KEY` | API key from console.dbos.dev |

## Architecture

```
┌─────────────────────────────────────────────┐
│            Spring Boot App (1–4 nodes)       │
│                                             │
│  WorkflowController  →  OrderWorkflowsImpl  │
│                              │              │
│                         DBOS Transact       │
│                              │              │
└──────────────────────────────┼──────────────┘
                               │
                    ┌──────────▼──────────┐
                    │     PostgreSQL 17    │
                    │                     │
                    │  dbos.workflow_status│
                    │  dbos.operation_outputs│
                    │  dbos.notifications  │
                    │  orders (your table) │
                    └─────────────────────┘
                               │
                    ┌──────────▼──────────┐
                    │   DBOS Conductor     │
                    │  console.dbos.dev   │
                    │  (optional, free)   │
                    └─────────────────────┘
```
