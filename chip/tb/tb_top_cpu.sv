// Pre-PnR pad substitute for both the RTL and the synthesized core.
module tb_top_cpu (
    input logic clk, rst_n,
    top_if.CPU_if cpu_port
);
    wire [11:0] data_in, data_out;

    top_cpu_synth cpu (
        .clk(clk), .rst_n(rst_n),
        .data_in(data_in), .data_out(data_out),
        .sram_addr(cpu_port.sram_addr),
        .memwrite(cpu_port.memwrite), .inout_sw(cpu_port.inout_sw)
    );

    Buffer_InOut buffer_cpu (
        .switch(cpu_port.inout_sw),
        .DATA(data_out), .IMM(data_in), .SRAM_Bus(cpu_port.data_bus)
    );
endmodule
