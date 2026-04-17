// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "Vtop__pch.h"
#include "Vtop___024root.h"

void Vtop___024root___ico_sequent__TOP__0(Vtop___024root* vlSelf);

void Vtop___024root___eval_ico(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_ico\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VicoTriggered.word(0U))) {
        Vtop___024root___ico_sequent__TOP__0(vlSelf);
    }
}

VL_INLINE_OPT void Vtop___024root___ico_sequent__TOP__0(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___ico_sequent__TOP__0\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.telemetry_streamer__DOT__clk = vlSelfRef.clk;
    vlSelfRef.telemetry_streamer__DOT__rst_n = vlSelfRef.rst_n;
    vlSelfRef.telemetry_streamer__DOT__enable_i = vlSelfRef.enable_i;
    vlSelfRef.telemetry_streamer__DOT__sample_period_i 
        = vlSelfRef.sample_period_i;
    vlSelfRef.telemetry_streamer__DOT__trigger_i = vlSelfRef.trigger_i;
    vlSelfRef.telemetry_streamer__DOT__clear_i = vlSelfRef.clear_i;
    vlSelfRef.telemetry_streamer__DOT__data_valid_i 
        = vlSelfRef.data_valid_i;
    vlSelfRef.telemetry_streamer__DOT__v_total_i = vlSelfRef.v_total_i;
    vlSelfRef.telemetry_streamer__DOT__defect_count_i 
        = vlSelfRef.defect_count_i;
    vlSelfRef.telemetry_streamer__DOT__action_i = vlSelfRef.action_i;
    vlSelfRef.telemetry_streamer__DOT__gamma_effective_i 
        = vlSelfRef.gamma_effective_i;
    vlSelfRef.telemetry_streamer__DOT__ckl_violation_rising_i 
        = vlSelfRef.ckl_violation_rising_i;
    vlSelfRef.telemetry_streamer__DOT__ckl_violation_slow_i 
        = vlSelfRef.ckl_violation_slow_i;
    vlSelfRef.telemetry_streamer__DOT__ckl_violation_sat_i 
        = vlSelfRef.ckl_violation_sat_i;
    vlSelfRef.telemetry_streamer__DOT__safe_state_i 
        = vlSelfRef.safe_state_i;
    vlSelfRef.telemetry_streamer__DOT__trend_improving_i 
        = vlSelfRef.trend_improving_i;
    vlSelfRef.telemetry_streamer__DOT__trend_worsening_i 
        = vlSelfRef.trend_worsening_i;
    vlSelfRef.telemetry_streamer__DOT__custom_field0_i 
        = vlSelfRef.custom_field0_i;
    vlSelfRef.telemetry_streamer__DOT__custom_field1_i 
        = vlSelfRef.custom_field1_i;
    vlSelfRef.telemetry_streamer__DOT__m_axis_tready 
        = vlSelfRef.m_axis_tready;
    vlSelfRef.m_axis_tvalid = vlSelfRef.telemetry_streamer__DOT__m_axis_tvalid;
    vlSelfRef.m_axis_tdata = vlSelfRef.telemetry_streamer__DOT__m_axis_tdata;
    vlSelfRef.m_axis_tlast = vlSelfRef.telemetry_streamer__DOT__m_axis_tlast;
    vlSelfRef.m_axis_tkeep = vlSelfRef.telemetry_streamer__DOT__m_axis_tkeep;
    vlSelfRef.sample_count_o = vlSelfRef.telemetry_streamer__DOT__sample_count_reg;
    vlSelfRef.telemetry_streamer__DOT__sample_count_o 
        = vlSelfRef.telemetry_streamer__DOT__sample_count_reg;
    vlSelfRef.dropped_count_o = vlSelfRef.telemetry_streamer__DOT__dropped_count_reg;
    vlSelfRef.telemetry_streamer__DOT__dropped_count_o 
        = vlSelfRef.telemetry_streamer__DOT__dropped_count_reg;
    vlSelfRef.telemetry_streamer__DOT__packet_word0 
        = (((QData)((IData)(vlSelfRef.telemetry_streamer__DOT__timestamp)) 
            << 0x20U) | (QData)((IData)(vlSelfRef.v_total_i)));
    vlSelfRef.telemetry_streamer__DOT__sample_trigger 
        = ((IData)(vlSelfRef.enable_i) & ((IData)(vlSelfRef.data_valid_i) 
                                          & ((IData)(vlSelfRef.trigger_i) 
                                             | ((IData)(vlSelfRef.telemetry_streamer__DOT__period_counter) 
                                                >= (IData)(vlSelfRef.sample_period_i)))));
    vlSelfRef.telemetry_streamer__DOT__flags = ((((IData)(vlSelfRef.trend_worsening_i) 
                                                  << 5U) 
                                                 | (((IData)(vlSelfRef.trend_improving_i) 
                                                     << 4U) 
                                                    | ((IData)(vlSelfRef.safe_state_i) 
                                                       << 3U))) 
                                                | (((IData)(vlSelfRef.ckl_violation_sat_i) 
                                                    << 2U) 
                                                   | (((IData)(vlSelfRef.ckl_violation_slow_i) 
                                                       << 1U) 
                                                      | (IData)(vlSelfRef.ckl_violation_rising_i))));
    vlSelfRef.fifo_level_o = (0x1ffU & ((IData)(vlSelfRef.telemetry_streamer__DOT__wr_ptr) 
                                        - (IData)(vlSelfRef.telemetry_streamer__DOT__rd_ptr)));
    vlSelfRef.telemetry_streamer__DOT__packet_word1 
        = (((QData)((IData)(vlSelfRef.telemetry_streamer__DOT__flags)) 
            << 0x38U) | (((QData)((IData)((((IData)(vlSelfRef.action_i) 
                                            << 8U) 
                                           | (IData)(vlSelfRef.defect_count_i)))) 
                          << 0x28U) | (((QData)((IData)(vlSelfRef.gamma_effective_i)) 
                                        << 0x18U) | (QData)((IData)(
                                                                    (0xffffffU 
                                                                     & vlSelfRef.custom_field0_i))))));
    vlSelfRef.telemetry_streamer__DOT__fifo_level_o 
        = vlSelfRef.fifo_level_o;
    vlSelfRef.telemetry_streamer__DOT__fifo_count = vlSelfRef.fifo_level_o;
    vlSelfRef.fifo_empty_o = (0U == (IData)(vlSelfRef.fifo_level_o));
    vlSelfRef.telemetry_streamer__DOT__fifo_full_o 
        = (0xfeU <= (IData)(vlSelfRef.fifo_level_o));
    vlSelfRef.telemetry_streamer__DOT__fifo_empty_o 
        = vlSelfRef.fifo_empty_o;
    vlSelfRef.fifo_full_o = vlSelfRef.telemetry_streamer__DOT__fifo_full_o;
}

