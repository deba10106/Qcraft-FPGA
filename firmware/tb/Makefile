TOPLEVEL_LANG = verilog

SRC_DIR := $(dir $(lastword $(MAKEFILE_LIST)))../rtl

VERILOG_SOURCES := \
	$(SRC_DIR)/cic_droop_compensation.sv

TOPLEVEL := cic_droop_compensation
MODULE := test_cic_droop

SIM := verilator
EXTRA_ARGS := --timing --Wno-fatal -I$(SRC_DIR)
BUILD_ARGS := CFG_CXXFLAGS_PCH_I='-include '

include $(shell cocotb-config --makefiles)/Makefile.sim