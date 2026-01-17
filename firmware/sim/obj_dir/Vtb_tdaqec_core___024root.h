// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design internal header
// See Vtb_tdaqec_core.h for the primary calling header

#ifndef VERILATED_VTB_TDAQEC_CORE___024ROOT_H_
#define VERILATED_VTB_TDAQEC_CORE___024ROOT_H_  // guard

#include "verilated.h"
#include "verilated_timing.h"


class Vtb_tdaqec_core__Syms;

class alignas(VL_CACHE_LINE_BYTES) Vtb_tdaqec_core___024root final : public VerilatedModule {
  public:

    // DESIGN SPECIFIC STATE
    CData/*0:0*/ tb_tdaqec_core__DOT__clk;
    CData/*0:0*/ tb_tdaqec_core__DOT__rst_n;
    CData/*0:0*/ tb_tdaqec_core__DOT__syndrome_valid_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__syndrome_vec_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h0_wv_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h0_wc_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h1_wv_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h1_wc_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h2_wv_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h2_wc_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h3_wv_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_h3_wc_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o0_wh0_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o0_wh1_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o0_wh2_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o0_wh3_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o1_wh0_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o1_wh1_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o1_wh2_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o1_wh3_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o2_wh0_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o2_wh1_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o2_wh2_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o2_wh3_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o3_wh0_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o3_wh1_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o3_wh2_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__rl_o3_wh3_i;
    CData/*7:0*/ tb_tdaqec_core__DOT__dut__DOT__syndrome_reg;
    CData/*7:0*/ tb_tdaqec_core__DOT__dut__DOT__defect_count_reg;
    CData/*7:0*/ tb_tdaqec_core__DOT__dut__DOT__defect_count_next;
    CData/*0:0*/ tb_tdaqec_core__DOT__dut__DOT__defect_valid;
    CData/*0:0*/ tb_tdaqec_core__DOT__dut__DOT__rl_valid;
    CData/*1:0*/ tb_tdaqec_core__DOT__dut__DOT__rl_action;
    CData/*1:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__action_next;
    CData/*0:0*/ __VstlFirstIteration;
    CData/*0:0*/ __Vtrigprevexpr___TOP__tb_tdaqec_core__DOT__clk__0;
    CData/*0:0*/ __Vtrigprevexpr___TOP__tb_tdaqec_core__DOT__rst_n__0;
    CData/*0:0*/ __VactContinue;
    SData/*15:0*/ tb_tdaqec_core__DOT__gamma_phys_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__margin_q1_15_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_h0_b_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_h1_b_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_h2_b_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_h3_b_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_o0_b_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_o1_b_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_o2_b_i;
    SData/*15:0*/ tb_tdaqec_core__DOT__rl_o3_b_i;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__v_total_int;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next;
    IData/*16:0*/ tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled;
    IData/*17:0*/ tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum;
    IData/*31:0*/ __VactIterCount;
    QData/*63:0*/ tb_tdaqec_core__DOT__weight_vec_i;
    QData/*63:0*/ tb_tdaqec_core__DOT__gamma_cool_vec_o;
    QData/*63:0*/ tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next;
    VlUnpacked<SData/*15:0*/, 4> tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history;
    VlUnpacked<CData/*1:0*/, 4> tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history;
    VlDelayScheduler __VdlySched;
    VlTriggerScheduler __VtrigSched_hf9d3b4a8__0;
    VlTriggerVec<1> __VstlTriggered;
    VlTriggerVec<3> __VactTriggered;
    VlTriggerVec<3> __VnbaTriggered;

    // INTERNAL VARIABLES
    Vtb_tdaqec_core__Syms* const vlSymsp;

    // CONSTRUCTORS
    Vtb_tdaqec_core___024root(Vtb_tdaqec_core__Syms* symsp, const char* v__name);
    ~Vtb_tdaqec_core___024root();
    VL_UNCOPYABLE(Vtb_tdaqec_core___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
