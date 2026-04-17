`timescale 1ns/1ps

module cooling_jump_operator #(
    parameter int N_STAB       = 48,
    parameter int N_QUBITS     = 16,
    parameter int GAMMA_WIDTH  = 16,
    parameter int CODE_FAMILY_WIDTH = 2
) (
    input  logic clk,
    input  logic rst_n,
    input  logic valid_i,

    // Syndrome input (2 bits per stabilizer: 00=+1, 01=defect, 10=ambiguous, 11=error)
    input  logic [N_STAB*2-1:0]          syndrome_vec_i,

    // Per-stabilizer cooling rates from cooling_rate_calculator
    input  logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_i,
    input  logic [N_STAB-1:0]             cooling_active_i,

    // Code family selector
    // 00 = surface_code, 01 = plaquette, 10 = qldpc
    input  logic [CODE_FAMILY_WIDTH-1:0]   code_family_i,

    // Qubit-to-stabilizer mapping
    input  logic [N_STAB*4-1:0]           stab_to_qubit_i,

    // Outputs: jump operator pulse parameters per active stabilizer
    output logic                          valid_o,
    output logic                          active_jumps_o,
    output logic [N_STAB-1:0]             jump_stab_idx_o,
    output logic [N_QUBITS-1:0]          pulse_target_qubits_o,
    output logic [N_STAB*GAMMA_WIDTH-1:0] pulse_amplitude_o,
    output logic [N_STAB*15-1:0]          pulse_duration_o,
    output logic [N_STAB*2-1:0]           pulse_shape_o
);

    localparam logic [1:0] SYND_PLUS  = 2'b00;
    localparam logic [1:0] SYND_DEFECT = 2'b01;

    localparam logic [1:0] SHAPE_GAUSSIAN = 2'b00;
    localparam logic [1:0] SHAPE_DRAG    = 2'b01;
    localparam logic [1:0] SHAPE_SQUARE   = 2'b10;
    localparam logic [1:0] SHAPE_COSINE   = 2'b11;

    logic [N_STAB-1:0]             jump_active;
    logic [N_QUBITS-1:0]           target_qubits;
    logic [N_STAB*GAMMA_WIDTH-1:0]  amplitudes;
    logic [N_STAB*15-1:0]           durations;
    logic [N_STAB*2-1:0]            shapes;
    logic                           any_active;

    always_comb begin
        jump_active   = '0;
        target_qubits = '0;
        amplitudes    = '0;
        durations     = '0;
        shapes        = '0;
        any_active     = 1'b0;

        for (int j = 0; j < N_STAB; j++) begin
            logic [1:0]  synd;
            logic [GAMMA_WIDTH-1:0] gamma_j;
            logic        active_j;
            logic [3:0]  target_q;
            logic [GAMMA_WIDTH-1:0] amp;
            logic [14:0] dur;
            logic [1:0]  shape;

            synd    = syndrome_vec_i[j*2 +: 2];
            gamma_j = gamma_cool_vec_i[j*GAMMA_WIDTH +: GAMMA_WIDTH];
            active_j = cooling_active_i[j];
            target_q = stab_to_qubit_i[j*4 +: 4];

            if (synd == SYND_DEFECT && active_j) begin
                jump_active[j] = 1'b1;
                any_active = 1'b1;

                if (target_q < N_QUBITS) begin
                    target_qubits[target_q] = 1'b1;
                end

                amp = gamma_j;

                case (code_family_i)
                    2'b00: begin
                        shape = SHAPE_DRAG;
                        dur = 15'd80 + {7'b0, target_q[3:0], 4'b0};
                    end
                    2'b01: begin
                        shape = SHAPE_GAUSSIAN;
                        dur = 15'd100 + {7'b0, target_q[3:0], 4'b0};
                    end
                    default: begin
                        shape = SHAPE_SQUARE;
                        dur = 15'd60 + {7'b0, target_q[3:0], 4'b0};
                    end
                endcase

                amplitudes[j*GAMMA_WIDTH +: GAMMA_WIDTH] = amp;
                durations[j*15 +: 15] = dur;
                shapes[j*2 +: 2] = shape;
            end else begin
                amplitudes[j*GAMMA_WIDTH +: GAMMA_WIDTH] = '0;
                durations[j*15 +: 15] = '0;
                shapes[j*2 +: 2] = '0;
            end
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o              <= 1'b0;
            active_jumps_o       <= 1'b0;
            jump_stab_idx_o      <= '0;
            pulse_target_qubits_o <= '0;
            pulse_amplitude_o    <= '0;
            pulse_duration_o     <= '0;
            pulse_shape_o        <= '0;
        end else begin
            valid_o              <= valid_i;
            active_jumps_o      <= any_active;
            jump_stab_idx_o      <= jump_active;
            pulse_target_qubits_o <= target_qubits;
            pulse_amplitude_o    <= amplitudes;
            pulse_duration_o     <= durations;
            pulse_shape_o        <= shapes;
        end
    end

endmodule