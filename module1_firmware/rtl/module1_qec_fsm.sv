`timescale 1ns/1ps

module module1_qec_fsm #(
    parameter int MAX_ROUNDS = 32,
    parameter int DECODE_TIMEOUT_CYCLES = 256
) (
    input  logic clk_qec,
    input  logic rst_n_qec,

    input  logic start_cmd_i,
    input  logic stop_cmd_i,
    input  logic pause_cmd_i,
    input  logic resume_cmd_i,

    input  logic round_start_i,
    input  logic round_end_i,
    input  logic decode_done_i,
    input  logic correction_applied_i,

    output logic qec_enable_o,
    output logic measuring_x_o,
    output logic measuring_z_o,
    output logic decoding_o,
    output logic applying_o,
    output logic qec_fault_o,
    output logic idle_o,

    output logic handoff_req_o,
    input  logic handoff_ack_i,

    output logic [$clog2(MAX_ROUNDS)-1:0] round_count_o
);

    typedef enum logic [2:0] {
        ST_IDLE            = 3'd0,
        ST_MEASURE_X       = 3'd1,
        ST_DECODE_X        = 3'd2,
        ST_APPLY_X_CORR    = 3'd3,
        ST_MEASURE_Z       = 3'd4,
        ST_DECODE_Z        = 3'd5,
        ST_APPLY_Z_CORR    = 3'd6
    } state_t;

    state_t state_d, state_q;

    logic [$clog2(MAX_ROUNDS)-1:0] round_cnt_d, round_cnt_q;
    logic [$clog2(DECODE_TIMEOUT_CYCLES)-1:0] timeout_cnt_d, timeout_cnt_q;
    logic fault_d, fault_q;

    always_comb begin
        state_d = state_q;
        round_cnt_d = round_cnt_q;
        timeout_cnt_d = timeout_cnt_q;
        fault_d = fault_q;

        unique case (state_q)
            ST_IDLE: begin
                if (start_cmd_i) begin
                    state_d = ST_MEASURE_X;
                    round_cnt_d = '0;
                    fault_d = 1'b0;
                end
            end
            ST_MEASURE_X: begin
                if (stop_cmd_i) begin
                    state_d = ST_IDLE;
                end else if (round_end_i) begin
                    state_d = ST_DECODE_X;
                    timeout_cnt_d = '0;
                end
            end
            ST_DECODE_X: begin
                if (decode_done_i) begin
                    state_d = ST_APPLY_X_CORR;
                    timeout_cnt_d = '0;
                end else if (timeout_cnt_q >= DECODE_TIMEOUT_CYCLES[$clog2(DECODE_TIMEOUT_CYCLES)-1:0]) begin
                    state_d = ST_IDLE;
                    fault_d = 1'b1;
                end else begin
                    timeout_cnt_d = timeout_cnt_q + 1'b1;
                end
            end
            ST_APPLY_X_CORR: begin
                if (correction_applied_i) begin
                    state_d = ST_MEASURE_Z;
                end else if (timeout_cnt_q >= DECODE_TIMEOUT_CYCLES[$clog2(DECODE_TIMEOUT_CYCLES)-1:0]) begin
                    state_d = ST_IDLE;
                    fault_d = 1'b1;
                end else begin
                    timeout_cnt_d = timeout_cnt_q + 1'b1;
                end
            end
            ST_MEASURE_Z: begin
                if (stop_cmd_i) begin
                    state_d = ST_IDLE;
                end else if (round_end_i) begin
                    state_d = ST_DECODE_Z;
                    timeout_cnt_d = '0;
                end
            end
            ST_DECODE_Z: begin
                if (decode_done_i) begin
                    state_d = ST_APPLY_Z_CORR;
                    timeout_cnt_d = '0;
                end else if (timeout_cnt_q >= DECODE_TIMEOUT_CYCLES[$clog2(DECODE_TIMEOUT_CYCLES)-1:0]) begin
                    state_d = ST_IDLE;
                    fault_d = 1'b1;
                end else begin
                    timeout_cnt_d = timeout_cnt_q + 1'b1;
                end
            end
            ST_APPLY_Z_CORR: begin
                if (correction_applied_i) begin
                    round_cnt_d = round_cnt_q + 1'b1;
                    if (round_cnt_q >= MAX_ROUNDS[$clog2(MAX_ROUNDS)-1:0] - 1) begin
                        state_d = ST_IDLE;
                    end else begin
                        state_d = ST_MEASURE_X;
                    end
                end else if (timeout_cnt_q >= DECODE_TIMEOUT_CYCLES[$clog2(DECODE_TIMEOUT_CYCLES)-1:0]) begin
                    state_d = ST_IDLE;
                    fault_d = 1'b1;
                end else begin
                    timeout_cnt_d = timeout_cnt_q + 1'b1;
                end
            end
            default: begin
                state_d = ST_IDLE;
            end
        endcase

        if (pause_cmd_i && state_q inside {ST_MEASURE_X, ST_MEASURE_Z}) begin
            state_d = ST_IDLE;
            handoff_req_o = 1'b1;
        end
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            state_q       <= ST_IDLE;
            round_cnt_q    <= '0;
            timeout_cnt_q  <= '0;
            fault_q        <= 1'b0;
        end else begin
            state_q       <= state_d;
            round_cnt_q   <= round_cnt_d;
            timeout_cnt_q <= timeout_cnt_d;
            fault_q       <= fault_d;
        end
    end

    assign qec_enable_o   = (state_q != ST_IDLE);
    assign measuring_x_o   = (state_q == ST_MEASURE_X);
    assign measuring_z_o   = (state_q == ST_MEASURE_Z);
    assign decoding_o      = (state_q == ST_DECODE_X) || (state_q == ST_DECODE_Z);
    assign applying_o      = (state_q == ST_APPLY_X_CORR) || (state_q == ST_APPLY_Z_CORR);
    assign qec_fault_o     = fault_q;
    assign idle_o           = (state_q == ST_IDLE);
    assign handoff_req_o   = (state_q == ST_IDLE) && start_cmd_i && pause_cmd_i;
    assign round_count_o   = round_cnt_q;

endmodule