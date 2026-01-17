#include "Vtb_tdaqec_fpga_top.h"
#include "verilated.h"

// Verilator harness for tb_tdaqec_fpga_top testbench.
// The SystemVerilog testbench drives all stimuli and calls $finish.
// This C++ main simply advances simulation time until $finish.

vluint64_t main_time = 0;

double sc_time_stamp() { return main_time; }

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);

    Vtb_tdaqec_fpga_top* top = new Vtb_tdaqec_fpga_top{"tb_tdaqec_fpga_top"};

    while (!Verilated::gotFinish()) {
        top->eval();
        ++main_time;
    }

    delete top;
    return 0;
}
