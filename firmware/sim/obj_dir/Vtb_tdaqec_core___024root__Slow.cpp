// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtb_tdaqec_core.h for the primary calling header

#include "Vtb_tdaqec_core__pch.h"
#include "Vtb_tdaqec_core__Syms.h"
#include "Vtb_tdaqec_core___024root.h"

void Vtb_tdaqec_core___024root___ctor_var_reset(Vtb_tdaqec_core___024root* vlSelf);

Vtb_tdaqec_core___024root::Vtb_tdaqec_core___024root(Vtb_tdaqec_core__Syms* symsp, const char* v__name)
    : VerilatedModule{v__name}
    , __VdlySched{*symsp->_vm_contextp__}
    , vlSymsp{symsp}
 {
    // Reset structure values
    Vtb_tdaqec_core___024root___ctor_var_reset(this);
}

void Vtb_tdaqec_core___024root::__Vconfigure(bool first) {
    if (false && first) {}  // Prevent unused
}

Vtb_tdaqec_core___024root::~Vtb_tdaqec_core___024root() {
}
