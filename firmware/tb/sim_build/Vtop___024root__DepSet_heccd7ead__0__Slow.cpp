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
    vlSelfRef.__Vtrigprevexpr___TOP__clk__0 = vlSelfRef.clk;
    vlSelfRef.__Vtrigprevexpr___TOP__rst_n__0 = vlSelfRef.rst_n;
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
    vlSelfRef.telemetry_streamer__DOT__m_axis_tkeep = 0xffU;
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
            VL_FATAL_MT("../rtl/../rtl/telemetry_streamer.sv", 21, "", "Settle region did not converge.");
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
        VL_DBG_MSGF("         'act' region trigger index 0 is active: @(posedge clk)\n");
    }
    if ((2ULL & vlSelfRef.__VactTriggered.word(0U))) {
        VL_DBG_MSGF("         'act' region trigger index 1 is active: @(negedge rst_n)\n");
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
        VL_DBG_MSGF("         'nba' region trigger index 0 is active: @(posedge clk)\n");
    }
    if ((2ULL & vlSelfRef.__VnbaTriggered.word(0U))) {
        VL_DBG_MSGF("         'nba' region trigger index 1 is active: @(negedge rst_n)\n");
    }
}
#endif  // VL_DEBUG

VL_ATTR_COLD void Vtop___024root___ctor_var_reset(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___ctor_var_reset\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    const uint64_t __VscopeHash = VL_MURMUR64_HASH(vlSelf->name());
    vlSelf->clk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16707436170211756652ull);
    vlSelf->rst_n = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1638864771569018232ull);
    vlSelf->enable_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 8806458648673187119ull);
    vlSelf->sample_period_i = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 6864462456957787814ull);
    vlSelf->trigger_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 1006263455114290630ull);
    vlSelf->clear_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10938798824802689879ull);
    vlSelf->data_valid_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15173712922932373219ull);
    vlSelf->v_total_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4091225901614988013ull);
    vlSelf->defect_count_i = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 6749853860184455682ull);
    vlSelf->action_i = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 13225348531519977782ull);
    vlSelf->gamma_effective_i = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 4630634558779878705ull);
    vlSelf->ckl_violation_rising_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15292542740052979893ull);
    vlSelf->ckl_violation_slow_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 2127373724268544384ull);
    vlSelf->ckl_violation_sat_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12904272773100205954ull);
    vlSelf->safe_state_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5156243465520626037ull);
    vlSelf->trend_improving_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 923869804269556978ull);
    vlSelf->trend_worsening_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 17196736916160806770ull);
    vlSelf->custom_field0_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 12031195490748913042ull);
    vlSelf->custom_field1_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 6167620777063641551ull);
    vlSelf->m_axis_tvalid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 11050073027672567459ull);
    vlSelf->m_axis_tready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5619517951140101778ull);
    vlSelf->m_axis_tdata = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 8796747702141925029ull);
    vlSelf->m_axis_tlast = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 3666489172703407315ull);
    vlSelf->m_axis_tkeep = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3915191572914464546ull);
    vlSelf->fifo_level_o = VL_SCOPED_RAND_RESET_I(9, __VscopeHash, 8135397573687224042ull);
    vlSelf->fifo_full_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14345466071129771759ull);
    vlSelf->fifo_empty_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14741498820574787075ull);
    vlSelf->sample_count_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1071674990839507796ull);
    vlSelf->dropped_count_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 2828380817354175574ull);
    vlSelf->telemetry_streamer__DOT__clk = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9223778001797693423ull);
    vlSelf->telemetry_streamer__DOT__rst_n = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12080232870625230120ull);
    vlSelf->telemetry_streamer__DOT__enable_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15454409641080324015ull);
    vlSelf->telemetry_streamer__DOT__sample_period_i = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 5228713981008688821ull);
    vlSelf->telemetry_streamer__DOT__trigger_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 6464268034873849904ull);
    vlSelf->telemetry_streamer__DOT__clear_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7530005174928002536ull);
    vlSelf->telemetry_streamer__DOT__data_valid_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18319789534047742214ull);
    vlSelf->telemetry_streamer__DOT__v_total_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3934888692017977773ull);
    vlSelf->telemetry_streamer__DOT__defect_count_i = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 13602803133939078013ull);
    vlSelf->telemetry_streamer__DOT__action_i = VL_SCOPED_RAND_RESET_I(4, __VscopeHash, 1497747759233739121ull);
    vlSelf->telemetry_streamer__DOT__gamma_effective_i = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 13677671630710686314ull);
    vlSelf->telemetry_streamer__DOT__ckl_violation_rising_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13134860538398781536ull);
    vlSelf->telemetry_streamer__DOT__ckl_violation_slow_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 12222067913000621152ull);
    vlSelf->telemetry_streamer__DOT__ckl_violation_sat_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 5784338273918641916ull);
    vlSelf->telemetry_streamer__DOT__safe_state_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 7892278565923793929ull);
    vlSelf->telemetry_streamer__DOT__trend_improving_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 15918879421275687766ull);
    vlSelf->telemetry_streamer__DOT__trend_worsening_i = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14469395469880609637ull);
    vlSelf->telemetry_streamer__DOT__custom_field0_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 9318300339861608659ull);
    vlSelf->telemetry_streamer__DOT__custom_field1_i = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 15905044902348372294ull);
    vlSelf->telemetry_streamer__DOT__m_axis_tvalid = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 10557594657951044631ull);
    vlSelf->telemetry_streamer__DOT__m_axis_tready = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16957104784080679228ull);
    vlSelf->telemetry_streamer__DOT__m_axis_tdata = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 10206668393373647076ull);
    vlSelf->telemetry_streamer__DOT__m_axis_tlast = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 18203390183123946559ull);
    vlSelf->telemetry_streamer__DOT__m_axis_tkeep = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 3729009973934318363ull);
    vlSelf->telemetry_streamer__DOT__fifo_level_o = VL_SCOPED_RAND_RESET_I(9, __VscopeHash, 2693148310719578380ull);
    vlSelf->telemetry_streamer__DOT__fifo_full_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9932946786577240582ull);
    vlSelf->telemetry_streamer__DOT__fifo_empty_o = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16334362148969552016ull);
    vlSelf->telemetry_streamer__DOT__sample_count_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 4560494505109227696ull);
    vlSelf->telemetry_streamer__DOT__dropped_count_o = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 1603824779262195321ull);
    vlSelf->telemetry_streamer__DOT__timestamp = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 16160368500437982264ull);
    vlSelf->telemetry_streamer__DOT__period_counter = VL_SCOPED_RAND_RESET_I(16, __VscopeHash, 1559920422148747807ull);
    vlSelf->telemetry_streamer__DOT__sample_trigger = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9941927517490539919ull);
    vlSelf->telemetry_streamer__DOT__packet_word0 = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 716802326254126568ull);
    vlSelf->telemetry_streamer__DOT__packet_word1 = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 9330651174644216609ull);
    vlSelf->telemetry_streamer__DOT__flags = VL_SCOPED_RAND_RESET_I(8, __VscopeHash, 7901817534667221914ull);
    for (int __Vi0 = 0; __Vi0 < 256; ++__Vi0) {
        vlSelf->telemetry_streamer__DOT__fifo_mem[__Vi0] = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 11533410098262744191ull);
    }
    vlSelf->telemetry_streamer__DOT__wr_ptr = VL_SCOPED_RAND_RESET_I(9, __VscopeHash, 12829574992403668371ull);
    vlSelf->telemetry_streamer__DOT__rd_ptr = VL_SCOPED_RAND_RESET_I(9, __VscopeHash, 4447401175131905756ull);
    vlSelf->telemetry_streamer__DOT__fifo_we = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 13793106354184539967ull);
    vlSelf->telemetry_streamer__DOT__fifo_re = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9039397141877862896ull);
    vlSelf->telemetry_streamer__DOT__fifo_din = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 10605082411242331818ull);
    vlSelf->telemetry_streamer__DOT__fifo_dout = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 12402076494087970136ull);
    vlSelf->telemetry_streamer__DOT__wr_state = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 13135716583083468486ull);
    vlSelf->telemetry_streamer__DOT__packet_captured = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 16591516707020587285ull);
    vlSelf->telemetry_streamer__DOT__rd_state = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 2625122055190199412ull);
    vlSelf->telemetry_streamer__DOT__rd_data_reg = VL_SCOPED_RAND_RESET_Q(64, __VscopeHash, 12011785530883981036ull);
    vlSelf->telemetry_streamer__DOT__fifo_count = VL_SCOPED_RAND_RESET_I(9, __VscopeHash, 3602511286876919794ull);
    vlSelf->telemetry_streamer__DOT__sample_count_reg = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3132886240231191432ull);
    vlSelf->telemetry_streamer__DOT__dropped_count_reg = VL_SCOPED_RAND_RESET_I(32, __VscopeHash, 3505323149153923475ull);
    vlSelf->__Vdly__telemetry_streamer__DOT__wr_state = VL_SCOPED_RAND_RESET_I(2, __VscopeHash, 10935998103004701217ull);
    vlSelf->__Vdly__telemetry_streamer__DOT__wr_ptr = VL_SCOPED_RAND_RESET_I(9, __VscopeHash, 14383939257462236093ull);
    vlSelf->__Vtrigprevexpr___TOP__clk__0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 9526919608049418986ull);
    vlSelf->__Vtrigprevexpr___TOP__rst_n__0 = VL_SCOPED_RAND_RESET_I(1, __VscopeHash, 14803524876191471008ull);
}
