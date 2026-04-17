// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "Vtop__pch.h"
#include "Vtop__Syms.h"
#include "Vtop___024root.h"

// Parameter definitions for Vtop___024root
constexpr SData/*15:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__ADDR_M1_FW_VERSION;
constexpr SData/*15:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__ADDR_M1_HEARTBEAT;
constexpr SData/*15:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__ADDR_M1_UPTIME_HI;
constexpr SData/*15:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__ADDR_M1_UPTIME_LO;
constexpr SData/*15:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__ADDR_M1_CAPABILITY;
constexpr SData/*15:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__ADDR_M1_STATUS;
constexpr IData/*31:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__REG_COUNT;
constexpr IData/*31:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__M1_FW_VERSION_VALUE;
constexpr IData/*31:0*/ Vtop___024root::m1_ctrl_telemetry__DOT__M1_CAPABILITY_FLAGS;


void Vtop___024root___ctor_var_reset(Vtop___024root* vlSelf);

Vtop___024root::Vtop___024root(Vtop__Syms* symsp, const char* v__name)
    : VerilatedModule{v__name}
    , vlSymsp{symsp}
 {
    // Reset structure values
    Vtop___024root___ctor_var_reset(this);
}

void Vtop___024root::__Vconfigure(bool first) {
    (void)first;  // Prevent unused variable warning
}

Vtop___024root::~Vtop___024root() {
}
