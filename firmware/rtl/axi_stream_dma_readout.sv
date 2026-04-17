`timescale 1ns/1ps

// AXI-Stream DMA Readout Interface for Experience Buffer
//
// Provides a master AXI-Stream port for streaming experience buffer
// data to the ARM processor (PS) on ZCU216 for RL training.
// Also supports register-based random access for batch sampling.
//
// Reference: Plan Section 1.1 — "Add experience buffer DMA readout
// interface (AXI-Stream master to ARM cores)"

module axi_stream_dma_readout #(
    parameter int STATE_WIDTH   = 64,
    parameter int ACTION_WIDTH  = 4,
    parameter int REWARD_WIDTH  = 16,
    parameter int AXIS_DATA_W  = 64,
    parameter int BUFFER_DEPTH  = 1024,
    parameter int ADDR_WIDTH    = 10
) (
    input  logic                               clk,
    input  logic                               rst_n,

    // Experience buffer connection (slave read)
    input  logic                               exp_rd_valid_i,
    input  logic [STATE_WIDTH-1:0]             exp_rd_state_i,
    input  logic [ACTION_WIDTH-1:0]            exp_rd_action_i,
    input  logic signed [REWARD_WIDTH-1:0]      exp_rd_reward_i,
    input  logic [STATE_WIDTH-1:0]             exp_rd_next_state_i,
    input  logic                               exp_rd_done_i,

    // Random access interface to experience buffer
    output logic                               exp_rd_req_o,
    output logic [ADDR_WIDTH-1:0]              exp_rd_addr_o,
    input  logic [ADDR_WIDTH:0]                exp_fill_level_i,

    // AXI-Stream master output (to ARM PS DMA)
    output logic                               m_axis_tvalid,
    input  logic                               m_axis_tready,
    output logic [AXIS_DATA_W-1:0]            m_axis_tdata,
    output logic                               m_axis_tlast,
    output logic [7:0]                         m_axis_tkeep,

    // DMA control (from config registers)
    input  logic                               dma_start_i,       // Pulse to start DMA transfer
    input  logic                               dma_stop_i,        // Stop transfer
    input  logic [ADDR_WIDTH:0]                dma_count_i,       // Number of entries to transfer
    input  logic                               dma_continuous_i,  // Continuous streaming mode

    // DMA status
    output logic                               dma_busy_o,        // DMA transfer in progress
    output logic [ADDR_WIDTH:0]                dma_transferred_o, // Entries transferred
    output logic                               dma_done_o         // Transfer complete pulse
);

    // Entry packing: state(64) | action(4) | reward(16) | next_state(64) | done(1) = 149 bits
    // Pack into two 64-bit AXI-Stream beats per entry:
    //   Beat 0: state[63:0]
    //   Beat 1: {next_state[63:32], reward[15:0], action[3:0], done, 0[11:0]}
    //   Beat 2: next_state[31:0]
    // For simplicity, use 3 beats per entry with tlast on beat 2.

    typedef enum logic [2:0] {
        DMA_IDLE,
        DMA_REQ,
        DMA_WAIT,
        DMA_PACK0,
        DMA_PACK1,
        DMA_PACK2,
        DMA_DONE
    } dma_state_t;

    dma_state_t state;
    logic [ADDR_WIDTH:0] count;
    logic [ADDR_WIDTH:0] transferred;

    // Current experience data registers
    logic [STATE_WIDTH-1:0]        cur_state;
    logic [ACTION_WIDTH-1:0]       cur_action;
    logic signed [REWARD_WIDTH-1:0] cur_reward;
    logic [STATE_WIDTH-1:0]        cur_next_state;
    logic                          cur_done;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state           <= DMA_IDLE;
            count           <= '0;
            transferred     <= '0;
            cur_state       <= '0;
            cur_action      <= '0;
            cur_reward      <= '0;
            cur_next_state  <= '0;
            cur_done        <= 1'b0;
            m_axis_tvalid   <= 1'b0;
            m_axis_tdata    <= '0;
            m_axis_tlast    <= 1'b0;
            m_axis_tkeep    <= 8'hFF;
            exp_rd_req_o   <= 1'b0;
            exp_rd_addr_o  <= '0;
            dma_busy_o     <= 1'b0;
            dma_done_o     <= 1'b0;
            dma_transferred_o <= '0;
        end else begin
            m_axis_tvalid <= 1'b0;
            exp_rd_req_o  <= 1'b0;
            dma_done_o    <= 1'b0;

            case (state)
                DMA_IDLE: begin
                    dma_busy_o <= 1'b0;
                    if (dma_start_i || dma_continuous_i) begin
                        state       <= DMA_REQ;
                        count       <= '0;
                        transferred <= '0;
                        dma_busy_o  <= 1'b1;
                    end
                end

                DMA_REQ: begin
                    exp_rd_req_o  <= 1'b1;
                    exp_rd_addr_o <= count[ADDR_WIDTH-1:0];
                    state         <= DMA_WAIT;
                end

                DMA_WAIT: begin
                    if (exp_rd_valid_i) begin
                        cur_state      <= exp_rd_state_i;
                        cur_action     <= exp_rd_action_i;
                        cur_reward     <= exp_rd_reward_i;
                        cur_next_state <= exp_rd_next_state_i;
                        cur_done       <= exp_rd_done_i;
                        state          <= DMA_PACK0;
                    end
                end

                DMA_PACK0: begin
                    // Beat 0: state[63:0]
                    m_axis_tvalid <= 1'b1;
                    m_axis_tdata  <= cur_state;
                    m_axis_tlast  <= 1'b0;
                    m_axis_tkeep  <= 8'hFF;
                    if (m_axis_tready) begin
                        state <= DMA_PACK1;
                    end
                end

                DMA_PACK1: begin
                    // Beat 1: {next_state[63:48], reward[15:0], action[3:0], done, reserved[11:0]}
                    m_axis_tvalid <= 1'b1;
                    m_axis_tdata  <= {cur_next_state[STATE_WIDTH-1:STATE_WIDTH-16],
                                      cur_reward[15:0],
                                      cur_action[3:0],
                                      cur_done,
                                      10'd0};
                    m_axis_tlast  <= 1'b0;
                    m_axis_tkeep  <= 8'hFF;
                    if (m_axis_tready) begin
                        state <= DMA_PACK2;
                    end
                end

                DMA_PACK2: begin
                    // Beat 2: next_state[47:0] + tlast
                    m_axis_tvalid <= 1'b1;
                    m_axis_tdata  <= cur_next_state[STATE_WIDTH-17:0];
                    m_axis_tlast  <= 1'b1;
                    m_axis_tkeep  <= 8'hFF;
                    if (m_axis_tready) begin
                        transferred <= transferred + 1'b1;
                        count       <= count + 1'b1;
                        if (dma_stop_i || (dma_count_i != '0 && count >= dma_count_i - 1 && !dma_continuous_i)) begin
                            state <= DMA_DONE;
                        end else begin
                            state <= DMA_REQ;
                        end
                    end
                end

                DMA_DONE: begin
                    dma_busy_o  <= 1'b0;
                    dma_done_o  <= 1'b1;
                    dma_transferred_o <= transferred;
                    state <= DMA_IDLE;
                end

                default: state <= DMA_IDLE;
            endcase
        end
    end

endmodule