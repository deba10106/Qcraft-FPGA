// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_tdaqec_core.h for the primary calling header

#include "Vtb_tdaqec_core__pch.h"
#include "Vtb_tdaqec_core___024root.h"

VlCoroutine Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__0(Vtb_tdaqec_core___024root* vlSelf);
VlCoroutine Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__1(Vtb_tdaqec_core___024root* vlSelf);

void Vtb_tdaqec_core___024root___eval_initial(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_initial\n"); );
    // Body
    Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__0(vlSelf);
    Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__1(vlSelf);
    vlSelf->__Vtrigprevexpr___TOP__tb_tdaqec_core__DOT__clk__0 
        = vlSelf->tb_tdaqec_core__DOT__clk;
    vlSelf->__Vtrigprevexpr___TOP__tb_tdaqec_core__DOT__rst_n__0 
        = vlSelf->tb_tdaqec_core__DOT__rst_n;
}

VL_INLINE_OPT VlCoroutine Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__0(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__0\n"); );
    // Body
    vlSelf->tb_tdaqec_core__DOT__clk = 0U;
    while (1U) {
        co_await vlSelf->__VdlySched.delay(0x1388ULL, 
                                           nullptr, 
                                           "tb_tdaqec_core.sv", 
                                           48);
        vlSelf->tb_tdaqec_core__DOT__clk = (1U & (~ (IData)(vlSelf->tb_tdaqec_core__DOT__clk)));
    }
}

VL_INLINE_OPT VlCoroutine Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__1(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_initial__TOP__Vtiming__1\n"); );
    // Body
    vlSelf->tb_tdaqec_core__DOT__rst_n = 0U;
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__weight_vec_i = 0ULL;
    vlSelf->tb_tdaqec_core__DOT__gamma_phys_i = 0x64U;
    vlSelf->tb_tdaqec_core__DOT__margin_q1_15_i = 0x2000U;
    vlSelf->tb_tdaqec_core__DOT__rl_h0_wv_i = 4U;
    vlSelf->tb_tdaqec_core__DOT__rl_h0_wc_i = 8U;
    vlSelf->tb_tdaqec_core__DOT__rl_h0_b_i = 0xff38U;
    vlSelf->tb_tdaqec_core__DOT__rl_h1_wv_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__rl_h1_wc_i = 0xcU;
    vlSelf->tb_tdaqec_core__DOT__rl_h1_b_i = 0xffceU;
    vlSelf->tb_tdaqec_core__DOT__rl_h2_wv_i = 0xaU;
    vlSelf->tb_tdaqec_core__DOT__rl_h2_wc_i = 2U;
    vlSelf->tb_tdaqec_core__DOT__rl_h2_b_i = 0xfe70U;
    vlSelf->tb_tdaqec_core__DOT__rl_h3_wv_i = 6U;
    vlSelf->tb_tdaqec_core__DOT__rl_h3_wc_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__rl_h3_b_i = 0xff6aU;
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh0_i = 2U;
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh1_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh2_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o0_wh3_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o0_b_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh0_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh1_i = 2U;
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh2_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o1_wh3_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o1_b_i = 0xaU;
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh0_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh1_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh2_i = 2U;
    vlSelf->tb_tdaqec_core__DOT__rl_o2_wh3_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__rl_o2_b_i = 0x14U;
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh0_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh1_i = 0U;
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh2_i = 3U;
    vlSelf->tb_tdaqec_core__DOT__rl_o3_wh3_i = 4U;
    vlSelf->tb_tdaqec_core__DOT__rl_o3_b_i = 0x1eU;
    vlSelf->tb_tdaqec_core__DOT__weight_vec_i = 0x1000100010001ULL;
    co_await vlSelf->__VdlySched.delay(0xc350ULL, nullptr, 
                                       "tb_tdaqec_core.sv", 
                                       112);
    vlSelf->tb_tdaqec_core__DOT__rst_n = 1U;
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       117);
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i = 0x44U;
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       117);
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i = 0x44U;
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       117);
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i = 0x44U;
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       117);
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i = 0x44U;
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       117);
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = 1U;
    vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i = 0x44U;
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       128);
    vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i = 0U;
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    co_await vlSelf->__VtrigSched_hf9d3b4a8__0.trigger(0U, 
                                                       nullptr, 
                                                       "@(posedge tb_tdaqec_core.clk)", 
                                                       "tb_tdaqec_core.sv", 
                                                       132);
    VL_WRITEF("v_total_o = %0#\ndefect_count = %0#\nrl_action = %0#\nv_delta = %0d\nv_mean = %0#\naction_history = 0x%x\ngamma_cool[0] = %0#\ngamma_cool[1] = %0#\ngamma_cool[2] = %0#\ngamma_cool[3] = %0#\n",
              32,vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int,
              8,(IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg),
              2,vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_action,
              16,(0xffffU & (vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int 
                             - vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
                             [3U])),16,(0xffffU & (vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_sum 
                                                   >> 2U)),
              8,((vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history
                  [3U] << 6U) | ((vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history
                                  [2U] << 4U) | ((vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history
                                                  [1U] 
                                                  << 2U) 
                                                 | vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history
                                                 [0U]))),
              16,(0xffffU & (IData)(vlSelf->tb_tdaqec_core__DOT__gamma_cool_vec_o)),
              16,(0xffffU & (IData)((vlSelf->tb_tdaqec_core__DOT__gamma_cool_vec_o 
                                     >> 0x10U))),16,
              (0xffffU & (IData)((vlSelf->tb_tdaqec_core__DOT__gamma_cool_vec_o 
                                  >> 0x20U))),16,(0xffffU 
                                                  & (IData)(
                                                            (vlSelf->tb_tdaqec_core__DOT__gamma_cool_vec_o 
                                                             >> 0x30U))));
    VL_FINISH_MT("tb_tdaqec_core.sv", 145, "");
}

