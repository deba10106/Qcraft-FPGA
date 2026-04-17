#!/bin/bash
# Run all cocotb tests using Verilator backend
# Usage: ./run_tests.sh [test_name]
#   test_name: ml_decoder | cic_droop | ckl_assertions | feedback | jesd204b | dma | cic_fixedpoint | jesd_async | decoder_e2e | ml_decoder_noise
#   (default: run all)

set -e

BASEDIR="$(cd "$(dirname "$0")/.." && pwd)"
M2_RTL="$BASEDIR/firmware/rtl"
M1_RTL="$BASEDIR/module1_firmware/rtl"

# Activate venv if not already active
if [ -z "$TDAQEC_ENV_ACTIVE" ]; then
    source "$BASEDIR/verification/env.sh" || exit 1
fi

run_test() {
    local name=$1
    local testfile=$2
    local topmodule=$3
    local rtldir=$4
    local srcdir=$5
    shift 5

    echo "=========================================="
    echo "  Running test: $name"
    echo "=========================================="

    local workdir="/tmp/tb_${name}_$$"
    rm -rf "$workdir"
    mkdir -p "$workdir"

    local EXTRA_SOURCES=""
    while [ $# -gt 0 ]; do
        EXTRA_SOURCES="$EXTRA_SOURCES $1"
        shift
    done

    cd "$workdir"
    cocotb-test-run \
        --top-level "$topmodule" \
        --top-level-lang systemverilog \
        --verilog-sources "$rtldir/$srcdir" $EXTRA_SOURCES \
        --test-module "$testfile" \
        --sim verilator \
        --sim-args "--timing --Wno-fatal -I$M2_RTL -I$M1_RTL" \
        2>&1 | tail -30

    local result=${PIPESTATUS[0]}
    cd "$BASEDIR"
    rm -rf "$workdir"

    if [ $result -eq 0 ]; then
        echo "PASS: $name"
    else
        echo "FAIL: $name (exit code $result)"
    fi
    return $result
}

# Individual tests
case "${1:-all}" in
    ml_decoder)
        run_test "ml_decoder" "test_ml_decoder" "ml_decoder" "$M1_RTL" "ml_decoder.sv"
        ;;
    cic_droop)
        run_test "cic_droop" "test_cic_droop" "cic_droop_compensation" "$M2_RTL" "cic_droop_compensation.sv"
        ;;
    ckl_assertions)
        run_test "ckl_assertions" "test_ckl_assertions" "ckl_safety_assertions" "$M2_RTL" "ckl_safety_assertions.sv"
        ;;
    feedback)
        run_test "feedback" "test_feedback_controller" "feedback_controller" "$M1_RTL" "feedback_controller.sv"
        ;;
    jesd204b)
        run_test "jesd204b" "test_jesd204b_cdc" "jesd204b_wrapper" "$M2_RTL" "jesd204b_wrapper.sv"
        ;;
    dma)
        run_test "dma" "test_dma_readout" "axi_stream_dma_readout" "$M2_RTL" "axi_stream_dma_readout.sv"
        ;;
    cic_fixedpoint)
        run_test "cic_fixedpoint" "test_cic_fixedpoint" "cic_droop_compensation" "$M2_RTL" "cic_droop_compensation.sv"
        ;;
    jesd_async)
        run_test "jesd_async" "test_jesd204b_async_ratio" "jesd204b_wrapper" "$M2_RTL" "jesd204b_wrapper.sv"
        ;;
    decoder_e2e)
        run_test "decoder_e2e" "test_decoder_e2e" "decoder_engine" "$M1_RTL" "decoder_engine.sv"
        ;;
    ml_decoder_noise)
        run_test "ml_decoder_noise" "test_ml_decoder_noise" "ml_decoder" "$M1_RTL" "ml_decoder.sv"
        ;;
    all)
        PASS=0
        FAIL=0
        for test in ml_decoder cic_droop ckl_assertions feedback jesd204b dma cic_fixedpoint jesd_async decoder_e2e ml_decoder_noise; do
            if bash "$BASEDIR/verification/run_tests.sh" "$test"; then
                PASS=$((PASS + 1))
            else
                FAIL=$((FAIL + 1))
            fi
        done
        echo ""
        echo "========================================="
        echo "  Test Summary: $PASS PASS, $FAIL FAIL"
        echo "========================================="
        [ $FAIL -eq 0 ] || exit 1
        ;;
    *)
        echo "Unknown test: $1"
        echo "Available tests: ml_decoder, cic_droop, ckl_assertions, feedback, jesd204b, dma, all"
        exit 1
        ;;
esac