`timescale 1ns/1ps

// Gate Synchronization Controller
//
// Coordinates between:
//   1. External DQEC decoder/controller (gate operations)
//   2. TDAqEC dissipative cooling (Liouvillian operations)
//
// Key principle: Cooling and gate operations are MUTUALLY EXCLUSIVE
//   - During gates: cooling PAUSED
//   - During idle/syndrome extraction: cooling ACTIVE
//
// This module provides:
//   - Gate activity detection
//   - Automatic cooling pause during gates
//   - Stroboscopic sync for periodic cooling windows
//   - Integration hooks for external DQEC decoders

module gate_sync_controller #(
    parameter int N_STAB        = 48,
    parameter int GAMMA_WIDTH   = 16,
    parameter int COOLDOWN_CYCLES = 10  // Cycles to wait after gate before cooling
) (
    input  logic                     clk,
    input  logic                     rst_n,

    // External DQEC interface
    input  logic                     gate_active_i,       // High during gate operations
    input  logic                     measurement_active_i, // High during syndrome measurement
    input  logic                     decoder_busy_i,      // External decoder processing
    input  logic                     dqec_valid_i,        // DQEC correction ready
    input  logic [N_STAB-1:0]        dqec_correction_i,   // Correction from decoder

       // Module handoff interface (G4: TDAQEC↔DQEC coordination)
    input  logic                     m1_active_i,          // Module 1 (QEC decoder) active
    input  logic                     m2_active_i,          // Module 2 (TDAQEC cooling) active
    output logic                     handoff_req_o,        // Request handoff to other module
    input  logic                     handoff_ack_i,        // Acknowledge handoff

       // Stroboscopic timing
    input  logic                     strobe_trigger_i,    // External strobe sync
    input  logic [15:0]              strobe_period_i,     // Strobe period in cycles
    input  logic                     strobe_enable_i,     // Enable stroboscopic mode

    // Cooling control (from TDAqEC core)
    input  logic                     cooling_request_i,   // Core wants to apply cooling
    input  logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_in_i, // Requested cooling rates

    // Gated cooling output
    output logic                     cooling_allowed_o,   // Cooling can proceed
    output logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_out_o, // Gated cooling rates
    output logic                     cooling_active_o,    // Cooling is actually happening

    // Status outputs
    output logic                     gate_window_o,       // In gate window (no cooling)
    output logic                     cooling_window_o,    // In cooling window
    output logic                     strobe_tick_o,       // Strobe boundary
    output logic [15:0]              time_in_window_o,    // Cycles in current window

    // DQEC integration outputs
    output logic                     apply_correction_o,  // Apply DQEC correction now
    output logic [N_STAB-1:0]        correction_mask_o    // Which stabilizers to correct
);

    // =========================================================================
    // State Machine
    // =========================================================================
    
    typedef enum logic [3:0] {
        IDLE,
        GATE_ACTIVE,      // Gate operation in progress - NO COOLING
        GATE_COOLDOWN,    // Post-gate cooldown - NO COOLING
        MEASUREMENT,      // Syndrome measurement - NO COOLING  
        DECODING,         // Waiting for decoder - NO COOLING
        COOLING_WINDOW,   // Safe to apply cooling
        CORRECTION,       // Applying DQEC correction
        HANDOFF_TO_DQEC,  // Transitioning cooling→QEC decoding
        DQEC_ACTIVE,      // QEC decoder is actively correcting
        HANDOFF_TO_COOLING // Transitioning QEC→cooling
    } state_t;
    
    state_t state, next_state;
    
    // Window timing
    logic [15:0] window_counter;
    logic [15:0] strobe_counter;
    logic        strobe_tick;
    
    // Cooldown counter
    logic [$clog2(COOLDOWN_CYCLES):0] cooldown_counter;

    // =========================================================================
    // Strobe Generator
    // =========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            strobe_counter <= '0;
            strobe_tick    <= 1'b0;
        end else if (strobe_enable_i) begin
            if (strobe_trigger_i) begin
                // External sync
                strobe_counter <= '0;
                strobe_tick    <= 1'b1;
            end else if (strobe_counter >= strobe_period_i - 1) begin
                strobe_counter <= '0;
                strobe_tick    <= 1'b1;
            end else begin
                strobe_counter <= strobe_counter + 1'b1;
                strobe_tick    <= 1'b0;
            end
        end else begin
            strobe_tick <= 1'b0;
        end
    end
    
    assign strobe_tick_o = strobe_tick;

    // =========================================================================
    // State Machine Logic
    // =========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end
    
    always_comb begin
        next_state = state;
        
        case (state)
            IDLE: begin
                if (gate_active_i) begin
                    next_state = GATE_ACTIVE;
                end else if (measurement_active_i) begin
                    next_state = MEASUREMENT;
                end else if (cooling_request_i) begin
                    next_state = COOLING_WINDOW;
                end
            end
            
            GATE_ACTIVE: begin
                if (!gate_active_i) begin
                    next_state = GATE_COOLDOWN;
                end
            end
            
            GATE_COOLDOWN: begin
                if (gate_active_i) begin
                    next_state = GATE_ACTIVE;  // Another gate started
                end else if (cooldown_counter >= COOLDOWN_CYCLES) begin
                    if (measurement_active_i) begin
                        next_state = MEASUREMENT;
                    end else begin
                        next_state = IDLE;
                    end
                end
            end
            
            MEASUREMENT: begin
                if (!measurement_active_i) begin
                    if (decoder_busy_i) begin
                        next_state = DECODING;
                    end else if (dqec_valid_i) begin
                        next_state = CORRECTION;
                    end else begin
                        next_state = IDLE;
                    end
                end
            end
            
            DECODING: begin
                if (!decoder_busy_i) begin
                    if (dqec_valid_i) begin
                        next_state = CORRECTION;
                    end else begin
                        next_state = IDLE;
                    end
                end
            end
            
            COOLING_WINDOW: begin
                if (gate_active_i) begin
                    next_state = GATE_ACTIVE;
                end else if (measurement_active_i) begin
                    next_state = MEASUREMENT;
                end else if (!cooling_request_i) begin
                    next_state = IDLE;
                end
                // Stroboscopic: exit on strobe boundary
                if (strobe_enable_i && strobe_tick) begin
                    next_state = IDLE;
                end
            end
            
            CORRECTION: begin
                // Single cycle to apply correction
                next_state = IDLE;
            end
            
            HANDOFF_TO_DQEC: begin
                // m2_active was deasserted, m1_active being asserted
                // Wait for decoder to assert busy
                if (decoder_busy_i || m1_active_i) begin
                    next_state = DQEC_ACTIVE;
                end else if (!handoff_req_o) begin
                    // Handoff cancelled
                    next_state = IDLE;
                end
            end
            
            DQEC_ACTIVE: begin
                // Module 1 QEC decoder is actively running
                // Only exit when m1 goes inactive or handoff back
                if (!m1_active_i) begin
                    next_state = HANDOFF_TO_COOLING;
                end else if (gate_active_i) begin
                    next_state = GATE_ACTIVE;
                end
            end
            
            HANDOFF_TO_COOLING: begin
                // Transitioning back to cooling mode
                if (m2_active_i) begin
                    next_state = COOLING_WINDOW;
                end else begin
                    next_state = IDLE;
                end
            end
            
            default: next_state = IDLE;
        endcase
    end

    // =========================================================================
    // Cooldown Counter
    // =========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cooldown_counter <= '0;
        end else if (state == GATE_COOLDOWN) begin
            if (cooldown_counter < COOLDOWN_CYCLES) begin
                cooldown_counter <= cooldown_counter + 1'b1;
            end
        end else begin
            cooldown_counter <= '0;
        end
    end

    // =========================================================================
    // Window Counter
    // =========================================================================
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            window_counter <= '0;
        end else if (state != next_state) begin
            window_counter <= '0;  // Reset on state change
        end else begin
            window_counter <= window_counter + 1'b1;
        end
    end
    
    assign time_in_window_o = window_counter;

    // =========================================================================
    // Output Logic
    // =========================================================================
    
    // Cooling is only allowed in COOLING_WINDOW state (NOT during handoff or DQEC)
    assign cooling_allowed_o = (state == COOLING_WINDOW);
    
    // Gate cooling output - zero when not allowed
    always_comb begin
        if (cooling_allowed_o) begin
            gamma_cool_out_o = gamma_cool_in_i;
        end else begin
            gamma_cool_out_o = '0;  // Zero cooling during gates
        end
    end
    
    assign cooling_active_o = cooling_allowed_o && cooling_request_i;
    
    // Window status
    assign gate_window_o = (state == GATE_ACTIVE) || 
                           (state == GATE_COOLDOWN) ||
                           (state == MEASUREMENT) ||
                           (state == DECODING) ||
                           (state == HANDOFF_TO_DQEC) ||
                           (state == DQEC_ACTIVE);
    assign cooling_window_o = (state == COOLING_WINDOW);
    
    // DQEC correction
    assign apply_correction_o = (state == CORRECTION);
    assign correction_mask_o  = apply_correction_o ? dqec_correction_i : '0;

    // Handoff request: asserted during HANDOFF_TO_DQEC state
    assign handoff_req_o = (state == HANDOFF_TO_DQEC);

    // =========================================================================
    // Assertions (simulation only)
    // =========================================================================
    // synthesis translate_off
    
    // Verify mutual exclusion
    always @(posedge clk) begin
        if (cooling_active_o && gate_active_i) begin
            $error("VIOLATION: Cooling active during gate operation!");
        end
        if (cooling_active_o && measurement_active_i) begin
            $error("VIOLATION: Cooling active during measurement!");
        end
    end
    
    // synthesis translate_on

endmodule