VL_INLINE_OPT void Vtb_tdaqec_core___024root___act_comb__TOP__0(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___act_comb__TOP__0\n"); );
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

void Vtb_tdaqec_core___024root___eval_act(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_act\n"); );
    // Body
    if ((6ULL & vlSelf->__VactTriggered.word(0U))) {
        Vtb_tdaqec_core___024root___act_comb__TOP__0(vlSelf);
    }
}

VL_INLINE_OPT void Vtb_tdaqec_core___024root___nba_sequent__TOP__0(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___nba_sequent__TOP__0\n"); );
    // Init
    CData/*1:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0 = 0;
    CData/*0:0*/ __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0;
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0 = 0;
    CData/*1:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v1;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v1 = 0;
    CData/*1:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v2;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v2 = 0;
    CData/*1:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v3;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v3 = 0;
    CData/*0:0*/ __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v4;
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v4 = 0;
    SData/*15:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0 = 0;
    CData/*0:0*/ __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0;
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0 = 0;
    SData/*15:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v1;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v1 = 0;
    SData/*15:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v2;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v2 = 0;
    SData/*15:0*/ __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v3;
    __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v3 = 0;
    CData/*0:0*/ __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v4;
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v4 = 0;
    // Body
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0 = 0U;
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v4 = 0U;
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0 = 0U;
    __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v4 = 0U;
    if (vlSelf->tb_tdaqec_core__DOT__rst_n) {
        if (vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_valid) {
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history
                [1U];
            __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0 = 1U;
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v1 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history
                [2U];
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v2 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history
                [3U];
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v3 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_action;
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
                [1U];
            __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0 = 1U;
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v1 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
                [2U];
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v2 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history
                [3U];
            __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v3 
                = (0xffffU & vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int);
        }
        vlSelf->tb_tdaqec_core__DOT__gamma_cool_vec_o 
            = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_next;
        if (vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i) {
            vlSelf->tb_tdaqec_core__DOT__dut__DOT__syndrome_reg 
                = vlSelf->tb_tdaqec_core__DOT__syndrome_vec_i;
            vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg 
                = vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_next;
        }
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_action 
            = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_rl_policy_infer__DOT__action_next;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int 
            = vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__sum_next;
    } else {
        __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v4 = 1U;
        __Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v4 = 1U;
        vlSelf->tb_tdaqec_core__DOT__gamma_cool_vec_o = 0ULL;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__syndrome_reg = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_count_reg = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_action = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__v_total_int = 0U;
    }
    if (__Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[0U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v0;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[1U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v1;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[2U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v2;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[3U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v3;
    }
    if (__Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history__v4) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[0U] = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[1U] = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[2U] = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__action_history[3U] = 0U;
    }
    if (__Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[0U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v0;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[1U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v1;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[2U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v2;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[3U] 
            = __Vdlyvval__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v3;
    }
    if (__Vdlyvset__tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history__v4) {
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[0U] = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[1U] = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[2U] = 0U;
        vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_state_encoder__DOT__v_history[3U] = 0U;
    }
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
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__rl_valid 
        = ((IData)(vlSelf->tb_tdaqec_core__DOT__rst_n) 
           && (IData)(vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_valid));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__defect_valid 
        = ((IData)(vlSelf->tb_tdaqec_core__DOT__rst_n) 
           && (IData)(vlSelf->tb_tdaqec_core__DOT__syndrome_valid_i));
}

VL_INLINE_OPT void Vtb_tdaqec_core___024root___nba_comb__TOP__0(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___nba_comb__TOP__0\n"); );
    // Init
    CData/*1:0*/ tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local;
    tb_tdaqec_core__DOT__dut__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd_local = 0;
    CData/*1:0*/ tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd;
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__synd = 0;
    SData/*15:0*/ tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight;
    tb_tdaqec_core__DOT__dut__DOT__u_defect_weight_calculator__DOT__unnamedblk1__DOT__unnamedblk2__DOT__weight = 0;
    IData/*31:0*/ tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult;
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult = 0;
    // Body
    tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult 
        = ((IData)(vlSelf->tb_tdaqec_core__DOT__gamma_phys_i) 
           * (IData)(vlSelf->tb_tdaqec_core__DOT__margin_q1_15_i));
    vlSelf->tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__gamma_scaled 
        = (0x1ffffU & ((IData)(vlSelf->tb_tdaqec_core__DOT__gamma_phys_i) 
                       + VL_SHIFTR_III(17,17,32, (tb_tdaqec_core__DOT__dut__DOT__u_cooling_rate_calculator__DOT__unnamedblk1__DOT__mult 
                                                  >> 0x10U), 0xfU)));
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
}

VL_INLINE_OPT void Vtb_tdaqec_core___024root___nba_comb__TOP__1(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___nba_comb__TOP__1\n"); );
    // Init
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

void Vtb_tdaqec_core___024root___eval_nba(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_nba\n"); );
    // Body
    if ((1ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_tdaqec_core___024root___nba_sequent__TOP__0(vlSelf);
    }
    if ((6ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_tdaqec_core___024root___nba_comb__TOP__0(vlSelf);
    }
    if ((7ULL & vlSelf->__VnbaTriggered.word(0U))) {
        Vtb_tdaqec_core___024root___nba_comb__TOP__1(vlSelf);
    }
}

void Vtb_tdaqec_core___024root___timing_resume(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___timing_resume\n"); );
    // Body
    if ((4ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VtrigSched_hf9d3b4a8__0.resume("@(posedge tb_tdaqec_core.clk)");
    }
    if ((2ULL & vlSelf->__VactTriggered.word(0U))) {
        vlSelf->__VdlySched.resume();
    }
}

void Vtb_tdaqec_core___024root___timing_commit(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___timing_commit\n"); );
    // Body
    if ((! (4ULL & vlSelf->__VactTriggered.word(0U)))) {
        vlSelf->__VtrigSched_hf9d3b4a8__0.commit("@(posedge tb_tdaqec_core.clk)");
    }
}

void Vtb_tdaqec_core___024root___eval_triggers__act(Vtb_tdaqec_core___024root* vlSelf);

bool Vtb_tdaqec_core___024root___eval_phase__act(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_phase__act\n"); );
    // Init
    VlTriggerVec<3> __VpreTriggered;
    CData/*0:0*/ __VactExecute;
    // Body
    Vtb_tdaqec_core___024root___eval_triggers__act(vlSelf);
    Vtb_tdaqec_core___024root___timing_commit(vlSelf);
    __VactExecute = vlSelf->__VactTriggered.any();
    if (__VactExecute) {
        __VpreTriggered.andNot(vlSelf->__VactTriggered, vlSelf->__VnbaTriggered);
        vlSelf->__VnbaTriggered.thisOr(vlSelf->__VactTriggered);
        Vtb_tdaqec_core___024root___timing_resume(vlSelf);
        Vtb_tdaqec_core___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

bool Vtb_tdaqec_core___024root___eval_phase__nba(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_phase__nba\n"); );
    // Init
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = vlSelf->__VnbaTriggered.any();
    if (__VnbaExecute) {
        Vtb_tdaqec_core___024root___eval_nba(vlSelf);
        vlSelf->__VnbaTriggered.clear();
    }
    return (__VnbaExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_tdaqec_core___024root___dump_triggers__nba(Vtb_tdaqec_core___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtb_tdaqec_core___024root___dump_triggers__act(Vtb_tdaqec_core___024root* vlSelf);
#endif  // VL_DEBUG

void Vtb_tdaqec_core___024root___eval(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval\n"); );
    // Init
    IData/*31:0*/ __VnbaIterCount;
    CData/*0:0*/ __VnbaContinue;
    // Body
    __VnbaIterCount = 0U;
    __VnbaContinue = 1U;
    while (__VnbaContinue) {
        if (VL_UNLIKELY((0x64U < __VnbaIterCount))) {
#ifdef VL_DEBUG
            Vtb_tdaqec_core___024root___dump_triggers__nba(vlSelf);
#endif
            VL_FATAL_MT("tb_tdaqec_core.sv", 3, "", "NBA region did not converge.");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        __VnbaContinue = 0U;
        vlSelf->__VactIterCount = 0U;
        vlSelf->__VactContinue = 1U;
        while (vlSelf->__VactContinue) {
            if (VL_UNLIKELY((0x64U < vlSelf->__VactIterCount))) {
#ifdef VL_DEBUG
                Vtb_tdaqec_core___024root___dump_triggers__act(vlSelf);
#endif
                VL_FATAL_MT("tb_tdaqec_core.sv", 3, "", "Active region did not converge.");
            }
            vlSelf->__VactIterCount = ((IData)(1U) 
                                       + vlSelf->__VactIterCount);
            vlSelf->__VactContinue = 0U;
            if (Vtb_tdaqec_core___024root___eval_phase__act(vlSelf)) {
                vlSelf->__VactContinue = 1U;
            }
        }
        if (Vtb_tdaqec_core___024root___eval_phase__nba(vlSelf)) {
            __VnbaContinue = 1U;
        }
    }
}

#ifdef VL_DEBUG
void Vtb_tdaqec_core___024root___eval_debug_assertions(Vtb_tdaqec_core___024root* vlSelf) {
    if (false && vlSelf) {}  // Prevent unused
    Vtb_tdaqec_core__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtb_tdaqec_core___024root___eval_debug_assertions\n"); );
}
#endif  // VL_DEBUG
