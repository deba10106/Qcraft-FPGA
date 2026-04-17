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
    output logic         module_resume_o,

    // ML decoder weight programming interface
    output logic         ml_weight_we_o,
    output logic [7:0]   ml_weight_addr_o,
    output logic [31:0]  ml_weight_wdata_o,

    // ML decoder policy hot-swap
    output logic         ml_policy_swap_o,

    // Logical-to-physical qubit mapping interface
    output logic         map_we_o,
    output logic [5:0]   map_addr_o,
    output logic [5:0]   map_phys_o,
    output logic         map_enable_o,

    // Cloud connectivity read-only outputs
    output logic [31:0]  fw_version_o,
    output logic [31:0]  heartbeat_o,
    output logic [63:0]  uptime_cycles_o,
    output logic [31:0]  capability_flags_o,
    output logic [31:0]  module_status_o
);

    localparam int REG_COUNT = 32;

    // Cloud connectivity register addresses (high address region)
    localparam logic [15:0] ADDR_M1_FW_VERSION     = 16'h0080;  // RO: firmware version
    localparam logic [15:0] ADDR_M1_HEARTBEAT       = 16'h0084;  // RO: free-running counter
    localparam logic [15:0] ADDR_M1_UPTIME_HI       = 16'h0088;  // RO: uptime cycles upper 32
    localparam logic [15:0] ADDR_M1_UPTIME_LO       = 16'h008C;  // RO: uptime cycles lower 32
    localparam logic [15:0] ADDR_M1_CAPABILITY       = 16'h0090;  // RO: capability flags
    localparam logic [15:0] ADDR_M1_STATUS           = 16'h0094;  // RO: module status

    localparam logic [31:0] M1_FW_VERSION_VALUE = 32'h01_00_00;  // v1.0.0
    // Capability flags: [0]=has_decoder_engine, [1]=has_ml_decoder, [2]=has_lut_decoder,
    //                   [3]=has_uf_decoder, [4]=has_telemetry, [5]=has_qubit_mapping,
    //                   [8:12]=max_n_stab(64), [16:20]=max_code_distance(17)
    localparam logic [31:0] M1_CAPABILITY_FLAGS = 32'h0040_003F;

    logic [31:0] regs[REG_COUNT-1:0];
    logic [4:0]  addr_idx;

    // Cloud connectivity counters (declared before read path to avoid implicit nets)
    logic [31:0] heartbeat_reg;
    logic [63:0] uptime_reg;
    logic [31:0] module_status_reg;

    assign addr_idx = cfg_addr_i[6:2];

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
            // ML decoder weight programming
            ml_weight_we_o        <= 1'b0;
            ml_weight_addr_o     <= '0;
            ml_weight_wdata_o    <= '0;
            // ML policy swap
            ml_policy_swap_o     <= 1'b0;
            // Qubit mapping
            map_we_o             <= 1'b0;
            map_addr_o           <= '0;
            map_phys_o           <= '0;
            map_enable_o         <= 1'b0;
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
            // Default: no ML weight write
            ml_weight_we_o        <= 1'b0;
            // Default: no policy swap
            ml_policy_swap_o      <= 1'b0;
            // Default: no qubit mapping write
            map_we_o              <= 1'b0;

            if (cfg_wr_en_i) begin
                regs[addr_idx] <= cfg_wdata_i;

                // Register 1: MODULE_CONTROL command word
                if (addr_idx == 5'd1) begin
                    module_start_o  <= cfg_wdata_i[0];
                    module_stop_o   <= cfg_wdata_i[1];
                    module_pause_o  <= cfg_wdata_i[2];
                    module_resume_o <= cfg_wdata_i[3];
                end

                // Register 3: ML decoder weight programming
                // Bits [7:0] = weight_addr, Bits [31:0] = weight_wdata
                if (addr_idx == 5'd3) begin
                    ml_weight_we_o     <= 1'b1;
                    ml_weight_addr_o   <= cfg_wdata_i[15:8];
                    ml_weight_wdata_o <= cfg_wdata_i;
                end

                // Register 4: ML policy swap (write 1 to trigger atomic bank swap)
                if (addr_idx == 5'd4) begin
                    ml_policy_swap_o <= cfg_wdata_i[0];
                end

                // Register 5: Qubit mapping control
                // Bit [0] = map_enable, Bit [8] = map_we pulse
                // Bits [15:10] = map_addr, bits [23:18] = map_phys
                if (addr_idx == 5'd5) begin
                    map_enable_o <= cfg_wdata_i[0];
                    if (cfg_wdata_i[8]) begin
                        map_we_o    <= 1'b1;
                        map_addr_o  <= cfg_wdata_i[15:10];
                        map_phys_o  <= cfg_wdata_i[23:18];
                    end
                end

                // Use the high address bits to distinguish programming
                // spaces from regular control-plane registers.
                if (cfg_addr_i[15]) begin
                    // cfg_addr_i[15]=1 selects the Module 1 UF region.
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
                    lut_cfg_addr_o <= {11'd0, cfg_addr_i[9:5]};
                    unique case (cfg_addr_i[4:2])
                        3'd0: lut_cfg_syndrome_o[31:0]    <= cfg_wdata_i;
                        3'd1: lut_cfg_syndrome_o[63:32]   <= cfg_wdata_i;
                        3'd2: lut_cfg_correction_o[31:0]  <= cfg_wdata_i;
                        3'd3: lut_cfg_correction_o[63:32] <= cfg_wdata_i;
                        3'd4: lut_cfg_confidence_o        <= cfg_wdata_i[15:0];
                        3'd5: lut_cfg_we_o                <= 1'b1;
                        default: ;
                    endcase
                end else if (cfg_addr_i[12]) begin
                    // cfg_addr_i[12]=1: ML decoder weight programming region
                    // Address format: cfg_addr_i[11:4] = weight address
                    ml_weight_we_o     <= 1'b1;
                    ml_weight_addr_o   <= cfg_addr_i[11:4];
                    ml_weight_wdata_o  <= cfg_wdata_i;
                end
            end
        end
    end

    // Read path (combines local registers + cloud connectivity registers)
    always_ff @(posedge clk_ctrl or negedge rst_n_ctrl) begin
        if (!rst_n_ctrl) begin
            cfg_rdata_o <= '0;
        end else begin
            if (cfg_rd_en_i) begin
                if (cfg_addr_i == ADDR_M1_FW_VERSION)
                    cfg_rdata_o <= M1_FW_VERSION_VALUE;
                else if (cfg_addr_i == ADDR_M1_HEARTBEAT)
                    cfg_rdata_o <= heartbeat_reg;
                else if (cfg_addr_i == ADDR_M1_UPTIME_HI)
                    cfg_rdata_o <= uptime_reg[63:32];
                else if (cfg_addr_i == ADDR_M1_UPTIME_LO)
                    cfg_rdata_o <= uptime_reg[31:0];
                else if (cfg_addr_i == ADDR_M1_CAPABILITY)
                    cfg_rdata_o <= M1_CAPABILITY_FLAGS;
                else if (cfg_addr_i == ADDR_M1_STATUS)
                    cfg_rdata_o <= module_status_reg;
                else if (addr_idx < REG_COUNT)
                    cfg_rdata_o <= regs[addr_idx];
                else
                    cfg_rdata_o <= '0;
            end
        end
    end

    // Config bit: use bit 0 of register 0 to enable syndrome extraction.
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
            lut_policy_meta_o<= regs[6];
            ml_policy_meta_o <= regs[7];
            uf_policy_meta_o <= regs[8];
        end
    end

    // ======================================================================
    // Cloud connectivity: heartbeat, uptime, status (FR-008)
    // ======================================================================
    // heartbeat_reg, uptime_reg, module_status_reg declared above (line 82)

    always_ff @(posedge clk_ctrl or negedge rst_n_ctrl) begin
        if (!rst_n_ctrl) begin
            heartbeat_reg <= 32'h0;
            uptime_reg    <= 64'h0;
            module_status_reg <= 32'h0;
        end else begin
            heartbeat_reg <= heartbeat_reg + 1'b1;
            uptime_reg    <= uptime_reg + 1'b1;
            module_status_reg[0] <= regs[0][0];  // enable_syndrome
            module_status_reg[2:1] <= regs[0][2:1]; // decoder_mode
            module_status_reg[4] <= |regs[1];     // module_control active
            module_status_reg[8] <= regs[5][0];   // map_enable
        end
    end

    // Cloud connectivity outputs
    assign fw_version_o      = M1_FW_VERSION_VALUE;
    assign heartbeat_o       = heartbeat_reg;
    assign uptime_cycles_o   = uptime_reg;
    assign capability_flags_o = M1_CAPABILITY_FLAGS;
    assign module_status_o   = module_status_reg;

endmodule