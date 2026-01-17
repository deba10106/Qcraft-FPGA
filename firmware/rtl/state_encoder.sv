`timescale 1ns/1ps

// State Encoder for RL Policy
//
// Maintains history buffers for:
//   - V(t) history (last HISTORY_LEN values)
//   - Action history (last HISTORY_LEN actions)
//   - Defect count history (last HISTORY_LEN counts)
//
// Outputs a packed state vector suitable for extended RL policy networks.

module state_encoder #(
    parameter int ACC_WIDTH    = 32,
    parameter int COUNT_WIDTH  = 8,
    parameter int ACT_WIDTH    = 2,
    parameter int HISTORY_LEN  = 4,    // Number of history entries
    parameter int FEAT_WIDTH   = 16    // Width of each feature in output
) (
    input  logic                   clk,
    input  logic                   rst_n,
    input  logic                   valid_i,

    // Current state inputs
    input  logic [ACC_WIDTH-1:0]   v_total_i,
    input  logic [COUNT_WIDTH-1:0] defect_count_i,
    input  logic [ACT_WIDTH-1:0]   action_i,

    // State vector output (packed features)
    output logic                   valid_o,
    output logic [FEAT_WIDTH-1:0]  v_current_o,           // Current V(t) scaled
    output logic [FEAT_WIDTH-1:0]  defect_count_current_o,
    output logic [FEAT_WIDTH-1:0]  action_current_o,

    // History outputs (oldest first)
    output logic [HISTORY_LEN*FEAT_WIDTH-1:0] v_history_o,
    output logic [HISTORY_LEN*FEAT_WIDTH-1:0] defect_history_o,
    output logic [HISTORY_LEN*ACT_WIDTH-1:0]  action_history_o,

    // Derived features
    output logic signed [FEAT_WIDTH-1:0] v_delta_o,       // V(t) - V(t-1)
    output logic [FEAT_WIDTH-1:0]        v_mean_o,        // Mean of V history
    output logic [COUNT_WIDTH-1:0]       defect_sum_o     // Sum of defect counts
);

    // History shift registers
    logic [FEAT_WIDTH-1:0]  v_history      [HISTORY_LEN-1:0];
    logic [FEAT_WIDTH-1:0]  defect_history [HISTORY_LEN-1:0];
    logic [ACT_WIDTH-1:0]   action_history [HISTORY_LEN-1:0];

    // Scale V(t) to FEAT_WIDTH (take lower bits)
    logic [FEAT_WIDTH-1:0] v_scaled;
    assign v_scaled = v_total_i[FEAT_WIDTH-1:0];

    // Scale defect count
    logic [FEAT_WIDTH-1:0] defect_scaled;
    assign defect_scaled = {{(FEAT_WIDTH-COUNT_WIDTH){1'b0}}, defect_count_i};

    // History update logic
    always_ff @(posedge clk or negedge rst_n) begin
        integer i_ff;  // Local loop variable for always_ff
        if (!rst_n) begin
            valid_o <= 1'b0;
            for (i_ff = 0; i_ff < HISTORY_LEN; i_ff = i_ff + 1) begin
                v_history[i_ff]      <= '0;
                defect_history[i_ff] <= '0;
                action_history[i_ff] <= '0;
            end
        end else begin
            valid_o <= valid_i;
            if (valid_i) begin
                // Shift history (oldest at index 0, newest at HISTORY_LEN-1)
                for (i_ff = 0; i_ff < HISTORY_LEN - 1; i_ff = i_ff + 1) begin
                    v_history[i_ff]      <= v_history[i_ff + 1];
                    defect_history[i_ff] <= defect_history[i_ff + 1];
                    action_history[i_ff] <= action_history[i_ff + 1];
                end
                // Insert new values at the end
                v_history[HISTORY_LEN - 1]      <= v_scaled;
                defect_history[HISTORY_LEN - 1] <= defect_scaled;
                action_history[HISTORY_LEN - 1] <= action_i;
            end
        end
    end

    // Current outputs
    assign v_current_o           = v_scaled;
    assign defect_count_current_o = defect_scaled;
    assign action_current_o      = {{(FEAT_WIDTH-ACT_WIDTH){1'b0}}, action_i};

    // Pack history outputs
    genvar g;
    generate
        for (g = 0; g < HISTORY_LEN; g = g + 1) begin : gen_pack_history
            assign v_history_o[g*FEAT_WIDTH +: FEAT_WIDTH]           = v_history[g];
            assign defect_history_o[g*FEAT_WIDTH +: FEAT_WIDTH]      = defect_history[g];
            assign action_history_o[g*ACT_WIDTH +: ACT_WIDTH]        = action_history[g];
        end
    endgenerate

    // Derived features
    // V delta: V(t) - V(t-1)
    logic signed [FEAT_WIDTH:0] v_delta_calc;
    always_comb begin
        v_delta_calc = $signed({1'b0, v_scaled}) - $signed({1'b0, v_history[HISTORY_LEN - 1]});
    end
    assign v_delta_o = v_delta_calc[FEAT_WIDTH-1:0];

    // V mean: simple average of history (shift-based approximation for HISTORY_LEN=4)
    logic [FEAT_WIDTH+1:0] v_sum;
    always_comb begin
        integer i_sum;  // Local loop variable
        v_sum = '0;
        for (i_sum = 0; i_sum < HISTORY_LEN; i_sum = i_sum + 1) begin
            v_sum = v_sum + v_history[i_sum];
        end
    end
    // Divide by HISTORY_LEN (assume power of 2 for simplicity)
    localparam int SHIFT_AMT = $clog2(HISTORY_LEN);
    assign v_mean_o = v_sum[FEAT_WIDTH + SHIFT_AMT - 1 -: FEAT_WIDTH];

    // Defect count sum
    logic [COUNT_WIDTH+1:0] defect_sum_calc;
    always_comb begin
        integer i_defect;  // Local loop variable
        defect_sum_calc = '0;
        for (i_defect = 0; i_defect < HISTORY_LEN; i_defect = i_defect + 1) begin
            defect_sum_calc = defect_sum_calc + defect_history[i_defect][COUNT_WIDTH-1:0];
        end
    end
    assign defect_sum_o = defect_sum_calc[COUNT_WIDTH-1:0];

endmodule
