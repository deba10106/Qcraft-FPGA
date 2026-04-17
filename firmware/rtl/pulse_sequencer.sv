`timescale 1ns/1ps

// Pulse Sequencer Module
//
// Executes instruction-based pulse sequences with:
//   - Program memory for instructions
//   - Timing engine with configurable resolution
//   - Conditional branching based on external triggers
//   - Loop support with counter
//   - Real-time parameter updates
//
// Instruction Format (64 bits):
//   [63:60] opcode (4 bits)
//   [59:48] channel (12 bits)
//   [47:32] parameter1 (16 bits) - e.g., waveform_id, amplitude
//   [31:0]  parameter2 (32 bits) - e.g., duration, target_addr

module pulse_sequencer #(
    parameter int INSTR_WIDTH   = 64,
    parameter int ADDR_WIDTH    = 12,     // 4096 instructions
    parameter int TIMER_WIDTH   = 32,     // 32-bit timer
    parameter int N_TRIGGERS    = 8,      // Number of trigger inputs
    parameter int LOOP_DEPTH    = 8,      // Max loop nesting
    parameter int N_CHANNELS    = 48
) (
    input  logic                         clk,
    input  logic                         rst_n,

    // Control
    input  logic                         start_i,
    input  logic                         stop_i,
    input  logic                         abort_i,

    // External triggers
    input  logic [N_TRIGGERS-1:0]        trigger_i,

    // Instruction memory interface (for loading)
    input  logic                         imem_we_i,
    input  logic [ADDR_WIDTH-1:0]        imem_addr_i,
    input  logic [INSTR_WIDTH-1:0]       imem_wdata_i,

    // Start address
    input  logic [ADDR_WIDTH-1:0]        start_addr_i,

    // Outputs to waveform generator
    output logic                         pulse_valid_o,
    output logic [11:0]                  pulse_channel_o,
    output logic [15:0]                  pulse_param_o,
    output logic [31:0]                  pulse_duration_o,

    // Frequency/amplitude update outputs
    output logic                         freq_update_o,
    output logic [11:0]                  freq_channel_o,
    output logic [31:0]                  freq_value_o,

    output logic                         amp_update_o,
    output logic [11:0]                  amp_channel_o,
    output logic [15:0]                  amp_value_o,

    // Status
    output logic                         running_o,
    output logic                         done_o,
    output logic                         error_o,
    output logic [ADDR_WIDTH-1:0]        current_pc_o
);

    // Opcodes
    localparam logic [3:0] OP_NOP       = 4'h0;
    localparam logic [3:0] OP_PLAY      = 4'h1;  // Play waveform
    localparam logic [3:0] OP_WAIT      = 4'h2;  // Wait duration
    localparam logic [3:0] OP_WAIT_TRIG = 4'h3;  // Wait for trigger
    localparam logic [3:0] OP_SET_FREQ  = 4'h4;  // Set channel frequency
    localparam logic [3:0] OP_SET_AMP   = 4'h5;  // Set channel amplitude
    localparam logic [3:0] OP_BRANCH    = 4'h6;  // Unconditional branch
    localparam logic [3:0] OP_BRANCH_IF = 4'h7;  // Conditional branch on trigger
    localparam logic [3:0] OP_LOOP      = 4'h8;  // Loop with counter
    localparam logic [3:0] OP_ENDLOOP   = 4'h9;  // End of loop
    localparam logic [3:0] OP_CALL      = 4'hA;  // Call subroutine
    localparam logic [3:0] OP_RET       = 4'hB;  // Return from subroutine
    localparam logic [3:0] OP_STOP      = 4'hF;  // Stop execution

    // Instruction memory
    logic [INSTR_WIDTH-1:0] imem [0:(1 << ADDR_WIDTH)-1];

    // Program counter and state
    logic [ADDR_WIDTH-1:0] pc;
    logic [INSTR_WIDTH-1:0] current_instr;

    // Decode fields
    wire [3:0]  opcode  = current_instr[63:60];
    wire [11:0] channel = current_instr[59:48];
    wire [15:0] param1  = current_instr[47:32];
    wire [31:0] param2  = current_instr[31:0];

    // Timer for WAIT instructions
    logic [TIMER_WIDTH-1:0] wait_counter;
    logic                   waiting;

    // Loop stack
    logic [ADDR_WIDTH-1:0]   loop_addr  [LOOP_DEPTH-1:0];
    logic [15:0]             loop_count [LOOP_DEPTH-1:0];
    logic [$clog2(LOOP_DEPTH)-1:0] loop_sp;

    // Call stack (return addresses)
    logic [ADDR_WIDTH-1:0] call_stack [LOOP_DEPTH-1:0];
    logic [$clog2(LOOP_DEPTH)-1:0] call_sp;

    // FSM states
    typedef enum logic [2:0] {
        S_IDLE,
        S_FETCH,
        S_DECODE,
        S_EXECUTE,
        S_WAIT,
        S_DONE,
        S_ERROR
    } state_t;

    state_t state;
    state_t prev_state;

    // Track previous state for first-entry detection
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            prev_state <= S_IDLE;
        end else begin
            prev_state <= state;
        end
    end

    // Instruction memory write
    always_ff @(posedge clk) begin
        if (imem_we_i) begin
            imem[imem_addr_i] <= imem_wdata_i;
        end
    end

    // Instruction fetch
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_instr <= '0;
        end else if (state == S_FETCH) begin
            current_instr <= imem[pc];
        end
    end

    // Main sequencer FSM
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state        <= S_IDLE;
            pc           <= '0;
            wait_counter <= '0;
            waiting      <= 1'b0;
            loop_sp      <= '0;
            call_sp      <= '0;
            running_o    <= 1'b0;
            done_o       <= 1'b0;
            error_o      <= 1'b0;

            pulse_valid_o <= 1'b0;
            freq_update_o <= 1'b0;
            amp_update_o  <= 1'b0;

            for (int i = 0; i < LOOP_DEPTH; i = i + 1) begin
                loop_addr[i]  <= '0;
                loop_count[i] <= '0;
                call_stack[i] <= '0;
            end
        end else begin
            // Default outputs
            pulse_valid_o <= 1'b0;
            freq_update_o <= 1'b0;
            amp_update_o  <= 1'b0;

            if (abort_i) begin
                state     <= S_IDLE;
                running_o <= 1'b0;
                error_o   <= 1'b1;
            end else begin
                case (state)
                    S_IDLE: begin
                        done_o  <= 1'b0;
                        error_o <= 1'b0;
                        if (start_i) begin
                            pc        <= start_addr_i;
                            running_o <= 1'b1;
                            state     <= S_FETCH;
                        end
                    end

                    S_FETCH: begin
                        state <= S_DECODE;
                    end

                    S_DECODE: begin
                        state <= S_EXECUTE;
                    end

                    S_EXECUTE: begin
                        case (opcode)
                            OP_NOP: begin
                                pc    <= pc + 1'b1;
                                state <= S_FETCH;
                            end

                            OP_PLAY: begin
                                pulse_valid_o    <= 1'b1;
                                pulse_channel_o  <= channel;
                                pulse_param_o    <= param1;
                                pulse_duration_o <= param2;
                                // Wait for duration
                                wait_counter <= param2;
                                waiting      <= 1'b1;
                                state        <= S_WAIT;
                            end

                            OP_WAIT: begin
                                wait_counter <= param2;
                                waiting      <= 1'b1;
                                state        <= S_WAIT;
                            end

                            OP_WAIT_TRIG: begin
                                // Wait until any specified trigger fires
                                // Reset counter on first entry (from S_DECODE)
                                if (state == S_EXECUTE && prev_state == S_DECODE) begin
                                    wait_counter <= '0;
                                end else if ((trigger_i & param1[N_TRIGGERS-1:0]) != '0) begin
                                    pc    <= pc + 1'b1;
                                    state <= S_FETCH;
                                end else if (param2 != 0 && wait_counter >= param2) begin
                                    // Timeout
                                    pc    <= pc + 1'b1;
                                    state <= S_FETCH;
                                end else begin
                                    wait_counter <= wait_counter + 1'b1;
                                end
                            end

                            OP_SET_FREQ: begin
                                freq_update_o  <= 1'b1;
                                freq_channel_o <= channel;
                                freq_value_o   <= param2;
                                pc    <= pc + 1'b1;
                                state <= S_FETCH;
                            end

                            OP_SET_AMP: begin
                                amp_update_o  <= 1'b1;
                                amp_channel_o <= channel;
                                amp_value_o   <= param1;
                                pc    <= pc + 1'b1;
                                state <= S_FETCH;
                            end

                            OP_BRANCH: begin
                                pc    <= param2[ADDR_WIDTH-1:0];
                                state <= S_FETCH;
                            end

                            OP_BRANCH_IF: begin
                                if ((trigger_i & param1[N_TRIGGERS-1:0]) != '0) begin
                                    pc <= param2[ADDR_WIDTH-1:0];
                                end else begin
                                    pc <= pc + 1'b1;
                                end
                                state <= S_FETCH;
                            end

                            OP_LOOP: begin
                                // Push loop start
                                if (loop_sp != LOOP_DEPTH - 1) begin
                                    loop_addr[loop_sp]  <= pc + 1'b1;
                                    loop_count[loop_sp] <= param1;
                                    loop_sp <= loop_sp + 1'b1;
                                    pc      <= pc + 1'b1;
                                    state   <= S_FETCH;
                                end else begin
                                    state <= S_ERROR;
                                end
                            end

                            OP_ENDLOOP: begin
                                if (loop_sp > 0) begin
                                    if (loop_count[loop_sp-1] > 1) begin
                                        // Continue loop
                                        loop_count[loop_sp-1] <= loop_count[loop_sp-1] - 1'b1;
                                        pc    <= loop_addr[loop_sp-1];
                                        state <= S_FETCH;
                                    end else begin
                                        // Exit loop
                                        loop_sp <= loop_sp - 1'b1;
                                        pc      <= pc + 1'b1;
                                        state   <= S_FETCH;
                                    end
                                end else begin
                                    state <= S_ERROR;
                                end
                            end

                            OP_CALL: begin
                                if (call_sp != LOOP_DEPTH - 1) begin
                                    call_stack[call_sp] <= pc + 1'b1;
                                    call_sp <= call_sp + 1'b1;
                                    pc      <= param2[ADDR_WIDTH-1:0];
                                    state   <= S_FETCH;
                                end else begin
                                    state <= S_ERROR;
                                end
                            end

                            OP_RET: begin
                                if (call_sp > 0) begin
                                    call_sp <= call_sp - 1'b1;
                                    pc      <= call_stack[call_sp-1];
                                    state   <= S_FETCH;
                                end else begin
                                    state <= S_ERROR;
                                end
                            end

                            OP_STOP: begin
                                running_o <= 1'b0;
                                done_o    <= 1'b1;
                                state     <= S_DONE;
                            end

                            default: begin
                                // Unknown opcode
                                state <= S_ERROR;
                            end
                        endcase
                    end

                    S_WAIT: begin
                        if (wait_counter == 0 || stop_i) begin
                            waiting <= 1'b0;
                            pc      <= pc + 1'b1;
                            state   <= S_FETCH;
                        end else begin
                            wait_counter <= wait_counter - 1'b1;
                        end
                    end

                    S_DONE: begin
                        if (start_i) begin
                            pc        <= start_addr_i;
                            running_o <= 1'b1;
                            done_o    <= 1'b0;
                            state     <= S_FETCH;
                        end
                    end

                    S_ERROR: begin
                        running_o <= 1'b0;
                        error_o   <= 1'b1;
                        // Stay in error until reset or new start
                        if (start_i) begin
                            pc        <= start_addr_i;
                            running_o <= 1'b1;
                            error_o   <= 1'b0;
                            loop_sp   <= '0;
                            call_sp   <= '0;
                            state     <= S_FETCH;
                        end
                    end
                endcase
            end
        end
    end

    assign current_pc_o = pc;

endmodule
