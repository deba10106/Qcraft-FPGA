// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Primary model header
//
// This header should be included by all source files instantiating the design.
// The class here is then constructed to instantiate the design.
// See the Verilator manual for examples.

#ifndef VERILATED_VTOP_H_
#define VERILATED_VTOP_H_  // guard

#include "verilated.h"
#include "svdpi.h"

class Vtop__Syms;
class Vtop___024root;

// This class is the main interface to the Verilated model
class alignas(VL_CACHE_LINE_BYTES) Vtop VL_NOT_FINAL : public VerilatedModel {
  private:
    // Symbol table holding complete model state (owned by this class)
    Vtop__Syms* const vlSymsp;

  public:

    // CONSTEXPR CAPABILITIES
    // Verilated with --trace?
    static constexpr bool traceCapable = false;

    // PORTS
    // The application code writes and reads these signals to
    // propagate new values into/out from the Verilated model.
    VL_IN8(&clk,0,0);
    VL_IN8(&rst_n,0,0);
    VL_IN8(&enable_i,0,0);
    VL_IN8(&trigger_i,0,0);
    VL_IN8(&clear_i,0,0);
    VL_IN8(&data_valid_i,0,0);
    VL_IN8(&defect_count_i,7,0);
    VL_IN8(&action_i,3,0);
    VL_IN8(&ckl_violation_rising_i,0,0);
    VL_IN8(&ckl_violation_slow_i,0,0);
    VL_IN8(&ckl_violation_sat_i,0,0);
    VL_IN8(&safe_state_i,0,0);
    VL_IN8(&trend_improving_i,0,0);
    VL_IN8(&trend_worsening_i,0,0);
    VL_OUT8(&m_axis_tvalid,0,0);
    VL_IN8(&m_axis_tready,0,0);
    VL_OUT8(&m_axis_tlast,0,0);
    VL_OUT8(&m_axis_tkeep,7,0);
    VL_OUT8(&fifo_full_o,0,0);
    VL_OUT8(&fifo_empty_o,0,0);
    VL_IN16(&sample_period_i,15,0);
    VL_IN16(&gamma_effective_i,15,0);
    VL_OUT16(&fifo_level_o,8,0);
    VL_IN(&v_total_i,31,0);
    VL_IN(&custom_field0_i,31,0);
    VL_IN(&custom_field1_i,31,0);
    VL_OUT(&sample_count_o,31,0);
    VL_OUT(&dropped_count_o,31,0);
    VL_OUT64(&m_axis_tdata,63,0);

    // CELLS
    // Public to allow access to /* verilator public */ items.
    // Otherwise the application code can consider these internals.

    // Root instance pointer to allow access to model internals,
    // including inlined /* verilator public_flat_* */ items.
    Vtop___024root* const rootp;

    // CONSTRUCTORS
    /// Construct the model; called by application code
    /// If contextp is null, then the model will use the default global context
    /// If name is "", then makes a wrapper with a
    /// single model invisible with respect to DPI scope names.
    explicit Vtop(VerilatedContext* contextp, const char* name = "TOP");
    explicit Vtop(const char* name = "TOP");
    /// Destroy the model; called (often implicitly) by application code
    virtual ~Vtop();
  private:
    VL_UNCOPYABLE(Vtop);  ///< Copying not allowed

  public:
    // API METHODS
    /// Evaluate the model.  Application must call when inputs change.
    void eval() { eval_step(); }
    /// Evaluate when calling multiple units/models per time step.
    void eval_step();
    /// Evaluate at end of a timestep for tracing, when using eval_step().
    /// Application must call after all eval() and before time changes.
    void eval_end_step() {}
    /// Simulation complete, run final blocks.  Application must call on completion.
    void final();
    /// Are there scheduled events to handle?
    bool eventsPending();
    /// Returns time at next time slot. Aborts if !eventsPending()
    uint64_t nextTimeSlot();
    /// Trace signals in the model; called by application code
    void trace(VerilatedTraceBaseC* tfp, int levels, int options = 0) { contextp()->trace(tfp, levels, options); }
    /// Retrieve name of this model instance (as passed to constructor).
    const char* name() const;

    // Abstract methods from VerilatedModel
    const char* hierName() const override final;
    const char* modelName() const override final;
    unsigned threads() const override final;
    /// Prepare for cloning the model at the process level (e.g. fork in Linux)
    /// Release necessary resources. Called before cloning.
    void prepareClone() const;
    /// Re-init after cloning the model at the process level (e.g. fork in Linux)
    /// Re-allocate necessary resources. Called after cloning.
    void atClone() const;
  private:
    // Internal functions - trace registration
    void traceBaseModel(VerilatedTraceBaseC* tfp, int levels, int options);
};

#endif  // guard
