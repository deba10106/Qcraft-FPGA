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
        VL_IN8(clk,0,0);
        VL_IN8(rst_n,0,0);
        VL_IN8(enable_i,0,0);
        VL_IN8(trigger_i,0,0);
        VL_IN8(clear_i,0,0);
        VL_IN8(data_valid_i,0,0);
        VL_IN8(defect_count_i,7,0);
        VL_IN8(action_i,3,0);
        VL_IN8(ckl_violation_rising_i,0,0);
        VL_IN8(ckl_violation_slow_i,0,0);
        VL_IN8(ckl_violation_sat_i,0,0);
        VL_IN8(safe_state_i,0,0);
        VL_IN8(trend_improving_i,0,0);
        VL_IN8(trend_worsening_i,0,0);
        VL_OUT8(m_axis_tvalid,0,0);
        VL_IN8(m_axis_tready,0,0);
        VL_OUT8(m_axis_tlast,0,0);
        VL_OUT8(m_axis_tkeep,7,0);
        VL_OUT8(fifo_full_o,0,0);
        VL_OUT8(fifo_empty_o,0,0);
        CData/*0:0*/ telemetry_streamer__DOT__clk;
        CData/*0:0*/ telemetry_streamer__DOT__rst_n;
        CData/*0:0*/ telemetry_streamer__DOT__enable_i;
        CData/*0:0*/ telemetry_streamer__DOT__trigger_i;
        CData/*0:0*/ telemetry_streamer__DOT__clear_i;
        CData/*0:0*/ telemetry_streamer__DOT__data_valid_i;
        CData/*7:0*/ telemetry_streamer__DOT__defect_count_i;
        CData/*3:0*/ telemetry_streamer__DOT__action_i;
        CData/*0:0*/ telemetry_streamer__DOT__ckl_violation_rising_i;
        CData/*0:0*/ telemetry_streamer__DOT__ckl_violation_slow_i;
        CData/*0:0*/ telemetry_streamer__DOT__ckl_violation_sat_i;
        CData/*0:0*/ telemetry_streamer__DOT__safe_state_i;
        CData/*0:0*/ telemetry_streamer__DOT__trend_improving_i;
        CData/*0:0*/ telemetry_streamer__DOT__trend_worsening_i;
        CData/*0:0*/ telemetry_streamer__DOT__m_axis_tvalid;
        CData/*0:0*/ telemetry_streamer__DOT__m_axis_tready;
        CData/*0:0*/ telemetry_streamer__DOT__m_axis_tlast;
        CData/*7:0*/ telemetry_streamer__DOT__m_axis_tkeep;
        CData/*0:0*/ telemetry_streamer__DOT__fifo_full_o;
        CData/*0:0*/ telemetry_streamer__DOT__fifo_empty_o;
        CData/*0:0*/ telemetry_streamer__DOT__sample_trigger;
        CData/*7:0*/ telemetry_streamer__DOT__flags;
        CData/*0:0*/ telemetry_streamer__DOT__fifo_we;
        CData/*0:0*/ telemetry_streamer__DOT__fifo_re;
        CData/*1:0*/ telemetry_streamer__DOT__wr_state;
        CData/*0:0*/ telemetry_streamer__DOT__packet_captured;
        CData/*1:0*/ telemetry_streamer__DOT__rd_state;
        CData/*1:0*/ __Vdly__telemetry_streamer__DOT__wr_state;
        CData/*0:0*/ __VstlFirstIteration;
        CData/*0:0*/ __VicoFirstIteration;
        CData/*0:0*/ __Vtrigprevexpr___TOP__clk__0;
        CData/*0:0*/ __Vtrigprevexpr___TOP__rst_n__0;
        CData/*0:0*/ __VactContinue;
        VL_IN16(sample_period_i,15,0);
        VL_IN16(gamma_effective_i,15,0);
        VL_OUT16(fifo_level_o,8,0);
        SData/*15:0*/ telemetry_streamer__DOT__sample_period_i;
        SData/*15:0*/ telemetry_streamer__DOT__gamma_effective_i;
        SData/*8:0*/ telemetry_streamer__DOT__fifo_level_o;
        SData/*15:0*/ telemetry_streamer__DOT__period_counter;
        SData/*8:0*/ telemetry_streamer__DOT__wr_ptr;
        SData/*8:0*/ telemetry_streamer__DOT__rd_ptr;
        SData/*8:0*/ telemetry_streamer__DOT__fifo_count;
        SData/*8:0*/ __Vdly__telemetry_streamer__DOT__wr_ptr;
    };
    struct {
        VL_IN(v_total_i,31,0);
        VL_IN(custom_field0_i,31,0);
        VL_IN(custom_field1_i,31,0);
        VL_OUT(sample_count_o,31,0);
        VL_OUT(dropped_count_o,31,0);
        IData/*31:0*/ telemetry_streamer__DOT__v_total_i;
        IData/*31:0*/ telemetry_streamer__DOT__custom_field0_i;
        IData/*31:0*/ telemetry_streamer__DOT__custom_field1_i;
        IData/*31:0*/ telemetry_streamer__DOT__sample_count_o;
        IData/*31:0*/ telemetry_streamer__DOT__dropped_count_o;
        IData/*31:0*/ telemetry_streamer__DOT__timestamp;
        IData/*31:0*/ telemetry_streamer__DOT__sample_count_reg;
        IData/*31:0*/ telemetry_streamer__DOT__dropped_count_reg;
        IData/*31:0*/ __VactIterCount;
        VL_OUT64(m_axis_tdata,63,0);
        QData/*63:0*/ telemetry_streamer__DOT__m_axis_tdata;
        QData/*63:0*/ telemetry_streamer__DOT__packet_word0;
        QData/*63:0*/ telemetry_streamer__DOT__packet_word1;
        QData/*63:0*/ telemetry_streamer__DOT__fifo_din;
        QData/*63:0*/ telemetry_streamer__DOT__fifo_dout;
        QData/*63:0*/ telemetry_streamer__DOT__rd_data_reg;
        VlUnpacked<QData/*63:0*/, 256> telemetry_streamer__DOT__fifo_mem;
    };
    VlTriggerVec<1> __VstlTriggered;
    VlTriggerVec<1> __VicoTriggered;
    VlTriggerVec<2> __VactTriggered;
    VlTriggerVec<2> __VnbaTriggered;

    // INTERNAL VARIABLES
    Vtop__Syms* const vlSymsp;

    // PARAMETERS
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__ACC_WIDTH = 0x00000020U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__COUNT_WIDTH = 8U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__ACTION_WIDTH = 4U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__GAMMA_WIDTH = 0x00000010U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__N_STAB = 0x00000030U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__FIFO_DEPTH = 0x00000100U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__AXIS_WIDTH = 0x00000040U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__PACKET_WORDS = 2U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__FIFO_WIDTH = 0x00000040U;
    static constexpr IData/*31:0*/ telemetry_streamer__DOT__FIFO_ADDR_WIDTH = 8U;

    // CONSTRUCTORS
    Vtop___024root(Vtop__Syms* symsp, const char* v__name);
    ~Vtop___024root();
    VL_UNCOPYABLE(Vtop___024root);

    // INTERNAL METHODS
    void __Vconfigure(bool first);
};


#endif  // guard
