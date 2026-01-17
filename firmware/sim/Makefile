# Simple Verilator-based build for TDAQEC firmware
#
# By default builds and runs tb_tdaqec_core. You can override TOP on the
# command line to run other testbenches, e.g.:
#   make TOP=tb_tdaqec_top
#   make TOP=tb_tdaqec_fpga_top
#   make TOP=tb_experience_buffer
#   make TOP=tb_telemetry_streamer
#   make TOP=tb_ddc_channel
#   make TOP=tb_ddc_bank

TOP     ?= tb_tdaqec_core
RTL_DIR := ../rtl

RTL_SRCS := \
	$(RTL_DIR)/defect_weight_calculator.sv \
	$(RTL_DIR)/cooling_rate_calculator.sv \
	$(RTL_DIR)/rl_policy_infer.sv \
	$(RTL_DIR)/ckl_monitor.sv \
	$(RTL_DIR)/safety_interlock.sv \
	$(RTL_DIR)/state_encoder.sv \
	$(RTL_DIR)/tdaqec_core.sv \
	$(RTL_DIR)/config_regs.sv \
	$(RTL_DIR)/tdaqec_top.sv \
	$(RTL_DIR)/syndrome_detector.sv \
	$(RTL_DIR)/iq_integrate_decimate.sv \
	$(RTL_DIR)/tdaqec_fpga_top.sv \
	$(RTL_DIR)/waveform_generator.sv \
	$(RTL_DIR)/pulse_sequencer.sv \
	$(RTL_DIR)/experience_buffer.sv \
	$(RTL_DIR)/telemetry_streamer.sv \
	$(RTL_DIR)/ddc_channel.sv \
	$(RTL_DIR)/ddc_bank.sv \
	$(RTL_DIR)/liouvillian_calibrator.sv \
	$(RTL_DIR)/gate_sync_controller.sv

TB_SRCS  := $(TOP).sv sim_main_$(TOP).cpp

all: sim

sim: $(TOP)
	./$(TOP)

$(TOP): $(RTL_SRCS) $(TB_SRCS)
	verilator -Wall --timing --Wno-fatal --cc --exe \
		$(TB_SRCS) $(RTL_SRCS) \
		--top-module $(TOP) \
		-CFLAGS "-std=c++17" \
		-o V$(TOP)
	make -C obj_dir -f V$(TOP).mk
	cp obj_dir/V$(TOP) $(TOP)

clean:
	rm -rf obj_dir $(TOP)

.PHONY: all sim clean
