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
    vlSelfRef.m1_ctrl_telemetry__DOT__clk_ctrl = vlSelfRef.clk_ctrl;
    vlSelfRef.m1_ctrl_telemetry__DOT__rst_n_ctrl = vlSelfRef.rst_n_ctrl;
    vlSelfRef.m1_ctrl_telemetry__DOT__cfg_wr_en_i = vlSelfRef.cfg_wr_en_i;
    vlSelfRef.m1_ctrl_telemetry__DOT__cfg_rd_en_i = vlSelfRef.cfg_rd_en_i;
    vlSelfRef.m1_ctrl_telemetry__DOT__cfg_addr_i = vlSelfRef.cfg_addr_i;
    vlSelfRef.m1_ctrl_telemetry__DOT__cfg_wdata_i = vlSelfRef.cfg_wdata_i;
    vlSelfRef.m1_ctrl_telemetry__DOT__addr_idx = (0x1fU 
                                                  & ((IData)(vlSelfRef.cfg_addr_i) 
                                                     >> 2U));
    vlSelfRef.cfg_rdata_o = vlSelfRef.m1_ctrl_telemetry__DOT__cfg_rdata_o;
    vlSelfRef.enable_syndrome_o = vlSelfRef.m1_ctrl_telemetry__DOT__enable_syndrome_o;
    vlSelfRef.decoder_mode_o = vlSelfRef.m1_ctrl_telemetry__DOT__decoder_mode_o;
    vlSelfRef.lut_policy_meta_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_policy_meta_o;
    vlSelfRef.ml_policy_meta_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_meta_o;
    vlSelfRef.uf_policy_meta_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_policy_meta_o;
    vlSelfRef.lut_cfg_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_we_o;
    vlSelfRef.lut_cfg_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_addr_o;
    vlSelfRef.lut_cfg_syndrome_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o;
    vlSelfRef.lut_cfg_correction_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_correction_o;
    vlSelfRef.lut_cfg_confidence_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_confidence_o;
    vlSelfRef.uf_edge_cfg_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o;
    vlSelfRef.uf_edge_cfg_is_edge_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o;
    vlSelfRef.uf_edge_cfg_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_addr_o;
    vlSelfRef.uf_edge_cfg_wdata_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_wdata_o;
    vlSelfRef.uf_max_passes_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_max_passes_o;
    vlSelfRef.module_start_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_start_o;
    vlSelfRef.module_stop_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_stop_o;
    vlSelfRef.module_pause_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_pause_o;
    vlSelfRef.module_resume_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_resume_o;
    vlSelfRef.ml_weight_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_we_o;
    vlSelfRef.ml_weight_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_addr_o;
    vlSelfRef.ml_weight_wdata_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_wdata_o;
    vlSelfRef.ml_policy_swap_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_swap_o;
    vlSelfRef.map_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_we_o;
    vlSelfRef.map_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_addr_o;
    vlSelfRef.map_phys_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_phys_o;
    vlSelfRef.map_enable_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_enable_o;
    vlSelfRef.fw_version_o = vlSelfRef.m1_ctrl_telemetry__DOT__fw_version_o;
    vlSelfRef.heartbeat_o = vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg;
    vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_o = vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg;
    vlSelfRef.uptime_cycles_o = vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg;
    vlSelfRef.m1_ctrl_telemetry__DOT__uptime_cycles_o 
        = vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg;
    vlSelfRef.capability_flags_o = vlSelfRef.m1_ctrl_telemetry__DOT__capability_flags_o;
    vlSelfRef.module_status_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg;
    vlSelfRef.m1_ctrl_telemetry__DOT__module_status_o 
        = vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg;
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

void Vtop___024root___eval_nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((3ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        Vtop___024root___nba_sequent__TOP__0(vlSelf);
    }
}

