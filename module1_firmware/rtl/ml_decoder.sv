`timescale 1ns/1ps

module ml_decoder #(
    parameter int N_STAB      = 64,
    parameter int CORR_WIDTH  = 64,
    parameter int HIDDEN_UNITS = 64,
    parameter int WEIGHT_W    = 8,
    parameter int BIAS_W      = 16,
    parameter int ACCUM_W     = 32
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    input  logic [N_STAB-1:0]     syndrome_bits_i,
    input  logic                  syndrome_valid_i,

    output logic [CORR_WIDTH-1:0]  correction_bits_o,
    output logic                  correction_valid_o,
    output logic [15:0]           confidence_o,

    input  logic                  weight_we_i,
    input  logic [7:0]            weight_addr_i,
    input  logic [31:0]           weight_wdata_i,

    input  logic                  policy_swap_i,
    input  logic                  qec_round_end_i,
    input  logic                  policy_rollback_i,
    output logic                  policy_active_bank_o,
    output logic                  policy_swap_pending_o,
    output logic                  rollback_available_o,

    // Shadow policy evaluation (G11: online A/B testing without swapping)
    input  logic                  evaluate_shadow_i,    // Run inference through shadow bank
    output logic [CORR_WIDTH-1:0] shadow_correction_o,  // Shadow bank correction output
    output logic [15:0]           shadow_confidence_o   // Shadow bank confidence output
);

    logic [WEIGHT_W-1:0] h_weights_shadow [HIDDEN_UNITS-1:0][N_STAB-1:0];
    logic [BIAS_W-1:0]   h_biases_shadow [HIDDEN_UNITS-1:0];
    logic [WEIGHT_W-1:0] o_weights_shadow [CORR_WIDTH-1:0][HIDDEN_UNITS-1:0];
    logic [BIAS_W-1:0]   o_biases_shadow [CORR_WIDTH-1:0];

    logic [WEIGHT_W-1:0] h_weights_active [HIDDEN_UNITS-1:0][N_STAB-1:0];
    logic [BIAS_W-1:0]   h_biases_active [HIDDEN_UNITS-1:0];
    logic [WEIGHT_W-1:0] o_weights_active [CORR_WIDTH-1:0][HIDDEN_UNITS-1:0];
    logic [BIAS_W-1:0]   o_biases_active [CORR_WIDTH-1:0];

    logic [WEIGHT_W-1:0] h_weights_prev [HIDDEN_UNITS-1:0][N_STAB-1:0];
    logic [BIAS_W-1:0]   h_biases_prev [HIDDEN_UNITS-1:0];
    logic [WEIGHT_W-1:0] o_weights_prev [CORR_WIDTH-1:0][HIDDEN_UNITS-1:0];
    logic [BIAS_W-1:0]   o_biases_prev [CORR_WIDTH-1:0];

    logic active_bank;
    logic swap_pending;
    logic prev_bank_valid;

    assign policy_active_bank_o = active_bank;
    assign policy_swap_pending_o = swap_pending;
    assign rollback_available_o  = prev_bank_valid;

    // =========================================================================
    // Reset: all shadow and active banks to zero
    // =========================================================================
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                h_biases_shadow[n] <= {BIAS_W{1'b0}};
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                o_biases_shadow[n] <= {BIAS_W{1'b0}};
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                for (int i = 0; i < N_STAB; i++) begin
                    h_weights_shadow[n][i] <= {WEIGHT_W{1'b0}};
                end
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                for (int h = 0; h < HIDDEN_UNITS; h++) begin
                    o_weights_shadow[n][h] <= {WEIGHT_W{1'b0}};
                end
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                h_biases_active[n] <= {BIAS_W{1'b0}};
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                o_biases_active[n] <= {BIAS_W{1'b0}};
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                for (int i = 0; i < N_STAB; i++) begin
                    h_weights_active[n][i] <= {WEIGHT_W{1'b0}};
                end
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                for (int h = 0; h < HIDDEN_UNITS; h++) begin
                    o_weights_active[n][h] <= {WEIGHT_W{1'b0}};
                end
            end
            active_bank <= 1'b0;
        end
    end

    // =========================================================================
    // Reset: all previous banks to zero
    // =========================================================================
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                h_biases_prev[n] <= {BIAS_W{1'b0}};
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                o_biases_prev[n] <= {BIAS_W{1'b0}};
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                for (int i = 0; i < N_STAB; i++) begin
                    h_weights_prev[n][i] <= {WEIGHT_W{1'b0}};
                end
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                for (int h = 0; h < HIDDEN_UNITS; h++) begin
                    o_weights_prev[n][h] <= {WEIGHT_W{1'b0}};
                end
            end
        end
    end

    // =========================================================================
    // swap_pending register: set on policy_swap_i, cleared on swap execution
    // or rollback. Priority: rollback > swap.
    // =========================================================================
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            swap_pending <= 1'b0;
        end else if (policy_rollback_i & prev_bank_valid) begin
            swap_pending <= 1'b0;
        end else if (policy_swap_i) begin
            swap_pending <= 1'b1;
        end else if (swap_pending & qec_round_end_i) begin
            swap_pending <= 1'b0;
        end
    end

    // =========================================================================
    // prev_bank_valid register: set after first swap, cleared on rollback
    // =========================================================================
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            prev_bank_valid <= 1'b0;
        end else if (policy_rollback_i & prev_bank_valid) begin
            prev_bank_valid <= 1'b0;
        end else if (swap_pending & qec_round_end_i) begin
            prev_bank_valid <= 1'b1;
        end
    end

    // =========================================================================
    // Policy swap: shadow → active copy with round-boundary sync
    // Rollback: prev → active restore. Priority: rollback > swap.
    // =========================================================================
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            // noop
        end else if (policy_rollback_i & prev_bank_valid) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                h_biases_active[n] <= h_biases_prev[n];
            end
        end else if (swap_pending & qec_round_end_i) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                h_biases_prev[n] <= h_biases_active[n];
                h_biases_active[n] <= h_biases_shadow[n];
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            // noop
        end else if (policy_rollback_i & prev_bank_valid) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                o_biases_active[n] <= o_biases_prev[n];
            end
        end else if (swap_pending & qec_round_end_i) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                o_biases_prev[n] <= o_biases_active[n];
                o_biases_active[n] <= o_biases_shadow[n];
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            // noop
        end else if (policy_rollback_i & prev_bank_valid) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                for (int i = 0; i < N_STAB; i++) begin
                    h_weights_active[n][i] <= h_weights_prev[n][i];
                end
            end
        end else if (swap_pending & qec_round_end_i) begin
            for (int n = 0; n < HIDDEN_UNITS; n++) begin
                for (int i = 0; i < N_STAB; i++) begin
                    h_weights_prev[n][i] <= h_weights_active[n][i];
                    h_weights_active[n][i] <= h_weights_shadow[n][i];
                end
            end
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            // noop
        end else if (policy_rollback_i & prev_bank_valid) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                for (int h = 0; h < HIDDEN_UNITS; h++) begin
                    o_weights_active[n][h] <= o_weights_prev[n][h];
                end
            end
        end else if (swap_pending & qec_round_end_i) begin
            for (int n = 0; n < CORR_WIDTH; n++) begin
                for (int h = 0; h < HIDDEN_UNITS; h++) begin
                    o_weights_prev[n][h] <= o_weights_active[n][h];
                    o_weights_active[n][h] <= o_weights_shadow[n][h];
                end
            end
            active_bank <= ~active_bank;
        end
    end

    // =========================================================================
    // Weight programming — writes go to shadow bank
    // =========================================================================
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            // noop
        end else if (weight_we_i) begin
            case (weight_addr_i[7:6])
                2'b00: begin
                    if (weight_addr_i[5:1] < HIDDEN_UNITS / 2) begin
                        if (weight_addr_i[0] == 1'b0) begin
                            h_biases_shadow[weight_addr_i[5:1] * 2] <= weight_wdata_i[15:0];
                        end else begin
                            h_biases_shadow[weight_addr_i[5:1] * 2 + 1] <= weight_wdata_i[15:0];
                        end
                    end
                end
                2'b01: begin
                    if (weight_addr_i[5:1] < CORR_WIDTH / 2) begin
                        if (weight_addr_i[0] == 1'b0) begin
                            o_biases_shadow[weight_addr_i[5:1] * 2] <= weight_wdata_i[15:0];
                        end else begin
                            o_biases_shadow[weight_addr_i[5:1] * 2 + 1] <= weight_wdata_i[15:0];
                        end
                    end
                end
                2'b10: begin
                    begin
                        int unsigned neuron_idx;
                        int unsigned input_idx;
                        neuron_idx = weight_addr_i[5:0];
                        input_idx = weight_wdata_i[15:8];
                        if (neuron_idx < HIDDEN_UNITS && input_idx < N_STAB) begin
                            h_weights_shadow[neuron_idx][input_idx] <= weight_wdata_i[7:0];
                        end
                    end
                end
                2'b11: begin
                    begin
                        int unsigned neuron_idx;
                        int unsigned hidden_idx;
                        neuron_idx = weight_addr_i[5:0];
                        hidden_idx = weight_wdata_i[15:8];
                        if (neuron_idx < CORR_WIDTH && hidden_idx < HIDDEN_UNITS) begin
                            o_weights_shadow[neuron_idx][hidden_idx] <= weight_wdata_i[7:0];
                        end
                    end
                end
            endcase
        end
    end

    // =========================================================================
    // Pipeline Stage 0: Input registration
    // =========================================================================
    logic [N_STAB-1:0] syndrome_reg;
    logic              syndrome_valid_reg;

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            syndrome_reg       <= '0;
            syndrome_valid_reg <= 1'b0;
        end else begin
            syndrome_reg       <= syndrome_bits_i;
            syndrome_valid_reg <= syndrome_valid_i;
        end
    end

    // =========================================================================
    // Pipeline Stage 1: Hidden layer computation
    // =========================================================================
    logic signed [ACCUM_W-1:0] hidden_acc [HIDDEN_UNITS-1:0];
    logic signed [ACCUM_W-1:0] hidden_act [HIDDEN_UNITS-1:0];
    logic                      hidden_valid;

    // Shadow bank hidden layer (G11)
    logic signed [ACCUM_W-1:0] hidden_acc_shadow [HIDDEN_UNITS-1:0];
    logic signed [ACCUM_W-1:0] hidden_act_shadow [HIDDEN_UNITS-1:0];

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            hidden_valid <= 1'b0;
            for (int k = 0; k < HIDDEN_UNITS; k++) begin
                hidden_acc[k] <= '0;
                hidden_act[k] <= '0;
                hidden_acc_shadow[k] <= '0;
                hidden_act_shadow[k] <= '0;
            end
        end else begin
            hidden_valid <= syndrome_valid_reg;
            if (syndrome_valid_reg) begin
                for (int k = 0; k < HIDDEN_UNITS; k++) begin
                    logic signed [ACCUM_W-1:0] acc;
                    logic signed [ACCUM_W-1:0] acc_shadow;
                    logic signed [WEIGHT_W:0] w_ext;
                    // Active bank computation
                    acc = $signed({{(ACCUM_W-BIAS_W){h_biases_active[k][BIAS_W-1]}}, h_biases_active[k]});
                    w_ext = {1'b0, h_weights_active[k][0]};
                    for (int i = 0; i < N_STAB; i++) begin
                        if (syndrome_reg[i]) begin
                            w_ext = {1'b0, h_weights_active[k][i]};
                            acc = acc + $signed({{(ACCUM_W-WEIGHT_W-1){w_ext[WEIGHT_W]}}, w_ext});
                        end
                    end
                    hidden_acc[k] <= acc;
                    hidden_act[k] <= acc[ACCUM_W-1] ? '0 : acc;
                    // Shadow bank computation (G11: run in parallel)
                    acc_shadow = $signed({{(ACCUM_W-BIAS_W){h_biases_shadow[k][BIAS_W-1]}}, h_biases_shadow[k]});
                    w_ext = {1'b0, h_weights_shadow[k][0]};
                    for (int i = 0; i < N_STAB; i++) begin
                        if (syndrome_reg[i]) begin
                            w_ext = {1'b0, h_weights_shadow[k][i]};
                            acc_shadow = acc_shadow + $signed({{(ACCUM_W-WEIGHT_W-1){w_ext[WEIGHT_W]}}, w_ext});
                        end
                    end
                    hidden_acc_shadow[k] <= acc_shadow;
                    hidden_act_shadow[k] <= acc_shadow[ACCUM_W-1] ? '0 : acc_shadow;
                end
            end
        end
    end

    // =========================================================================
    // Pipeline Stage 2: Output layer computation
    // =========================================================================
    logic signed [ACCUM_W-1:0] logits [CORR_WIDTH-1:0];
    logic signed [ACCUM_W-1:0] logits_shadow [CORR_WIDTH-1:0];
    logic                      output_valid;

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            output_valid <= 1'b0;
            for (int n = 0; n < CORR_WIDTH; n++) begin
                logits[n] <= '0;
                logits_shadow[n] <= '0;
            end
        end else begin
            output_valid <= hidden_valid;
            if (hidden_valid) begin
                for (int n = 0; n < CORR_WIDTH; n++) begin
                    logic signed [ACCUM_W-1:0] acc;
                    logic signed [ACCUM_W-1:0] acc_shadow;
                    logic signed [15:0] h_clamped;
                    logic signed [15:0] h_clamped_shadow;
                    // Active bank output
                    acc = $signed({{(ACCUM_W-BIAS_W){o_biases_active[n][BIAS_W-1]}}, o_biases_active[n]});
                    for (int k = 0; k < HIDDEN_UNITS; k++) begin
                        h_clamped = hidden_act[k][15:0];
                        acc = acc + $signed(o_weights_active[n][k]) * h_clamped;
                    end
                    logits[n] <= acc;
                    // Shadow bank output (G11)
                    acc_shadow = $signed({{(ACCUM_W-BIAS_W){o_biases_shadow[n][BIAS_W-1]}}, o_biases_shadow[n]});
                    for (int k = 0; k < HIDDEN_UNITS; k++) begin
                        h_clamped_shadow = hidden_act_shadow[k][15:0];
                        acc_shadow = acc_shadow + $signed(o_weights_shadow[n][k]) * h_clamped_shadow;
                    end
                    logits_shadow[n] <= acc_shadow;
                end
            end
        end
    end

    // =========================================================================
    // Pipeline Stage 3: Argmax + output registration
    // =========================================================================
    logic [$clog2(CORR_WIDTH)-1:0] argmax_idx;
    logic signed [ACCUM_W-1:0] max_logit;
    logic [CORR_WIDTH-1:0] correction_next;
    logic [15:0] conf_next;

    // Shadow argmax (G11)
    logic [$clog2(CORR_WIDTH)-1:0] argmax_idx_shadow;
    logic signed [ACCUM_W-1:0] max_logit_shadow;
    logic [CORR_WIDTH-1:0] shadow_correction_next;
    logic [15:0] shadow_conf_next;

    always_comb begin
        argmax_idx = '0;
        max_logit = logits[0];
        argmax_idx_shadow = '0;
        max_logit_shadow = logits_shadow[0];
        for (int n = 1; n < CORR_WIDTH; n++) begin
            if (logits[n] > max_logit) begin
                max_logit = logits[n];
                argmax_idx = n[$clog2(CORR_WIDTH)-1:0];
            end
            if (logits_shadow[n] > max_logit_shadow) begin
                max_logit_shadow = logits_shadow[n];
                argmax_idx_shadow = n[$clog2(CORR_WIDTH)-1:0];
            end
        end

        correction_next = '0;
        if (argmax_idx < CORR_WIDTH) begin
            correction_next[argmax_idx] = 1'b1;
        end

        shadow_correction_next = '0;
        if (argmax_idx_shadow < CORR_WIDTH) begin
            shadow_correction_next[argmax_idx_shadow] = 1'b1;
        end

        if (max_logit > 32'sd32767) begin
            conf_next = 16'h7FFF;
        end else if (max_logit < -32'sd32768) begin
            conf_next = 16'h8000;
        end else begin
            conf_next = max_logit[15:0];
        end

        if (max_logit_shadow > 32'sd32767) begin
            shadow_conf_next = 16'h7FFF;
        end else if (max_logit_shadow < -32'sd32768) begin
            shadow_conf_next = 16'h8000;
        end else begin
            shadow_conf_next = max_logit_shadow[15:0];
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            correction_bits_o    <= '0;
            correction_valid_o   <= 1'b0;
            confidence_o         <= '0;
            shadow_correction_o  <= '0;
            shadow_confidence_o  <= '0;
        end else begin
            correction_valid_o <= output_valid;
            if (output_valid) begin
                // When evaluate_shadow_i is asserted, output shadow bank result
                // on the main port; otherwise output active bank result
                if (evaluate_shadow_i) begin
                    correction_bits_o <= shadow_correction_next;
                    confidence_o      <= shadow_conf_next;
                end else begin
                    correction_bits_o <= correction_next;
                    confidence_o      <= conf_next;
                end
                // Shadow output always available on dedicated port for A/B comparison
                shadow_correction_o <= shadow_correction_next;
                shadow_confidence_o <= shadow_conf_next;
            end
        end
    end
        end

        correction_next = '0;
        if (argmax_idx < CORR_WIDTH) begin
            correction_next[argmax_idx] = 1'b1;
        end

        if (max_logit > 32'sd32767) begin
            conf_next = 16'h7FFF;
        end else if (max_logit < -32'sd32768) begin
            conf_next = 16'h8000;
        end else begin
            conf_next = max_logit[15:0];
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            correction_bits_o   <= '0;
            correction_valid_o <= 1'b0;
            confidence_o        <= '0;
        end else begin
            correction_valid_o <= output_valid;
            if (output_valid) begin
                correction_bits_o <= correction_next;
                confidence_o       <= conf_next;
            end
        end
    end

endmodule
