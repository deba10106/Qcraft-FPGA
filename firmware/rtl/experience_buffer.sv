`timescale 1ns/1ps

// Experience Buffer for Online Reinforcement Learning
//
// Stores (state, action, reward, next_state, done) tuples in a ring buffer.
// Supports:
//   - Sequential write of new experiences
//   - Random access read for batch sampling
//   - DMA interface for host access
//   - Configurable buffer depth (power of 2)
//
// Memory layout per entry:
//   [STATE_WIDTH-1:0]      state
//   [ACTION_WIDTH-1:0]     action  
//   [REWARD_WIDTH-1:0]     reward (signed Q8.8 format)
//   [STATE_WIDTH-1:0]      next_state
//   [0]                    done flag

module experience_buffer #(
    parameter int STATE_WIDTH   = 64,    // State vector width
    parameter int ACTION_WIDTH  = 4,     // Action index width
    parameter int REWARD_WIDTH  = 16,    // Reward width (Q8.8 signed)
    parameter int BUFFER_DEPTH  = 1024,  // Number of entries (power of 2)
    parameter int ADDR_WIDTH    = $clog2(BUFFER_DEPTH)
) (
    input  logic                     clk,
    input  logic                     rst_n,

    // Write interface (new experience)
    input  logic                     wr_valid_i,
    input  logic [STATE_WIDTH-1:0]   wr_state_i,
    input  logic [ACTION_WIDTH-1:0]  wr_action_i,
    input  logic signed [REWARD_WIDTH-1:0] wr_reward_i,
    input  logic [STATE_WIDTH-1:0]   wr_next_state_i,
    input  logic                     wr_done_i,
    output logic                     wr_ready_o,

    // Random read interface (for batch sampling)
    input  logic                     rd_req_i,
    input  logic [ADDR_WIDTH-1:0]    rd_addr_i,
    output logic                     rd_valid_o,
    output logic [STATE_WIDTH-1:0]   rd_state_o,
    output logic [ACTION_WIDTH-1:0]  rd_action_o,
    output logic signed [REWARD_WIDTH-1:0] rd_reward_o,
    output logic [STATE_WIDTH-1:0]   rd_next_state_o,
    output logic                     rd_done_o,

    // Status outputs
    output logic [ADDR_WIDTH:0]      fill_level_o,    // Number of valid entries
    output logic                     full_o,
    output logic                     empty_o,
    output logic [ADDR_WIDTH-1:0]    write_ptr_o,     // Current write position

    // DMA read interface (sequential access for host)
    input  logic                     dma_rd_req_i,
    input  logic [ADDR_WIDTH-1:0]    dma_rd_addr_i,
    output logic                     dma_rd_valid_o,
    output logic [STATE_WIDTH+ACTION_WIDTH+REWARD_WIDTH+STATE_WIDTH:0] dma_rd_data_o
);

    // Entry width calculation
    localparam int ENTRY_WIDTH = STATE_WIDTH + ACTION_WIDTH + REWARD_WIDTH + STATE_WIDTH + 1;

    // Memory array
    logic [ENTRY_WIDTH-1:0] buffer_mem [BUFFER_DEPTH-1:0];

    // Pointers and counters
    logic [ADDR_WIDTH-1:0] write_ptr;
    logic [ADDR_WIDTH:0]   count;  // One extra bit for full detection
    logic                  wrapped;  // Buffer has wrapped at least once

    // Pack/unpack helpers
    function automatic logic [ENTRY_WIDTH-1:0] pack_entry(
        input logic [STATE_WIDTH-1:0]   state,
        input logic [ACTION_WIDTH-1:0]  action,
        input logic signed [REWARD_WIDTH-1:0] reward,
        input logic [STATE_WIDTH-1:0]   next_state,
        input logic                     done
    );
        return {state, action, reward, next_state, done};
    endfunction

    // Write logic
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            write_ptr <= '0;
            count     <= '0;
            wrapped   <= 1'b0;
        end else begin
            if (wr_valid_i && wr_ready_o) begin
                // Pack and store the experience
                buffer_mem[write_ptr] <= pack_entry(
                    wr_state_i,
                    wr_action_i,
                    wr_reward_i,
                    wr_next_state_i,
                    wr_done_i
                );

                // Advance write pointer (wraps automatically)
                write_ptr <= write_ptr + 1'b1;

                // Update count (saturates at BUFFER_DEPTH)
                if (count < BUFFER_DEPTH) begin
                    count <= count + 1'b1;
                end

                // Track if we've wrapped
                if (write_ptr == BUFFER_DEPTH - 1) begin
                    wrapped <= 1'b1;
                end
            end
        end
    end

    // Write ready - always ready (overwrites oldest on full)
    assign wr_ready_o = 1'b1;

    // Status outputs
    assign fill_level_o = count;
    assign full_o       = (count == BUFFER_DEPTH);
    assign empty_o      = (count == 0);
    assign write_ptr_o  = write_ptr;

    // Random read logic (1-cycle latency)
    logic [ENTRY_WIDTH-1:0] rd_entry;
    logic                   rd_valid_reg;
    logic [ADDR_WIDTH-1:0]  rd_addr_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_valid_reg <= 1'b0;
            rd_entry     <= '0;
        end else begin
            rd_valid_reg <= rd_req_i;
            if (rd_req_i) begin
                // Validate address is within valid range
                if (wrapped || rd_addr_i < write_ptr) begin
                    rd_entry <= buffer_mem[rd_addr_i];
                end else begin
                    rd_entry <= '0;  // Invalid address
                end
            end
        end
    end

    // Unpack read data
    assign rd_valid_o      = rd_valid_reg;
    assign rd_done_o       = rd_entry[0];
    assign rd_next_state_o = rd_entry[STATE_WIDTH:1];
    assign rd_reward_o     = rd_entry[STATE_WIDTH+REWARD_WIDTH:STATE_WIDTH+1];
    assign rd_action_o     = rd_entry[STATE_WIDTH+REWARD_WIDTH+ACTION_WIDTH:STATE_WIDTH+REWARD_WIDTH+1];
    assign rd_state_o      = rd_entry[ENTRY_WIDTH-1:STATE_WIDTH+REWARD_WIDTH+ACTION_WIDTH+1];

    // DMA read logic (1-cycle latency)
    logic                   dma_valid_reg;
    logic [ENTRY_WIDTH-1:0] dma_entry;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dma_valid_reg <= 1'b0;
            dma_entry     <= '0;
        end else begin
            dma_valid_reg <= dma_rd_req_i;
            if (dma_rd_req_i) begin
                dma_entry <= buffer_mem[dma_rd_addr_i];
            end
        end
    end

    assign dma_rd_valid_o = dma_valid_reg;
    assign dma_rd_data_o  = dma_entry;

    // Assertions for simulation
    // synthesis translate_off
    initial begin
        assert (BUFFER_DEPTH == (1 << ADDR_WIDTH))
            else $error("BUFFER_DEPTH must be power of 2");
    end
    // synthesis translate_on

endmodule
