#!/bin/bash
# CI lint gate: exits 1 on any Verilator ERROR (not "Exiting due to warnings")
set -e

BASEDIR="$(cd "$(dirname "$0")/.." && pwd)"
M2_RTL="$BASEDIR/firmware/rtl"
M1_RTL="$BASEDIR/module1_firmware/rtl"

# Activate venv if not already active
if [ -z "$TDAQEC_ENV_ACTIVE" ]; then
    source "$BASEDIR/verification/env.sh" || exit 1
fi

INCLUDES="-I$M2_RTL -I$M1_RTL"
FAIL=0
PASS=0

for f in "$M2_RTL"/*.sv "$M1_RTL"/*.sv; do
    [ -f "$f" ] || continue
    BASE=$(basename "$f")
    ERRORS=$(verilator --lint-only -Wall $INCLUDES "$f" 2>&1 | grep "^%Error" | grep -v "Exiting due to" || true)
    if [ -n "$ERRORS" ]; then
        echo "FAIL: $BASE"
        echo "$ERRORS"
        FAIL=$((FAIL + 1))
    else
        echo "PASS: $BASE"
        PASS=$((PASS + 1))
    fi
done

for top in "$M2_RTL/qcraft_fpga_top.sv" "$M1_RTL/module1_top.sv"; do
    BASE=$(basename "$top")
    ERRORS=$(verilator --lint-only -Wall $INCLUDES "$top" 2>&1 | grep "^%Error" | grep -v "Exiting due to" || true)
    if [ -n "$ERRORS" ]; then
        echo "FAIL: $BASE (integration)"
        echo "$ERRORS"
        FAIL=$((FAIL + 1))
    else
        echo "PASS: $BASE (integration)"
        PASS=$((PASS + 1))
    fi
done

echo ""
echo "========================================"
echo "  Lint Summary: $PASS PASS, $FAIL FAIL"
echo "========================================"

[ $FAIL -eq 0 ] || exit 1