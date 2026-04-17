# Verilator-based simulation build for TDAQEC firmware
#
# Usage:
#   make TOP=tb_tdaqec_core        (default)
#   make TOP=tb_tdaqec_top
#   make TOP=tb_tdaqec_fpga_top
#   make lint                        (lint all RTL)
#   make lint-module MODULE=ml_decoder (lint single module)

TOP     ?= tb_tdaqec_core
RTL_DIR := ../rtl
M1_RTL_DIR := ../../module1_firmware/rtl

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
	$(RTL_DIR)/gate_sync_controller.sv \
	$(RTL_DIR)/cic_droop_compensation.sv \
	$(RTL_DIR)/jesd204b_wrapper.sv \
	$(RTL_DIR)/axi_stream_dma_readout.sv \
	$(RTL_DIR)/ckl_safety_assertions.sv \
	$(RTL_DIR)/qcraft_fpga_top.sv

M1_RTL_SRCS := \
	$(M1_RTL_DIR)/ml_decoder.sv \
	$(M1_RTL_DIR)/decoder_engine.sv \
	$(M1_RTL_DIR)/feedback_controller.sv \
	$(M1_RTL_DIR)/m1_ctrl_telemetry.sv \
	$(M1_RTL_DIR)/module1_qec_fsm.sv \
	$(M1_RTL_DIR)/syndrome_extractor.sv \
	$(M1_RTL_DIR)/lut_decoder.sv \
	$(M1_RTL_DIR)/uf_decoder.sv \
	$(M1_RTL_DIR)/module1_top.sv

ALL_RTL := $(RTL_SRCS) $(M1_RTL_SRCS)

TB_SRCS  := $(TOP).sv sim_main_$(TOP).cpp

VERILATOR_FLAGS := -Wall --timing --Wno-fatal -cc --exe \
	-I$(RTL_DIR) -I$(M1_RTL_DIR)

all: sim

sim: $(TOP)
	./$(TOP)

$(TOP): $(ALL_RTL) $(TB_SRCS)
	verilator $(VERILATOR_FLAGS) \
		$(TB_SRCS) $(ALL_RTL) \
		--top-module $(TOP) \
		-CFLAGS "-std=c++17" \
		-o V$(TOP)
	make -C obj_dir -f V$(TOP).mk
	cp obj_dir/V$(TOP) $(TOP)

lint:
	@for f in $(ALL_RTL); do \
		echo "Linting $$f..."; \
		verilator --lint-only -Wall -I$(RTL_DIR) -I$(M1_RTL_DIR) $$f 2>&1 | grep "^%Error[^-]"; \
		if [ $$? -eq 0 ]; then echo "PASS: $$f"; else echo "FAIL: $$f"; fi; \
	done

lint-stack:
	verilator --lint-only -Wall -I$(RTL_DIR) -I$(M1_RTL_DIR) \
		$(RTL_DIR)/qcraft_fpga_top.sv 2>&1 | grep "^%Error[^-]"

clean:
	rm -rf obj_dir $(TOP)

.PHONY: all sim lint lint-stack clean