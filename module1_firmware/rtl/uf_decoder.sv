module uf_decoder #(
    parameter int N_STAB      = 64,
    parameter int CORR_WIDTH  = 64,
    parameter int MAX_EDGES   = 64,
    parameter int MAX_PASSES  = 4
) (
    input  logic                   clk_qec,
    input  logic                   rst_n_qec,

    // Syndrome input
    input  logic [N_STAB-1:0]      syndrome_bits_i,
    input  logic                   syndrome_valid_i,

    // Simple edge RAM configuration interface (host/Module 1 control-plane)
    // One edge programmed per cycle while the decoder is idle.
    input  logic                   edge_cfg_we_i,
    input  logic [$clog2(MAX_EDGES)-1:0] edge_cfg_addr_i,
    input  logic [$clog2(N_STAB)-1:0]    edge_cfg_src_i,
    input  logic [$clog2(N_STAB)-1:0]    edge_cfg_dst_i,

    // Runtime UF policy controls
    input  logic [7:0]             max_passes_i,  // 0 => treat as 1, values > MAX_PASSES are clamped

    // Correction output
    output logic [CORR_WIDTH-1:0]  correction_bits_o,
    output logic                   correction_valid_o,

    // Decoder confidence (rough heuristic)
    output logic [15:0]           confidence_o
);
    // ----------------------------------------------------------------------
    // Internal types and storage
    // ----------------------------------------------------------------------
    localparam int INDEX_W     = (N_STAB <= 1)    ? 1 : $clog2(N_STAB);
    localparam int EDGE_ADDR_W = (MAX_EDGES <= 1) ? 1 : $clog2(MAX_EDGES);

    typedef struct packed {
        logic [INDEX_W-1:0] src;
        logic [INDEX_W-1:0] dst;
    } edge_t;

    edge_t edge_ram [MAX_EDGES];

    // Cluster register: bit per stabilizer node indicating which nodes belong
    // to the current union-find cluster(s) seeded by defects.
    logic [N_STAB-1:0] cluster_reg;

    // Latched defect pattern for the current round (for potential extensions).
    logic [N_STAB-1:0] defect_reg;

    // Iteration state
    typedef enum logic [1:0] {
        S_IDLE,
        S_PASS,
        S_DONE
    } state_t;

    state_t                 state;
    logic [EDGE_ADDR_W-1:0] edge_idx;
    logic [7:0]             pass_idx;
    logic [7:0]             passes_limit;

    // Combinational helper to map cluster_reg to correction bits width.
    logic [CORR_WIDTH-1:0]  correction_next;

    always_comb begin
        correction_next = '0;
        if (CORR_WIDTH >= N_STAB) begin
            correction_next[N_STAB-1:0] = cluster_reg;
        end else begin
            correction_next = cluster_reg[CORR_WIDTH-1:0];
        end
    end

    // ----------------------------------------------------------------------
    // Edge RAM programming (allowed only while idle)
    // ----------------------------------------------------------------------
    integer i;
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            for (i = 0; i < MAX_EDGES; i++) begin
                edge_ram[i].src <= '0;
                edge_ram[i].dst <= '0;
            end
        end else begin
            if ((state == S_IDLE) && edge_cfg_we_i) begin
                edge_ram[edge_cfg_addr_i].src <= edge_cfg_src_i[INDEX_W-1:0];
                edge_ram[edge_cfg_addr_i].dst <= edge_cfg_dst_i[INDEX_W-1:0];
            end
        end
    end

    // ----------------------------------------------------------------------
    // Main UF iteration FSM
    // ----------------------------------------------------------------------
    always_ff @(posedge clk_qec or negedge rst_n_qec) begin
        if (!rst_n_qec) begin
            state               <= S_IDLE;
            cluster_reg         <= '0;
            defect_reg          <= '0;
            edge_idx            <= '0;
            pass_idx            <= 8'd0;
            passes_limit        <= 8'd1;
            correction_bits_o   <= '0;
            correction_valid_o  <= 1'b0;
            confidence_o        <= 16'd0;
        end else begin
            // Default outputs each cycle
            correction_valid_o <= 1'b0;

            case (state)
                S_IDLE: begin
                    // Latch a new syndrome pattern and start UF passes when a
                    // valid pulse arrives.
                    if (syndrome_valid_i) begin
                        defect_reg   <= syndrome_bits_i;
                        cluster_reg  <= syndrome_bits_i;
                        edge_idx     <= '0;
                        pass_idx     <= 8'd0;

                        // Clamp passes_limit to [1, MAX_PASSES]
                        if (max_passes_i == 8'd0) begin
                            passes_limit <= 8'd1;
                        end else if (max_passes_i > MAX_PASSES[7:0]) begin
                            passes_limit <= MAX_PASSES[7:0];
                        end else begin
                            passes_limit <= max_passes_i;
                        end

                        state <= S_PASS;
                    end
                end

                S_PASS: begin
                    // One edge processed per cycle. If either endpoint of the
                    // edge is already in the cluster, pull the other endpoint
                    // into the cluster as well. Repeating this over a bounded
                    // number of passes grows UF clusters along the configured
                    // interaction graph.
                    edge_t e;
                    logic hit;

                    e   = edge_ram[edge_idx];
                    hit = cluster_reg[e.src] | cluster_reg[e.dst];

                    if (hit) begin
                        cluster_reg[e.src] <= 1'b1;
                        cluster_reg[e.dst] <= 1'b1;
                    end

                    if (edge_idx == MAX_EDGES-1) begin
                        edge_idx <= '0;
                        pass_idx <= pass_idx + 8'd1;
                        if ((pass_idx + 8'd1) >= passes_limit) begin
                            // Done iterating: emit a correction based on the
                            // final UF clusters.
                            correction_bits_o  <= correction_next;
                            correction_valid_o <= 1'b1;
                            // Heuristic confidence: more passes suggest more
                            // complex error patterns; keep this simple.
                            confidence_o       <= 16'h9000 - {8'd0, pass_idx};
                            state             <= S_DONE;
                        end
                    end else begin
                        edge_idx <= edge_idx + {{(EDGE_ADDR_W-1){1'b0}}, 1'b1};
                    end
                end

                S_DONE: begin
                    // Single-cycle pulse on correction_valid_o, then return to
                    // idle to accept a new syndrome.
                    state <= S_IDLE;
                end

                default: begin
                    state <= S_IDLE;
                end
            endcase
        end
    end

endmodule
