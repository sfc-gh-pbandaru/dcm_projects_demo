#!/usr/bin/env bash
# =============================================================================
# 03_deploy.sh
# Full demo deploy workflow:
#   1. Analyze  - validate definitions and resolve dependencies
#   2. Plan     - preview all CREATE/ALTER/DROP operations
#   3. Deploy   - apply changes to Snowflake (requires confirmation)
#
# Usage:
#   cd codegen/demo_dcm_retail
#   bash setup/03_deploy.sh [--target DEV|PROD]
#
# Flags:
#   --target  Target from manifest.yml (default: DEV)
#   --dry-run Run analyze + plan only, skip deploy
# =============================================================================

set -e

CONNECTION="mySnowhouse"
TARGET="DEV"
DRY_RUN=false
DEMO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# Parse args
while [[ $# -gt 0 ]]; do
    case $1 in
        --target) TARGET="$2"; shift 2 ;;
        --dry-run) DRY_RUN=true; shift ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

PROJECT_ID="DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV"
if [[ "$TARGET" == "PROD" ]]; then
    PROJECT_ID="DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE"
fi

echo "===================================================="
echo " DCM Retail Demo - Deploy Pipeline"
echo " Target:  $TARGET  ($PROJECT_ID)"
echo " Dry-run: $DRY_RUN"
echo "===================================================="
echo ""

# ---- STEP 1: Analyze --------------------------------------------------------
echo "[1/3] Running analyze..."
snow dcm raw-analyze "$PROJECT_ID" \
    -c "$CONNECTION" \
    --target "$TARGET" \
    --project-dir "$DEMO_DIR"
echo "✓ Analyze complete"
echo ""

# ---- STEP 2: Plan -----------------------------------------------------------
echo "[2/3] Running plan..."
snow dcm plan "$PROJECT_ID" \
    -c "$CONNECTION" \
    --target "$TARGET" \
    --project-dir "$DEMO_DIR"
echo "✓ Plan complete - review out/plan/plan_result.json before continuing"
echo ""

if [[ "$DRY_RUN" == true ]]; then
    echo "Dry-run mode: skipping deploy."
    exit 0
fi

# ---- STEP 3: Deploy (with confirmation) ------------------------------------
echo "[3/3] Ready to deploy to $TARGET."
read -p "  Proceed with deploy? (y/N): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Deploy cancelled."
    exit 0
fi

snow dcm deploy "$PROJECT_ID" \
    -c "$CONNECTION" \
    --target "$TARGET" \
    --project-dir "$DEMO_DIR" \
    --alias "demo-$(date +%Y%m%d-%H%M%S)"

echo ""
echo "===================================================="
echo " Deploy complete!"
echo " Next step: bash setup/04_seed_data.sh"
echo "===================================================="
