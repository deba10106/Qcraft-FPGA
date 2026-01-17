// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table implementation internals

#include "Vtb_tdaqec_core__pch.h"
#include "Vtb_tdaqec_core.h"
#include "Vtb_tdaqec_core___024root.h"

// FUNCTIONS
Vtb_tdaqec_core__Syms::~Vtb_tdaqec_core__Syms()
{
}

Vtb_tdaqec_core__Syms::Vtb_tdaqec_core__Syms(VerilatedContext* contextp, const char* namep, Vtb_tdaqec_core* modelp)
    : VerilatedSyms{contextp}
    // Setup internal state of the Syms class
    , __Vm_modelp{modelp}
    // Setup module instances
    , TOP{this, namep}
{
    // Configure time unit / time precision
    _vm_contextp__->timeunit(-9);
    _vm_contextp__->timeprecision(-12);
    // Setup each module's pointers to their submodules
    // Setup each module's pointer back to symbol table (for public functions)
    TOP.__Vconfigure(true);
}
