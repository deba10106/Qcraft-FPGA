#include "Vtb_tdaqec_core.h"
#include "verilated.h"

// Simple Verilator harness for the tb_tdaqec_core testbench.
// The SystemVerilog testbench drives clock, reset, and stimuli
// and calls $finish when done. This C++ main simply advances
// simulation time and evaluates the design until $finish.

vluint64_t main_time = 0;

double sc_time_stamp() { return main_time; }

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);

    Vtb_tdaqec_core* top = new Vtb_tdaqec_core;

    while (!Verilated::gotFinish()) {
        top->eval();
        ++main_time;
    }

    delete top;
    return 0;
}
