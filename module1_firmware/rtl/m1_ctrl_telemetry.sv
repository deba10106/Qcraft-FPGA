module m1_ctrl_telemetry (
    input  logic         clk_ctrl,
    input  logic         rst_n_ctrl,

    // Simple abstracted control-plane register/bus interface
    input  logic         cfg_wr_en_i,
    input  logic         cfg_rd_en_i,
    input  logic [15:0]  cfg_addr_i,
    input  logic [31:0]  cfg_wdata_i,
    output logic [31:0]  cfg_rdata_o,

    // Example decoded configuration output
    output logic         enable_syndrome_o,
    output logic [1:0]   decoder_mode_o,
    output logic [31:0]  lut_policy_meta_o,
    output logic [31:0]  ml_policy_meta_o,
    output logic [31:0]  uf_policy_meta_o,

    // Module 1 LUT decoder configuration bridge toward decoder_engine
    output logic         lut_cfg_we_o,
    output logic [15:0]  lut_cfg_addr_o,
    output logic [63:0]  lut_cfg_syndrome_o,
    output logic [63:0]  lut_cfg_correction_o,
    output logic [15:0]  lut_cfg_confidence_o,

    // Module 1 UF decoder configuration bridge toward decoder_engine
    output logic         uf_edge_cfg_we_o,
    output logic         uf_edge_cfg_is_edge_o,
    output logic [15:0]  uf_edge_cfg_addr_o,
    output logic [31:0]  uf_edge_cfg_wdata_o,
    output logic [7:0]   uf_max_passes_o,

    // MODULE_CONTROL-style command pulses
    output logic         module_start_o,
    output logic         module_stop_o,
    output logic         module_pause_o,
    output logic         module_resume_o
);

    localparam int REG_COUNT = 16;

    logic [31:0] regs[REG_COUNT-1:0];
    logic [3:0]  addr_idx;

    assign addr_idx = cfg_addr_i[5:2];

    // Write path
    always_ff @(posedge clk_ctrl or negedge rst_n_ctrl) begin
        if (!rst_n_ctrl) begin
            integer i;
            for (i = 0; i < REG_COUNT; i = i + 1) begin
                regs[i] <= '0;
            end
            // LUT config defaults
            lut_cfg_we_o          <= 1'b0;
            lut_cfg_addr_o        <= '0;
            lut_cfg_syndrome_o    <= '0;
            lut_cfg_correction_o  <= '0;
            lut_cfg_confidence_o  <= 16'd0;
            // UF config defaults
            uf_edge_cfg_we_o      <= 1'b0;
            uf_edge_cfg_is_edge_o <= 1'b0;
            uf_edge_cfg_addr_o    <= '0;
            uf_edge_cfg_wdata_o   <= '0;
            uf_max_passes_o       <= 8'd1;
            // MODULE_CONTROL pulses
            module_start_o        <= 1'b0;
            module_stop_o         <= 1'b0;
            module_pause_o        <= 1'b0;
            module_resume_o       <= 1'b0;
        end else begin
            // Default: no UF edge write unless a UF region write occurs
            uf_edge_cfg_we_o      <= 1'b0;
            uf_edge_cfg_is_edge_o <= 1'b0;
            // Default: no LUT write unless a LUT commit word is written
            lut_cfg_we_o          <= 1'b0;
            // Default: no MODULE_CONTROL pulses unless command word written
            module_start_o        <= 1'b0;
            module_stop_o         <= 1'b0;
            module_pause_o        <= 1'b0;
            module_resume_o       <= 1'b0;

            if (cfg_wr_en_i) begin
                regs[addr_idx] <= cfg_wdata_i;

                // MODULE_CONTROL command word: addr_idx == 1
                if (addr_idx == 4'd1) begin
                    module_start_o  <= cfg_wdata_i[0];
                    module_stop_o   <= cfg_wdata_i[1];
                    module_pause_o  <= cfg_wdata_i[2];
                    module_resume_o <= cfg_wdata_i[3];
                end

                // Use the high address bits to distinguish programming
                // spaces from regular control-plane registers.
                if (cfg_addr_i[15]) begin
                    // cfg_addr_i[15]=1 selects the Module 1 UF region.
                    // Within this region, cfg_addr_i[14] selects between
                    // control (max_passes) and edge programming.
                    if (cfg_addr_i[14]) begin
                        // UF control word: lower 8 bits encode max_passes
                        uf_max_passes_o <= cfg_wdata_i[7:0];
                    end else begin
                        // UF edge programming: one edge per write.
                        uf_edge_cfg_we_o      <= 1'b1;
                        uf_edge_cfg_is_edge_o <= 1'b1;
                        uf_edge_cfg_addr_o    <= cfg_addr_i;
                        uf_edge_cfg_wdata_o   <= cfg_wdata_i;
                    end
                end else if (cfg_addr_i[13]) begin
                    // cfg_addr_i[13]=1 selects the Module 1 LUT region.
                    // cfg_addr_i[9:5] encodes the LUT entry index (0..31).
                    // cfg_addr_i[4:2] selects the field within the entry:
                    //   0: syndrome[31:0]
                    //   1: syndrome[63:32]
                    //   2: correction[31:0]
                    //   3: correction[63:32]
                    //   4: confidence[15:0]
                    //   5: commit (pulse lut_cfg_we_o)
                    lut_cfg_addr_o <= {11'd0, cfg_addr_i[9:5]};
                    unique case (cfg_addr_i[4:2])
                        3'd0: lut_cfg_syndrome_o[31:0]    <= cfg_wdata_i;
                        3'd1: lut_cfg_syndrome_o[63:32]   <= cfg_wdata_i;
                        3'd2: lut_cfg_correction_o[31:0]  <= cfg_wdata_i;
                        3'd3: lut_cfg_correction_o[63:32] <= cfg_wdata_i;
                        3'd4: lut_cfg_confidence_o        <= cfg_wdata_i[15:0];
                        3'd5: lut_cfg_we_o                <= 1'b1;
                        default: /* no-op */;
                    endcase
                end
            end
        end
    end

    // Read path
    always_ff @(posedge clk_ctrl or negedge rst_n_ctrl) begin
        if (!rst_n_ctrl) begin
            cfg_rdata_o <= '0;
        end else begin
            if (cfg_rd_en_i) begin
                cfg_rdata_o <= regs[addr_idx];
            end
        end
    end

    // Example config bit: use bit 0 of register 0 to enable syndrome extraction.
    always_ff @(posedge clk_ctrl or negedge rst_n_ctrl) begin
        if (!rst_n_ctrl) begin
            enable_syndrome_o <= 1'b0;
        end else begin
            enable_syndrome_o <= regs[0][0];
        end
    end

    // Decoder mode and policy metadata are mirrored from internal registers.
    always_ff @(posedge clk_ctrl or negedge rst_n_ctrl) begin
        if (!rst_n_ctrl) begin
            decoder_mode_o   <= 2'b00;
            lut_policy_meta_o<= 32'd0;
            ml_policy_meta_o <= 32'd0;
            uf_policy_meta_o <= 32'd0;
        end else begin
            decoder_mode_o   <= regs[0][2:1];
            lut_policy_meta_o<= regs[1];
            ml_policy_meta_o <= regs[2];
            uf_policy_meta_o <= regs[3];
        end
    end

endmodule
