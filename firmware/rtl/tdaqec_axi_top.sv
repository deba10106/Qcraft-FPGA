`timescale 1ns/1ps

// AXI4-Lite facing top-level wrapper for TDAQEC FPGA system.
//
// Exposes an AXI-Lite slave interface for configuration and status
// access, and connects it to the existing tdaqec_fpga_top via the
// axi_cfg_bridge. I/Q data, kill, and cooling outputs are direct
// ports suitable for integration into a larger SoC design.

module tdaqec_axi_top #(
    parameter int N_STAB        = 48,
    parameter int WEIGHT_WIDTH  = 16,
    parameter int ACC_WIDTH     = 32,
    parameter int GAMMA_WIDTH   = 16,
    parameter int COUNT_WIDTH   = 8,
    parameter int IQ_WIDTH      = 12,
    parameter int AXI_ADDR_WIDTH = 8,
    parameter int AXI_DATA_WIDTH = 32
) (
    input  logic                          ACLK,
    input  logic                          ARESETN,

    // AXI4-Lite slave interface
    input  logic [AXI_ADDR_WIDTH-1:0]     S_AXI_AWADDR,
    input  logic                          S_AXI_AWVALID,
    output logic                          S_AXI_AWREADY,

    input  logic [AXI_DATA_WIDTH-1:0]     S_AXI_WDATA,
    input  logic [(AXI_DATA_WIDTH/8)-1:0] S_AXI_WSTRB,
    input  logic                          S_AXI_WVALID,
    output logic                          S_AXI_WREADY,

    output logic [1:0]                    S_AXI_BRESP,
    output logic                          S_AXI_BVALID,
    input  logic                          S_AXI_BREADY,

    input  logic [AXI_ADDR_WIDTH-1:0]     S_AXI_ARADDR,
    input  logic                          S_AXI_ARVALID,
    output logic                          S_AXI_ARREADY,

    output logic [AXI_DATA_WIDTH-1:0]     S_AXI_RDATA,
    output logic [1:0]                    S_AXI_RRESP,
    output logic                          S_AXI_RVALID,
    input  logic                          S_AXI_RREADY,

    // External control and data
    input  logic                          kill_i,
    input  logic                          iq_valid_i,
    input  logic [N_STAB*2*IQ_WIDTH-1:0]  iq_vec_i,

    // Outputs
    output logic                          gamma_valid_o,
    output logic [ACC_WIDTH-1:0]          v_total_o,
    output logic [N_STAB*GAMMA_WIDTH-1:0] gamma_cool_vec_o
);

    // Local config bus wires
    logic                      cfg_req;
    logic                      cfg_we;
    logic [AXI_ADDR_WIDTH-1:0] cfg_addr;
    logic [AXI_DATA_WIDTH-1:0] cfg_wdata;
    logic [AXI_DATA_WIDTH-1:0] cfg_rdata;
    logic                      cfg_ready;

    // AXI to local config bridge
    axi_cfg_bridge #(
        .AXI_ADDR_WIDTH (AXI_ADDR_WIDTH),
        .AXI_DATA_WIDTH (AXI_DATA_WIDTH),
        .CFG_ADDR_WIDTH (AXI_ADDR_WIDTH),
        .CFG_DATA_WIDTH (AXI_DATA_WIDTH)
    ) u_axi_cfg_bridge (
        .ACLK         (ACLK),
        .ARESETN      (ARESETN),
        .S_AXI_AWADDR (S_AXI_AWADDR),
        .S_AXI_AWVALID(S_AXI_AWVALID),
        .S_AXI_AWREADY(S_AXI_AWREADY),
        .S_AXI_WDATA  (S_AXI_WDATA),
        .S_AXI_WSTRB  (S_AXI_WSTRB),
        .S_AXI_WVALID (S_AXI_WVALID),
        .S_AXI_WREADY (S_AXI_WREADY),
        .S_AXI_BRESP  (S_AXI_BRESP),
        .S_AXI_BVALID (S_AXI_BVALID),
        .S_AXI_BREADY (S_AXI_BREADY),
        .S_AXI_ARADDR (S_AXI_ARADDR),
        .S_AXI_ARVALID(S_AXI_ARVALID),
        .S_AXI_ARREADY(S_AXI_ARREADY),
        .S_AXI_RDATA  (S_AXI_RDATA),
        .S_AXI_RRESP  (S_AXI_RRESP),
        .S_AXI_RVALID (S_AXI_RVALID),
        .S_AXI_RREADY (S_AXI_RREADY),
        .cfg_req_o    (cfg_req),
        .cfg_we_o     (cfg_we),
        .cfg_addr_o   (cfg_addr[AXI_ADDR_WIDTH-1:0]),
        .cfg_wdata_o  (cfg_wdata),
        .cfg_rdata_i  (cfg_rdata),
        .cfg_ready_i  (cfg_ready)
    );

    // Map AXI clock/reset to internal clock/reset
    logic clk_int;
    logic rstn_int;

    assign clk_int  = ACLK;
    assign rstn_int = ARESETN;

    // TDAQEC FPGA-level top
    tdaqec_fpga_top #(
        .N_STAB       (N_STAB),
        .WEIGHT_WIDTH (WEIGHT_WIDTH),
        .ACC_WIDTH    (ACC_WIDTH),
        .GAMMA_WIDTH  (GAMMA_WIDTH),
        .COUNT_WIDTH  (COUNT_WIDTH),
        .IQ_WIDTH     (IQ_WIDTH),
        .ADDR_WIDTH   (AXI_ADDR_WIDTH),
        .DATA_WIDTH   (AXI_DATA_WIDTH)
    ) u_tdaqec_fpga_top (
        .clk              (clk_int),
        .rst_n            (rstn_int),
        .kill_i           (kill_i),
        .cfg_req_i        (cfg_req),
        .cfg_we_i         (cfg_we),
        .cfg_addr_i       (cfg_addr[AXI_ADDR_WIDTH-1:0]),
        .cfg_wdata_i      (cfg_wdata),
        .cfg_rdata_o      (cfg_rdata),
        .cfg_ready_o      (cfg_ready),
        .iq_valid_i       (iq_valid_i),
        .iq_vec_i         (iq_vec_i),
        .gamma_valid_o    (gamma_valid_o),
        .v_total_o        (v_total_o),
        .gamma_cool_vec_o (gamma_cool_vec_o)
    );

endmodule