VL_INLINE_OPT void Vtop___024root___nba_sequent__TOP__0(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__0\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    IData/*31:0*/ __Vdly__m1_ctrl_telemetry__DOT__heartbeat_reg;
    __Vdly__m1_ctrl_telemetry__DOT__heartbeat_reg = 0;
    QData/*63:0*/ __Vdly__m1_ctrl_telemetry__DOT__uptime_reg;
    __Vdly__m1_ctrl_telemetry__DOT__uptime_reg = 0;
    IData/*31:0*/ __VdlyVal__m1_ctrl_telemetry__DOT__regs__v0;
    __VdlyVal__m1_ctrl_telemetry__DOT__regs__v0 = 0;
    CData/*4:0*/ __VdlyDim0__m1_ctrl_telemetry__DOT__regs__v0;
    __VdlyDim0__m1_ctrl_telemetry__DOT__regs__v0 = 0;
    CData/*0:0*/ __VdlySet__m1_ctrl_telemetry__DOT__regs__v0;
    __VdlySet__m1_ctrl_telemetry__DOT__regs__v0 = 0;
    CData/*0:0*/ __VdlySet__m1_ctrl_telemetry__DOT__regs__v1;
    __VdlySet__m1_ctrl_telemetry__DOT__regs__v1 = 0;
    // Body
    __Vdly__m1_ctrl_telemetry__DOT__heartbeat_reg = vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg;
    __Vdly__m1_ctrl_telemetry__DOT__uptime_reg = vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg;
    __VdlySet__m1_ctrl_telemetry__DOT__regs__v0 = 0U;
    __VdlySet__m1_ctrl_telemetry__DOT__regs__v1 = 0U;
    if ((1U & (~ (IData)(vlSelfRef.rst_n_ctrl)))) {
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 1U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 2U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 3U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 4U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 5U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 6U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 7U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 8U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 9U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0xaU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0xbU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0xcU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0xdU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0xeU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0xfU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x10U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x11U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x12U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x13U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x14U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x15U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x16U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x17U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x18U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x19U;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x1aU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x1bU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x1cU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x1dU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x1eU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x1fU;
        vlSelfRef.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = 0x20U;
    }
    if (vlSelfRef.rst_n_ctrl) {
        __Vdly__m1_ctrl_telemetry__DOT__heartbeat_reg 
            = ((IData)(1U) + vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg);
        __Vdly__m1_ctrl_telemetry__DOT__uptime_reg 
            = (1ULL + vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg);
        vlSelfRef.m1_ctrl_telemetry__DOT__decoder_mode_o 
            = (3U & (vlSelfRef.m1_ctrl_telemetry__DOT__regs
                     [0U] >> 1U));
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_policy_meta_o 
            = vlSelfRef.m1_ctrl_telemetry__DOT__regs
            [6U];
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_meta_o 
            = vlSelfRef.m1_ctrl_telemetry__DOT__regs
            [7U];
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_policy_meta_o 
            = vlSelfRef.m1_ctrl_telemetry__DOT__regs
            [8U];
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_we_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_we_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_swap_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_start_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_stop_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_pause_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_resume_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__map_we_o = 0U;
        if (vlSelfRef.cfg_wr_en_i) {
            __VdlyVal__m1_ctrl_telemetry__DOT__regs__v0 
                = vlSelfRef.cfg_wdata_i;
            __VdlyDim0__m1_ctrl_telemetry__DOT__regs__v0 
                = vlSelfRef.m1_ctrl_telemetry__DOT__addr_idx;
            __VdlySet__m1_ctrl_telemetry__DOT__regs__v0 = 1U;
            if ((0x8000U & (IData)(vlSelfRef.cfg_addr_i))) {
                if ((1U & (~ ((IData)(vlSelfRef.cfg_addr_i) 
                              >> 0xeU)))) {
                    vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_addr_o 
                        = vlSelfRef.cfg_addr_i;
                    vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o = 1U;
                    vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o = 1U;
                    vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_wdata_o 
                        = vlSelfRef.cfg_wdata_i;
                }
                if ((0x4000U & (IData)(vlSelfRef.cfg_addr_i))) {
                    vlSelfRef.m1_ctrl_telemetry__DOT__uf_max_passes_o 
                        = (0xffU & vlSelfRef.cfg_wdata_i);
                }
            }
            if ((3U == (IData)(vlSelfRef.m1_ctrl_telemetry__DOT__addr_idx))) {
                vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_we_o = 1U;
                vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_addr_o 
                    = (0xffU & (vlSelfRef.cfg_wdata_i 
                                >> 8U));
                vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_wdata_o 
                    = vlSelfRef.cfg_wdata_i;
            }
            if ((1U & (~ ((IData)(vlSelfRef.cfg_addr_i) 
                          >> 0xfU)))) {
                if ((0x2000U & (IData)(vlSelfRef.cfg_addr_i))) {
                    if ((0x10U & (IData)(vlSelfRef.cfg_addr_i))) {
                        if ((1U & (~ ((IData)(vlSelfRef.cfg_addr_i) 
                                      >> 3U)))) {
                            if ((4U & (IData)(vlSelfRef.cfg_addr_i))) {
                                vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_we_o = 1U;
                            }
                            if ((1U & (~ ((IData)(vlSelfRef.cfg_addr_i) 
                                          >> 2U)))) {
                                vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_confidence_o 
                                    = (0xffffU & vlSelfRef.cfg_wdata_i);
                            }
                        }
                    }
                    vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_addr_o 
                        = (0x1fU & ((IData)(vlSelfRef.cfg_addr_i) 
                                    >> 5U));
                    if ((1U & (~ ((IData)(vlSelfRef.cfg_addr_i) 
                                  >> 4U)))) {
                        if ((1U & (~ ((IData)(vlSelfRef.cfg_addr_i) 
                                      >> 3U)))) {
                            vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o 
                                = ((4U & (IData)(vlSelfRef.cfg_addr_i))
                                    ? ((0xffffffffULL 
                                        & vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o) 
                                       | ((QData)((IData)(vlSelfRef.cfg_wdata_i)) 
                                          << 0x20U))
                                    : ((0xffffffff00000000ULL 
                                        & vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o) 
                                       | (IData)((IData)(vlSelfRef.cfg_wdata_i))));
                        }
                        if ((8U & (IData)(vlSelfRef.cfg_addr_i))) {
                            vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_correction_o 
                                = ((4U & (IData)(vlSelfRef.cfg_addr_i))
                                    ? ((0xffffffffULL 
                                        & vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_correction_o) 
                                       | ((QData)((IData)(vlSelfRef.cfg_wdata_i)) 
                                          << 0x20U))
                                    : ((0xffffffff00000000ULL 
                                        & vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_correction_o) 
                                       | (IData)((IData)(vlSelfRef.cfg_wdata_i))));
                        }
                    }
                }
                if ((1U & (~ ((IData)(vlSelfRef.cfg_addr_i) 
                              >> 0xdU)))) {
                    if ((0x1000U & (IData)(vlSelfRef.cfg_addr_i))) {
                        vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_we_o = 1U;
                        vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_addr_o 
                            = (0xffU & ((IData)(vlSelfRef.cfg_addr_i) 
                                        >> 4U));
                        vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_wdata_o 
                            = vlSelfRef.cfg_wdata_i;
                    }
                }
            }
            if ((5U == (IData)(vlSelfRef.m1_ctrl_telemetry__DOT__addr_idx))) {
                vlSelfRef.m1_ctrl_telemetry__DOT__map_enable_o 
                    = (1U & vlSelfRef.cfg_wdata_i);
                if ((0x100U & vlSelfRef.cfg_wdata_i)) {
                    vlSelfRef.m1_ctrl_telemetry__DOT__map_addr_o 
                        = (0x3fU & (vlSelfRef.cfg_wdata_i 
                                    >> 0xaU));
                    vlSelfRef.m1_ctrl_telemetry__DOT__map_phys_o 
                        = (0x3fU & (vlSelfRef.cfg_wdata_i 
                                    >> 0x12U));
                    vlSelfRef.m1_ctrl_telemetry__DOT__map_we_o = 1U;
                }
            }
            if ((4U == (IData)(vlSelfRef.m1_ctrl_telemetry__DOT__addr_idx))) {
                vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_swap_o 
                    = (1U & vlSelfRef.cfg_wdata_i);
            }
            if ((1U == (IData)(vlSelfRef.m1_ctrl_telemetry__DOT__addr_idx))) {
                vlSelfRef.m1_ctrl_telemetry__DOT__module_start_o 
                    = (1U & vlSelfRef.cfg_wdata_i);
                vlSelfRef.m1_ctrl_telemetry__DOT__module_stop_o 
                    = (1U & (vlSelfRef.cfg_wdata_i 
                             >> 1U));
                vlSelfRef.m1_ctrl_telemetry__DOT__module_pause_o 
                    = (1U & (vlSelfRef.cfg_wdata_i 
                             >> 2U));
                vlSelfRef.m1_ctrl_telemetry__DOT__module_resume_o 
                    = (1U & (vlSelfRef.cfg_wdata_i 
                             >> 3U));
            }
        }
        if (vlSelfRef.cfg_rd_en_i) {
            vlSelfRef.m1_ctrl_telemetry__DOT__cfg_rdata_o 
                = ((0x80U == (IData)(vlSelfRef.cfg_addr_i))
                    ? 0x10000U : ((0x84U == (IData)(vlSelfRef.cfg_addr_i))
                                   ? vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg
                                   : ((0x88U == (IData)(vlSelfRef.cfg_addr_i))
                                       ? (IData)((vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg 
                                                  >> 0x20U))
                                       : ((0x8cU == (IData)(vlSelfRef.cfg_addr_i))
                                           ? (IData)(vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg)
                                           : ((0x90U 
                                               == (IData)(vlSelfRef.cfg_addr_i))
                                               ? 0x40003fU
                                               : ((0x94U 
                                                   == (IData)(vlSelfRef.cfg_addr_i))
                                                   ? vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg
                                                   : 
                                                  vlSelfRef.m1_ctrl_telemetry__DOT__regs
                                                  [vlSelfRef.m1_ctrl_telemetry__DOT__addr_idx]))))));
        }
        vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg 
            = ((0xfffffff8U & vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg) 
               | (7U & vlSelfRef.m1_ctrl_telemetry__DOT__regs
                  [0U]));
        vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg 
            = ((0xffffffefU & vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg) 
               | ((0U != vlSelfRef.m1_ctrl_telemetry__DOT__regs
                   [1U]) << 4U));
        vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg 
            = ((0xfffffeffU & vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg) 
               | (0x100U & (vlSelfRef.m1_ctrl_telemetry__DOT__regs
                            [5U] << 8U)));
    } else {
        __Vdly__m1_ctrl_telemetry__DOT__heartbeat_reg = 0U;
        __Vdly__m1_ctrl_telemetry__DOT__uptime_reg = 0ULL;
        __VdlySet__m1_ctrl_telemetry__DOT__regs__v1 = 1U;
        vlSelfRef.m1_ctrl_telemetry__DOT__decoder_mode_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_policy_meta_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_meta_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_policy_meta_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_addr_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_we_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_addr_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_we_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_wdata_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o = 0ULL;
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_correction_o = 0ULL;
        vlSelfRef.m1_ctrl_telemetry__DOT__uf_max_passes_o = 1U;
        vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_confidence_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__map_enable_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_swap_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__map_addr_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__map_phys_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_start_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_stop_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_pause_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_resume_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__map_we_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_addr_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_wdata_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__cfg_rdata_o = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg = 0U;
    }
    vlSelfRef.m1_ctrl_telemetry__DOT__enable_syndrome_o 
        = ((IData)(vlSelfRef.rst_n_ctrl) && (1U & vlSelfRef.m1_ctrl_telemetry__DOT__regs
                                             [0U]));
    vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg 
        = __Vdly__m1_ctrl_telemetry__DOT__heartbeat_reg;
    vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg = __Vdly__m1_ctrl_telemetry__DOT__uptime_reg;
    vlSelfRef.enable_syndrome_o = vlSelfRef.m1_ctrl_telemetry__DOT__enable_syndrome_o;
    vlSelfRef.decoder_mode_o = vlSelfRef.m1_ctrl_telemetry__DOT__decoder_mode_o;
    vlSelfRef.lut_policy_meta_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_policy_meta_o;
    vlSelfRef.ml_policy_meta_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_meta_o;
    vlSelfRef.uf_policy_meta_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_policy_meta_o;
    vlSelfRef.uf_edge_cfg_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_addr_o;
    vlSelfRef.uf_edge_cfg_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o;
    vlSelfRef.lut_cfg_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_we_o;
    vlSelfRef.uf_edge_cfg_is_edge_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o;
    vlSelfRef.lut_cfg_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_addr_o;
    vlSelfRef.ml_weight_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_we_o;
    vlSelfRef.uf_edge_cfg_wdata_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_edge_cfg_wdata_o;
    vlSelfRef.lut_cfg_syndrome_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o;
    vlSelfRef.lut_cfg_correction_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_correction_o;
    vlSelfRef.uf_max_passes_o = vlSelfRef.m1_ctrl_telemetry__DOT__uf_max_passes_o;
    vlSelfRef.lut_cfg_confidence_o = vlSelfRef.m1_ctrl_telemetry__DOT__lut_cfg_confidence_o;
    vlSelfRef.map_enable_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_enable_o;
    vlSelfRef.ml_policy_swap_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_policy_swap_o;
    vlSelfRef.map_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_addr_o;
    vlSelfRef.map_phys_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_phys_o;
    vlSelfRef.module_start_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_start_o;
    vlSelfRef.module_stop_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_stop_o;
    vlSelfRef.module_pause_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_pause_o;
    vlSelfRef.module_resume_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_resume_o;
    vlSelfRef.map_we_o = vlSelfRef.m1_ctrl_telemetry__DOT__map_we_o;
    vlSelfRef.ml_weight_addr_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_addr_o;
    vlSelfRef.ml_weight_wdata_o = vlSelfRef.m1_ctrl_telemetry__DOT__ml_weight_wdata_o;
    vlSelfRef.cfg_rdata_o = vlSelfRef.m1_ctrl_telemetry__DOT__cfg_rdata_o;
    vlSelfRef.heartbeat_o = vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg;
    vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_o = vlSelfRef.m1_ctrl_telemetry__DOT__heartbeat_reg;
    vlSelfRef.uptime_cycles_o = vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg;
    vlSelfRef.m1_ctrl_telemetry__DOT__uptime_cycles_o 
        = vlSelfRef.m1_ctrl_telemetry__DOT__uptime_reg;
    if (__VdlySet__m1_ctrl_telemetry__DOT__regs__v0) {
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[__VdlyDim0__m1_ctrl_telemetry__DOT__regs__v0] 
            = __VdlyVal__m1_ctrl_telemetry__DOT__regs__v0;
    }
    if (__VdlySet__m1_ctrl_telemetry__DOT__regs__v1) {
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[1U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[2U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[3U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[4U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[5U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[6U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[7U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[8U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[9U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0xaU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0xbU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0xcU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0xdU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0xeU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0xfU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x10U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x11U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x12U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x13U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x14U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x15U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x16U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x17U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x18U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x19U] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x1aU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x1bU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x1cU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x1dU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x1eU] = 0U;
        vlSelfRef.m1_ctrl_telemetry__DOT__regs[0x1fU] = 0U;
    }
    vlSelfRef.module_status_o = vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg;
    vlSelfRef.m1_ctrl_telemetry__DOT__module_status_o 
        = vlSelfRef.m1_ctrl_telemetry__DOT__module_status_reg;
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
            VL_FATAL_MT("../rtl/../../module1_firmware/rtl/m1_ctrl_telemetry.sv", 1, "", "Input combinational region did not converge.");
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
            VL_FATAL_MT("../rtl/../../module1_firmware/rtl/m1_ctrl_telemetry.sv", 1, "", "NBA region did not converge.");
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
                VL_FATAL_MT("../rtl/../../module1_firmware/rtl/m1_ctrl_telemetry.sv", 1, "", "Active region did not converge.");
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
    if (VL_UNLIKELY(((vlSelfRef.clk_ctrl & 0xfeU)))) {
        Verilated::overWidthError("clk_ctrl");}
    if (VL_UNLIKELY(((vlSelfRef.rst_n_ctrl & 0xfeU)))) {
        Verilated::overWidthError("rst_n_ctrl");}
    if (VL_UNLIKELY(((vlSelfRef.cfg_wr_en_i & 0xfeU)))) {
        Verilated::overWidthError("cfg_wr_en_i");}
    if (VL_UNLIKELY(((vlSelfRef.cfg_rd_en_i & 0xfeU)))) {
        Verilated::overWidthError("cfg_rd_en_i");}
}
#endif  // VL_DEBUG
