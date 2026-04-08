#!/usr/bin/env bash
# =============================================================================
# 04_seed_data.sh
# Loads sample data into RAW tables to power the dynamic tables and views.
#
# Usage:
#   cd codegen/demo_dcm_retail
#   bash setup/04_seed_data.sh
# =============================================================================

set -e

CONNECTION="mySnowhouse"
DEMO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "===================================================="
echo " DCM Retail Demo - Seed Data Load"
echo "===================================================="

for sql_file in "$DEMO_DIR/data/seed_products.sql" \
                "$DEMO_DIR/data/seed_customers.sql" \
                "$DEMO_DIR/data/seed_orders.sql"; do
    echo "Loading: $(basename $sql_file)..."
    snow sql -f "$sql_file" -c "$CONNECTION"
    echo "✓ Done"
done

echo ""
echo "===================================================="
echo " Seed data loaded successfully."
echo " Dynamic tables will refresh per their TARGET_LAG."
echo " Query the SERVE layer views to verify:"
echo "   SELECT * FROM DCM_DEMO_DB.SERVE.V_SALES_SUMMARY LIMIT 10;"
echo "   SELECT * FROM DCM_DEMO_DB.SERVE.V_TOP_CUSTOMERS LIMIT 10;"
echo "===================================================="
