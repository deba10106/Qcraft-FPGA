// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vtop.h for the primary calling header

#ifndef VERILATED_VTOP___024ROOT_H_
#define VERILATED_VTOP___024ROOT_H_  // guard

#include "verilated.h"


class Vtop__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vtop___024root final : public VerilatedModule {
  public:

    // DESIGN SPECIFIC STATE
    // Anonymous structures to workaround compiler member-count bugs
    struct {
        VL_IN8(clk_ctrl,0,0);
        VL_IN8(rst_n_ctrl,0,0);
        VL_IN8(cfg_wr_en_i,0,0);
        VL_IN8(cfg_rd_en_i,0,0);
        VL_OUT8(enable_syndrome_o,0,0);
        VL_OUT8(decoder_mode_o,1,0);
        VL_OUT8(lut_cfg_we_o,0,0);
        VL_OUT8(uf_edge_cfg_we_o,0,0);
        VL_OUT8(uf_edge_cfg_is_edge_o,0,0);
        VL_OUT8(uf_max_passes_o,7,0);
        VL_OUT8(module_start_o,0,0);
        VL_OUT8(module_stop_o,0,0);
        VL_OUT8(module_pause_o,0,0);
        VL_OUT8(module_resume_o,0,0);
        VL_OUT8(ml_weight_we_o,0,0);
        VL_OUT8(ml_weight_addr_o,7,0);
        VL_OUT8(ml_policy_swap_o,0,0);
        VL_OUT8(map_we_o,0,0);
        VL_OUT8(map_addr_o,5,0);
        VL_OUT8(map_phys_o,5,0);
        VL_OUT8(map_enable_o,0,0);
        CData/*0:0*/ m1_ctrl_telemetry__DOT__clk_ctrl;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__rst_n_ctrl;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__cfg_wr_en_i;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__cfg_rd_en_i;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__enable_syndrome_o;
        CData/*1:0*/ m1_ctrl_telemetry__DOT__decoder_mode_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__lut_cfg_we_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o;
        CData/*7:0*/ m1_ctrl_telemetry__DOT__uf_max_passes_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__module_start_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__module_stop_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__module_pause_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__module_resume_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__ml_weight_we_o;
        CData/*7:0*/ m1_ctrl_telemetry__DOT__ml_weight_addr_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__ml_policy_swap_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__map_we_o;
        CData/*5:0*/ m1_ctrl_telemetry__DOT__map_addr_o;
        CData/*5:0*/ m1_ctrl_telemetry__DOT__map_phys_o;
        CData/*0:0*/ m1_ctrl_telemetry__DOT__map_enable_o;
        CData/*4:0*/ m1_ctrl_telemetry__DOT__addr_idx;
        CData/*0:0*/ __VstlFirstIteration;
        CData/*0:0*/ __VicoFirstIteration;
        CData/*0:0*/ __Vtrigprevexpr___TOP__clk_ctrl__0;
        CData/*0:0*/ __Vtrigprevexpr___TOP__rst_n_ctrl__0;
        CData/*0:0*/ __VactContinue;
        VL_IN16(cfg_addr_i,15,0);
        VL_OUT16(lut_cfg_addr_o,15,0);
        VL_OUT16(lut_cfg_confidence_o,15,0);
        VL_OUT16(uf_edge_cfg_addr_o,15,0);
        SData/*15:0*/ m1_ctrl_telemetry__DOT__cfg_addr_i;
        SData/*15:0*/ m1_ctrl_telemetry__DOT__lut_cfg_addr_o;
        SData/*15:0*/ m1_ctrl_telemetry__DOT__lut_cfg_confidence_o;
        SData/*15:0*/ m1_ctrl_telemetry__DOT__uf_edge_cfg_addr_o;
        VL_IN(cfg_wdata_i,31,0);
        VL_OUT(cfg_rdata_o,31,0);
        VL_OUT(lut_policy_meta_o,31,0);
        VL_OUT(ml_policy_meta_o,31,0);
        VL_OUT(uf_policy_meta_o,31,0);
        VL_OUT(uf_edge_cfg_wdata_o,31,0);
        VL_OUT(ml_weight_wdata_o,31,0);
        VL_OUT(fw_version_o,31,0);
    };
    struct {
        VL_OUT(heartbeat_o,31,0);
        VL_OUT(capability_flags_o,31,0);
        VL_OUT(module_status_o,31,0);
        IData/*31:0*/ m1_ctrl_telemetry__DOT__cfg_wdata_i;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__cfg_rdata_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__lut_policy_meta_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__ml_policy_meta_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__uf_policy_meta_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__uf_edge_cfg_wdata_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__ml_weight_wdata_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__fw_version_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__heartbeat_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__capability_flags_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__module_status_o;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__heartbeat_reg;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__module_status_reg;
        IData/*31:0*/ m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i;
        IData/*31:0*/ __VactIterCount;
        VL_OUT64(lut_cfg_syndrome_o,63,0);
        VL_OUT64(lut_cfg_correction_o,63,0);
        VL_OUT64(uptime_cycles_o,63,0);
        QData/*63:0*/ m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o;
        QData/*63:0*/ m1_ctrl_telemetry__DOT__lut_cfg_correction_o;
        QData/*63:0*/ m1_ctrl_telemetry__DOT__uptime_cycles_o;
        QData/*63:0*/ m1_ctrl_telemetry__DOT__uptime_reg;
        VlUnpacked<IData/*31:0*/, 32> m1_ctrl_telemetry__DOT__regs;
    };
    VlTriggerVec<1> __VstlTriggered;
    VlTriggerVec<1> __VicoTriggered;
    VlTriggerVec<2> __VactTriggered;
    VlTriggerVec<2> __VnbaTriggered;

    // INTERNAL VARIABLES
    Vtop__Syms* const vlSymsp;

    // PARAMETERS
    static constexpr SData/*15:0*/ m1_ctrl_telemetry__DOT__ADDR_M1_FW_VERSION = 0x0080U;
    static constexpr SData/*15:0*/ m1_ctrl_telemetry__DOT__ADDR_M1_HEARTBEAT = 0x0084U;
    static constexpr SData/*15:0*/ m1_ctrl_telemetry__DOT__ADDR_M1_UPTIME_HI = 0x0088U;
    static constexpr SData/*15:0*/ m1_ctrl_telemetry__DOT__ADDR_M1_UPTIME_LO = 0x008cU;
    static constexpr SData/*15:0*/ m1_ctrl_telemetry__DOT__ADDR_M1_CAPABILITY = 0x0090U;
    static constexpr SData/*15:0*/ m1_ctrl_telemetry__DOT__ADDR_M1_STATUS = 0x0094U;
    static constexpr IData/*31:0*/ m1_ctrl_telemetry__DOT__REG_COUNT = 0x00000020U;
    static constexpr IData/*31:0*/ m1_ctrl_telemetry__DOT__M1_FW_VERSION_VALUE = 0x00010000U;
    static constexpr IData/*31:0*/ m1_ctrl_telemetry__DOT__M1_CAPABILITY_FLAGS = 0x0040003fU;

    // CONSTRUCTORS
    Vtop___024root(Vtop__Syms* symsp, const char* v__name);
    ~Vtop___024root();
    VL_UNCOPYABLE(Vtop___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
