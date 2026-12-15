// Interrupt Controller unit test (spec: CLAUDE.md 10절 intc)
`timescale 1ns/1ps
module tb_intc;
    import soc_pkg::*;
    logic clk = 0, rst_n = 0;
    logic [2:0] evt = '0;
    logic [9:0] reg_addr = '0;
    logic reg_we = 0;
    logic [11:0] reg_wdata = '0, reg_rdata;
    logic irq;
    always #5 clk = ~clk;
    `include "tb_util.svh"
    intc dut (.*);

    task automatic wr(input logic [11:0] a, input logic [11:0] d);
        @(negedge clk); reg_addr = a[9:0]; reg_we = 1; reg_wdata = d;
        @(negedge clk); reg_we = 0;
    endtask
    task automatic expect_rd(input logic [11:0] a, input logic [11:0] exp, input string msg);
        reg_addr = a[9:0]; #1;
        check(reg_rdata == exp, $sformatf("%s (read %03h, expected %03h)", msg, reg_rdata, exp));
    endtask
    task automatic pulse(input int src);
        @(negedge clk); evt[src] = 1; @(negedge clk); evt[src] = 0;
    endtask

    initial begin
        repeat (2) @(negedge clk); rst_n = 1;
        check(irq == 0, "reset: no irq"); expect_rd(IC_VECTOR, 0, "reset: vector 0");
        pulse(1);
        check(irq == 0, "pending but disabled: no irq");
        expect_rd(IC_VECTOR, 0, "disabled source not in vector");
        wr(IC_ENABLE, 12'h7);
        expect_rd(IC_ENABLE, 12'h7, "IC_ENABLE readback");
        check(irq == 1, "DMA pending -> irq"); expect_rd(IC_VECTOR, IRQ_DMA_VEC, "DMA pending -> vector 0x1F4");
        pulse(2);
        expect_rd(IC_VECTOR, IRQ_DMA_VEC, "DMA has priority over CLUSTER");
        pulse(0);
        expect_rd(IC_VECTOR, IRQ_FRAME_VEC, "FRAME has top priority");
        wr(IC_CLR_FRAME, 0);
        expect_rd(IC_VECTOR, IRQ_DMA_VEC, "clear FRAME -> DMA");
        wr(IC_CLR_DMA, 0);
        expect_rd(IC_VECTOR, IRQ_CLUSTER_VEC, "clear DMA -> CLUSTER");
        wr(IC_ENABLE, 12'h3);
        check(irq == 0, "CLUSTER disabled -> no irq"); expect_rd(IC_VECTOR, 0, "CLUSTER disabled -> vector 0");
        wr(IC_ENABLE, 12'h7);
        check(irq == 1, "re-enable shows held CLUSTER pending");
        // clear and new event in the same cycle: event wins
        @(negedge clk); reg_addr = IC_CLR_CL[9:0]; reg_we = 1; evt[2] = 1;
        @(negedge clk); reg_we = 0; evt[2] = 0;
        expect_rd(IC_VECTOR, IRQ_CLUSTER_VEC, "event wins over same-cycle clear");
        wr(IC_CLR_CL, 0);
        check(irq == 0, "all cleared");
        expect_rd(12'h3C0, 0, "other address reads 0");
        finish_test("intc");
    end
endmodule
