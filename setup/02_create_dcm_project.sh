#!/usr/bin/env bash
# =============================================================================
# 02_create_dcm_project.sh
# Registers the DCM project in Snowflake for each target.
#
# Prerequisites:
#   - Snowflake CLI >= 3.16 installed (`snow --version`)
#   - 01_setup_prerequisites.sql has been executed
#   - Connection named 'mySnowhouse' configured in ~/.snowflake/config.toml
#
# Usage:
#   cd codegen/demo_dcm_retail
#   bash setup/02_create_dcm_project.sh
# =============================================================================

set -e

CONNECTION="mySnowhouse"
DEMO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "===================================================="
echo " DCM Retail Demo - Project Registration"
echo "===================================================="
echo "Project directory: $DEMO_DIR"
echo "Connection:        $CONNECTION"
echo ""

# Register the DEV project (runs from the project root where manifest.yml lives)
echo "[1/2] Registering DEV project..."
snow dcm create DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV \
    -c "$CONNECTION" \
    --project-dir "$DEMO_DIR"

echo ""
echo "[2/2] Registering PROD project..."
snow dcm create DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE \
    -c "$CONNECTION" \
    --project-dir "$DEMO_DIR"

echo ""
echo "===================================================="
echo " Projects registered successfully."
echo " Next step: bash setup/03_deploy.sh"
echo "===================================================="
