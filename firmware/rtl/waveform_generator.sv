`timescale 1ns/1ps

// Waveform Generator for Cooling Pulses
//
// Generates IQ waveforms for each cooling channel using:
//   - Numerically Controlled Oscillator (NCO) for carrier frequency
//   - Envelope shaper (Gaussian, flat-top, or custom)
//   - Amplitude modulation from cooling rate commands
//
// This module outputs parallel IQ samples for all channels at the DAC rate.

module waveform_generator #(
    parameter int N_CHANNELS    = 48,
    parameter int PHASE_WIDTH   = 32,    // NCO phase accumulator width
    parameter int FREQ_WIDTH    = 32,    // Frequency tuning word width
    parameter int AMP_WIDTH     = 16,    // Amplitude width
    parameter int IQ_WIDTH      = 16,    // Output IQ sample width
    parameter int ENV_WIDTH     = 12,    // Envelope LUT address width
    parameter int ENV_DEPTH     = 4096   // Envelope LUT depth
) (
    input  logic                         clk,
    input  logic                         rst_n,

    // Per-channel frequency tuning words
    input  logic [N_CHANNELS*FREQ_WIDTH-1:0] freq_vec_i,

    // Per-channel phase offsets
    input  logic [N_CHANNELS*PHASE_WIDTH-1:0] phase_offset_vec_i,

    // Per-channel amplitudes (from cooling rate calculator)
    input  logic [N_CHANNELS*AMP_WIDTH-1:0] amplitude_vec_i,

    // Global envelope control
    input  logic                         env_start_i,       // Start envelope
    input  logic                         env_reset_i,       // Reset envelope to start
    input  logic [1:0]                   env_type_i,        // 0=flat, 1=gaussian, 2=cosine, 3=custom
    input  logic [ENV_WIDTH-1:0]         env_rise_len_i,    // Rise time in samples
    input  logic [ENV_WIDTH-1:0]         env_hold_len_i,    // Hold time in samples
    input  logic [ENV_WIDTH-1:0]         env_fall_len_i,    // Fall time in samples

    // Output IQ samples (packed: I then Q for each channel)
    output logic                         valid_o,
    output logic [N_CHANNELS*2*IQ_WIDTH-1:0] iq_vec_o,

    // Status
    output logic                         env_active_o,      // Envelope is running
    output logic                         env_done_o         // Envelope completed
);

    // ===========================================
    // Phase accumulators (one per channel)
    // ===========================================
    logic [PHASE_WIDTH-1:0] phase_acc [N_CHANNELS-1:0];

    genvar ch;
    generate
        for (ch = 0; ch < N_CHANNELS; ch = ch + 1) begin : gen_nco
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    phase_acc[ch] <= '0;
                end else begin
                    // Add frequency tuning word each cycle
                    phase_acc[ch] <= phase_acc[ch] +
                        freq_vec_i[ch*FREQ_WIDTH +: FREQ_WIDTH] +
                        phase_offset_vec_i[ch*PHASE_WIDTH +: PHASE_WIDTH];
                end
            end
        end
    endgenerate

    // ===========================================
    // Envelope Generator FSM
    // ===========================================
    typedef enum logic [1:0] {
        ENV_IDLE,
        ENV_RISE,
        ENV_HOLD,
        ENV_FALL
    } env_state_t;

    env_state_t env_state;
    logic [ENV_WIDTH-1:0] env_counter;
    logic [AMP_WIDTH-1:0] env_value;

    // Envelope value calculation
    logic [AMP_WIDTH-1:0] env_rise_val, env_hold_val, env_fall_val;

    always_comb begin
        // Linear ramp for rise (can be replaced with Gaussian LUT)
        if (env_rise_len_i != 0) begin
            env_rise_val = (env_counter << (AMP_WIDTH - ENV_WIDTH)) / env_rise_len_i;
        end else begin
            env_rise_val = {AMP_WIDTH{1'b1}};
        end

        env_hold_val = {AMP_WIDTH{1'b1}};  // Full amplitude

        // Linear ramp for fall
        if (env_fall_len_i != 0) begin
            env_fall_val = {AMP_WIDTH{1'b1}} - ((env_counter << (AMP_WIDTH - ENV_WIDTH)) / env_fall_len_i);
        end else begin
            env_fall_val = '0;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            env_state   <= ENV_IDLE;
            env_counter <= '0;
            env_value   <= '0;
            env_done_o  <= 1'b0;
        end else begin
            if (env_reset_i) begin
                env_state   <= ENV_IDLE;
                env_counter <= '0;
                env_value   <= '0;
                env_done_o  <= 1'b0;
            end else begin
                case (env_state)
                    ENV_IDLE: begin
                        env_done_o <= 1'b0;
                        if (env_start_i) begin
                            env_state   <= ENV_RISE;
                            env_counter <= '0;
                        end
                    end

                    ENV_RISE: begin
                        env_value <= env_rise_val;
                        if (env_counter >= env_rise_len_i) begin
                            env_state   <= ENV_HOLD;
                            env_counter <= '0;
                        end else begin
                            env_counter <= env_counter + 1'b1;
                        end
                    end

                    ENV_HOLD: begin
                        env_value <= env_hold_val;
                        if (env_counter >= env_hold_len_i) begin
                            env_state   <= ENV_FALL;
                            env_counter <= '0;
                        end else begin
                            env_counter <= env_counter + 1'b1;
                        end
                    end

                    ENV_FALL: begin
                        env_value <= env_fall_val;
                        if (env_counter >= env_fall_len_i) begin
                            env_state   <= ENV_IDLE;
                            env_counter <= '0;
                            env_done_o  <= 1'b1;
                        end else begin
                            env_counter <= env_counter + 1'b1;
                        end
                    end
                endcase
            end
        end
    end

    assign env_active_o = (env_state != ENV_IDLE);

    // ===========================================
    // Sine/Cosine LUT (shared, addressed by phase MSBs)
    // ===========================================
    localparam int LUT_ADDR_WIDTH = 10;  // 1024 entries
    localparam int LUT_DEPTH = 1 << LUT_ADDR_WIDTH;

    // Generate sine LUT at elaboration time
    logic signed [IQ_WIDTH-1:0] sin_lut [LUT_DEPTH-1:0];
    logic signed [IQ_WIDTH-1:0] cos_lut [LUT_DEPTH-1:0];

    // Initialize LUT with sine/cosine values
    initial begin
        for (int i = 0; i < LUT_DEPTH; i = i + 1) begin
            // Scale to IQ_WIDTH-1 bits (leave headroom)
            sin_lut[i] = $rtoi($sin(2.0 * 3.14159265358979 * i / LUT_DEPTH) * ((1 << (IQ_WIDTH-2)) - 1));
            cos_lut[i] = $rtoi($cos(2.0 * 3.14159265358979 * i / LUT_DEPTH) * ((1 << (IQ_WIDTH-2)) - 1));
        end
    end

    // ===========================================
    // Per-channel IQ generation
    // ===========================================
    logic [N_CHANNELS*2*IQ_WIDTH-1:0] iq_next;

    always_comb begin
        iq_next = '0;

        for (int j = 0; j < N_CHANNELS; j = j + 1) begin
            logic [LUT_ADDR_WIDTH-1:0] lut_addr;
            logic signed [IQ_WIDTH-1:0] sin_val, cos_val;
            logic [AMP_WIDTH-1:0] amp;
            logic [AMP_WIDTH-1:0] modulated_amp;
            logic signed [IQ_WIDTH+AMP_WIDTH-1:0] i_scaled, q_scaled;

            // Use MSBs of phase accumulator for LUT address
            lut_addr = phase_acc[j][PHASE_WIDTH-1 -: LUT_ADDR_WIDTH];

            // Lookup sine/cosine
            sin_val = sin_lut[lut_addr];
            cos_val = cos_lut[lut_addr];

            // Get per-channel amplitude
            amp = amplitude_vec_i[j*AMP_WIDTH +: AMP_WIDTH];

            // Apply envelope modulation
            modulated_amp = (amp * env_value) >> AMP_WIDTH;

            // Scale sine/cosine by amplitude
            i_scaled = cos_val * $signed({1'b0, modulated_amp});
            q_scaled = sin_val * $signed({1'b0, modulated_amp});

            // Take MSBs for output
            iq_next[(j*2*IQ_WIDTH) +: IQ_WIDTH] = i_scaled[IQ_WIDTH+AMP_WIDTH-1 -: IQ_WIDTH];
            iq_next[(j*2*IQ_WIDTH) + IQ_WIDTH +: IQ_WIDTH] = q_scaled[IQ_WIDTH+AMP_WIDTH-1 -: IQ_WIDTH];
        end
    end

    // Output register
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_o  <= 1'b0;
            iq_vec_o <= '0;
        end else begin
            valid_o  <= env_active_o;
            iq_vec_o <= iq_next;
        end
    end

endmodule
