// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "Vtop__pch.h"
#include "Vtop___024root.h"

VL_ATTR_COLD void Vtop___024root___eval_static(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_static\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.__Vtrigprevexpr___TOP__clk_ctrl__0 = vlSelfRef.clk_ctrl;
    vlSelfRef.__Vtrigprevexpr___TOP__rst_n_ctrl__0 
        = vlSelfRef.rst_n_ctrl;
}

VL_ATTR_COLD void Vtop___024root___eval_initial__TOP(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_initial(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_initial\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vtop___024root___eval_initial__TOP(vlSelf);
}

VL_ATTR_COLD void Vtop___024root___eval_initial__TOP(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_initial__TOP\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.m1_ctrl_telemetry__DOT__fw_version_o = 0x10000U;
    vlSelfRef.m1_ctrl_telemetry__DOT__capability_flags_o = 0x40003fU;
}

VL_ATTR_COLD void Vtop___024root___eval_final(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_final\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__stl(Vtop___024root* vlSelf);
#endif  // VL_DEBUG
VL_ATTR_COLD bool Vtop___024root___eval_phase__stl(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_settle(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_settle\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    IData/*31:0*/ __VstlIterCount;
    CData/*0:0*/ __VstlContinue;
    // Body
    __VstlIterCount = 0U;
    vlSelfRef.__VstlFirstIteration = 1U;
    __VstlContinue = 1U;
    while (__VstlContinue) {
        if (VL_UNLIKELY(((0x64U < __VstlIterCount)))) {
#ifdef VL_DEBUG
            Vtop___024root___dump_triggers__stl(vlSelf);
#endif
            VL_FATAL_MT("../rtl/../../module1_firmware/rtl/m1_ctrl_telemetry.sv", 1, "", "Settle region did not converge.");
        }
        __VstlIterCount = ((IData)(1U) + __VstlIterCount);
        __VstlContinue = 0U;
        if (Vtop___024root___eval_phase__stl(vlSelf)) {
            __VstlContinue = 1U;
        }
        vlSelfRef.__VstlFirstIteration = 0U;
    }
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__stl(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__stl\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VstlTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VstlTriggered.word(0U))) {
        VL_DBG_MSGF("         'stl' region trigger index 0 is active: Internal 'stl' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

void Vtop___024root___ico_sequent__TOP__0(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop___024root___eval_stl(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_stl\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1ULL & vlSelfRef.__VstlTriggered.word(0U))) {
        Vtop___024root___ico_sequent__TOP__0(vlSelf);
    }
}

VL_ATTR_COLD void Vtop___024root___eval_triggers__stl(Vtop___024root* vlSelf);

VL_ATTR_COLD bool Vtop___024root___eval_phase__stl(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__stl\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Init
    CData/*0:0*/ __VstlExecute;
    // Body
    Vtop___024root___eval_triggers__stl(vlSelf);
    __VstlExecute = vlSelfRef.__VstlTriggered.any();
    if (__VstlExecute) {
        Vtop___024root___eval_stl(vlSelf);
    }
    return (__VstlExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__ico(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__ico\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VicoTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VicoTriggered.word(0U))) {
        VL_DBG_MSGF("         'ico' region trigger index 0 is active: Internal 'ico' trigger - first iteration\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__act\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VactTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 0 is active: @(posedge clk_ctrl)\n");
    }
    if ((2ULL & vlSelfRef.__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 1 is active: @(negedge rst_n_ctrl)\n");
    }
}
#endif  // VL_DEBUG

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___dump_triggers__nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((1U & (~ vlSelfRef.__VnbaTriggered.any()))) {
        VL_DBG_MSGF("         No triggers active\n");
    }
    if ((1ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 0 is active: @(posedge clk_ctrl)\n");
    }
    if ((2ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 1 is active: @(negedge rst_n_ctrl)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtop___024root___ctor_var_reset(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___ctor_var_reset\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->name());
    vlSelf->clk_ctrl = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1529723742980183922ull);
    vlSelf->rst_n_ctrl = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8098726696077725762ull);
    vlSelf->cfg_wr_en_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10822067611099188905ull);
    vlSelf->cfg_rd_en_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 458125123332981287ull);
    vlSelf->cfg_addr_i = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 10108581663128876698ull);
    vlSelf->cfg_wdata_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17667327468064638099ull);
    vlSelf->cfg_rdata_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 5883815775620493519ull);
    vlSelf->enable_syndrome_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 59556198956159556ull);
    vlSelf->decoder_mode_o = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 3414791235283571044ull);
    vlSelf->lut_policy_meta_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7470263903901205700ull);
    vlSelf->ml_policy_meta_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16999887239570614835ull);
    vlSelf->uf_policy_meta_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14615131999414276597ull);
    vlSelf->lut_cfg_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6495675774708661861ull);
    vlSelf->lut_cfg_addr_o = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 16415368611619030598ull);
    vlSelf->lut_cfg_syndrome_o = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 9525331939367225786ull);
    vlSelf->lut_cfg_correction_o = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 18444300379008744035ull);
    vlSelf->lut_cfg_confidence_o = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 4838804427337429073ull);
    vlSelf->uf_edge_cfg_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13648659037403033805ull);
    vlSelf->uf_edge_cfg_is_edge_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3953992287986272582ull);
    vlSelf->uf_edge_cfg_addr_o = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 15136202025652489202ull);
    vlSelf->uf_edge_cfg_wdata_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10726924236104763757ull);
    vlSelf->uf_max_passes_o = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 14381395745685343587ull);
    vlSelf->module_start_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3462709111746502827ull);
    vlSelf->module_stop_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17924829766283468395ull);
    vlSelf->module_pause_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6602620564639201959ull);
    vlSelf->module_resume_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7711932567909775669ull);
    vlSelf->ml_weight_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1618265603932755416ull);
    vlSelf->ml_weight_addr_o = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 18384119040167125945ull);
    vlSelf->ml_weight_wdata_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4024575592209104945ull);
    vlSelf->ml_policy_swap_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 4498706724890071789ull);
    vlSelf->map_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8230303788237665258ull);
    vlSelf->map_addr_o = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 508436139122276219ull);
    vlSelf->map_phys_o = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 12016718900691213268ull);
    vlSelf->map_enable_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15859858089326888705ull);
    vlSelf->fw_version_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 421325494206365818ull);
    vlSelf->heartbeat_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11781616223642456693ull);
    vlSelf->uptime_cycles_o = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 4460722767729772793ull);
    vlSelf->capability_flags_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10506729451015812644ull);
    vlSelf->module_status_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 11306350015794238915ull);
    vlSelf->m1_ctrl_telemetry__DOT__clk_ctrl = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16561837643955192743ull);
    vlSelf->m1_ctrl_telemetry__DOT__rst_n_ctrl = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18219714775088731918ull);
    vlSelf->m1_ctrl_telemetry__DOT__cfg_wr_en_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9087534166322665315ull);
    vlSelf->m1_ctrl_telemetry__DOT__cfg_rd_en_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14313620060116975435ull);
    vlSelf->m1_ctrl_telemetry__DOT__cfg_addr_i = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 759504434947727361ull);
    vlSelf->m1_ctrl_telemetry__DOT__cfg_wdata_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 566746355777459826ull);
    vlSelf->m1_ctrl_telemetry__DOT__cfg_rdata_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14256611703579822904ull);
    vlSelf->m1_ctrl_telemetry__DOT__enable_syndrome_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1474218918963506711ull);
    vlSelf->m1_ctrl_telemetry__DOT__decoder_mode_o = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 17491274392759593737ull);
    vlSelf->m1_ctrl_telemetry__DOT__lut_policy_meta_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17340974795102314126ull);
    vlSelf->m1_ctrl_telemetry__DOT__ml_policy_meta_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3685436731694038088ull);
    vlSelf->m1_ctrl_telemetry__DOT__uf_policy_meta_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 5663819653168407926ull);
    vlSelf->m1_ctrl_telemetry__DOT__lut_cfg_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2722661053560896228ull);
    vlSelf->m1_ctrl_telemetry__DOT__lut_cfg_addr_o = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 2673871611948360763ull);
    vlSelf->m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 1167066553545177776ull);
    vlSelf->m1_ctrl_telemetry__DOT__lut_cfg_correction_o = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 4184172951339469766ull);
    vlSelf->m1_ctrl_telemetry__DOT__lut_cfg_confidence_o = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 5476085581131216621ull);
    vlSelf->m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3206382378276379000ull);
    vlSelf->m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2526817380824619509ull);
    vlSelf->m1_ctrl_telemetry__DOT__uf_edge_cfg_addr_o = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 11874562659282574382ull);
    vlSelf->m1_ctrl_telemetry__DOT__uf_edge_cfg_wdata_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 14468020927079493589ull);
    vlSelf->m1_ctrl_telemetry__DOT__uf_max_passes_o = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 15156542488704563724ull);
    vlSelf->m1_ctrl_telemetry__DOT__module_start_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 919857327830537429ull);
    vlSelf->m1_ctrl_telemetry__DOT__module_stop_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2859997710309117608ull);
    vlSelf->m1_ctrl_telemetry__DOT__module_pause_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8630112889383492915ull);
    vlSelf->m1_ctrl_telemetry__DOT__module_resume_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 238984647557722436ull);
    vlSelf->m1_ctrl_telemetry__DOT__ml_weight_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18202192067682431689ull);
    vlSelf->m1_ctrl_telemetry__DOT__ml_weight_addr_o = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 17084696899157968429ull);
    vlSelf->m1_ctrl_telemetry__DOT__ml_weight_wdata_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 769082514826081555ull);
    vlSelf->m1_ctrl_telemetry__DOT__ml_policy_swap_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10759300050878991192ull);
    vlSelf->m1_ctrl_telemetry__DOT__map_we_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8571543653184617867ull);
    vlSelf->m1_ctrl_telemetry__DOT__map_addr_o = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 10764206676777155530ull);
    vlSelf->m1_ctrl_telemetry__DOT__map_phys_o = VL_SCOPED_RAND_RESET_I(6, __VscopeHash, 16626567391978652248ull);
    vlSelf->m1_ctrl_telemetry__DOT__map_enable_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9552846071991867282ull);
    vlSelf->m1_ctrl_telemetry__DOT__fw_version_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3371831955700112911ull);
    vlSelf->m1_ctrl_telemetry__DOT__heartbeat_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 10029999328402013864ull);
    vlSelf->m1_ctrl_telemetry__DOT__uptime_cycles_o = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 2392454552310600364ull);
    vlSelf->m1_ctrl_telemetry__DOT__capability_flags_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 8990235217956394511ull);
    vlSelf->m1_ctrl_telemetry__DOT__module_status_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17603823458958205155ull);
    for (int __Vi0 = 0; __Vi0 < 32; ++__Vi0) {
        vlSelf->m1_ctrl_telemetry__DOT__regs[__Vi0] = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 8013938267353998009ull);
    }
    vlSelf->m1_ctrl_telemetry__DOT__addr_idx = VL_SCOPED_RAND_RESET_I(5, __VscopeHash, 9772390766518820170ull);
    vlSelf->m1_ctrl_telemetry__DOT__heartbeat_reg = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 13979959531528649091ull);
    vlSelf->m1_ctrl_telemetry__DOT__uptime_reg = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 4937621635606893066ull);
    vlSelf->m1_ctrl_telemetry__DOT__module_status_reg = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 7927183233161294968ull);
    vlSelf->m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 17938305659084198866ull);
    vlSelf->__Vtrigprevexpr___TOP__clk_ctrl__0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16499203054029763826ull);
    vlSelf->__Vtrigprevexpr___TOP__rst_n_ctrl__0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15569979575113773600ull);
}
