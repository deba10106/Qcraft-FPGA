module module1_qec_fsm (
    input  logic clk_qec,
    input  logic rst_n_qec,

    input  logic start_cmd_i,
    input  logic stop_cmd_i,
    input  logic pause_cmd_i,
    input  logic resume_cmd_i,

    input  logic round_start_i,
    input  logic round_end_i,

    output logic qec_enable_o
);

    typedef enum logic [1:0] {
        ST_IDLE  = 2'b00,
        ST_RUN   = 2'b01,
        ST_PAUSE = 2'b10
    } state_t;

    state_t state_d, state_q;

    always_comb begin
        state_d = state_q;
        unique case (state_q)
            ST_IDLE: begin
                if (start_cmd_i) begin
                    state_d = ST_RUN;
                end
            end
            ST_RUN: begin
                if (stop_cmd_i) begin
                    state_d = ST_IDLE;
                end else if (pause_cmd_i) begin
                    state_d = ST_PAUSE;
                end
            end
            ST_PAUSE: begin
                if (stop_cmd_i) begin
                    state_d = ST_IDLE;
                end else if (resume_cmd_i) begin
                    state_d = ST_RUN;
                end
            end
            default: begin
                state_d = ST_IDLE;
            end
        endcase
    end

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            state_q <= ST_IDLE;
        end else begin
            state_q <= state_d;
        end
    end

    always_comb begin
        qec_enable_o = (state_q == ST_RUN);
    end

endmodule
