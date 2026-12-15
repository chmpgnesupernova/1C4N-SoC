// Top interface between real cpu and virtual SRAM.
// clk and clocking block declaration are passed by Macro SYNTHESIS.
// Make sure the instr port is padded by inout, because this CPU is based on the Von Neumann Architecture.
interface top_if
`ifndef SYNTHESIS
(input bit clk)
`endif
;
`ifndef SYNTHESIS
    timeunit 1ns;
    timeprecision 1ps;
`endif
    import top_pkg::*;
    
    wire bus_t      data_bus;
    sram_addr_t     sram_addr;
    logic           irq;                // 인터럽트 요청 (CPU 입력)
    logic           memwrite;

    modport CPU_if (
        inout data_bus,
        output sram_addr,
        output memwrite,
        input  irq
    );

    modport SRAM_if (
        inout data_bus,
        input sram_addr,
        input memwrite
    );

`ifndef SYNTHESIS
`ifndef GATE_SIM
    clocking cb_cpu @(posedge clk);
        default input #3.5ns output #0.5ns;
        output memwrite;
        output sram_addr;
        inout data_bus;
    endclocking  
`endif
`endif
endinterface
