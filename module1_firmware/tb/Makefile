TOPLEVEL_LANG = verilog

SRC_DIR := $(dir $(lastword $(MAKEFILE_LIST)))../rtl

VERILOG_SOURCES := \
	$(SRC_DIR)/ml_decoder.sv

TOPLEVEL := ml_decoder
MODULE := test_ml_decoder

SIM := verilator
EXTRA_ARGS := --timing --Wno-fatal -I$(SRC_DIR)
BUILD_ARGS := CFG_CXXFLAGS_PCH_I='-include '

include $(shell cocotb-config --makefiles)/Makefile.sim