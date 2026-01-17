`timescale 1ns/1ps

// Telemetry Streamer Module
//
// Collects runtime metrics and streams them to host via DMA.
// Supports:
//   - Periodic snapshot of system state
//   - Triggered capture on events (CKL violation, etc.)
//   - Circular buffer with configurable depth
//   - AXI-Stream output for DMA engine
//
// Telemetry packet format (configurable):
//   - Timestamp (32-bit cycle counter)
//   - V(t) total defect weight
//   - Defect count
//   - RL action
//   - Cooling rate summary
//   - CKL flags
//   - Custom fields

module telemetry_streamer #(
    parameter int ACC_WIDTH     = 32,
    parameter int COUNT_WIDTH   = 8,
    parameter int ACTION_WIDTH  = 4,
    parameter int GAMMA_WIDTH   = 16,
    parameter int N_STAB        = 48,
    parameter int FIFO_DEPTH    = 256,  // Telemetry FIFO depth
    parameter int AXIS_WIDTH    = 64    // AXI-Stream data width
) (
    input  logic                     clk,
    input  logic                     rst_n,

    // Control inputs
    input  logic                     enable_i,           // Enable telemetry capture
    input  logic [15:0]              sample_period_i,    // Cycles between samples (0 = every cycle)
    input  logic                     trigger_i,          // Force immediate capture
    input  logic                     clear_i,            // Clear FIFO

    // Telemetry inputs
    input  logic                     data_valid_i,
    input  logic [ACC_WIDTH-1:0]     v_total_i,
    input  logic [COUNT_WIDTH-1:0]   defect_count_i,
    input  logic [ACTION_WIDTH-1:0]  action_i,
    input  logic [GAMMA_WIDTH-1:0]   gamma_effective_i,
    input  logic                     ckl_violation_rising_i,
    input  logic                     ckl_violation_slow_i,
    input  logic                     ckl_violation_sat_i,
    input  logic                     safe_state_i,
    input  logic                     trend_improving_i,
    input  logic                     trend_worsening_i,

    // Extended telemetry (optional)
    input  logic [31:0]              custom_field0_i,
    input  logic [31:0]              custom_field1_i,

    // AXI-Stream output (to DMA)
    output logic                     m_axis_tvalid,
    input  logic                     m_axis_tready,
    output logic [AXIS_WIDTH-1:0]    m_axis_tdata,
    output logic                     m_axis_tlast,
    output logic [(AXIS_WIDTH/8)-1:0] m_axis_tkeep,

    // Status outputs
    output logic [$clog2(FIFO_DEPTH):0] fifo_level_o,
    output logic                     fifo_full_o,
    output logic                     fifo_empty_o,
    output logic [31:0]              sample_count_o,     // Total samples captured
    output logic [31:0]              dropped_count_o     // Samples dropped due to full FIFO
);

    // Telemetry packet structure (2 x 64-bit words = 128 bits)
    // Word 0: [63:32] timestamp, [31:0] v_total
    // Word 1: [63:56] flags, [55:48] action, [47:40] defect_count, [39:24] gamma, [23:0] custom
    
    localparam int PACKET_WORDS = 2;

    // Timestamp counter
    logic [31:0] timestamp;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            timestamp <= '0;
        end else begin
            timestamp <= timestamp + 1'b1;
        end
    end

    // Sample period counter
    logic [15:0] period_counter;
    logic        sample_trigger;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            period_counter <= '0;
        end else if (enable_i && data_valid_i) begin
            if (period_counter >= sample_period_i) begin
                period_counter <= '0;
            end else begin
                period_counter <= period_counter + 1'b1;
            end
        end
    end

    assign sample_trigger = enable_i && data_valid_i && 
                           (trigger_i || (period_counter >= sample_period_i));

    // Pack telemetry packet
    logic [AXIS_WIDTH-1:0] packet_word0, packet_word1;
    logic [7:0] flags;

    assign flags = {
        2'b0,                    // Reserved
        trend_worsening_i,
        trend_improving_i,
        safe_state_i,
        ckl_violation_sat_i,
        ckl_violation_slow_i,
        ckl_violation_rising_i
    };

    assign packet_word0 = {timestamp, v_total_i};
    assign packet_word1 = {
        flags,                                           // [63:56]
        {(8-ACTION_WIDTH){1'b0}}, action_i,             // [55:48]
        defect_count_i,                                  // [47:40]
        gamma_effective_i,                               // [39:24]
        custom_field0_i[23:0]                            // [23:0]
    };

    // FIFO for telemetry packets
    localparam int FIFO_WIDTH = AXIS_WIDTH;
    localparam int FIFO_ADDR_WIDTH = $clog2(FIFO_DEPTH);

    logic [FIFO_WIDTH-1:0] fifo_mem [FIFO_DEPTH-1:0];
    logic [FIFO_ADDR_WIDTH:0] wr_ptr, rd_ptr;
    logic fifo_we, fifo_re;
    logic [FIFO_WIDTH-1:0] fifo_din, fifo_dout;

    // Write state machine (writes 2 words per packet)
    typedef enum logic [1:0] {
        WR_IDLE,
        WR_WORD0,
        WR_WORD1
    } wr_state_t;

    wr_state_t wr_state;
    logic packet_captured;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_state <= WR_IDLE;
            fifo_we  <= 1'b0;
            fifo_din <= '0;
            packet_captured <= 1'b0;
        end else begin
            fifo_we <= 1'b0;
            packet_captured <= 1'b0;

            case (wr_state)
                WR_IDLE: begin
                    if (sample_trigger && !fifo_full_o) begin
                        fifo_din <= packet_word0;
                        fifo_we  <= 1'b1;
                        wr_state <= WR_WORD1;
                    end
                end

                WR_WORD1: begin
                    if (!fifo_full_o) begin
                        fifo_din <= packet_word1;
                        fifo_we  <= 1'b1;
                        wr_state <= WR_IDLE;
                        packet_captured <= 1'b1;
                    end
                end

                default: wr_state <= WR_IDLE;
            endcase

            if (clear_i) begin
                wr_state <= WR_IDLE;
            end
        end
    end

    // FIFO write pointer
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
        end else if (clear_i) begin
            wr_ptr <= '0;
        end else if (fifo_we && !fifo_full_o) begin
            wr_ptr <= wr_ptr + 1'b1;
        end
    end

    // FIFO memory write
    always_ff @(posedge clk) begin
        if (fifo_we && !fifo_full_o) begin
            fifo_mem[wr_ptr[FIFO_ADDR_WIDTH-1:0]] <= fifo_din;
        end
    end

    // Read state machine (streams to AXI-Stream)
    typedef enum logic [1:0] {
        RD_IDLE,
        RD_WORD0,
        RD_WORD1
    } rd_state_t;

    rd_state_t rd_state;
    logic [FIFO_WIDTH-1:0] rd_data_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_state       <= RD_IDLE;
            rd_ptr         <= '0;
            m_axis_tvalid  <= 1'b0;
            m_axis_tdata   <= '0;
            m_axis_tlast   <= 1'b0;
        end else if (clear_i) begin
            rd_state       <= RD_IDLE;
            rd_ptr         <= '0;
            m_axis_tvalid  <= 1'b0;
        end else begin
            case (rd_state)
                RD_IDLE: begin
                    m_axis_tvalid <= 1'b0;
                    m_axis_tlast  <= 1'b0;
                    // Check if we have at least 2 words (1 packet)
                    if ((wr_ptr - rd_ptr) >= 2) begin
                        m_axis_tdata  <= fifo_mem[rd_ptr[FIFO_ADDR_WIDTH-1:0]];
                        m_axis_tvalid <= 1'b1;
                        m_axis_tlast  <= 1'b0;
                        rd_state      <= RD_WORD0;
                    end
                end

                RD_WORD0: begin
                    if (m_axis_tready) begin
                        rd_ptr        <= rd_ptr + 1'b1;
                        m_axis_tdata  <= fifo_mem[(rd_ptr[FIFO_ADDR_WIDTH-1:0] + 1)];
                        m_axis_tlast  <= 1'b1;  // Last word of packet
                        rd_state      <= RD_WORD1;
                    end
                end

                RD_WORD1: begin
                    if (m_axis_tready) begin
                        rd_ptr        <= rd_ptr + 1'b1;
                        m_axis_tvalid <= 1'b0;
                        m_axis_tlast  <= 1'b0;
                        rd_state      <= RD_IDLE;
                    end
                end

                default: rd_state <= RD_IDLE;
            endcase
        end
    end

    assign m_axis_tkeep = {(AXIS_WIDTH/8){1'b1}};  // All bytes valid

    // FIFO status
    wire [FIFO_ADDR_WIDTH:0] fifo_count = wr_ptr - rd_ptr;
    assign fifo_level_o = fifo_count;
    assign fifo_full_o  = (fifo_count >= FIFO_DEPTH - 2);  // Leave room for 2-word packet
    assign fifo_empty_o = (fifo_count == 0);

    // Statistics counters
    logic [31:0] sample_count_reg, dropped_count_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sample_count_reg  <= '0;
            dropped_count_reg <= '0;
        end else if (clear_i) begin
            sample_count_reg  <= '0;
            dropped_count_reg <= '0;
        end else begin
            if (packet_captured) begin
                sample_count_reg <= sample_count_reg + 1'b1;
            end
            if (sample_trigger && fifo_full_o) begin
                dropped_count_reg <= dropped_count_reg + 1'b1;
            end
        end
    end

    assign sample_count_o  = sample_count_reg;
    assign dropped_count_o = dropped_count_reg;

endmodule
