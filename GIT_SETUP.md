# Git Repository Setup — DCM Retail Demo

This guide sets up a local git repository for the demo project so you can show version-controlled infrastructure-as-code during the presentation.

---

## Prerequisites

- Git installed (`git --version`)
- Snowflake CLI >= 3.16 (`snow --version`)
- Active connection `mySnowhouse` in `~/.snowflake/config.toml`

---

## 1. Initialize the Git Repository

```bash
cd /path/to/codegen/demo_dcm_retail

git init
git add .
git commit -m "feat: initial DCM retail pipeline project"
```

---

## 2. Verify the Structure

```bash
git log --oneline
git ls-files
```

Expected output:
```
manifest.yml
sources/definitions/analytics.sql
sources/definitions/infrastructure.sql
sources/definitions/serve.sql
sources/definitions/tables.sql
sources/definitions/tasks.sql
data/seed_customers.sql
data/seed_orders.sql
data/seed_products.sql
setup/01_setup_prerequisites.sql
setup/02_create_dcm_project.sh
setup/03_deploy.sh
setup/04_seed_data.sh
setup/05_teardown.sql
```

---

## 3. Add .gitignore

```bash
cat > .gitignore << 'EOF'
# DCM plan/analyze output
out/

# Shell script logs
*.log

# macOS
.DS_Store
EOF

git add .gitignore
git commit -m "chore: add .gitignore"
```

---

## 4. Run the Full Demo Workflow

### Step 1 — Bootstrap prerequisites in Snowflake

```bash
snow sql -f setup/01_setup_prerequisites.sql -c mySnowhouse
```

### Step 2 — Register the DCM project

```bash
bash setup/02_create_dcm_project.sh
```

### Step 3 — Analyze, Plan, Deploy (DEV)

```bash
bash setup/03_deploy.sh --target DEV
```

### Step 4 — Load seed data

```bash
bash setup/04_seed_data.sh
```

### Step 5 — Query the SERVE layer

```sql
-- Run in Snowsight or via CLI:
SELECT * FROM DCM_DEMO_DB.SERVE.V_SALES_SUMMARY LIMIT 20;
SELECT * FROM DCM_DEMO_DB.SERVE.V_TOP_CUSTOMERS LIMIT 10;
SELECT * FROM DCM_DEMO_DB.SERVE.V_PRODUCT_PERFORMANCE;
```

---

## 5. Demonstrate a Change (Live Git Workflow)

This is the core "aha moment" for the demo — show DCM detecting and applying only the delta.

### Add a column to ORDERS

Edit `sources/definitions/tables.sql`. Find the `DEFINE TABLE DCM_DEMO_DB.RAW.ORDERS` block and add a new column before the closing `)`:

```sql
    DISCOUNT_PCT    NUMBER(5,2)     DEFAULT 0
```

### Commit the change

```bash
git add sources/definitions/tables.sql
git commit -m "feat: add DISCOUNT_PCT column to RAW.ORDERS"
git log --oneline
```

### Run plan — show only the delta

```bash
snow dcm plan DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV \
    -c mySnowhouse --target DEV --project-dir .
```

Expected plan output:
```
ALTER TABLE  DCM_DEMO_DB.RAW.ORDERS  ADD COLUMN DISCOUNT_PCT NUMBER(5,2)
```

### Deploy the change

```bash
snow dcm deploy DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV \
    -c mySnowhouse --target DEV --project-dir . \
    --alias "demo-add-discount-col"
```

---

## 6. Show Deployment History

```bash
snow dcm list -c mySnowhouse
snow dcm describe DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV -c mySnowhouse
```

Or in SQL:
```sql
SHOW DCM PROJECTS IN SCHEMA DCM_DEMO_DB.PROJECTS;
DESCRIBE DCM PROJECT DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV;
```

---

## 7. Optional — Push to Remote (GitHub/GitLab)

```bash
# Create a new repo on GitHub, then:
git remote add origin https://github.com/<your-org>/dcm-retail-demo.git
git branch -M main
git push -u origin main
```

This enables the CI/CD pattern shown in the presentation slides.

---

## 8. Teardown After Demo

```bash
snow sql -f setup/05_teardown.sql -c mySnowhouse
```

This drops all demo objects from Snowflake cleanly.

---

## Demo Talking Points Cheatsheet

| Moment | What to show |
|--------|-------------|
| "Infrastructure as code" | `git log --oneline` — infra tracked like app code |
| "Declarative, not imperative" | `tables.sql` — DEFINE keyword, describe desired state |
| "Dependency resolution" | `snow dcm raw-analyze` — shows the DAG automatically |
| "Preview before apply" | `snow dcm plan` — only the delta, safe to review |
| "Multi-environment" | `manifest.yml` — one file, DEV vs PROD via templating |
| "Change management" | Edit a column, `git commit`, `plan` shows exactly 1 ALTER |
| "History tracking" | `--alias` on deploy, `DESCRIBE DCM PROJECT` |
| "Auto task handling" | Mention: DCM suspends/resumes task graph automatically |
