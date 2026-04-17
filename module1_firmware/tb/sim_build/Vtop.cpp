// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Model implementation (design independent parts)

#include "Vtop__pch.h"

//============================================================
// Constructors

Vtop::Vtop(VerilatedContext* _vcontextp__, const char* _vcname__)
    : VerilatedModel{*_vcontextp__}
    , vlSymsp{new Vtop__Syms(contextp(), _vcname__, this)}
    , clk_ctrl{vlSymsp->TOP.clk_ctrl}
    , rst_n_ctrl{vlSymsp->TOP.rst_n_ctrl}
    , cfg_wr_en_i{vlSymsp->TOP.cfg_wr_en_i}
    , cfg_rd_en_i{vlSymsp->TOP.cfg_rd_en_i}
    , enable_syndrome_o{vlSymsp->TOP.enable_syndrome_o}
    , decoder_mode_o{vlSymsp->TOP.decoder_mode_o}
    , lut_cfg_we_o{vlSymsp->TOP.lut_cfg_we_o}
    , uf_edge_cfg_we_o{vlSymsp->TOP.uf_edge_cfg_we_o}
    , uf_edge_cfg_is_edge_o{vlSymsp->TOP.uf_edge_cfg_is_edge_o}
    , uf_max_passes_o{vlSymsp->TOP.uf_max_passes_o}
    , module_start_o{vlSymsp->TOP.module_start_o}
    , module_stop_o{vlSymsp->TOP.module_stop_o}
    , module_pause_o{vlSymsp->TOP.module_pause_o}
    , module_resume_o{vlSymsp->TOP.module_resume_o}
    , ml_weight_we_o{vlSymsp->TOP.ml_weight_we_o}
    , ml_weight_addr_o{vlSymsp->TOP.ml_weight_addr_o}
    , ml_policy_swap_o{vlSymsp->TOP.ml_policy_swap_o}
    , map_we_o{vlSymsp->TOP.map_we_o}
    , map_addr_o{vlSymsp->TOP.map_addr_o}
    , map_phys_o{vlSymsp->TOP.map_phys_o}
    , map_enable_o{vlSymsp->TOP.map_enable_o}
    , cfg_addr_i{vlSymsp->TOP.cfg_addr_i}
    , lut_cfg_addr_o{vlSymsp->TOP.lut_cfg_addr_o}
    , lut_cfg_confidence_o{vlSymsp->TOP.lut_cfg_confidence_o}
    , uf_edge_cfg_addr_o{vlSymsp->TOP.uf_edge_cfg_addr_o}
    , cfg_wdata_i{vlSymsp->TOP.cfg_wdata_i}
    , cfg_rdata_o{vlSymsp->TOP.cfg_rdata_o}
    , lut_policy_meta_o{vlSymsp->TOP.lut_policy_meta_o}
    , ml_policy_meta_o{vlSymsp->TOP.ml_policy_meta_o}
    , uf_policy_meta_o{vlSymsp->TOP.uf_policy_meta_o}
    , uf_edge_cfg_wdata_o{vlSymsp->TOP.uf_edge_cfg_wdata_o}
    , ml_weight_wdata_o{vlSymsp->TOP.ml_weight_wdata_o}
    , fw_version_o{vlSymsp->TOP.fw_version_o}
    , heartbeat_o{vlSymsp->TOP.heartbeat_o}
    , capability_flags_o{vlSymsp->TOP.capability_flags_o}
    , module_status_o{vlSymsp->TOP.module_status_o}
    , lut_cfg_syndrome_o{vlSymsp->TOP.lut_cfg_syndrome_o}
    , lut_cfg_correction_o{vlSymsp->TOP.lut_cfg_correction_o}
    , uptime_cycles_o{vlSymsp->TOP.uptime_cycles_o}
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
