// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vtop__pch.h"

//============================================================
// Constructors

Vtop::Vtop(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vtop__Syms(contextp(), _vcname__, this)}
    , clk{vlSymsp->TOP.clk}
    , rst_n{vlSymsp->TOP.rst_n}
    , enable_i{vlSymsp->TOP.enable_i}
    , trigger_i{vlSymsp->TOP.trigger_i}
    , clear_i{vlSymsp->TOP.clear_i}
    , data_valid_i{vlSymsp->TOP.data_valid_i}
    , defect_count_i{vlSymsp->TOP.defect_count_i}
    , action_i{vlSymsp->TOP.action_i}
    , ckl_violation_rising_i{vlSymsp->TOP.ckl_violation_rising_i}
    , ckl_violation_slow_i{vlSymsp->TOP.ckl_violation_slow_i}
    , ckl_violation_sat_i{vlSymsp->TOP.ckl_violation_sat_i}
    , safe_state_i{vlSymsp->TOP.safe_state_i}
    , trend_improving_i{vlSymsp->TOP.trend_improving_i}
    , trend_worsening_i{vlSymsp->TOP.trend_worsening_i}
    , m_axis_tvalid{vlSymsp->TOP.m_axis_tvalid}
    , m_axis_tready{vlSymsp->TOP.m_axis_tready}
    , m_axis_tlast{vlSymsp->TOP.m_axis_tlast}
    , m_axis_tkeep{vlSymsp->TOP.m_axis_tkeep}
    , fifo_full_o{vlSymsp->TOP.fifo_full_o}
    , fifo_empty_o{vlSymsp->TOP.fifo_empty_o}
    , sample_period_i{vlSymsp->TOP.sample_period_i}
    , gamma_effective_i{vlSymsp->TOP.gamma_effective_i}
    , fifo_level_o{vlSymsp->TOP.fifo_level_o}
    , v_total_i{vlSymsp->TOP.v_total_i}
    , custom_field0_i{vlSymsp->TOP.custom_field0_i}
    , custom_field1_i{vlSymsp->TOP.custom_field1_i}
    , sample_count_o{vlSymsp->TOP.sample_count_o}
    , dropped_count_o{vlSymsp->TOP.dropped_count_o}
    , m_axis_tdata{vlSymsp->TOP.m_axis_tdata}
    , rootp{&(vlSymsp->TOP)}
{
    // Register model with the context
    contextp()->addModel(this);
}

Vtop::Vtop(const char* _vcname__)
    : Vtop(Verilated::threadContextp(), _vcname__)
{
}

//============================================================
// Destructor

Vtop::~Vtop() {
    delete vlSymsp;
}

//============================================================
// Evaluation function

#ifdef VL_DEBUG
void Vtop___024root___eval_debug_assertions(Vtop___024root* vlSelf);
#endif  // VL_DEBUG
void Vtop___024root___eval_static(Vtop___024root* vlSelf);
void Vtop___024root___eval_initial(Vtop___024root* vlSelf);
void Vtop___024root___eval_settle(Vtop___024root* vlSelf);
void Vtop___024root___eval(Vtop___024root* vlSelf);

void Vtop::eval_step() {
    VL_DEBUG_IF(VL_DBG_MSGF("+++++TOP Evaluate Vtop::eval_step\n"); );
#ifdef VL_DEBUG
    // Debug assertions
    Vtop___024root___eval_debug_assertions(&(vlSymsp->TOP));
#endif  // VL_DEBUG
    vlSymsp->__Vm_deleter.deleteAll();
    if (VL_UNLIKELY(!vlSymsp->__Vm_didInit)) {
        vlSymsp->__Vm_didInit = true;
        VL_DEBUG_IF(VL_DBG_MSGF("+ Initial\n"););
        Vtop___024root___eval_static(&(vlSymsp->TOP));
        Vtop___024root___eval_initial(&(vlSymsp->TOP));
        Vtop___024root___eval_settle(&(vlSymsp->TOP));
    }
    VL_DEBUG_IF(VL_DBG_MSGF("+ Eval\n"););
    Vtop___024root___eval(&(vlSymsp->TOP));
    // Evaluate cleanup
    Verilated::endOfEval(vlSymsp->__Vm_evalMsgQp);
}

//============================================================
// Events and timing
bool Vtop::eventsPending() { return false; }

uint64_t Vtop::nextTimeSlot() {
    VL_FATAL_MT(__FILE__, __LINE__, "", "No delays in the design");
    return 0;
}

//============================================================
// Utilities

const char* Vtop::name() const {
    return vlSymsp->name();
}

//============================================================
// Invoke final blocks

void Vtop___024root___eval_final(Vtop___024root* vlSelf);

VL_ATTR_COLD void Vtop::final() {
    Vtop___024root___eval_final(&(vlSymsp->TOP));
}

//============================================================
// Implementations of abstract methods from VerilatedModel

const char* Vtop::hierName() const { return vlSymsp->name(); }
const char* Vtop::modelName() const { return "Vtop"; }
unsigned Vtop::threads() const { return 1; }
void Vtop::prepareClone() const { contextp()->prepareClone(); }
void Vtop::atClone() const {
    contextp()->threadPoolpOnClone();
}
