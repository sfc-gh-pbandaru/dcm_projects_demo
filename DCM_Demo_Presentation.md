# DCM — Database Change Management
## Declarative Infrastructure-as-Code for Snowflake

---

## Agenda

1. The Problem: Managing Snowflake Infrastructure at Scale
2. What is DCM?
3. Core Concepts — DEFINE, idempotency, dependency resolution
4. Supported Object Types
5. Multi-environment with Jinja Templating
6. Live Demo — Retail Analytics Pipeline
7. Git Integration & CI/CD
8. Q&A

---

## The Problem Today

Managing Snowflake infrastructure at scale is painful:

- **Manual DDL scripts** — no guarantee of idempotency
- **No drift detection** — "What's actually deployed vs what's in Git?"
- **Order matters** — must manually manage creation order for dependencies
- **Environment sprawl** — separate scripts for DEV, STAGING, PROD
- **No deployment history** — who deployed what, when?

> Teams spend time on plumbing, not on building data products.

---

## What is DCM?

**Database Change Management (DCM)** is a Snowflake-native declarative infrastructure tool.

You describe the **desired state** of your Snowflake objects.  
DCM figures out what to `CREATE`, `ALTER`, or `DROP` to get there.

```sql
-- You write this:
DEFINE TABLE RETAIL_DB.RAW.ORDERS (
    ORDER_ID   NUMBER NOT NULL,
    ORDER_DATE DATE,
    STATUS     VARCHAR(20) DEFAULT 'PENDING'
)
CHANGE_TRACKING = TRUE;
```

DCM handles: *create it if new, alter it if changed, drop it if removed.*

---

## Key Principles

| Principle | Description |
|-----------|-------------|
| **Declarative** | Describe desired state, not imperative steps |
| **Idempotent** | Same definition = same result every run |
| **Dependency-aware** | Auto-resolves object creation order |
| **Version-controlled** | Lives in Git, works in any CI/CD pipeline |
| **Snowflake-native** | Project is a first-class Snowflake object |
| **Multi-environment** | DEV/PROD from one codebase via Jinja templating |

---

## Supported Object Types

DCM supports **14+ Snowflake object types** via `DEFINE`:

| Layer | Object Types |
|-------|-------------|
| **Infrastructure** | Database, Schema, Warehouse, Internal Stage |
| **Data** | Table, View, Dynamic Table |
| **Orchestration** | Task (with full DAG support) |
| **Functions** | SQL Function, Data Metric Function |
| **Access Control** | Account Role, Database Role, Grants |
| **Governance** | Tag, Authentication Policy, DMF Attachments |

> Demo covers: **Warehouse · Tables · Dynamic Tables · Views · Tasks**

---

## How DCM Works

```
Git Repository
     │
     ▼
 manifest.yml          ← targets, templating config
 sources/definitions/
     ├── infrastructure.sql   ← DEFINE WAREHOUSE, SCHEMA
     ├── tables.sql           ← DEFINE TABLE
     ├── analytics.sql        ← DEFINE DYNAMIC TABLE
     ├── serve.sql            ← DEFINE VIEW
     └── tasks.sql            ← DEFINE TASK
     │
     ▼
snow dcm raw-analyze   ← validate + dependency graph
snow dcm plan          ← preview: CREATE / ALTER / DROP
snow dcm deploy        ← apply to Snowflake
```

Every deployment is tracked as a named alias in the DCM project history.

---

## DEFINE vs CREATE — Side by Side

```sql
-- Standard Snowflake DDL (imperative, not idempotent)
CREATE TABLE IF NOT EXISTS MY_DB.RAW.CUSTOMERS (
    CUSTOMER_ID  NUMBER,
    FULL_NAME    VARCHAR(200)
);

-- DCM Definition (declarative, idempotent, drift-aware)
DEFINE TABLE MY_DB.RAW.CUSTOMERS (
    CUSTOMER_ID  NUMBER,
    FULL_NAME    VARCHAR(200)
);
```