void Vtop___024root___eval_triggers__ico(Vtop___024root* vlSelf);

bool Vtop___024root___eval_phase__ico(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__ico\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ __VicoExecute;
    // Body
    Vtop___024root___eval_triggers__ico(vlSelf);
    __VicoExecute = vlSelfRef.__VicoTriggered.any();
    if (__VicoExecute) {
        Vtop___024root___eval_ico(vlSelf);
    }
    return (__VicoExecute);
}

void Vtop___024root___eval_act(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_act\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

void Vtop___024root___nba_sequent__TOP__0(Vtop___024root* vlSelf);
void Vtop___024root___nba_sequent__TOP__1(Vtop___024root* vlSelf);
void Vtop___024root___nba_sequent__TOP__2(Vtop___024root* vlSelf);

void Vtop___024root___eval_nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((3ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        Vtop___024root___nba_sequent__TOP__0(vlSelf);
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        Vtop___024root___nba_sequent__TOP__1(vlSelf);
    }
    if ((3ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        Vtop___024root___nba_sequent__TOP__2(vlSelf);
    }
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__0(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__0\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*1:0*/ __Vdly__telemetry_streamer__DOT__rd_state;
    __Vdly__telemetry_streamer__DOT__rd_state = 0;
    SData/*8:0*/ __Vdly__telemetry_streamer__DOT__rd_ptr;
    __Vdly__telemetry_streamer__DOT__rd_ptr = 0;
    IData/*31:0*/ __Vdly__telemetry_streamer__DOT__sample_count_reg;
    __Vdly__telemetry_streamer__DOT__sample_count_reg = 0;
    IData/*31:0*/ __Vdly__telemetry_streamer__DOT__dropped_count_reg;
    __Vdly__telemetry_streamer__DOT__dropped_count_reg = 0;
    // Body
    __Vdly__telemetry_streamer__DOT__dropped_count_reg 
        = vlSelfRef.telemetry_streamer__DOT__dropped_count_reg;
    vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_state 
        = vlSelfRef.telemetry_streamer__DOT__wr_state;
    __Vdly__telemetry_streamer__DOT__rd_state = vlSelfRef.telemetry_streamer__DOT__rd_state;
    __Vdly__telemetry_streamer__DOT__sample_count_reg 
        = vlSelfRef.telemetry_streamer__DOT__sample_count_reg;
    __Vdly__telemetry_streamer__DOT__rd_ptr = vlSelfRef.telemetry_streamer__DOT__rd_ptr;
    vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_ptr 
        = vlSelfRef.telemetry_streamer__DOT__wr_ptr;
    if (vlSelfRef.rst_n) {
        vlSelfRef.telemetry_streamer__DOT__timestamp 
            = ((IData)(1U) + vlSelfRef.telemetry_streamer__DOT__timestamp);
        if (((IData)(vlSelfRef.enable_i) & (IData)(vlSelfRef.data_valid_i))) {
            vlSelfRef.telemetry_streamer__DOT__period_counter 
                = (((IData)(vlSelfRef.telemetry_streamer__DOT__period_counter) 
                    >= (IData)(vlSelfRef.sample_period_i))
                    ? 0U : (0xffffU & ((IData)(1U) 
                                       + (IData)(vlSelfRef.telemetry_streamer__DOT__period_counter))));
        }
        if (vlSelfRef.clear_i) {
            __Vdly__telemetry_streamer__DOT__dropped_count_reg = 0U;
            __Vdly__telemetry_streamer__DOT__sample_count_reg = 0U;
            vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_ptr = 0U;
            __Vdly__telemetry_streamer__DOT__rd_state = 0U;
            __Vdly__telemetry_streamer__DOT__rd_ptr = 0U;
            vlSelfRef.telemetry_streamer__DOT__m_axis_tvalid = 0U;
        } else {
            if (((IData)(vlSelfRef.telemetry_streamer__DOT__sample_trigger) 
                 & (IData)(vlSelfRef.telemetry_streamer__DOT__fifo_full_o))) {
                __Vdly__telemetry_streamer__DOT__dropped_count_reg 
                    = ((IData)(1U) + vlSelfRef.telemetry_streamer__DOT__dropped_count_reg);
            }
            if (vlSelfRef.telemetry_streamer__DOT__packet_captured) {
                __Vdly__telemetry_streamer__DOT__sample_count_reg 
                    = ((IData)(1U) + vlSelfRef.telemetry_streamer__DOT__sample_count_reg);
            }
            if (((IData)(vlSelfRef.telemetry_streamer__DOT__fifo_we) 
                 & (~ (IData)(vlSelfRef.telemetry_streamer__DOT__fifo_full_o)))) {
                vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_ptr 
                    = (0x1ffU & ((IData)(1U) + (IData)(vlSelfRef.telemetry_streamer__DOT__wr_ptr)));
            }
            if ((0U == (IData)(vlSelfRef.telemetry_streamer__DOT__rd_state))) {
                vlSelfRef.telemetry_streamer__DOT__m_axis_tvalid = 0U;
                vlSelfRef.telemetry_streamer__DOT__m_axis_tlast = 0U;
                if ((2U <= ((IData)(vlSelfRef.telemetry_streamer__DOT__wr_ptr) 
                            - (IData)(vlSelfRef.telemetry_streamer__DOT__rd_ptr)))) {
                    vlSelfRef.telemetry_streamer__DOT__m_axis_tdata 
                        = vlSelfRef.telemetry_streamer__DOT__fifo_mem
                        [(0xffU & (IData)(vlSelfRef.telemetry_streamer__DOT__rd_ptr))];
                    vlSelfRef.telemetry_streamer__DOT__m_axis_tvalid = 1U;
                    vlSelfRef.telemetry_streamer__DOT__m_axis_tlast = 0U;
                    __Vdly__telemetry_streamer__DOT__rd_state = 1U;
                }
            } else if ((1U == (IData)(vlSelfRef.telemetry_streamer__DOT__rd_state))) {
                if (vlSelfRef.m_axis_tready) {
                    __Vdly__telemetry_streamer__DOT__rd_ptr 
                        = (0x1ffU & ((IData)(1U) + (IData)(vlSelfRef.telemetry_streamer__DOT__rd_ptr)));
                    vlSelfRef.telemetry_streamer__DOT__m_axis_tdata 
                        = vlSelfRef.telemetry_streamer__DOT__fifo_mem
                        [(0xffU & (IData)(vlSelfRef.telemetry_streamer__DOT__rd_ptr))];
                    vlSelfRef.telemetry_streamer__DOT__m_axis_tlast = 1U;
                    __Vdly__telemetry_streamer__DOT__rd_state = 2U;
                }
            } else if ((2U == (IData)(vlSelfRef.telemetry_streamer__DOT__rd_state))) {
                if (vlSelfRef.m_axis_tready) {
                    __Vdly__telemetry_streamer__DOT__rd_ptr 
                        = (0x1ffU & ((IData)(1U) + (IData)(vlSelfRef.telemetry_streamer__DOT__rd_ptr)));
                    vlSelfRef.telemetry_streamer__DOT__m_axis_tvalid = 0U;
                    vlSelfRef.telemetry_streamer__DOT__m_axis_tlast = 0U;
                    __Vdly__telemetry_streamer__DOT__rd_state = 0U;
                }
            } else {
                __Vdly__telemetry_streamer__DOT__rd_state = 0U;
            }
        }
    } else {
        vlSelfRef.telemetry_streamer__DOT__timestamp = 0U;
        vlSelfRef.telemetry_streamer__DOT__period_counter = 0U;
        __Vdly__telemetry_streamer__DOT__dropped_count_reg = 0U;
        __Vdly__telemetry_streamer__DOT__sample_count_reg = 0U;
        vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_ptr = 0U;
        __Vdly__telemetry_streamer__DOT__rd_state = 0U;
        __Vdly__telemetry_streamer__DOT__rd_ptr = 0U;
        vlSelfRef.telemetry_streamer__DOT__m_axis_tvalid = 0U;
        vlSelfRef.telemetry_streamer__DOT__m_axis_tdata = 0ULL;
        vlSelfRef.telemetry_streamer__DOT__m_axis_tlast = 0U;
    }
    vlSelfRef.telemetry_streamer__DOT__dropped_count_reg 
        = __Vdly__telemetry_streamer__DOT__dropped_count_reg;
    vlSelfRef.telemetry_streamer__DOT__sample_count_reg 
        = __Vdly__telemetry_streamer__DOT__sample_count_reg;
    vlSelfRef.telemetry_streamer__DOT__rd_state = __Vdly__telemetry_streamer__DOT__rd_state;
    vlSelfRef.telemetry_streamer__DOT__rd_ptr = __Vdly__telemetry_streamer__DOT__rd_ptr;
    vlSelfRef.dropped_count_o = vlSelfRef.telemetry_streamer__DOT__dropped_count_reg;
    vlSelfRef.telemetry_streamer__DOT__dropped_count_o 
        = vlSelfRef.telemetry_streamer__DOT__dropped_count_reg;
    vlSelfRef.sample_count_o = vlSelfRef.telemetry_streamer__DOT__sample_count_reg;
    vlSelfRef.telemetry_streamer__DOT__sample_count_o 
        = vlSelfRef.telemetry_streamer__DOT__sample_count_reg;
    vlSelfRef.m_axis_tvalid = vlSelfRef.telemetry_streamer__DOT__m_axis_tvalid;
    vlSelfRef.m_axis_tlast = vlSelfRef.telemetry_streamer__DOT__m_axis_tlast;
    vlSelfRef.m_axis_tdata = vlSelfRef.telemetry_streamer__DOT__m_axis_tdata;
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__1(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__1\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    QData/*63:0*/ __VdlyVal__telemetry_streamer__DOT__fifo_mem__v0;
    __VdlyVal__telemetry_streamer__DOT__fifo_mem__v0 = 0;
    CData/*7:0*/ __VdlyDim0__telemetry_streamer__DOT__fifo_mem__v0;
    __VdlyDim0__telemetry_streamer__DOT__fifo_mem__v0 = 0;
    CData/*0:0*/ __VdlySet__telemetry_streamer__DOT__fifo_mem__v0;
    __VdlySet__telemetry_streamer__DOT__fifo_mem__v0 = 0;
    // Body
    __VdlySet__telemetry_streamer__DOT__fifo_mem__v0 = 0U;
    if (((IData)(vlSelfRef.telemetry_streamer__DOT__fifo_we) 
         & (~ (IData)(vlSelfRef.telemetry_streamer__DOT__fifo_full_o)))) {
        __VdlyVal__telemetry_streamer__DOT__fifo_mem__v0 
            = vlSelfRef.telemetry_streamer__DOT__fifo_din;
        __VdlyDim0__telemetry_streamer__DOT__fifo_mem__v0 
            = (0xffU & (IData)(vlSelfRef.telemetry_streamer__DOT__wr_ptr));
        __VdlySet__telemetry_streamer__DOT__fifo_mem__v0 = 1U;
    }
    if (__VdlySet__telemetry_streamer__DOT__fifo_mem__v0) {
        vlSelfRef.telemetry_streamer__DOT__fifo_mem[__VdlyDim0__telemetry_streamer__DOT__fifo_mem__v0] 
            = __VdlyVal__telemetry_streamer__DOT__fifo_mem__v0;
    }
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__2(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__2\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.telemetry_streamer__DOT__wr_ptr = vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_ptr;
    if (vlSelfRef.rst_n) {
        vlSelfRef.telemetry_streamer__DOT__fifo_we = 0U;
        vlSelfRef.telemetry_streamer__DOT__packet_captured = 0U;
        if ((0U == (IData)(vlSelfRef.telemetry_streamer__DOT__wr_state))) {
            if (((IData)(vlSelfRef.telemetry_streamer__DOT__sample_trigger) 
                 & (~ (IData)(vlSelfRef.telemetry_streamer__DOT__fifo_full_o)))) {
                vlSelfRef.telemetry_streamer__DOT__fifo_din 
                    = vlSelfRef.telemetry_streamer__DOT__packet_word0;
                vlSelfRef.telemetry_streamer__DOT__fifo_we = 1U;
                vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_state = 2U;
            }
        } else if ((2U == (IData)(vlSelfRef.telemetry_streamer__DOT__wr_state))) {
            if ((1U & (~ (IData)(vlSelfRef.telemetry_streamer__DOT__fifo_full_o)))) {
                vlSelfRef.telemetry_streamer__DOT__fifo_din 
                    = vlSelfRef.telemetry_streamer__DOT__packet_word1;
                vlSelfRef.telemetry_streamer__DOT__fifo_we = 1U;
                vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_state = 0U;
                vlSelfRef.telemetry_streamer__DOT__packet_captured = 1U;
            }
        } else {
            vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_state = 0U;
        }
        if (vlSelfRef.clear_i) {
            vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_state = 0U;
        }
    } else {
        vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_state = 0U;
        vlSelfRef.telemetry_streamer__DOT__fifo_we = 0U;
        vlSelfRef.telemetry_streamer__DOT__fifo_din = 0ULL;
        vlSelfRef.telemetry_streamer__DOT__packet_captured = 0U;
    }
    vlSelfRef.fifo_level_o = (0x1ffU & ((IData)(vlSelfRef.telemetry_streamer__DOT__wr_ptr) 
                                        - (IData)(vlSelfRef.telemetry_streamer__DOT__rd_ptr)));
    vlSelfRef.telemetry_streamer__DOT__packet_word0 
        = (((QData)((IData)(vlSelfRef.telemetry_streamer__DOT__timestamp)) 
            << 0x20U) | (QData)((IData)(vlSelfRef.v_total_i)));
    vlSelfRef.telemetry_streamer__DOT__wr_state = vlSelfRef.__Vdly__telemetry_streamer__DOT__wr_state;
    vlSelfRef.telemetry_streamer__DOT__sample_trigger 
        = ((IData)(vlSelfRef.enable_i) & ((IData)(vlSelfRef.data_valid_i) 
                                          & ((IData)(vlSelfRef.trigger_i) 
                                             | ((IData)(vlSelfRef.telemetry_streamer__DOT__period_counter) 
                                                >= (IData)(vlSelfRef.sample_period_i)))));
    vlSelfRef.telemetry_streamer__DOT__fifo_level_o 
        = vlSelfRef.fifo_level_o;
    vlSelfRef.telemetry_streamer__DOT__fifo_count = vlSelfRef.fifo_level_o;
    vlSelfRef.fifo_empty_o = (0U == (IData)(vlSelfRef.fifo_level_o));
    vlSelfRef.telemetry_streamer__DOT__fifo_full_o 
        = (0xfeU <= (IData)(vlSelfRef.fifo_level_o));
    vlSelfRef.telemetry_streamer__DOT__fifo_empty_o 
        = vlSelfRef.fifo_empty_o;
    vlSelfRef.fifo_full_o = vlSelfRef.telemetry_streamer__DOT__fifo_full_o;
}

void Vtop___024root___eval_triggers__act(Vtop___024root* vlSelf);

bool Vtop___024root___eval_phase__act(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__act\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    VlTriggerVec<2> __VpreTriggered;
    CData/*0:0*/ __VactExecute;
    // Body
    Vtop___024root___eval_triggers__act(vlSelf);
    __VactExecute = vlSelfRef.__VactTriggered.any();
    if (__VactExecute) {
        __VpreTriggered.andNot(vlSelfRef.__VactTriggered, vlSelfRef.__VnbaTriggered);
        vlSelfRef.__VnbaTriggered.thisOr(vlSelfRef.__VactTriggered);
        Vtop___024root___eval_act(vlSelf);
    }
    return (__VactExecute);
}

bool Vtop___024root___eval_phase__nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = vlSelfRef.__VnbaTriggered.any();
    if (__VnbaExecute) {
        Vtop___024root___eval_nba(vlSelf);
        vlSelfRef.__VnbaTriggered.clear();
    }
    return (__VnbaExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__ico(Vtop___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__nba(Vtop___024root* vlSelf);
#endif  // VL_DEBUG
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(Vtop___024root* vlSelf);
#endif  // VL_DEBUG

void Vtop___024root___eval(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    IData/*31:0*/ __VicoIterCount;
    CData/*0:0*/ __VicoContinue;
    IData/*31:0*/ __VnbaIterCount;
    CData/*0:0*/ __VnbaContinue;
    // Body
    __VicoIterCount = 0U;
    vlSelfRef.__VicoFirstIteration = 1U;
    __VicoContinue = 1U;
    while (__VicoContinue) {
        if (VL_UNLIKELY(((0x64U < __VicoIterCount)))) {
#ifdef VL_DEBUG
            Vtop___024root___dump_triggers__ico(vlSelf);
#endif
            VL_FATAL_MT("../rtl/../rtl/telemetry_streamer.sv", 21, "", "Input combinational region did not converge.");
        }
        __VicoIterCount = ((IData)(1U) + __VicoIterCount);
        __VicoContinue = 0U;
        if (Vtop___024root___eval_phase__ico(vlSelf)) {
            __VicoContinue = 1U;
        }
        vlSelfRef.__VicoFirstIteration = 0U;
    }
    __VnbaIterCount = 0U;
    __VnbaContinue = 1U;
    while (__VnbaContinue) {
        if (VL_UNLIKELY(((0x64U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            Vtop___024root___dump_triggers__nba(vlSelf);
#endif
            VL_FATAL_MT("../rtl/../rtl/telemetry_streamer.sv", 21, "", "NBA region did not converge.");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        __VnbaContinue = 0U;
        vlSelfRef.__VactIterCount = 0U;
        vlSelfRef.__VactContinue = 1U;
        while (vlSelfRef.__VactContinue) {
            if (VL_UNLIKELY(((0x64U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                Vtop___024root___dump_triggers__act(vlSelf);
#endif
                VL_FATAL_MT("../rtl/../rtl/telemetry_streamer.sv", 21, "", "Active region did not converge.");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
            vlSelfRef.__VactContinue = 0U;
            if (Vtop___024root___eval_phase__act(vlSelf)) {
                vlSelfRef.__VactContinue = 1U;
            }
        }
        if (Vtop___024root___eval_phase__nba(vlSelf)) {
            __VnbaContinue = 1U;
        }
    }
}

#ifdef VL_DEBUG
void Vtop___024root___eval_debug_assertions(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_debug_assertions\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if (VL_UNLIKELY(((vlSelfRef.clk & 0xfeU)))) {
        Verilated::overWidthError("clk");}
    if (VL_UNLIKELY(((vlSelfRef.rst_n & 0xfeU)))) {
        Verilated::overWidthError("rst_n");}
    if (VL_UNLIKELY(((vlSelfRef.enable_i & 0xfeU)))) {
        Verilated::overWidthError("enable_i");}
    if (VL_UNLIKELY(((vlSelfRef.trigger_i & 0xfeU)))) {
        Verilated::overWidthError("trigger_i");}
    if (VL_UNLIKELY(((vlSelfRef.clear_i & 0xfeU)))) {
        Verilated::overWidthError("clear_i");}
    if (VL_UNLIKELY(((vlSelfRef.data_valid_i & 0xfeU)))) {
        Verilated::overWidthError("data_valid_i");}
    if (VL_UNLIKELY(((vlSelfRef.action_i & 0xf0U)))) {
        Verilated::overWidthError("action_i");}
    if (VL_UNLIKELY(((vlSelfRef.ckl_violation_rising_i 
                      & 0xfeU)))) {
        Verilated::overWidthError("ckl_violation_rising_i");}
    if (VL_UNLIKELY(((vlSelfRef.ckl_violation_slow_i 
                      & 0xfeU)))) {
        Verilated::overWidthError("ckl_violation_slow_i");}
    if (VL_UNLIKELY(((vlSelfRef.ckl_violation_sat_i 
                      & 0xfeU)))) {
        Verilated::overWidthError("ckl_violation_sat_i");}
    if (VL_UNLIKELY(((vlSelfRef.safe_state_i & 0xfeU)))) {
        Verilated::overWidthError("safe_state_i");}
    if (VL_UNLIKELY(((vlSelfRef.trend_improving_i & 0xfeU)))) {
        Verilated::overWidthError("trend_improving_i");}
    if (VL_UNLIKELY(((vlSelfRef.trend_worsening_i & 0xfeU)))) {
        Verilated::overWidthError("trend_worsening_i");}
    if (VL_UNLIKELY(((vlSelfRef.m_axis_tready & 0xfeU)))) {
        Verilated::overWidthError("m_axis_tready");}
}
#endif  // VL_DEBUG
