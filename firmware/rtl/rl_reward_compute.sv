`timescale 1ns/1ps

// On-FPGA reward proxy for RL cooling policy (Q8.8 fixed-point).
//
// RTL-FPGA vs Cloud Training Reward Mapping (I-1):
//   This module computes a 4-term Q8.8 composite:
//     R_FPGA = w_f·F + w_l·(1-V/V_max) + w_p·(1-P/P_max) + w_s·S
//   The cloud training reward (Module2CoolingRewardEngine) uses richer terms:
//     R_cloud = w_V·(-ΔV) + w_Δ·(spectral_gap) + w_leak·(robustness) + w_p·(power) + w_s·(smooth)
//   Both optimize V(t) decay; RTL is the on-FPGA proxy, Python is the
//   training target. See TSD_06 §16.4 and CLOUD_RL_AGENT_ARCHITECTURE_PLAN §2.2.

module rl_reward_compute #(
    parameter int N_STAB = 48,
    parameter int V_WIDTH = 16,
    parameter int REWARD_WIDTH = 16
) (
    input  logic                         clk,
    input  logic                         rst_n,
    input  logic                         valid_i,

    // Inputs from CKL monitor and cooling pipeline
    input  logic [V_WIDTH-1:0]           lyapunov_v_i,
    input  logic [V_WIDTH-1:0]           v_max_i,
    input  logic [15:0]                  power_consumed_q8_8_i,
    input  logic [N_STAB-1:0]            stabilizer_defects_i,
    input  logic [2:0]                   stability_flags_i,

    // Configurable reward weights (Q0.8 fixed point)
    input  logic [7:0]                   weight_fidelity_i,
    input  logic [7:0]                   weight_lyapunov_i,
    input  logic [7:0]                   weight_power_i,
    input  logic [7:0]                   weight_stability_i,

    // Output
    output logic                         valid_o,
    output logic [REWARD_WIDTH-1:0]      reward_o,
    output logic                         reward_positive_o
);

    localparam REWARD_ONE_Q8_8 = 16'sh0100;

    logic [15:0] fidelity_component;
    logic [15:0] lyapunov_component;
    logic [15:0] power_component;
    logic [15:0] stability_component;
    logic [17:0] reward_sum;
    logic [REWARD_WIDTH-1:0] reward_clipped;

    always_comb begin
        logic [15:0] v_inverse;
        logic [15:0] defect_count;

        if (v_max_i != '0 && v_max_i > V_WIDTH'(1)) begin
            v_inverse = (16'sh0100 << 8) / v_max_i[V_WIDTH-1:0];
            fidelity_component = V_WIDTH'(16'sh0100) - (lyapunov_v_i * v_inverse) / 16'sh0100;
        end else begin
            fidelity_component = V_WIDTH'(16'sh0100);
        end

        if (v_max_i != '0) begin
            lyapunov_component = (V_WIDTH'(16'sh0100) - lyapunov_v_i) * weight_lyapunov_i;
        end else begin
            lyapunov_component = V_WIDTH'(16'sh0100) * weight_lyapunov_i;
        end

        power_component = (16'sh0100 - power_consumed_q8_8_i) * weight_power_i;

        defect_count = '0;
        for (int j = 0; j < N_STAB; j++) begin
            if (stabilizer_defects_i[j]) defect_count = defect_count + 16'sh0001;
        end

        case (stability_flags_i)
            3'b000: stability_component = 16'sh0100;
            3'b001: stability_component = 16'sh0080;
            3'b010: stability_component = 16'sh0040;
            3'b100: stability_component = 16'sh0020;
            default: stability_component = 16'sh0000;
        endcase
        stability_component = stability_component * weight_stability_i;

        reward_sum = fidelity_component * weight_fidelity_i
                    + lyapunov_component
                    + power_component
                    + stability_component;

        reward_clipped = reward_sum[REWARD_WIDTH-1+8:8];

        if (reward_clipped > REWARD_ONE_Q8_8) begin
            reward_clipped = REWARD_ONE_Q8_8;
        end
        if (reward_clipped[REWARD_WIDTH-1]) begin
            reward_clipped = '0;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o            <= 1'b0;
            reward_o           <= '0;
            reward_positive_o  <= 1'b0;
        end else begin
            valid_o            <= valid_i;
            reward_o           <= reward_clipped;
            reward_positive_o  <= ~reward_clipped[REWARD_WIDTH-1];
        end
    end

endmodule