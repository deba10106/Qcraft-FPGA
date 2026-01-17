`timescale 1ns/1ps

// Simplified digital syndrome detector.
//
// Consumes per-stabilizer I/Q samples and produces 2-bit syndromes:
//   2'b00 : +1 eigenspace (no defect)
//   2'b01 : -1 eigenspace (defect present)
//   2'b10 : ambiguous region
//   2'b11 : reserved (not used here)
//
// Magnitude is approximated as |I| + |Q| to avoid costly sqrt.
// Classification is based on low / high magnitude thresholds.

module syndrome_detector #(
    parameter int N_STAB    = 48,
    parameter int IQ_WIDTH  = 12,
    parameter int CONF_WIDTH = 8   // Confidence score width
) (
    input  logic                               clk,
    input  logic                               rst_n,
    input  logic                               valid_i,
    // Packed I/Q samples: for each stabilizer j, {I_j, Q_j}
    input  logic [N_STAB*2*IQ_WIDTH-1:0]       iq_vec_i,

    // Runtime-configurable thresholds
    input  logic [IQ_WIDTH:0]                  mag_thresh_low_i,   // Below: no defect
    input  logic [IQ_WIDTH:0]                  mag_thresh_high_i,  // Above: defect

    output logic                               valid_o,
    output logic [N_STAB*2-1:0]                syndrome_vec_o,
    // Per-stabilizer confidence scores (distance from threshold)
    output logic [N_STAB*CONF_WIDTH-1:0]       confidence_vec_o,
    // Count of ambiguous detections in this sample
    output logic [$clog2(N_STAB):0]            ambiguous_count_o
);

    logic [N_STAB*2-1:0]           syndrome_next;
    logic [N_STAB*CONF_WIDTH-1:0]   confidence_next;
    logic [$clog2(N_STAB):0]        ambig_count_next;

    // Helper function: absolute value of signed IQ sample
    function automatic [IQ_WIDTH-1:0] abs_val(input logic signed [IQ_WIDTH-1:0] x);
        begin
            if (x[IQ_WIDTH-1]) abs_val = -x; else abs_val = x;
        end
    endfunction

    always_comb begin
        syndrome_next    = '0;
        confidence_next  = '0;
        ambig_count_next = '0;

        for (int j = 0; j < N_STAB; j++) begin
            // Extract I/Q for stabilizer j
            logic signed [IQ_WIDTH-1:0] i_s, q_s;
            logic [IQ_WIDTH-1:0]        i_abs, q_abs;
            logic [IQ_WIDTH:0]          mag_approx; // one extra bit for sum
            logic [CONF_WIDTH-1:0]      conf;

            i_s = iq_vec_i[(j*2*IQ_WIDTH) +: IQ_WIDTH];
            q_s = iq_vec_i[(j*2*IQ_WIDTH) + IQ_WIDTH +: IQ_WIDTH];

            i_abs = abs_val(i_s);
            q_abs = abs_val(q_s);
            mag_approx = i_abs + q_abs;

            // Classify based on configurable thresholds
            if (mag_approx < mag_thresh_low_i) begin
                // +1 eigenspace (no defect)
                syndrome_next[j*2 +: 2] = 2'b00;
                // Confidence: distance from threshold (saturate to CONF_WIDTH)
                conf = (mag_thresh_low_i - mag_approx) > ((1 << CONF_WIDTH) - 1) ?
                       {CONF_WIDTH{1'b1}} : (mag_thresh_low_i - mag_approx);
            end else if (mag_approx > mag_thresh_high_i) begin
                // -1 eigenspace (defect present)
                syndrome_next[j*2 +: 2] = 2'b01;
                // Confidence: distance from threshold
                conf = (mag_approx - mag_thresh_high_i) > ((1 << CONF_WIDTH) - 1) ?
                       {CONF_WIDTH{1'b1}} : (mag_approx - mag_thresh_high_i);
            end else begin
                // Ambiguous region
                syndrome_next[j*2 +: 2] = 2'b10;
                conf = '0;  // Zero confidence for ambiguous
                ambig_count_next = ambig_count_next + 1'b1;
            end

            confidence_next[j*CONF_WIDTH +: CONF_WIDTH] = conf;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o          <= 1'b0;
            syndrome_vec_o   <= '0;
            confidence_vec_o <= '0;
            ambiguous_count_o <= '0;
        end else begin
            valid_o          <= valid_i;
            syndrome_vec_o   <= syndrome_next;
            confidence_vec_o <= confidence_next;
            ambiguous_count_o <= ambig_count_next;
        end
    end

endmodule
