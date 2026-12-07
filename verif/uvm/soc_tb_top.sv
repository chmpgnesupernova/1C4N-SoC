// UVM top: soc_top 과 인터페이스 연결, 데이터 로드, run_test
//   +BOOTROM +FLASH (메모리 모델), +FRAMES=<frames.hex> +LABELS=<labels.hex>, +UVM_TESTNAME
`timescale 1ns/1ps
module soc_tb_top;
    import uvm_pkg::*;
    import soc_uvm_pkg::*;
    logic clk = 0, rst_n = 0;
    always #32.5 clk = ~clk;

    cam_if  cam  (clk);
    gpio_if gpio (clk);
    bus_if  bus  (clk);

    soc_top dut (
        .clk, .rst_n,
        .cam_vsync(cam.vsync), .cam_valid(cam.valid), .cam_data(cam.data),
        .gpio_out(gpio.out), .gpio_in(gpio.in)
    );

    assign bus.dma_wr   = dut.u_sbc.dma_gnt;
    assign bus.dma_addr = dut.u_sbc.dma_addr;
    assign bus.dma_data = dut.u_sbc.dma_wdata;
    assign bus.dma_done = dut.u_dma.evt_dma;
    assign bus.rst_n    = rst_n;

    initial begin
        string f;
        bit [7:0] fr [N_IMG_DATA * 128];
        int lb [N_IMG_DATA];
        if ($value$plusargs("FRAMES=%s", f)) $readmemh(f, g_frames);
        if ($value$plusargs("LABELS=%s", f)) $readmemh(f, g_labels);
        uvm_config_db #(virtual cam_if)::set(null, "*", "cam_vif", cam);
        uvm_config_db #(virtual gpio_if)::set(null, "*", "gpio_vif", gpio);
        uvm_config_db #(virtual bus_if)::set(null, "*", "bus_vif", bus);
        repeat (4) @(negedge clk);
        rst_n = 1;
    end
    initial run_test();
endmodule
