// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_tdaqec_core.h for the primary calling header

#include "Vtb_tdaqec_core__pch.h"
#include "Vtb_tdaqec_core___024root.h"

VL_ATTR_COLD void Vtb_tdaqec_core___024root___eval_static(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_static\n"); );
}

VL_ATTR_COLD void Vtb_tdaqec_core___024root___eval_final(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_final\n"); );
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_tdaqec_core___024root___dump_triggers__stl(Vtb_tdaqec_core___024root* vlSelf);
#endif  // VL_DEBUG
VL_ATTR_COLD bool Vtb_tdaqec_core___024root___eval_phase__stl(Vtb_tdaqec_core___024root* vlSelf);

VL_ATTR_COLD void Vtb_tdaqec_core___024root___eval_settle(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_settle\n"); );
    // Init
    IData/*31:0*/ __VstlIterCount;
    CData/*0:0*/ __VstlContinue;
    // Body
    __VstlIterCount = 0U;
    vlSelf->__VstlFirstIteration = 1U;
    __VstlContinue = 1U;
    while (__VstlContinue) {
        if (VL_UNLIKELY((0x64U < __VstlIterCount))) {
#ifdef VL_DEBUG
            Vtb_tdaqec_core___024root___dump_triggers__stl(vlSelf);
#endif
            VL_FATAL_MT("tb_tdaqec_core.sv", 3, "", "Settle region did not converge.");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
        __VstlContinue = 0U;
        if (Vtb_tdaqec_core___024root___eval_phase__stl(vlSelf)) {
            __VstlContinue = 1U;
        }
        vlSelf->__VstlFirstIteration = 0U;
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_tdaqec_core___024root___dump_triggers__stl(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___dump_triggers__stl\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VstlTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelf->__VstlTriggered.word(0U))) {
        VL_DBG_MSGF("         'stl' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtb_tdaqec_core___024root___stl_sequent__TOP__0(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___stl_sequent__TOP__0\n"); );
    // Init
    CData/*1:0*/ tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local;
    tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local = 0;
    CData/*1:0*/ tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd;
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd = 0;
    SData/*15:0*/ tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight;
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_raw;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_raw = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_raw;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_raw = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_raw;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_raw = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_raw;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_raw = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_act;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_act = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_act;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_act = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_act;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_act = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_act;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_act = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit1;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit1 = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit2;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit2 = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit3;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit3 = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val = 0;
    IData/*16:0*/ tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled_rl;
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled_rl = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult;
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk2__DOT__mult_gain;
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk2__DOT__mult_gain = 0;
    CData/*1:0*/ tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd;
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__Vfuncout;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__x;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__x = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__Vfuncout;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__x;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__x = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__Vfuncout;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__x;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__x = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__Vfuncout;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__Vfuncout = 0;
    IData/*31:0*/ __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__x;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__x = 0;
    // Body
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
        = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
        [0U];
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
        = (0x3ffffU & (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
                       + vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
                       [1U]));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
        = (0x3ffffU & (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
                       + vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
                       [2U]));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
        = (0x3ffffU & (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
                       + vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
                       [3U]));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next = 0U;
    tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local 
        = (3U & (IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next 
            = (0xffU & ((IData)(1U) + (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next)));
    }
    tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i) 
                 >> 2U));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next 
            = (0xffU & ((IData)(1U) + (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next)));
    }
    tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i) 
                 >> 4U));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next 
            = (0xffU & ((IData)(1U) + (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next)));
    }
    tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i) 
                 >> 6U));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next 
            = (0xffU & ((IData)(1U) + (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next)));
    }
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next = 0U;
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd 
        = (3U & (IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i));
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight 
        = (0xffffU & (IData)(vlSelf->tb_tdaqec_core__DOT__weight_vec_i));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
            = (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
               + (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight));
    }
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i) 
                 >> 2U));
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight 
        = (0xffffU & (IData)((vlSelf->tb_tdaqec_core__DOT__weight_vec_i 
                              >> 0x10U)));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
            = (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
               + (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight));
    }
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i) 
                 >> 4U));
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight 
        = (0xffffU & (IData)((vlSelf->tb_tdaqec_core__DOT__weight_vec_i 
                              >> 0x20U)));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
            = (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
               + (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight));
    }
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i) 
                 >> 6U));
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight 
        = (0xffffU & (IData)((vlSelf->tb_tdaqec_core__DOT__weight_vec_i 
                              >> 0x30U)));
    if ((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd))) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
            = (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next 
               + (IData)(tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight));
    }
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult 
        = ((IData)(vlSelf->tb_tdaqec_core__DOT__gamma_phys_i) 
           * (IData)(vlSelf->tb_tdaqec_core__DOT__margin_q1_15_i));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled 
        = (0x1ffffU & ((IData)(vlSelf->tb_tdaqec_core__DOT__gamma_phys_i) 
                       + VL_SHIFTR_III(17,17,32, (tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult 
                                                  >> 0x10U), 0xfU)));
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_raw 
        = (((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h0_b_i) 
                                >> 0xfU)))) << 0x10U) 
             | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_h0_b_i)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h0_wv_i) 
               * (0xffffU & vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int))) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h0_wc_i) 
              * (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg)));
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__x 
        = tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_raw;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__Vfuncout 
        = ((__Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__x 
            >> 0x1fU) ? 0U : __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__x);
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_act 
        = __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__0__Vfuncout;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_raw 
        = (((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h1_b_i) 
                                >> 0xfU)))) << 0x10U) 
             | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_h1_b_i)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h1_wv_i) 
               * (0xffffU & vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int))) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h1_wc_i) 
              * (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg)));
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__x 
        = tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_raw;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__Vfuncout 
        = ((__Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__x 
            >> 0x1fU) ? 0U : __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__x);
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_act 
        = __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__1__Vfuncout;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_raw 
        = (((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h2_b_i) 
                                >> 0xfU)))) << 0x10U) 
             | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_h2_b_i)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h2_wv_i) 
               * (0xffffU & vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int))) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h2_wc_i) 
              * (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg)));
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__x 
        = tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_raw;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__Vfuncout 
        = ((__Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__x 
            >> 0x1fU) ? 0U : __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__x);
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_act 
        = __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__2__Vfuncout;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_raw 
        = (((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h3_b_i) 
                                >> 0xfU)))) << 0x10U) 
             | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_h3_b_i)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h3_wv_i) 
               * (0xffffU & vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int))) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_h3_wc_i) 
              * (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg)));
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__x 
        = tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_raw;
    __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__Vfuncout 
        = ((__Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__x 
            >> 0x1fU) ? 0U : __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__x);
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_act 
        = __Vfunc_tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__relu__3__Vfuncout;
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk2__DOT__mult_gain 
        = (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled 
           * ((0U == (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_action))
               ? 0U : ((1U == (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_action))
                        ? 0x4000U : 0x7fffU)));
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled_rl 
        = (0x1ffffU & (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled 
                       + VL_SHIFTR_III(17,17,32, (tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk2__DOT__mult_gain 
                                                  >> 0x10U), 0xfU)));
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit1 
        = (((((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o1_b_i) 
                                  >> 0xfU)))) << 0x10U) 
               | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_o1_b_i)) 
              + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o1_wh0_i) 
                 * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_act)) 
             + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o1_wh1_i) 
                * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_act)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o1_wh2_i) 
               * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_act)) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o1_wh3_i) 
              * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_act));
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit2 
        = (((((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o2_b_i) 
                                  >> 0xfU)))) << 0x10U) 
               | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_o2_b_i)) 
              + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o2_wh0_i) 
                 * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_act)) 
             + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o2_wh1_i) 
                * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_act)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o2_wh2_i) 
               * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_act)) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o2_wh3_i) 
              * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_act));
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit3 
        = (((((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o3_b_i) 
                                  >> 0xfU)))) << 0x10U) 
               | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_o3_b_i)) 
              + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o3_wh0_i) 
                 * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_act)) 
             + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o3_wh1_i) 
                * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_act)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o3_wh2_i) 
               * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_act)) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o3_wh3_i) 
              * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_act));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next = 0ULL;
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd 
        = (3U & (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__syndrome_reg));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next 
        = ((0xffffffffffff0000ULL & vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next) 
           | (IData)((IData)(((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd))
                               ? (0xffffU & tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled_rl)
                               : 0U))));
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__syndrome_reg) 
                 >> 2U));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next 
        = ((0xffffffff0000ffffULL & vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next) 
           | ((QData)((IData)(((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd))
                                ? (0xffffU & tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled_rl)
                                : 0U))) << 0x10U));
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__syndrome_reg) 
                 >> 4U));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next 
        = ((0xffff0000ffffffffULL & vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next) 
           | ((QData)((IData)(((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd))
                                ? (0xffffU & tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled_rl)
                                : 0U))) << 0x20U));
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd 
        = (3U & ((IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__syndrome_reg) 
                 >> 6U));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next 
        = ((0xffffffffffffULL & vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next) 
           | ((QData)((IData)(((1U == (IData)(tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk3__DOT__unnamedblk4__DOT__synd))
                                ? (0xffffU & tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled_rl)
                                : 0U))) << 0x30U));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__action_next = 0U;
    tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val 
        = (((((((- (IData)((1U & ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o0_b_i) 
                                  >> 0xfU)))) << 0x10U) 
               | (IData)(vlSelf->tb_tdaqec_core__DOT__rl_o0_b_i)) 
              + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o0_wh0_i) 
                 * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h0_act)) 
             + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o0_wh1_i) 
                * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h1_act)) 
            + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o0_wh2_i) 
               * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h2_act)) 
           + ((IData)(vlSelf->tb_tdaqec_core__DOT__rl_o0_wh3_i) 
              * tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__h3_act));
    if (VL_GTS_III(32, tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit1, tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val)) {
        tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val 
            = tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit1;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__action_next = 1U;
    }
    if (VL_GTS_III(32, tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit2, tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val)) {
        tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val 
            = tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit2;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__action_next = 2U;
    }
    if (VL_GTS_III(32, tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit3, tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val)) {
        tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__max_val 
            = tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__logit3;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__action_next = 3U;
    }
}

