// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table implementation internals

#include "Vtop__pch.h"
#include "Vtop.h"
#include "Vtop___024root.h"

// FUNCTIONS
Vtop__Syms::~Vtop__Syms()
{

    // Tear down scope hierarchy
    __Vhier.remove(0, &__Vscope_telemetry_streamer);

}

Vtop__Syms::Vtop__Syms(VerilatedContext* contextp, const char* namep, Vtop* modelp)
    : VerilatedSyms{contextp}
    // Setup internal state of the Syms class
    , __Vm_modelp{modelp}
    // Setup module instances
    , TOP{this, namep}
{
        // Check resources
        Verilated::stackCheck(67);
    // Configure time unit / time precision
    _vm_contextp__->timeunit(-9);
    _vm_contextp__->timeprecision(-12);
    // Setup each module's pointers to their submodules
    // Setup each module's pointer back to symbol table (for public functions)
    TOP.__Vconfigure(true);
    // Setup scopes
    __Vscope_TOP.configure(this, name(), "TOP", "TOP", "<null>", 0, VerilatedScope::SCOPE_OTHER);
    __Vscope_telemetry_streamer.configure(this, name(), "telemetry_streamer", "telemetry_streamer", "telemetry_streamer", -9, VerilatedScope::SCOPE_MODULE);

    // Set up scope hierarchy
    __Vhier.add(0, &__Vscope_telemetry_streamer);

    // Setup export functions
    for (int __Vfinal = 0; __Vfinal < 2; ++__Vfinal) {
        __Vscope_TOP.varInsert(__Vfinal,"action_i", &(TOP.action_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,1 ,3,0);
        __Vscope_TOP.varInsert(__Vfinal,"ckl_violation_rising_i", &(TOP.ckl_violation_rising_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"ckl_violation_sat_i", &(TOP.ckl_violation_sat_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"ckl_violation_slow_i", &(TOP.ckl_violation_slow_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"clear_i", &(TOP.clear_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"clk", &(TOP.clk), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"custom_field0_i", &(TOP.custom_field0_i), false, VLVT_UINT32,VLVD_IN|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"custom_field1_i", &(TOP.custom_field1_i), false, VLVT_UINT32,VLVD_IN|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"data_valid_i", &(TOP.data_valid_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"defect_count_i", &(TOP.defect_count_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_TOP.varInsert(__Vfinal,"dropped_count_o", &(TOP.dropped_count_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"enable_i", &(TOP.enable_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"fifo_empty_o", &(TOP.fifo_empty_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"fifo_full_o", &(TOP.fifo_full_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"fifo_level_o", &(TOP.fifo_level_o), false, VLVT_UINT16,VLVD_OUT|VLVF_PUB_RW,0,1 ,8,0);
        __Vscope_TOP.varInsert(__Vfinal,"gamma_effective_i", &(TOP.gamma_effective_i), false, VLVT_UINT16,VLVD_IN|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_TOP.varInsert(__Vfinal,"m_axis_tdata", &(TOP.m_axis_tdata), false, VLVT_UINT64,VLVD_OUT|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_TOP.varInsert(__Vfinal,"m_axis_tkeep", &(TOP.m_axis_tkeep), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_TOP.varInsert(__Vfinal,"m_axis_tlast", &(TOP.m_axis_tlast), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"m_axis_tready", &(TOP.m_axis_tready), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"m_axis_tvalid", &(TOP.m_axis_tvalid), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"rst_n", &(TOP.rst_n), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"safe_state_i", &(TOP.safe_state_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"sample_count_o", &(TOP.sample_count_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"sample_period_i", &(TOP.sample_period_i), false, VLVT_UINT16,VLVD_IN|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_TOP.varInsert(__Vfinal,"trend_improving_i", &(TOP.trend_improving_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"trend_worsening_i", &(TOP.trend_worsening_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"trigger_i", &(TOP.trigger_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"v_total_i", &(TOP.v_total_i), false, VLVT_UINT32,VLVD_IN|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"ACC_WIDTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__ACC_WIDTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"ACTION_WIDTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__ACTION_WIDTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"AXIS_WIDTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__AXIS_WIDTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"COUNT_WIDTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__COUNT_WIDTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"FIFO_ADDR_WIDTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__FIFO_ADDR_WIDTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"FIFO_DEPTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__FIFO_DEPTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"FIFO_WIDTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__FIFO_WIDTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"GAMMA_WIDTH", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__GAMMA_WIDTH))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"N_STAB", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__N_STAB))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"PACKET_WORDS", const_cast<void*>(static_cast<const void*>(&(TOP.telemetry_streamer__DOT__PACKET_WORDS))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"action_i", &(TOP.telemetry_streamer__DOT__action_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,3,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"ckl_violation_rising_i", &(TOP.telemetry_streamer__DOT__ckl_violation_rising_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"ckl_violation_sat_i", &(TOP.telemetry_streamer__DOT__ckl_violation_sat_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"ckl_violation_slow_i", &(TOP.telemetry_streamer__DOT__ckl_violation_slow_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"clear_i", &(TOP.telemetry_streamer__DOT__clear_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"clk", &(TOP.telemetry_streamer__DOT__clk), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"custom_field0_i", &(TOP.telemetry_streamer__DOT__custom_field0_i), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"custom_field1_i", &(TOP.telemetry_streamer__DOT__custom_field1_i), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"data_valid_i", &(TOP.telemetry_streamer__DOT__data_valid_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"defect_count_i", &(TOP.telemetry_streamer__DOT__defect_count_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"dropped_count_o", &(TOP.telemetry_streamer__DOT__dropped_count_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"dropped_count_reg", &(TOP.telemetry_streamer__DOT__dropped_count_reg), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"enable_i", &(TOP.telemetry_streamer__DOT__enable_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_count", &(TOP.telemetry_streamer__DOT__fifo_count), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,8,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_din", &(TOP.telemetry_streamer__DOT__fifo_din), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_dout", &(TOP.telemetry_streamer__DOT__fifo_dout), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_empty_o", &(TOP.telemetry_streamer__DOT__fifo_empty_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_full_o", &(TOP.telemetry_streamer__DOT__fifo_full_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_level_o", &(TOP.telemetry_streamer__DOT__fifo_level_o), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,8,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_mem", &(TOP.telemetry_streamer__DOT__fifo_mem), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,1,1 ,255,0 ,63,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_re", &(TOP.telemetry_streamer__DOT__fifo_re), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"fifo_we", &(TOP.telemetry_streamer__DOT__fifo_we), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"flags", &(TOP.telemetry_streamer__DOT__flags), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"gamma_effective_i", &(TOP.telemetry_streamer__DOT__gamma_effective_i), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"m_axis_tdata", &(TOP.telemetry_streamer__DOT__m_axis_tdata), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"m_axis_tkeep", &(TOP.telemetry_streamer__DOT__m_axis_tkeep), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"m_axis_tlast", &(TOP.telemetry_streamer__DOT__m_axis_tlast), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"m_axis_tready", &(TOP.telemetry_streamer__DOT__m_axis_tready), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"m_axis_tvalid", &(TOP.telemetry_streamer__DOT__m_axis_tvalid), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"packet_captured", &(TOP.telemetry_streamer__DOT__packet_captured), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"packet_word0", &(TOP.telemetry_streamer__DOT__packet_word0), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"packet_word1", &(TOP.telemetry_streamer__DOT__packet_word1), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"period_counter", &(TOP.telemetry_streamer__DOT__period_counter), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"rd_data_reg", &(TOP.telemetry_streamer__DOT__rd_data_reg), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"rd_ptr", &(TOP.telemetry_streamer__DOT__rd_ptr), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,8,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"rd_state", &(TOP.telemetry_streamer__DOT__rd_state), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,1,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"rst_n", &(TOP.telemetry_streamer__DOT__rst_n), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"safe_state_i", &(TOP.telemetry_streamer__DOT__safe_state_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"sample_count_o", &(TOP.telemetry_streamer__DOT__sample_count_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"sample_count_reg", &(TOP.telemetry_streamer__DOT__sample_count_reg), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"sample_period_i", &(TOP.telemetry_streamer__DOT__sample_period_i), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"sample_trigger", &(TOP.telemetry_streamer__DOT__sample_trigger), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"timestamp", &(TOP.telemetry_streamer__DOT__timestamp), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"trend_improving_i", &(TOP.telemetry_streamer__DOT__trend_improving_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"trend_worsening_i", &(TOP.telemetry_streamer__DOT__trend_worsening_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"trigger_i", &(TOP.telemetry_streamer__DOT__trigger_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"v_total_i", &(TOP.telemetry_streamer__DOT__v_total_i), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"wr_ptr", &(TOP.telemetry_streamer__DOT__wr_ptr), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,8,0);
        __Vscope_telemetry_streamer.varInsert(__Vfinal,"wr_state", &(TOP.telemetry_streamer__DOT__wr_state), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,1,0);
    }
}
