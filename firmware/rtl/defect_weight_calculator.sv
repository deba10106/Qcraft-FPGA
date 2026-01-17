`timescale 1ns/1ps

module defect_weight_calculator #(
    parameter int N_STAB        = 48,
    parameter int WEIGHT_WIDTH  = 16,
    parameter int ACC_WIDTH     = 32,
    parameter int COUNT_WIDTH   = 8
) (
    input  logic                          clk,
    input  logic                          rst_n,
    input  logic                          valid_i,
    input  logic [N_STAB*2-1:0]           syndrome_vec_i,
    input  logic [N_STAB*WEIGHT_WIDTH-1:0] weight_vec_i,

    output logic                          valid_o,
    output logic [ACC_WIDTH-1:0]          v_total_o,
    // Per-stabilizer defect weights v_j (0 if no defect, weight if defect)
    output logic [N_STAB*WEIGHT_WIDTH-1:0] v_per_stab_o,
    // Count of active defects
    output logic [COUNT_WIDTH-1:0]        defect_count_o,
    // Maximum single-stabilizer weight (for monitoring)
    output logic [WEIGHT_WIDTH-1:0]       v_max_o
);

    logic [ACC_WIDTH-1:0]            sum_next;
    logic [N_STAB*WEIGHT_WIDTH-1:0]  v_per_stab_next;
    logic [COUNT_WIDTH-1:0]          defect_count_next;
    logic [WEIGHT_WIDTH-1:0]         v_max_next;

    always_comb begin
        sum_next          = '0;
        v_per_stab_next   = '0;
        defect_count_next = '0;
        v_max_next        = '0;

        for (int j = 0; j < N_STAB; j++) begin
            logic [1:0] synd;
            logic [WEIGHT_WIDTH-1:0] weight;
            synd   = syndrome_vec_i[j*2 +: 2];
            weight = weight_vec_i[j*WEIGHT_WIDTH +: WEIGHT_WIDTH];

            if (synd == 2'b01) begin
                // Defect present: add to total and record per-stabilizer
                sum_next = sum_next + {{(ACC_WIDTH-WEIGHT_WIDTH){1'b0}}, weight};
                v_per_stab_next[j*WEIGHT_WIDTH +: WEIGHT_WIDTH] = weight;
                defect_count_next = defect_count_next + 1'b1;

                // Track maximum weight
                if (weight > v_max_next) begin
                    v_max_next = weight;
                end
            end else begin
                // No defect: zero weight for this stabilizer
                v_per_stab_next[j*WEIGHT_WIDTH +: WEIGHT_WIDTH] = '0;
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o        <= 1'b0;
            v_total_o      <= '0;
            v_per_stab_o   <= '0;
            defect_count_o <= '0;
            v_max_o        <= '0;
        end else begin
            valid_o        <= valid_i;
            v_total_o      <= sum_next;
            v_per_stab_o   <= v_per_stab_next;
            defect_count_o <= defect_count_next;
            v_max_o        <= v_max_next;
        end
    end

endmodule