**The only change is the keyword.**  
DCM handles: exists? skip. column added? ALTER. table removed? DROP.

---

## Jinja Templating — One Codebase, Multiple Environments

```yaml
# manifest.yml
templating:
  defaults:
    env_suffix: '_DEV'
    wh_size: 'XSMALL'
  configurations:
    PROD:
      env_suffix: ''
      wh_size: 'SMALL'
```

```sql
-- sources/definitions/infrastructure.sql
DEFINE WAREHOUSE DEMO_WH{{env_suffix}}
WITH
    WAREHOUSE_SIZE = '{{wh_size}}'
    AUTO_SUSPEND = 120
    AUTO_RESUME = TRUE;
```

- DEV deploys → `DEMO_WH_DEV` (XSMALL)
- PROD deploys → `DEMO_WH` (SMALL)

---

## Demo Scenario — Retail Analytics Pipeline

**Five object types, one declarative project:**

```
RAW (Tables)
  CUSTOMERS · PRODUCTS · ORDERS
        │
        ▼
ANALYTICS (Dynamic Tables)
  DT_DAILY_SALES         ← 1-hour refresh
  DT_CUSTOMER_METRICS    ← DOWNSTREAM refresh
        │
        ▼
SERVE (Views)
  V_SALES_SUMMARY · V_TOP_CUSTOMERS · V_PRODUCT_PERFORMANCE
        
PIPELINE (Tasks)
  TSK_NIGHTLY_ROOT → TSK_LOAD_CUSTOMERS ─┐
                   → TSK_LOAD_ORDERS    ─┴→ TSK_PIPELINE_COMPLETE
```

---

## Demo — Step 1: Project Registration

```bash
# One-time: register the DCM project in Snowflake
snow dcm create DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV \
    -c mySnowhouse

# Snowflake now tracks this project as a native object
snow dcm list -c mySnowhouse
```

---

## Demo — Step 2: Analyze (Validate & Dependency Graph)

```bash
snow dcm raw-analyze DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV \
    -c mySnowhouse --target DEV
```

What this does:
- Parses all `DEFINE` statements
- Resolves the dependency graph (Tables → Dynamic Tables → Views → Tasks)
- Catches errors before anything touches production

---

## Demo — Step 3: Plan (Preview Changes)

```bash
snow dcm plan DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV \
    -c mySnowhouse --target DEV
```

Output (first deploy — all CREATEs):
```
CREATE WAREHOUSE    DEMO_WH_DEV
CREATE SCHEMA       DCM_DEMO_DB.RAW
CREATE SCHEMA       DCM_DEMO_DB.ANALYTICS
CREATE TABLE        DCM_DEMO_DB.RAW.ORDERS
CREATE TABLE        DCM_DEMO_DB.RAW.CUSTOMERS
CREATE DYNAMIC TABLE DCM_DEMO_DB.ANALYTICS.DT_DAILY_SALES
CREATE VIEW         DCM_DEMO_DB.SERVE.V_SALES_SUMMARY
CREATE TASK         DCM_DEMO_DB.PIPELINE.TSK_NIGHTLY_ROOT
... (12 operations total)
```

---

## Demo — Step 4: Deploy

```bash
snow dcm deploy DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV \
    -c mySnowhouse --target DEV \
    --alias "demo-initial-deploy"
```

DCM automatically:
- Suspends task graph before changes
- Creates objects in dependency order
- Resumes task graph after deploy
- Tags the deployment with the alias for history

---

## Demo — Step 5: Make a Change (Show Idempotency)

Edit `tables.sql` — add a column to ORDERS:

```sql
DEFINE TABLE DCM_DEMO_DB.RAW.ORDERS (
    ORDER_ID        NUMBER NOT NULL,
    ...
    DISCOUNT_PCT    NUMBER(5,2) DEFAULT 0   -- ← new column
)
```

