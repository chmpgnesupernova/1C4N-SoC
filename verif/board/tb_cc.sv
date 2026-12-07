// Cluster Controller + Worker nodes unit test (spec: CLAUDE.md 10절 cluster_ctrl)
// +FLASH=build/board/cc_flash.hex  +WIMG=build/board/cc_worker.hex
`timescale 1ns/1ps
module tb_cc;
    import soc_pkg::*;
    logic clk = 0, rst_n = 0;
    logic [9:0] reg_addr = 10'h3F4; logic reg_we = 0; logic [11:0] reg_wdata = '0, reg_rdata;
    logic f_req, f_gnt; logic [11:0] f_addr, f_rdata, fl_addr;
    logic m_req, m_we, m_gnt; logic [9:0] m_addr; logic [11:0] m_wdata, m_rdata;
    logic wrst_n, l_we; logic [9:0] l_addr; logic [11:0] l_wdata [4], l_rdata [4];
    logic [3:0] done_wr;
    logic evt_cluster;
    logic h_valid = 0;
    logic [9:0] ram_addr; logic ram_we; logic [11:0] ram_wdata;
    logic unused_b, unused_we; logic [11:0] unused_wd;
    always #5 clk = ~clk;
    `include "tb_util.svh"

    cluster_ctrl dut (.*);
    for (genvar k = 0; k < 4; k++) begin : g_w
        worker_node u_w (.clk, .wrst_n, .cc_addr(l_addr), .cc_we(l_we), .cc_wdata(l_wdata[k]),
                         .cc_rdata(l_rdata[k]), .done_wr(done_wr[k]));
    end
    flash u_fl (.addr(fl_addr), .rdata(f_rdata));
    shared_arb #(.AW(12)) u_farb (.clk, .rst_n, .h_valid(1'b0), .h_addr('0), .h_we(1'b0), .h_wdata('0),
        .a_req(f_req), .a_addr(f_addr), .a_we(1'b0), .a_wdata('0), .a_gnt(f_gnt),
        .b_req(1'b0), .b_addr('0), .b_we(1'b0), .b_wdata('0), .b_gnt(unused_b),
        .m_addr(fl_addr), .m_we(unused_we), .m_wdata(unused_wd));
    // Host randomly occupies Shared RAM (reads of 0x200) to stall the CC
    bit host_noise = 0;
    always @(negedge clk) h_valid = host_noise && ($urandom % 4 == 0);
    shared_arb #(.AW(10)) u_rarb (.clk, .rst_n, .h_valid, .h_addr(10'h200), .h_we(1'b0), .h_wdata('0),
        .a_req(1'b0), .a_addr('0), .a_we(1'b0), .a_wdata('0), .a_gnt(),
        .b_req(m_req), .b_addr(m_addr), .b_we(m_we), .b_wdata(m_wdata), .b_gnt(m_gnt),
        .m_addr(ram_addr), .m_we(ram_we), .m_wdata(ram_wdata));
    sram_async #(.AW(10)) u_ram (.clk, .addr(ram_addr), .rdata(m_rdata), .we(ram_we), .wdata(ram_wdata));

    logic [11:0] wimg [0:1023];
    int n_evt = 0, n_partial_writes = 0;
    always @(posedge clk) begin
        if (evt_cluster) n_evt++;
        if (ram_we && ram_addr >= 10'h380) n_partial_writes++;
        if (wrst_n && dut.state != CC_RUN) begin errors++; $display("[FAIL] workers out of reset outside RUN"); end
    end

    task automatic wr(input logic [11:0] a, input logic [11:0] d);
        @(negedge clk); reg_addr = a[9:0]; reg_we = 1; reg_wdata = d;
        @(negedge clk); reg_we = 0; reg_addr = CC_STAT[9:0]; #1;
    endtask
    function automatic logic [3:0] stat(); return reg_rdata[3:0]; endfunction
    task automatic wait_idle(input int limit);
        int t = 0;
        while (stat() & 4'b0010) begin @(negedge clk); t++; if (t > limit) break; end
        @(negedge clk);
    endtask

    initial begin
        string f;
        if (!$value$plusargs("WIMG=%s", f)) $fatal(1, "+WIMG missing");
        $readmemh(f, wimg);
        for (int i = 0; i < 128; i++) u_ram.mem[10'h300 + 10'(i)] = 12'(i * 7);
        repeat (2) @(negedge clk); rst_n = 1; @(negedge clk);
        check(stat() == 0, "reset status 0");

        wr(CC_START, 12'h005);
        check(stat() == 0, "CC_START before LOAD is ignored");

        // LOAD
        wr(CC_PROG, 12'h400);
        check(stat() == 4'b0010, "LOAD: BUSY, not LOADED");
        wr(CC_START, 12'h005);              // ignored while busy
        wait_idle(5000);
        check(stat() == 4'b0001, "LOADED after LOAD");
        for (int i = 0; i < 514; i++)
            if (g_w[0].u_w.u_lsram.mem[i] != wimg[i])
                check(0, $sformatf("worker 0 Local SRAM word %0d", i));
        check(g_w[3].u_w.u_lsram.mem[10'h201] == 12'h456, "worker 3 got the image tail");
        check(n_evt == 0, "LOAD gives no interrupt");

        // Frame
        host_noise = 1;
        wr(CC_FRAME, 12'h300);
        wr(CC_START, 12'h02A);
        wait_idle(20000);
        check(stat() == 4'b0101, "DONE and LOADED after frame");
        check(n_evt == 1, "one CLUSTER event");
        check(g_w[0].u_w.u_lsram.mem[10'h3F0] == 12'd0, "worker 0 tile_id");
        check(g_w[0].u_w.u_lsram.mem[10'h3F1] == 12'h02A, "worker 0 frame_id");
        check(g_w[0].u_w.u_lsram.mem[10'h37F] == 12'(127 * 7), "worker 0 frame word 127");
        check(g_w[1].u_w.u_lsram.mem[10'h3F0] == 12'd1, "worker 1 tile_id");
        check(g_w[1].u_w.u_lsram.mem[10'h3F1] == 12'h02A, "worker 1 frame_id");
        check(g_w[1].u_w.u_lsram.mem[10'h37F] == 12'(127 * 7), "worker 1 frame word 127");
        check(g_w[2].u_w.u_lsram.mem[10'h3F0] == 12'd2, "worker 2 tile_id");
        check(g_w[2].u_w.u_lsram.mem[10'h3F1] == 12'h02A, "worker 2 frame_id");
        check(g_w[2].u_w.u_lsram.mem[10'h37F] == 12'(127 * 7), "worker 2 frame word 127");
        check(g_w[3].u_w.u_lsram.mem[10'h3F0] == 12'd3, "worker 3 tile_id");
        check(g_w[3].u_w.u_lsram.mem[10'h3F1] == 12'h02A, "worker 3 frame_id");
        check(g_w[3].u_w.u_lsram.mem[10'h37F] == 12'(127 * 7), "worker 3 frame word 127");
        for (int k = 0; k < 4; k++)
            for (int j = 0; j < 16; j++)
                check(u_ram.mem[10'h380 + 10'(16 * k + j)] == 12'(j * 7 + k + 12'h02A),
                      $sformatf("partial worker %0d word %0d = %03h", k, j, u_ram.mem[10'h380 + 10'(16 * k + j)]));
        wr(CC_STAT, 12'h004);
        check(stat() == 4'b0001, "DONE cleared by writing 1");

        // Second frame, DONE auto clear on start
        for (int i = 0; i < 128; i++) u_ram.mem[10'h300 + 10'(i)] = 12'(1000 + i);
        wr(CC_START, 12'h003);
        wait_idle(20000);
        check(u_ram.mem[10'h380 + 10'(16 * 2 + 5)] == 12'(1005 + 2 + 3), "second frame result");
        check(n_evt == 2, "second CLUSTER event");

        // TIMEOUT with a firmware that never writes DONE
        host_noise = 0;
        wr(CC_PROG, 12'h800);
        wait_idle(5000);
        check(stat() == 4'b0101, "reloaded (DONE from last frame still set)");
        for (int i = 10'h380; i < 10'h3C0; i++) u_ram.mem[i] = 12'hEEE;
        n_partial_writes = 0;
        wr(CC_START, 12'h004);
        check(stat() == 4'b0011, "start clears DONE");
        wait_idle(70000);
        check(stat() == 4'b1001, "TIMEOUT set, BUSY cleared");
        check(n_evt == 3, "CLUSTER event on timeout");
        check(n_partial_writes == 0 && u_ram.mem[10'h380] == 12'hEEE, "no partial results on timeout");
        wr(CC_STAT, 12'h008);
        check(stat() == 4'b0001, "TIMEOUT cleared");
        finish_test("cc");
    end

    // the timeout must fire after CC_TIMEOUT cycles of RUN, not earlier
    int run_cycles = 0;
    always @(posedge clk) begin
        if (dut.state == CC_RUN) run_cycles++;
        else if (run_cycles != 0) begin
            if (dut.timeout_bit && run_cycles != CC_TIMEOUT) begin
                errors++; $display("[FAIL] timeout after %0d RUN cycles", run_cycles);
            end
            run_cycles = 0;
        end
    end
endmodule
