// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table implementation internals

#include "Vtop__pch.h"
#include "Vtop.h"
#include "Vtop___024root.h"

// FUNCTIONS
Vtop__Syms::~Vtop__Syms()
{

    // Tear down scope hierarchy
    __Vhier.remove(0, &__Vscope_m1_ctrl_telemetry);
    __Vhier.remove(&__Vscope_m1_ctrl_telemetry, &__Vscope_m1_ctrl_telemetry__unnamedblk1);

}

Vtop__Syms::Vtop__Syms(VerilatedContext* contextp, const char* namep, Vtop* modelp)
    : VerilatedSyms{contextp}
    // Setup internal state of the Syms class
    , __Vm_modelp{modelp}
    // Setup module instances
    , TOP{this, namep}
{
        // Check resources
        Verilated::stackCheck(63);
    // Configure time unit / time precision
    _vm_contextp__->timeunit(-9);
    _vm_contextp__->timeprecision(-12);
    // Setup each module's pointers to their submodules
    // Setup each module's pointer back to symbol table (for public functions)
    TOP.__Vconfigure(true);
    // Setup scopes
    __Vscope_TOP.configure(this, name(), "TOP", "TOP", "<null>", 0, VerilatedScope::SCOPE_OTHER);
    __Vscope_m1_ctrl_telemetry.configure(this, name(), "m1_ctrl_telemetry", "m1_ctrl_telemetry", "m1_ctrl_telemetry", -9, VerilatedScope::SCOPE_MODULE);
    __Vscope_m1_ctrl_telemetry__unnamedblk1.configure(this, name(), "m1_ctrl_telemetry.unnamedblk1", "unnamedblk1", "<null>", -9, VerilatedScope::SCOPE_OTHER);

    // Set up scope hierarchy
    __Vhier.add(0, &__Vscope_m1_ctrl_telemetry);
    __Vhier.add(&__Vscope_m1_ctrl_telemetry, &__Vscope_m1_ctrl_telemetry__unnamedblk1);

    // Setup export functions
    for (int __Vfinal = 0; __Vfinal < 2; ++__Vfinal) {
        __Vscope_TOP.varInsert(__Vfinal,"capability_flags_o", &(TOP.capability_flags_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"cfg_addr_i", &(TOP.cfg_addr_i), false, VLVT_UINT16,VLVD_IN|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_TOP.varInsert(__Vfinal,"cfg_rd_en_i", &(TOP.cfg_rd_en_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"cfg_rdata_o", &(TOP.cfg_rdata_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"cfg_wdata_i", &(TOP.cfg_wdata_i), false, VLVT_UINT32,VLVD_IN|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"cfg_wr_en_i", &(TOP.cfg_wr_en_i), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"clk_ctrl", &(TOP.clk_ctrl), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"decoder_mode_o", &(TOP.decoder_mode_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,1 ,1,0);
        __Vscope_TOP.varInsert(__Vfinal,"enable_syndrome_o", &(TOP.enable_syndrome_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"fw_version_o", &(TOP.fw_version_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"heartbeat_o", &(TOP.heartbeat_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"lut_cfg_addr_o", &(TOP.lut_cfg_addr_o), false, VLVT_UINT16,VLVD_OUT|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_TOP.varInsert(__Vfinal,"lut_cfg_confidence_o", &(TOP.lut_cfg_confidence_o), false, VLVT_UINT16,VLVD_OUT|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_TOP.varInsert(__Vfinal,"lut_cfg_correction_o", &(TOP.lut_cfg_correction_o), false, VLVT_UINT64,VLVD_OUT|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_TOP.varInsert(__Vfinal,"lut_cfg_syndrome_o", &(TOP.lut_cfg_syndrome_o), false, VLVT_UINT64,VLVD_OUT|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_TOP.varInsert(__Vfinal,"lut_cfg_we_o", &(TOP.lut_cfg_we_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"lut_policy_meta_o", &(TOP.lut_policy_meta_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"map_addr_o", &(TOP.map_addr_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,1 ,5,0);
        __Vscope_TOP.varInsert(__Vfinal,"map_enable_o", &(TOP.map_enable_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"map_phys_o", &(TOP.map_phys_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,1 ,5,0);
        __Vscope_TOP.varInsert(__Vfinal,"map_we_o", &(TOP.map_we_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"ml_policy_meta_o", &(TOP.ml_policy_meta_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"ml_policy_swap_o", &(TOP.ml_policy_swap_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"ml_weight_addr_o", &(TOP.ml_weight_addr_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_TOP.varInsert(__Vfinal,"ml_weight_wdata_o", &(TOP.ml_weight_wdata_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"ml_weight_we_o", &(TOP.ml_weight_we_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"module_pause_o", &(TOP.module_pause_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"module_resume_o", &(TOP.module_resume_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"module_start_o", &(TOP.module_start_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"module_status_o", &(TOP.module_status_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"module_stop_o", &(TOP.module_stop_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"rst_n_ctrl", &(TOP.rst_n_ctrl), false, VLVT_UINT8,VLVD_IN|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"uf_edge_cfg_addr_o", &(TOP.uf_edge_cfg_addr_o), false, VLVT_UINT16,VLVD_OUT|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_TOP.varInsert(__Vfinal,"uf_edge_cfg_is_edge_o", &(TOP.uf_edge_cfg_is_edge_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"uf_edge_cfg_wdata_o", &(TOP.uf_edge_cfg_wdata_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"uf_edge_cfg_we_o", &(TOP.uf_edge_cfg_we_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,0);
        __Vscope_TOP.varInsert(__Vfinal,"uf_max_passes_o", &(TOP.uf_max_passes_o), false, VLVT_UINT8,VLVD_OUT|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_TOP.varInsert(__Vfinal,"uf_policy_meta_o", &(TOP.uf_policy_meta_o), false, VLVT_UINT32,VLVD_OUT|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_TOP.varInsert(__Vfinal,"uptime_cycles_o", &(TOP.uptime_cycles_o), false, VLVT_UINT64,VLVD_OUT|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ADDR_M1_CAPABILITY", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__ADDR_M1_CAPABILITY))), true, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ADDR_M1_FW_VERSION", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__ADDR_M1_FW_VERSION))), true, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ADDR_M1_HEARTBEAT", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__ADDR_M1_HEARTBEAT))), true, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ADDR_M1_STATUS", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__ADDR_M1_STATUS))), true, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ADDR_M1_UPTIME_HI", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__ADDR_M1_UPTIME_HI))), true, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ADDR_M1_UPTIME_LO", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__ADDR_M1_UPTIME_LO))), true, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"M1_CAPABILITY_FLAGS", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__M1_CAPABILITY_FLAGS))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"M1_FW_VERSION_VALUE", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__M1_FW_VERSION_VALUE))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"REG_COUNT", const_cast<void*>(static_cast<const void*>(&(TOP.m1_ctrl_telemetry__DOT__REG_COUNT))), true, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW|VLVF_DPI_CLAY,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"addr_idx", &(TOP.m1_ctrl_telemetry__DOT__addr_idx), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,4,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"capability_flags_o", &(TOP.m1_ctrl_telemetry__DOT__capability_flags_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"cfg_addr_i", &(TOP.m1_ctrl_telemetry__DOT__cfg_addr_i), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"cfg_rd_en_i", &(TOP.m1_ctrl_telemetry__DOT__cfg_rd_en_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"cfg_rdata_o", &(TOP.m1_ctrl_telemetry__DOT__cfg_rdata_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"cfg_wdata_i", &(TOP.m1_ctrl_telemetry__DOT__cfg_wdata_i), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"cfg_wr_en_i", &(TOP.m1_ctrl_telemetry__DOT__cfg_wr_en_i), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"clk_ctrl", &(TOP.m1_ctrl_telemetry__DOT__clk_ctrl), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"decoder_mode_o", &(TOP.m1_ctrl_telemetry__DOT__decoder_mode_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,1,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"enable_syndrome_o", &(TOP.m1_ctrl_telemetry__DOT__enable_syndrome_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"fw_version_o", &(TOP.m1_ctrl_telemetry__DOT__fw_version_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"heartbeat_o", &(TOP.m1_ctrl_telemetry__DOT__heartbeat_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"heartbeat_reg", &(TOP.m1_ctrl_telemetry__DOT__heartbeat_reg), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"lut_cfg_addr_o", &(TOP.m1_ctrl_telemetry__DOT__lut_cfg_addr_o), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"lut_cfg_confidence_o", &(TOP.m1_ctrl_telemetry__DOT__lut_cfg_confidence_o), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"lut_cfg_correction_o", &(TOP.m1_ctrl_telemetry__DOT__lut_cfg_correction_o), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"lut_cfg_syndrome_o", &(TOP.m1_ctrl_telemetry__DOT__lut_cfg_syndrome_o), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"lut_cfg_we_o", &(TOP.m1_ctrl_telemetry__DOT__lut_cfg_we_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"lut_policy_meta_o", &(TOP.m1_ctrl_telemetry__DOT__lut_policy_meta_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"map_addr_o", &(TOP.m1_ctrl_telemetry__DOT__map_addr_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,5,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"map_enable_o", &(TOP.m1_ctrl_telemetry__DOT__map_enable_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"map_phys_o", &(TOP.m1_ctrl_telemetry__DOT__map_phys_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,5,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"map_we_o", &(TOP.m1_ctrl_telemetry__DOT__map_we_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ml_policy_meta_o", &(TOP.m1_ctrl_telemetry__DOT__ml_policy_meta_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ml_policy_swap_o", &(TOP.m1_ctrl_telemetry__DOT__ml_policy_swap_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ml_weight_addr_o", &(TOP.m1_ctrl_telemetry__DOT__ml_weight_addr_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ml_weight_wdata_o", &(TOP.m1_ctrl_telemetry__DOT__ml_weight_wdata_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"ml_weight_we_o", &(TOP.m1_ctrl_telemetry__DOT__ml_weight_we_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"module_pause_o", &(TOP.m1_ctrl_telemetry__DOT__module_pause_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"module_resume_o", &(TOP.m1_ctrl_telemetry__DOT__module_resume_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"module_start_o", &(TOP.m1_ctrl_telemetry__DOT__module_start_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"module_status_o", &(TOP.m1_ctrl_telemetry__DOT__module_status_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"module_status_reg", &(TOP.m1_ctrl_telemetry__DOT__module_status_reg), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"module_stop_o", &(TOP.m1_ctrl_telemetry__DOT__module_stop_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"regs", &(TOP.m1_ctrl_telemetry__DOT__regs), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,1,1 ,31,0 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"rst_n_ctrl", &(TOP.m1_ctrl_telemetry__DOT__rst_n_ctrl), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uf_edge_cfg_addr_o", &(TOP.m1_ctrl_telemetry__DOT__uf_edge_cfg_addr_o), false, VLVT_UINT16,VLVD_NODIR|VLVF_PUB_RW,0,1 ,15,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uf_edge_cfg_is_edge_o", &(TOP.m1_ctrl_telemetry__DOT__uf_edge_cfg_is_edge_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uf_edge_cfg_wdata_o", &(TOP.m1_ctrl_telemetry__DOT__uf_edge_cfg_wdata_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uf_edge_cfg_we_o", &(TOP.m1_ctrl_telemetry__DOT__uf_edge_cfg_we_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uf_max_passes_o", &(TOP.m1_ctrl_telemetry__DOT__uf_max_passes_o), false, VLVT_UINT8,VLVD_NODIR|VLVF_PUB_RW,0,1 ,7,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uf_policy_meta_o", &(TOP.m1_ctrl_telemetry__DOT__uf_policy_meta_o), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uptime_cycles_o", &(TOP.m1_ctrl_telemetry__DOT__uptime_cycles_o), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_m1_ctrl_telemetry.varInsert(__Vfinal,"uptime_reg", &(TOP.m1_ctrl_telemetry__DOT__uptime_reg), false, VLVT_UINT64,VLVD_NODIR|VLVF_PUB_RW,0,1 ,63,0);
        __Vscope_m1_ctrl_telemetry__unnamedblk1.varInsert(__Vfinal,"i", &(TOP.m1_ctrl_telemetry__DOT__unnamedblk1__DOT__i), false, VLVT_UINT32,VLVD_NODIR|VLVF_PUB_RW,0,1 ,31,0);
    }
}
