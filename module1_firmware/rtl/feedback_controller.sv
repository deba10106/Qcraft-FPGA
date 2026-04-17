module feedback_controller #(
    parameter int CORR_WIDTH   = 64,
    parameter int N_STAB       = 64,
    parameter int MAP_ADDR_W   = 6,      // $clog2(N_STAB) max
    parameter int MAP_DATA_W   = 6       // Physical qubit index width
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    // Correction input from decoder
    input  logic [CORR_WIDTH-1:0]  correction_bits_i,
    input  logic                   correction_valid_i,

    // Logical-to-physical qubit mapping table programming
    input  logic                   map_we_i,          // Write enable for mapping table
    input  logic [MAP_ADDR_W-1:0]  map_addr_i,        // Logical qubit index
    input  logic [MAP_DATA_W-1:0]  map_phys_i,        // Physical qubit index

    // Enable mapping (0 = pass-through, 1 = apply mapping)
    input  logic                   map_enable_i,

    // Encoded correction command output toward QICK/Qubec or DAC/control fabric
    output logic [CORR_WIDTH-1:0]  corr_cmd_o,
    output logic                   corr_cmd_valid_o,

    // QICK/Qubec shared trigger interface (TSD Section 18.5)
    input  logic                   qec_cycle_start_i,  // Trigger from QICK/Qubec
    input  logic                   readout_end_i,      // Readout phase complete
    output logic                   qec_complete_o,     // Correction ready
    output logic                   qec_fault_o         // Correction failed / safety
);

    // =========================================================================
    // Logical-to-physical qubit mapping table
    // =========================================================================
    logic [MAP_DATA_W-1:0] qubit_map [N_STAB-1:0];

    integer init_idx;
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (init_idx = 0; init_idx < N_STAB; init_idx = init_idx + 1) begin
                // Default: identity mapping (logical i → physical i)
                qubit_map[init_idx] <= init_idx[MAP_DATA_W-1:0];
            end
        end else begin
            if (map_we_i) begin
                if (map_addr_i < N_STAB) begin
                    qubit_map[map_addr_i] <= map_phys_i;
                end
            end
        end
    end

    // =========================================================================
    // Correction pipeline
    // =========================================================================
    // Stage 1: Remap correction bits from logical to physical indices
    // Stage 2: Register output with QEC handshake signals

    logic [CORR_WIDTH-1:0] mapped_correction;
    logic                  mapped_valid;

    always_comb begin
        mapped_correction = '0;
        if (map_enable_i) begin
            // Remap: each set bit at logical index j produces a set bit at physical index qubit_map[j]
            for (int j = 0; j < N_STAB; j++) begin
                if (correction_bits_i[j]) begin
                    logic [MAP_DATA_W-1:0] phys_idx;
                    phys_idx = qubit_map[j];
                    if (phys_idx < CORR_WIDTH) begin
                        mapped_correction[phys_idx] = 1'b1;
                    end
                end
            end
            // Preserve any correction bits above N_STAB (passthrough)
            if (CORR_WIDTH > N_STAB) begin
                mapped_correction[CORR_WIDTH-1:N_STAB] =
                    correction_bits_i[CORR_WIDTH-1:N_STAB];
            end
        end else begin
            // Passthrough: no remapping
            mapped_correction = correction_bits_i;
        end
    end

    // =========================================================================
    // QEC handshake FSM per TSD Section 18.5
    // =========================================================================
    // States: IDLE → DECODING → CORRECTION_READY
    // qec_cycle_start_i triggers transition from IDLE → DECODING
    // When correction is computed, assert qec_complete_o
    // qec_fault_o asserted if no valid correction is available when expected

    typedef enum logic [1:0] {
        QS_IDLE,
        QS_DECODING,
        QS_CORRECTION_READY
    } qec_state_t;

    qec_state_t qec_state;

    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            qec_state       <= QS_IDLE;
            corr_cmd_o      <= '0;
            corr_cmd_valid_o <= 1'b0;
            qec_complete_o  <= 1'b0;
            qec_fault_o     <= 1'b0;
        end else begin
            qec_complete_o <= 1'b0;
            qec_fault_o    <= 1'b0;

            case (qec_state)
                QS_IDLE: begin
                    corr_cmd_valid_o <= 1'b0;
                    if (qec_cycle_start_i) begin
                        qec_state <= QS_DECODING;
                    end
                end

                QS_DECODING: begin
                    if (correction_valid_i) begin
                        corr_cmd_o       <= mapped_correction;
                        corr_cmd_valid_o <= 1'b1;
                        qec_complete_o   <= 1'b1;
                        qec_state        <= QS_CORRECTION_READY;
                    end else if (readout_end_i && !correction_valid_i) begin
                        // Readout done but no correction — fault
                        qec_fault_o      <= 1'b1;
                        corr_cmd_valid_o  <= 1'b0;
                        qec_state         <= QS_IDLE;
                    end
                end

                QS_CORRECTION_READY: begin
                    corr_cmd_valid_o <= 1'b0;
                    qec_state        <= QS_IDLE;
                end

                default: qec_state <= QS_IDLE;
            endcase
        end
    end

endmodule