VL_ATTR_COLD void Vtb_tdaqec_core___024root___eval_stl(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_stl\n"); );
    // Body
    if ((1ULL & vlSelf->__VstlTriggered.word(0U))) {
        Vtb_tdaqec_core___024root___stl_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD void Vtb_tdaqec_core___024root___eval_triggers__stl(Vtb_tdaqec_core___024root* vlSelf);

VL_ATTR_COLD bool Vtb_tdaqec_core___024root___eval_phase__stl(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_phase__stl\n"); );
    // Init
    CData/*0:0*/ __VstlExecute;
    // Body
    Vtb_tdaqec_core___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = vlSelf->__VstlTriggered.any();
    if (__VstlExecute) {
        Vtb_tdaqec_core___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_tdaqec_core___024root___dump_triggers__act(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___dump_triggers__act\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VactTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 0 is active: @(posedge tb_tdaqec_core.clk or negedge tb_tdaqec_core.rst_n)\n");
    }
    if ((2ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 1 is active: @([true] __VdlySched.awaitingCurrentTime())\n");
    }
    if ((4ULL & vlSelf->__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 2 is active: @(posedge tb_tdaqec_core.clk)\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_tdaqec_core___024root___dump_triggers__nba(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___dump_triggers__nba\n"); );
    // Body
    if ((1U & (~ (IData)(vlSelf->__VnbaTriggered.any())))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 0 is active: @(posedge tb_tdaqec_core.clk or negedge tb_tdaqec_core.rst_n)\n");
    }
    if ((2ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 1 is active: @([true] __VdlySched.awaitingCurrentTime())\n");
    }
    if ((4ULL & vlSelf->__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 2 is active: @(posedge tb_tdaqec_core.clk)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtb_tdaqec_core___024root___ctor_var_reset(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___ctor_var_reset\n"); );
    // Body
    vlSelf->tb_tdaqec_core__DOT__clk = VL_RAND_RESET_I(1);
    vlSelf->tb_tdaqec_core__DOT__rst_n = VL_RAND_RESET_I(1);
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = VL_RAND_RESET_I(1);
    vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__weight_vec_i = VL_RAND_RESET_Q(64);
    vlSelf->tb_tdaqec_core__DOT__gamma_phys_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__margin_q1_15_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_h0_wv_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h0_wc_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h1_wv_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h1_wc_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h2_wv_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h2_wc_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h3_wv_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h3_wc_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_h0_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_h1_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_h2_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_h3_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh0_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh1_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh2_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh3_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh0_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh1_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh2_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh3_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh0_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh1_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh2_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh3_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh0_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh1_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh2_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh3_i = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__rl_o0_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_o1_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_o2_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__rl_o3_b_i = VL_RAND_RESET_I(16);
    vlSelf->tb_tdaqec_core__DOT__gamma_cool_vec_o = VL_RAND_RESET_Q(64);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__syndrome_reg = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next = VL_RAND_RESET_I(8);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int = VL_RAND_RESET_I(32);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_valid = VL_RAND_RESET_I(1);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_action = VL_RAND_RESET_I(2);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next = VL_RAND_RESET_I(32);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__action_next = VL_RAND_RESET_I(2);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled = VL_RAND_RESET_I(17);
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next = VL_RAND_RESET_Q(64);
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[__Vi0] = VL_RAND_RESET_I(16);
    }
    for (int __Vi0 = 0; __Vi0 < 4; ++__Vi0) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[__Vi0] = VL_RAND_RESET_I(2);
    }
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum = VL_RAND_RESET_I(18);
    vlSelf->__Vtrigprevexpr___TOP__tb_tdaqec_core__DOT__clk__0 = VL_RAND_RESET_I(1);
    vlSelf->__Vtrigprevexpr___TOP__tb_tdaqec_core__DOT__rst_n__0 = VL_RAND_RESET_I(1);
}
