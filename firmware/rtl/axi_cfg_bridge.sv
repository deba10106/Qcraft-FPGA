`timescale 1ns/1ps

// Minimal AXI4-Lite to local config-bus bridge.
//
// Maps single-beat AXI-Lite read/write transactions to the existing
// cfg_req/cfg_we/cfg_addr/cfg_wdata interface used by config_regs.
//
// Assumptions:
// - Single outstanding write and read at a time.
// - Writes complete in a single cycle on the cfg bus.
// - Reads return data combinationally or within 1 cycle via cfg_rdata_i.

module axi_cfg_bridge #(
    parameter int AXI_ADDR_WIDTH = 8,
    parameter int AXI_DATA_WIDTH = 32,
    parameter int CFG_ADDR_WIDTH = 8,
    parameter int CFG_DATA_WIDTH = 32
) (
    input  logic                      ACLK,
    input  logic                      ARESETN,

    // AXI4-Lite write address channel
    input  logic [AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR,
    input  logic                      S_AXI_AWVALID,
    output logic                      S_AXI_AWREADY,

    // AXI4-Lite write data channel
    input  logic [AXI_DATA_WIDTH-1:0] S_AXI_WDATA,
    input  logic [(AXI_DATA_WIDTH/8)-1:0] S_AXI_WSTRB,
    input  logic                      S_AXI_WVALID,
    output logic                      S_AXI_WREADY,

    // AXI4-Lite write response channel
    output logic [1:0]                S_AXI_BRESP,
    output logic                      S_AXI_BVALID,
    input  logic                      S_AXI_BREADY,

    // AXI4-Lite read address channel
    input  logic [AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR,
    input  logic                      S_AXI_ARVALID,
    output logic                      S_AXI_ARREADY,

    // AXI4-Lite read data channel
    output logic [AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
    output logic [1:0]                S_AXI_RRESP,
    output logic                      S_AXI_RVALID,
    input  logic                      S_AXI_RREADY,

    // Local config bus
    output logic                      cfg_req_o,
    output logic                      cfg_we_o,
    output logic [CFG_ADDR_WIDTH-1:0] cfg_addr_o,
    output logic [CFG_DATA_WIDTH-1:0] cfg_wdata_o,
    input  logic [CFG_DATA_WIDTH-1:0] cfg_rdata_i,
    input  logic                      cfg_ready_i
);

    // --------------------
    // Write channel logic
    // --------------------

    typedef enum logic [1:0] {
        W_IDLE,
        W_DATA,
        W_RESP
    } wstate_t;

    wstate_t wstate;
    logic [AXI_ADDR_WIDTH-1:0]   awaddr_reg;
    logic [AXI_DATA_WIDTH-1:0]   wdata_reg;

    always_ff @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN) begin
            wstate      <= W_IDLE;
            awaddr_reg  <= '0;
            wdata_reg   <= '0;
            S_AXI_AWREADY <= 1'b0;
            S_AXI_WREADY  <= 1'b0;
            S_AXI_BVALID  <= 1'b0;
            S_AXI_BRESP   <= 2'b00; // OKAY
        end else begin
            // Default deasserts
            S_AXI_AWREADY <= 1'b0;
            S_AXI_WREADY  <= 1'b0;

            case (wstate)
                W_IDLE: begin
                    if (S_AXI_AWVALID && S_AXI_WVALID) begin
                        // Accept address and data in same cycle
                        S_AXI_AWREADY <= 1'b1;
                        S_AXI_WREADY  <= 1'b1;
                        awaddr_reg    <= S_AXI_AWADDR;
                        wdata_reg     <= S_AXI_WDATA;
                        wstate        <= W_RESP;
                    end else if (S_AXI_AWVALID) begin
                        S_AXI_AWREADY <= 1'b1;
                        awaddr_reg    <= S_AXI_AWADDR;
                        wstate        <= W_DATA;
                    end
                end

                W_DATA: begin
                    if (S_AXI_WVALID) begin
                        S_AXI_WREADY <= 1'b1;
                        wdata_reg    <= S_AXI_WDATA;
                        wstate       <= W_RESP;
                    end
                end

                W_RESP: begin
                    // Issue write on cfg bus (single-cycle pulse)
                    if (!S_AXI_BVALID) begin
                        S_AXI_BVALID <= 1'b1;
                        S_AXI_BRESP  <= 2'b00; // OKAY
                    end else if (S_AXI_BVALID && S_AXI_BREADY) begin
                        S_AXI_BVALID <= 1'b0;
                        wstate       <= W_IDLE;
                    end
                end
            endcase
        end
    end

    // cfg write pulse generation
    logic cfg_wr_pulse;

    always_comb begin
        cfg_wr_pulse = 1'b0;
        if (wstate == W_RESP && !S_AXI_BVALID) begin
            cfg_wr_pulse = 1'b1;
        end
    end

    // --------------------
    // Read channel logic
    // --------------------

    typedef enum logic [1:0] {
        R_IDLE,
        R_WAIT,
        R_SEND
    } rstate_t;

    rstate_t rstate;
    logic [AXI_ADDR_WIDTH-1:0]   araddr_reg;
    logic [CFG_DATA_WIDTH-1:0]   rdata_reg;

    always_ff @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN) begin
            rstate       <= R_IDLE;
            araddr_reg   <= '0;
            rdata_reg    <= '0;
            S_AXI_ARREADY <= 1'b0;
            S_AXI_RVALID  <= 1'b0;
            S_AXI_RRESP   <= 2'b00; // OKAY
        end else begin
            S_AXI_ARREADY <= 1'b0;

            case (rstate)
                R_IDLE: begin
                    if (S_AXI_ARVALID) begin
                        S_AXI_ARREADY <= 1'b1;
                        araddr_reg    <= S_AXI_ARADDR;
                        rstate        <= R_WAIT;
                    end
                end

                R_WAIT: begin
                    // Assume cfg_rdata_i is valid in this cycle or next;
                    // we sample it directly.
                    rdata_reg <= cfg_rdata_i;
                    rstate    <= R_SEND;
                end

                R_SEND: begin
                    if (!S_AXI_RVALID) begin
                        S_AXI_RVALID <= 1'b1;
                        S_AXI_RRESP  <= 2'b00; // OKAY
                    end else if (S_AXI_RVALID && S_AXI_RREADY) begin
                        S_AXI_RVALID <= 1'b0;
                        rstate       <= R_IDLE;
                    end
                end
            endcase
        end
    end

    assign S_AXI_RDATA = rdata_reg;

    // Generate a read pulse while in R_WAIT
    logic cfg_rd_pulse;
    always_comb begin
        cfg_rd_pulse = (rstate == R_WAIT);
    end

    // Merge write/read onto local config bus.
    // Writes take precedence if both asserted (rare for AXI-Lite masters).
    assign cfg_req_o  = cfg_wr_pulse | cfg_rd_pulse;
    assign cfg_we_o   = cfg_wr_pulse;

    assign cfg_addr_o = cfg_wr_pulse ? awaddr_reg[CFG_ADDR_WIDTH-1:0] :
                        cfg_rd_pulse ? araddr_reg[CFG_ADDR_WIDTH-1:0] :
                        '0;

    assign cfg_wdata_o = wdata_reg[CFG_DATA_WIDTH-1:0];

endmodule