Plan output:
```
ALTER TABLE  DCM_DEMO_DB.RAW.ORDERS  ADD COLUMN DISCOUNT_PCT NUMBER(5,2)
```

Only the delta is applied. Everything else = no-op.

---

## Demo — Step 6: Query the Results

```sql
-- Weekly sales summary by category
SELECT * FROM DCM_DEMO_DB.SERVE.V_SALES_SUMMARY
ORDER BY SALE_WEEK DESC LIMIT 20;

-- High-value customers (LTV > $1,000)
SELECT * FROM DCM_DEMO_DB.SERVE.V_TOP_CUSTOMERS LIMIT 10;

-- Product revenue ranking
SELECT * FROM DCM_DEMO_DB.SERVE.V_PRODUCT_PERFORMANCE;

-- Task pipeline run history
SELECT * FROM DCM_DEMO_DB.RAW.PIPELINE_LOG ORDER BY STARTED_AT DESC;
```

---

## Git Integration

DCM projects are plain files — they live in Git like application code.

```
demo_dcm_retail/
├── manifest.yml                   ← project config + targets
├── sources/definitions/
│   ├── infrastructure.sql         ← warehouse + schemas
│   ├── tables.sql                 ← raw tables
│   ├── analytics.sql              ← dynamic tables
│   ├── serve.sql                  ← views
│   └── tasks.sql                  ← task DAG
├── data/                          ← seed data (demo only)
└── setup/                         ← bootstrap scripts
```

**CI/CD pattern:**
- PR opened → `snow dcm raw-analyze` (validate)
- PR merged to `main` → `snow dcm plan` (preview)
- Tag/release → `snow dcm deploy --target PROD`

---

## CI/CD with GitHub Actions (Example)

```yaml
# .github/workflows/dcm-deploy.yml
name: DCM Deploy

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install Snowflake CLI
        run: pip install snowflake-cli
      - name: Analyze
        run: snow dcm raw-analyze $PROJECT -c $CONNECTION --target DEV
      - name: Plan
        run: snow dcm plan $PROJECT -c $CONNECTION --target DEV
      - name: Deploy
        run: snow dcm deploy $PROJECT -c $CONNECTION --target DEV --alias "ci-$GITHUB_SHA"
```

---

## Key Benefits Summary

| Challenge | DCM Solution |
|-----------|-------------|
| Drift between Git and Snowflake | `snow dcm plan` shows exact delta |
| Manual creation order | Auto dependency resolution |
| Multiple environments | Jinja templating in manifest.yml |
| Deployment history | `--alias` tracks every deploy |
| Onboarding new infra | `snow dcm list` + `describe` |
| CI/CD integration | Plain CLI, works in any pipeline |
| Task DAG changes | Auto suspend/resume on deploy |
| Column additions | Supported ALTER, no data loss |

---

## What DCM Does NOT Cover

Some objects require companion scripts (not `DEFINE`):

| Object | Approach |
|--------|----------|
| External stages (S3/Azure/GCS) | `post_deploy.sql` |
| Streams & Alerts | `post_deploy.sql` |
| Storage/API Integrations | `pre_deploy.sql` |
| Warehouse grants to Database Roles | Account role bridge + `post_deployment_grants.sql` |

These run as plain SQL before/after `snow dcm deploy`.

---

## Next Steps

1. **Try it now**: `snow dcm create <DB.SCHEMA.PROJECT> -c <connection>`
2. **Adopt existing objects**: `SELECT GET_DDL('TABLE', 'MY_DB.SCHEMA.MY_TABLE')` → convert `CREATE` to `DEFINE`
3. **Add to CI/CD**: Works with GitHub Actions, GitLab CI, Azure DevOps
4. **Snowflake Docs**: search "Database Change Management"

---

## Q&A

**Thank you!**

Demo repo: `codegen/demo_dcm_retail/`  
Run: `bash setup/03_deploy.sh --dry-run` to preview without deploying
