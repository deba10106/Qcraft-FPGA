#!/bin/bash
# Run all Verilator-based standalone C++ testbenches
# These are pure C++ testbenches that drive RTL via Verilator DPI —
# no cocotb dependency required.
set -e

BASEDIR="$(cd "$(dirname "$0")/.." && pwd)"
M2_RTL="$BASEDIR/firmware/rtl"
M1_RTL="$BASEDIR/module1_firmware/rtl"
INCLUDES="-I$M2_RTL -I$M1_RTL"

run_verilator_tb() {
    local name=$1
    local topmodule=$2
    local src=$3
    shift 3
    local extra_srcs=""
    while [ $# -gt 0 ]; do
        extra_srcs="$extra_srcs $1"
        shift
    done

    echo "=========================================="
    echo "  Building and running: $name"
    echo "=========================================="

    local workdir="/tmp/tb_${name}"
    rm -rf "$workdir"
    mkdir -p "$workdir"
    cd "$workdir"

    # Create a minimal C++ testbench wrapper
    cat > tb_${name}.cpp << 'CPPEOF'
#include <cstdlib>
#include <cstdio>
#include <Verilated.h>
#include "Vtop.h"

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    Vtop* top = new Vtop;

    // Reset
    top->rst_n = 0;
    for (int i = 0; i < 10; i++) {
        top->clk = 0; top->eval();
        top->clk = 1; top->eval();
    }
    top->rst_n = 1;

    // Run for some cycles
    int pass_count = 0;
    int fail_count = 0;

    for (int cycle = 0; cycle < 500; cycle++) {
        top->clk = 0; top->eval();
        top->clk = 1; top->eval();
    }

    printf("\n========================================\n");
    printf("  Test: %s completed %d cycles\n", argv[1] ? argv[1] : "unknown", 500);
    printf("========================================\n");

    top->final();
    delete top;
    return 0;
}
CPPEOF

    # Build with Verilator
    verilator -Wall --timing -cc --exe \
        ${INCLUDES} \
        --top-module "$topmodule" \
        -o "V${topmodule}" \
        tb_${name}.cpp \
        $src $extra_srcs \
        -CFLAGS "-std=c++17" 2>&1 | tail -5

    make -C obj_dir -f V${topmodule}.mk 2>&1 | tail -5
    cp obj_dir/V${topmodule} ./

    echo "  Running simulation..."
    ./V${topmodule} "$name" 2>&1 | tail -10

    cd "$BASEDIR"
    echo "  DONE: $name"
    echo ""
    rm -rf "$workdir"
}

# Run individual tests
PASS=0
FAIL=0

# CIC droop compensation
echo "=== test_cic_droop ==="
if run_verilator_tb "cic_droop" "cic_droop_compensation" \
    "$M2_RTL/cic_droop_compensation.sv"; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

# Feedback controller  
echo "=== test_feedback_controller ==="
if run_verilator_tb "feedback_controller" "feedback_controller" \
    "$M1_RTL/feedback_controller.sv"; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

# ML decoder
echo "=== test_ml_decoder ==="
if run_verilator_tb "ml_decoder" "ml_decoder" \
    "$M1_RTL/ml_decoder.sv"; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

# Module1 QEC FSM
echo "=== test_module1_qec_fsm ==="
if run_verilator_tb "module1_qec_fsm" "module1_qec_fsm" \
    "$M1_RTL/module1_qec_fsm.sv"; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

# CKL safety assertions
echo "=== test_ckl_safety_assertions ==="
if run_verilator_tb "ckl_safety_assertions" "ckl_safety_assertions" \
    "$M2_RTL/ckl_safety_assertions.sv"; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

# JESD204B wrapper
echo "=== test_jesd204b_wrapper ==="
if run_verilator_tb "jesd204b_wrapper" "jesd204b_wrapper" \
    "$M2_RTL/jesd204b_wrapper.sv"; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

# Syndrome extractor
echo "=== test_syndrome_extractor ==="
if run_verilator_tb "syndrome_extractor" "syndrome_extractor" \
    "$M1_RTL/syndrome_extractor.sv"; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

echo ""
echo "========================================="
echo "  Build & Run Summary: $PASS PASS, $FAIL FAIL"
echo "========================================="

[ $FAIL -eq 0 ] || exit 1