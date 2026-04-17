#!/bin/bash
# Activate the TDAQEC simulation environment
# Source this file: source verification/env.sh
#
# Prerequisites:
#   python3 -m venv .venv
#   .venv/bin/pip install -r requirements.txt

# BASH_SOURCE works when sourced; fall back to $0 for direct execution
if [ -n "${BASH_SOURCE+x}" ]; then
    THIS="${BASH_SOURCE[0]}"
else
    THIS="$0"
fi

BASEDIR="$(cd "$(dirname "$THIS")/.." && pwd)"
VENV="$BASEDIR/.venv"

if [ ! -d "$VENV" ]; then
    echo "ERROR: Virtual environment not found at $VENV"
    echo "Create it with:"
    echo "  python3 -m venv $VENV"
    echo "  $VENV/bin/pip install -r $BASEDIR/requirements.txt"
    return 1 2>/dev/null || exit 1
fi

# Activate Python venv
source "$VENV/bin/activate"

# Set VERILATOR_ROOT to the pip-installed package location
VR="$VENV/lib/python3.12/site-packages/verilator"
export VERILATOR_ROOT="$VR"

# VERILATOR_BIN_DIR must point to our wrapper that reports correct version
# (the pip verilator_bin binary prints "rev UNKNOWN.REV" which cocotb can't parse)
export VERILATOR_BIN_DIR="$VENV/bin"

# Put our verilator wrapper in PATH
export PATH="$VENV/bin:$PATH"

export TDAQEC_ENV_ACTIVE=1

VERILATOR_VER="$(verilator --version 2>&1 | head -1)"
COCOTB_VER="$(python3 -c 'import cocotb; print(cocotb.__version__)' 2>/dev/null || echo 'not found')"
COCOTB_TEST_VER="$(python3 -c 'import cocotb_test; print(cocotb_test.__version__)' 2>/dev/null || echo 'not found')"
echo "Environment activated:"
echo "  Verilator:    $VERILATOR_VER"
echo "  cocotb:       $COCOTB_VER"
echo "  cocotb-test:  $COCOTB_TEST_VER"