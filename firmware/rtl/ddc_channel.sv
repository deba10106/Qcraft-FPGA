`timescale 1ns/1ps

// Digital Down-Converter (DDC) Channel
//
// Single-channel DDC with:
//   - NCO for LO generation (configurable frequency)
//   - Complex mixer (I/Q demodulation)
//   - CIC decimation filter
//   - Optional FIR compensation filter
//
// Used for per-stabilizer readout signal processing.

module ddc_channel #(
    parameter int ADC_WIDTH     = 14,    // ADC sample width
    parameter int NCO_WIDTH     = 32,    // NCO phase accumulator width
    parameter int LUT_DEPTH     = 1024,  // Sine/cosine LUT depth (power of 2)
    parameter int IQ_WIDTH      = 16,    // Internal I/Q width
    parameter int CIC_STAGES    = 3,     // CIC filter stages
    parameter int CIC_DECIM     = 16,    // CIC decimation factor
    parameter int OUTPUT_WIDTH  = 16     // Output I/Q width
) (
    input  logic                      clk,
    input  logic                      rst_n,

    // NCO configuration
    input  logic [NCO_WIDTH-1:0]      freq_word_i,     // Frequency tuning word
    input  logic [NCO_WIDTH-1:0]      phase_offset_i,  // Phase offset

    // ADC input
    input  logic                      adc_valid_i,
    input  logic signed [ADC_WIDTH-1:0] adc_data_i,

    // I/Q output (after decimation)
    output logic                      iq_valid_o,
    output logic signed [OUTPUT_WIDTH-1:0] i_data_o,
    output logic signed [OUTPUT_WIDTH-1:0] q_data_o,

    // Status
    output logic [NCO_WIDTH-1:0]      phase_o          // Current NCO phase
);

    // =========================================================================
    // NCO - Numerically Controlled Oscillator
    // =========================================================================
    
    localparam int LUT_ADDR_WIDTH = $clog2(LUT_DEPTH);
    
    logic [NCO_WIDTH-1:0] phase_acc;
    logic signed [IQ_WIDTH-1:0] sin_val, cos_val;
    
    // Phase accumulator
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            phase_acc <= '0;
        end else if (adc_valid_i) begin
            phase_acc <= phase_acc + freq_word_i;
        end
    end
    
    assign phase_o = phase_acc + phase_offset_i;
    
    // Sine/Cosine LUT
    logic signed [IQ_WIDTH-1:0] sin_lut [LUT_DEPTH-1:0];
    logic signed [IQ_WIDTH-1:0] cos_lut [LUT_DEPTH-1:0];
    
    // LUT initialization
    initial begin
        for (int i = 0; i < LUT_DEPTH; i++) begin
            sin_lut[i] = $rtoi($sin(2.0 * 3.14159265358979 * i / LUT_DEPTH) * ((1 << (IQ_WIDTH-2)) - 1));
            cos_lut[i] = $rtoi($cos(2.0 * 3.14159265358979 * i / LUT_DEPTH) * ((1 << (IQ_WIDTH-2)) - 1));
        end
    end
    
    // LUT read (use MSBs of phase for address)
    wire [LUT_ADDR_WIDTH-1:0] lut_addr = phase_o[NCO_WIDTH-1 -: LUT_ADDR_WIDTH];
    
    always_ff @(posedge clk) begin
        sin_val <= sin_lut[lut_addr];
        cos_val <= cos_lut[lut_addr];
    end

    // =========================================================================
    // Complex Mixer
    // =========================================================================
    
    logic signed [ADC_WIDTH+IQ_WIDTH-1:0] mix_i_full, mix_q_full;
    logic signed [IQ_WIDTH-1:0] mix_i, mix_q;
    logic mix_valid;
    
    // Delay ADC data to align with LUT output
    logic signed [ADC_WIDTH-1:0] adc_data_d;
    logic adc_valid_d;
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            adc_data_d  <= '0;
            adc_valid_d <= 1'b0;
        end else begin
            adc_data_d  <= adc_data_i;
            adc_valid_d <= adc_valid_i;
        end
    end
    
    // Multiply and truncate
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mix_i_full <= '0;
            mix_q_full <= '0;
            mix_valid  <= 1'b0;
        end else begin
            mix_valid <= adc_valid_d;
            if (adc_valid_d) begin
                mix_i_full <= adc_data_d * cos_val;
                mix_q_full <= adc_data_d * sin_val;
            end
        end
    end
    
    // Scale down to IQ_WIDTH (take MSBs, keep sign)
    localparam int MIXER_SHIFT = ADC_WIDTH - 2;  // Adjust for LUT scaling
    assign mix_i = mix_i_full[ADC_WIDTH+IQ_WIDTH-2 -: IQ_WIDTH];
    assign mix_q = mix_q_full[ADC_WIDTH+IQ_WIDTH-2 -: IQ_WIDTH];

    // =========================================================================
    // CIC Decimation Filter
    // =========================================================================
    
    // CIC integrator width (needs to accommodate growth)
    localparam int CIC_WIDTH = IQ_WIDTH + CIC_STAGES * $clog2(CIC_DECIM);
    
    // Integrator stages
    logic signed [CIC_WIDTH-1:0] integ_i [CIC_STAGES-1:0];
    logic signed [CIC_WIDTH-1:0] integ_q [CIC_STAGES-1:0];
    
    // Comb stages (at decimated rate)
    logic signed [CIC_WIDTH-1:0] comb_i [CIC_STAGES-1:0];
    logic signed [CIC_WIDTH-1:0] comb_q [CIC_STAGES-1:0];
    logic signed [CIC_WIDTH-1:0] comb_delay_i [CIC_STAGES-1:0];
    logic signed [CIC_WIDTH-1:0] comb_delay_q [CIC_STAGES-1:0];
    
    // Decimation counter
    logic [$clog2(CIC_DECIM)-1:0] decim_cnt;
    logic decim_tick;
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            decim_cnt <= '0;
        end else if (mix_valid) begin
            if (decim_cnt == CIC_DECIM - 1) begin
                decim_cnt <= '0;
            end else begin
                decim_cnt <= decim_cnt + 1'b1;
            end
        end
    end
    
    assign decim_tick = mix_valid && (decim_cnt == CIC_DECIM - 1);
    
    // Integrator section (runs at full rate)
    always_ff @(posedge clk or negedge rst_n) begin
        integer s;
        if (!rst_n) begin
            for (s = 0; s < CIC_STAGES; s = s + 1) begin
                integ_i[s] <= '0;
                integ_q[s] <= '0;
            end
        end else if (mix_valid) begin
            // First integrator takes mixer output
            integ_i[0] <= integ_i[0] + {{(CIC_WIDTH-IQ_WIDTH){mix_i[IQ_WIDTH-1]}}, mix_i};
            integ_q[0] <= integ_q[0] + {{(CIC_WIDTH-IQ_WIDTH){mix_q[IQ_WIDTH-1]}}, mix_q};
            
            // Cascaded integrators
            for (s = 1; s < CIC_STAGES; s = s + 1) begin
                integ_i[s] <= integ_i[s] + integ_i[s-1];
                integ_q[s] <= integ_q[s] + integ_q[s-1];
            end
        end
    end
    
    // Comb section (runs at decimated rate)
    logic comb_valid;
    
    always_ff @(posedge clk or negedge rst_n) begin
        integer s;
        if (!rst_n) begin
            for (s = 0; s < CIC_STAGES; s = s + 1) begin
                comb_i[s]       <= '0;
                comb_q[s]       <= '0;
                comb_delay_i[s] <= '0;
                comb_delay_q[s] <= '0;
            end
            comb_valid <= 1'b0;
        end else begin
            comb_valid <= decim_tick;
            
            if (decim_tick) begin
                // First comb takes last integrator output
                comb_i[0]       <= integ_i[CIC_STAGES-1] - comb_delay_i[0];
                comb_q[0]       <= integ_q[CIC_STAGES-1] - comb_delay_q[0];
                comb_delay_i[0] <= integ_i[CIC_STAGES-1];
                comb_delay_q[0] <= integ_q[CIC_STAGES-1];
                
                // Cascaded combs
                for (s = 1; s < CIC_STAGES; s = s + 1) begin
                    comb_i[s]       <= comb_i[s-1] - comb_delay_i[s];
                    comb_q[s]       <= comb_q[s-1] - comb_delay_q[s];
                    comb_delay_i[s] <= comb_i[s-1];
                    comb_delay_q[s] <= comb_q[s-1];
                end
            end
        end
    end

    // =========================================================================
    // Output scaling
    // =========================================================================
    
    // Bit growth in CIC: CIC_STAGES * log2(CIC_DECIM)
    localparam int CIC_GAIN_BITS = CIC_STAGES * $clog2(CIC_DECIM);
    
    // Take MSBs for output
    logic signed [OUTPUT_WIDTH-1:0] out_i, out_q;
    logic out_valid;
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_i     <= '0;
            out_q     <= '0;
            out_valid <= 1'b0;
        end else begin
            out_valid <= comb_valid;
            if (comb_valid) begin
                // Take upper bits, saturate if needed
                out_i <= comb_i[CIC_STAGES-1][CIC_WIDTH-1 -: OUTPUT_WIDTH];
                out_q <= comb_q[CIC_STAGES-1][CIC_WIDTH-1 -: OUTPUT_WIDTH];
            end
        end
    end
    
    assign iq_valid_o = out_valid;
    assign i_data_o   = out_i;
    assign q_data_o   = out_q;

endmodule
