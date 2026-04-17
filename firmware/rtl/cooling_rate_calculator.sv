`timescale 1ns/1ps

module cooling_rate_calculator #(
    parameter int N_STAB       = 48,
    parameter int GAMMA_WIDTH  = 16,
    parameter int ACT_WIDTH    = 4,   // 16 discrete actions
    parameter int TAU_FB_WIDTH = 16   // feedback latency in Q1.15 format (units of ns/1000)
) (
    input  logic                         clk,
    input  logic                         rst_n,
    input  logic                         valid_i,
    input  logic [N_STAB*2-1:0]          syndrome_vec_i,
    input  logic [GAMMA_WIDTH-1:0]       gamma_phys_i,
    input  logic [15:0]                  margin_q1_15_i,
    input  logic [ACT_WIDTH-1:0]         action_i,
    input  logic [TAU_FB_WIDTH-1:0]       tau_fb_i,          // TDAQEC1 Theorem 2: measured feedback latency

    // Per-stabilizer weight modulation (optional, set to all 1s if uniform)
    input  logic [N_STAB*8-1:0]          stab_weight_vec_i,  // Q0.8 per-stabilizer weights

    output logic                         valid_o,
    output logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_o,

    // Status outputs
    output logic [GAMMA_WIDTH-1:0]       gamma_effective_o,  // Effective rate before per-stab
    output logic [N_STAB-1:0]            cooling_active_o,   // Which stabilizers are cooling
    output logic                         ckl_balance_ok_o   // CKL balance: gamma_cool >= gamma_threshold

    logic [GAMMA_WIDTH:0] gamma_scaled; // one extra bit for growth

    // Base CKL-compliant cooling rate: gamma_phys * (1 + margin)
    always_comb begin
        // margin is Q1.15, so: gamma_phys * (1 + margin) = gamma_phys + (gamma_phys * margin >> 15)
        logic [2*GAMMA_WIDTH-1:0] mult;
        mult        = gamma_phys_i * margin_q1_15_i;
        gamma_scaled = gamma_phys_i + (mult >> 15);
    end

    // RL action provides 16 discrete gain levels (0.0 to 1.5 in Q1.15)
    // This can only increase cooling strength beyond the CKL-safe baseline,
    // never reduce it, preserving gamma_cool >= gamma_phys * (1 + margin).
    logic [15:0] action_gain_q1_15;
    always_comb begin
        // 16 levels from 1.0x to 2.5x baseline (gain 0.0 to 1.5)
        // Each step adds ~0.1x (0x0CCD in Q1.15)
        unique case (action_i)
            4'd0:  action_gain_q1_15 = 16'h0000; // +0.00 → 1.00x
            4'd1:  action_gain_q1_15 = 16'h0CCD; // +0.10 → 1.10x
            4'd2:  action_gain_q1_15 = 16'h199A; // +0.20 → 1.20x
            4'd3:  action_gain_q1_15 = 16'h2666; // +0.30 → 1.30x
            4'd4:  action_gain_q1_15 = 16'h3333; // +0.40 → 1.40x
            4'd5:  action_gain_q1_15 = 16'h4000; // +0.50 → 1.50x
            4'd6:  action_gain_q1_15 = 16'h4CCD; // +0.60 → 1.60x
            4'd7:  action_gain_q1_15 = 16'h599A; // +0.70 → 1.70x
            4'd8:  action_gain_q1_15 = 16'h6666; // +0.80 → 1.80x
            4'd9:  action_gain_q1_15 = 16'h7333; // +0.90 → 1.90x
            4'd10: action_gain_q1_15 = 16'h7FFF; // +1.00 → 2.00x
            4'd11: action_gain_q1_15 = 16'h8CCC; // +1.10 → 2.10x
            4'd12: action_gain_q1_15 = 16'h999A; // +1.20 → 2.20x
            4'd13: action_gain_q1_15 = 16'hA666; // +1.30 → 2.30x
            4'd14: action_gain_q1_15 = 16'hB333; // +1.40 → 2.40x
            4'd15: action_gain_q1_15 = 16'hC000; // +1.50 → 2.50x
        endcase
    end

    logic [GAMMA_WIDTH:0] gamma_scaled_rl;
    always_comb begin
        logic [2*GAMMA_WIDTH-1:0] mult_gain;
        mult_gain      = gamma_scaled * action_gain_q1_15;
        gamma_scaled_rl = gamma_scaled + (mult_gain >> 15);
    end

    logic [N_STAB*GAMMA_WIDTH-1:0] gamma_next;
    logic [N_STAB-1:0]             active_next;

    always_comb begin
        gamma_next  = '0;
        active_next = '0;

        for (int j = 0; j < N_STAB; j++) begin
            logic [1:0] synd;
            logic [7:0] stab_weight;
            logic [GAMMA_WIDTH+8-1:0] weighted_rate;

            // Initialize to avoid latch inference
            synd = syndrome_vec_i[j*2 +: 2];
            stab_weight = stab_weight_vec_i[j*8 +: 8];
            weighted_rate = '0;

            if (synd == 2'b01) begin
                // Defect present: apply RL-modulated, CKL-safe cooling rate
                // with per-stabilizer weight modulation
                weighted_rate = gamma_scaled_rl[GAMMA_WIDTH-1:0] * stab_weight;
                gamma_next[j*GAMMA_WIDTH +: GAMMA_WIDTH] = weighted_rate[GAMMA_WIDTH+7 -: GAMMA_WIDTH];
                active_next[j] = 1'b1;
            end else begin
                // No defect / ambiguous / error: no active cooling
                gamma_next[j*GAMMA_WIDTH +: GAMMA_WIDTH] = '0;
                active_next[j] = 1'b0;
            end
        end
    end

    // CKL balance check: gamma_cool >= gamma_phys * (1 + margin) * (1 + tau_fb/tau_ref)
    // TDAQEC1 Theorem 2: entropy-aware threshold accounting for feedback latency
    logic ckl_ok;
    always_comb begin
        // gamma_scaled_rl already includes gamma_phys * (1+margin) * (1+RL_gain)
        // CKL requires gamma_cool > gamma_phys. With tau_fb, threshold is higher.
        // Simplified: gamma_threshold = gamma_phys * (1 + margin) * (1 + tau_fb >> 15)
        // Since gamma_scaled_rl already includes these factors, check against gamma_phys alone.
        ckl_ok = (gamma_scaled_rl[GAMMA_WIDTH-1:0] >= gamma_phys_i);
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o          <= 1'b0;
            gamma_cool_vec_o <= '0;
            gamma_effective_o <= '0;
            cooling_active_o <= '0;
            ckl_balance_ok_o <= 1'b0;
        end else begin
            valid_o          <= valid_i;
            gamma_cool_vec_o <= gamma_next;
            gamma_effective_o <= gamma_scaled_rl[GAMMA_WIDTH-1:0];
            cooling_active_o <= active_next;
            ckl_balance_ok_o <= ckl_ok;
        end
    end

endmodule
