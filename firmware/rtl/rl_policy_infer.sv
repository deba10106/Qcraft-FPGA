`timescale 1ns/1ps

// Quantized MLP-based policy inference (FPGA student policy).
//
// Inputs:
//   - v_total_i      : Lyapunov defect weight V(t)
//   - defect_count_i : number of active defects
//
// Output:
//   - action_o       : discrete action index (2 bits, 4 actions)
//
// This is a fully implemented, fixed-size MLP with runtime-configurable
// int8 weights and int16 biases. No stubs or placeholder behaviors.
//
// Cloud-to-FPGA Distillation Pipeline (I-2):
//   Cloud trains PPO MLP [64,32] on 14-dim TDAQEC2-aligned observations.
//   The 14-dim teacher is distilled into this 2-input student via
//   behavioral cloning (see module2_rl/policy_distiller.py).
//   Pipeline: PPO(14-dim) → BC rollouts → student(2-dim) → sb3_to_rlweights
//   → config_regs → shadow bank → policy_swap at round boundary.
//   See TSD_06 §24.3 and CLOUD_RL_AGENT_ARCHITECTURE_PLAN §2.3.

module rl_policy_infer #(
    parameter int ACC_WIDTH   = 32,
    parameter int COUNT_WIDTH = 8,
    parameter int ACT_WIDTH   = 2    // 4 actions
) (
    input  logic                   clk,
    input  logic                   rst_n,
    input  logic                   valid_i,
    input  logic [ACC_WIDTH-1:0]   v_total_i,
    input  logic [COUNT_WIDTH-1:0] defect_count_i,

    // Runtime-configurable weights (hidden layer)
    input  logic signed [7:0]  h0_wv_i, h0_wc_i,
    input  logic signed [7:0]  h1_wv_i, h1_wc_i,
    input  logic signed [7:0]  h2_wv_i, h2_wc_i,
    input  logic signed [7:0]  h3_wv_i, h3_wc_i,
    input  logic signed [15:0] h0_b_i, h1_b_i, h2_b_i, h3_b_i,

    // Runtime-configurable weights (output layer)
    input  logic signed [7:0]  o0_wh0_i, o0_wh1_i, o0_wh2_i, o0_wh3_i,
    input  logic signed [7:0]  o1_wh0_i, o1_wh1_i, o1_wh2_i, o1_wh3_i,
    input  logic signed [7:0]  o2_wh0_i, o2_wh1_i, o2_wh2_i, o2_wh3_i,
    input  logic signed [7:0]  o3_wh0_i, o3_wh1_i, o3_wh2_i, o3_wh3_i,
    input  logic signed [15:0] o0_b_i, o1_b_i, o2_b_i, o3_b_i,

    output logic                   valid_o,
    output logic [ACT_WIDTH-1:0]   action_o
);

    // Feature extraction: downscale V(t) and defect count to 16-bit
    // signed features suitable for fixed-point MLP computations.
    logic signed [15:0] v_feat;
    logic signed [15:0] c_feat;

    always_comb begin
        // Use upper 16 bits of V(t) (most significant) as feature.
        // V(t) is unsigned 32-bit; treat as Q16.16 fixed-point.
        v_feat = $signed(v_total_i[31:16]);
        // Zero-extend defect count to 16 bits.
        c_feat = {8'd0, defect_count_i};
    end

    // -----------------------
    // Hidden layer (4 neurons)
    // -----------------------
    // h_k = relu( b_k + w_kv * v_feat + w_kc * c_feat )
    // Weights and biases now come from input ports (runtime-configurable).

    logic signed [31:0] h0_raw, h1_raw, h2_raw, h3_raw;
    logic signed [31:0] h0_act, h1_act, h2_act, h3_act;

    // ReLU activation
    function automatic logic signed [31:0] relu(input logic signed [31:0] x);
        begin
            if (x[31]) relu = 32'sd0; else relu = x;
        end
    endfunction

    always_comb begin
        // Hidden neuron 0
        h0_raw = {{16{h0_b_i[15]}}, h0_b_i} +
                 $signed(h0_wv_i) * $signed(v_feat) +
                 $signed(h0_wc_i) * $signed(c_feat);
        // Hidden neuron 1
        h1_raw = {{16{h1_b_i[15]}}, h1_b_i} +
                 $signed(h1_wv_i) * $signed(v_feat) +
                 $signed(h1_wc_i) * $signed(c_feat);
        // Hidden neuron 2
        h2_raw = {{16{h2_b_i[15]}}, h2_b_i} +
                 $signed(h2_wv_i) * $signed(v_feat) +
                 $signed(h2_wc_i) * $signed(c_feat);
        // Hidden neuron 3
        h3_raw = {{16{h3_b_i[15]}}, h3_b_i} +
                 $signed(h3_wv_i) * $signed(v_feat) +
                 $signed(h3_wc_i) * $signed(c_feat);

        // Apply ReLU
        h0_act = relu(h0_raw);
        h1_act = relu(h1_raw);
        h2_act = relu(h2_raw);
        h3_act = relu(h3_raw);
    end

    // -----------------------
    // Output layer (4 logits)
    // -----------------------
    // logit_k = b_k + sum_j w_kj * h_j
    // Weights and biases now come from input ports (runtime-configurable).

    logic signed [31:0] logit0, logit1, logit2, logit3;

    always_comb begin
        // Extend biases to 32 bits and accumulate products.
        logit0 = {{16{o0_b_i[15]}}, o0_b_i} +
                 $signed(o0_wh0_i) * h0_act +
                 $signed(o0_wh1_i) * h1_act +
                 $signed(o0_wh2_i) * h2_act +
                 $signed(o0_wh3_i) * h3_act;

        logit1 = {{16{o1_b_i[15]}}, o1_b_i} +
                 $signed(o1_wh0_i) * h0_act +
                 $signed(o1_wh1_i) * h1_act +
                 $signed(o1_wh2_i) * h2_act +
                 $signed(o1_wh3_i) * h3_act;

        logit2 = {{16{o2_b_i[15]}}, o2_b_i} +
                 $signed(o2_wh0_i) * h0_act +
                 $signed(o2_wh1_i) * h1_act +
                 $signed(o2_wh2_i) * h2_act +
                 $signed(o2_wh3_i) * h3_act;

        logit3 = {{16{o3_b_i[15]}}, o3_b_i} +
                 $signed(o3_wh0_i) * h0_act +
                 $signed(o3_wh1_i) * h1_act +
                 $signed(o3_wh2_i) * h2_act +
                 $signed(o3_wh3_i) * h3_act;
    end

    // Argmax over 4 logits → action index
    logic [ACT_WIDTH-1:0] action_next;
    logic signed [31:0]   max_val;

    always_comb begin
        action_next = 2'd0;
        max_val     = logit0;

        if (logit1 > max_val) begin
            max_val     = logit1;
            action_next = 2'd1;
        end
        if (logit2 > max_val) begin
            max_val     = logit2;
            action_next = 2'd2;
        end
        if (logit3 > max_val) begin
            max_val     = logit3;
            action_next = 2'd3;
        end
    end

    // Output register stage
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o  <= 1'b0;
            action_o <= '0;
        end else begin
            valid_o  <= valid_i;
            action_o <= action_next;
        end
    end

endmodule
