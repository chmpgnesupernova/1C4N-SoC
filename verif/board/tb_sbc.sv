// System Bus Controller unit test (spec: CLAUDE.md 10절 sys_bus_ctrl)
`timescale 1ns/1ps
module tb_sbc;
    import soc_pkg::*;
    logic clk = 0, rst_n = 0;
    logic [9:0] h_addr = '0;
    logic h_we = 0, bus_err_set = 0, boot, host_rst;
    logic [11:0] h_wdata = '0, h_rdata;
    logic [9:0] reg_addr; logic reg_we; logic [11:0] reg_wdata, reg_rdata_dev;
    logic [9:0] ram_addr; logic ram_we; logic [11:0] ram_wdata, ram_rdata;
    logic [11:0] fl_addr, fl_rdata;
    logic dma_req = 0, dma_we = 1, dma_gnt, cc_req = 0, cc_we = 0, cc_gnt, ccf_req = 0, ccf_gnt;
    logic [9:0] dma_addr = 10'h250, cc_addr = 10'h251;
    logic [11:0] dma_wdata = 12'h0D0, cc_wdata = '0, ccf_addr = 12'h123;
    always #5 clk = ~clk;
    `include "tb_util.svh"

    // a fake device at 0x3F8 returning a constant
    assign reg_rdata_dev = (reg_addr == 10'h3F8) ? 12'h5A5 : 12'h000;

    sys_bus_ctrl dut (.*);
    sram_async #(.AW(10)) u_ram (.clk, .addr(ram_addr), .rdata(ram_rdata), .we(ram_we), .wdata(ram_wdata));
    flash u_fl (.addr(fl_addr), .rdata(fl_rdata));

    int rst_pulses = 0;
    always @(posedge clk) if (host_rst) rst_pulses++;

    task automatic wr(input logic [9:0] a, input logic [11:0] d);
        @(negedge clk); h_addr = a; h_we = 1; h_wdata = d;
        @(negedge clk); h_we = 0; h_addr = 10'h000;
    endtask
    task automatic rd(input logic [9:0] a, output logic [11:0] d);   // one-cycle read
        @(negedge clk); h_addr = a; h_we = 0; #1 d = h_rdata;
        @(negedge clk); h_addr = 10'h000;
    endtask

    initial begin
        logic [11:0] d;
        for (int i = 0; i < 16; i++) u_fl.mem[12'h100 + i] = 12'h700 + 12'(i);
        u_fl.mem[12'h123] = 12'hC0C;
        repeat (2) @(negedge clk); rst_n = 1;

        // Shared RAM
        wr(10'h200, 12'h111); wr(10'h3BF, 12'h3BF);
        rd(10'h200, d); check(d == 12'h111, "shared 0x200 readback");
        rd(10'h3BF, d); check(d == 12'h3BF, "shared 0x3BF readback");
        check(u_ram.mem[10'h200] == 12'h111, "write reached Shared RAM");

        // BOOT_CTRL
        rd(BOOT_CTRL[9:0], d); check(d == 12'h001, "BOOT resets to 1");
        @(negedge clk); bus_err_set = 1; @(negedge clk); bus_err_set = 0;
        rd(BOOT_CTRL[9:0], d); check(d == 12'h003, "BUS_ERR set");
        wr(BOOT_CTRL[9:0], 12'h003);       // bit0=1: no BOOT change, bit1: clear BUS_ERR
        rd(BOOT_CTRL[9:0], d); check(d == 12'h001, "BUS_ERR cleared by writing 1, BOOT kept");
        check(rst_pulses == 0, "no host reset yet");
        wr(BOOT_CTRL[9:0], 12'h000);
        @(negedge clk);
        check(rst_pulses == 1, "BOOT 1->0 gives one host reset pulse");
        rd(BOOT_CTRL[9:0], d); check(d == 12'h000, "BOOT now 0");
        wr(BOOT_CTRL[9:0], 12'h000); wr(BOOT_CTRL[9:0], 12'h001);
        rd(BOOT_CTRL[9:0], d);
        check(d == 12'h000 && rst_pulses == 1, "BOOT stays 0, no second pulse");

        // Flash registers
        wr(FLASH_ADDR[9:0], 12'h100);
        for (int i = 0; i < 4; i++) begin
            rd(FLASH_DATA[9:0], d);
            check(d == 12'h700 + 12'(i), $sformatf("FLASH_DATA word %0d", i));
        end
        rd(FLASH_ADDR[9:0], d); check(d == 0, "FLASH_ADDR is write-only (reads 0)");
        // back-to-back reads (LW takes one data cycle, but test two consecutive cycles)
        @(negedge clk); h_addr = FLASH_DATA[9:0]; #1 d = h_rdata;
        check(d == 12'h704, "consecutive read 4");
        @(negedge clk); #1 d = h_rdata; check(d == 12'h705, "consecutive read 5");
        @(negedge clk); h_addr = 0;

        // Register bus
        @(negedge clk); h_addr = 10'h3F8; h_we = 1; h_wdata = 12'h777; #1;
        check(reg_we && reg_addr == 10'h3F8 && reg_wdata == 12'h777, "reg bus write strobe");
        h_we = 0; #1 check(!reg_we && h_rdata == 12'h5A5, "device read data returned");
        h_addr = 10'h250; h_we = 1; #1 check(!reg_we, "shared write is not a register write");
        @(negedge clk); h_we = 0;
        rd(10'h3C4 + 10'd60, d); check(d == 0, "unused register reads 0");

        // Shared RAM arbitration
        @(negedge clk); h_addr = 10'h000; dma_req = 1; #1;
        check(dma_gnt, "DMA granted when host idle (fetch address)");
        h_addr = 10'h260; #1 check(!dma_gnt, "DMA blocked during host shared access");
        h_addr = 10'h3E4; #1 check(dma_gnt, "host MMIO access does not block Shared RAM");
        @(negedge clk); dma_req = 0; h_addr = 0;
        check(u_ram.mem[10'h250] == 12'h0D0, "DMA write reached RAM");

        // Flash arbitration
        @(negedge clk); ccf_req = 1; #1;
        check(ccf_gnt && fl_rdata == 12'hC0C, "CC flash read granted with its address");
        h_addr = FLASH_DATA[9:0]; #1 check(!ccf_gnt, "CC flash blocked by host FLASH_DATA read");
        h_we = 1; #1 check(ccf_gnt, "write to FLASH_DATA is not a flash read");
        @(negedge clk); h_we = 0; ccf_req = 0; h_addr = 0;
        finish_test("sbc");
    end
endmodule
