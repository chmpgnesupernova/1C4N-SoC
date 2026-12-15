// shared_arb unit test: Host priority, round robin, data routing
`timescale 1ns/1ps
module tb_arb;
    logic clk = 0, rst_n = 0;
    logic h_valid = 0, h_we = 0, a_req = 0, a_we = 0, b_req = 0, b_we = 0;
    logic [9:0] h_addr = '0, a_addr = 10'h111, b_addr = 10'h222, m_addr;
    logic [11:0] h_wdata = 12'hAAA, a_wdata = 12'h0A0, b_wdata = 12'h0B0, m_wdata;
    logic a_gnt, b_gnt, m_we;
    always #5 clk = ~clk;
    `include "tb_util.svh"
    shared_arb #(.AW(10)) dut (.*);
    int na = 0, nb = 0;
    always @(posedge clk) begin
        if (a_gnt) na++;
        if (b_gnt) nb++;
        if (a_gnt && b_gnt) begin errors++; $display("[FAIL] double grant"); end
        if (h_valid && (a_gnt || b_gnt)) begin errors++; $display("[FAIL] grant during host"); end
    end
    initial begin
        repeat (2) @(negedge clk); rst_n = 1;
        @(negedge clk); a_req = 1; #1;
        check(a_gnt && m_addr == 10'h111 && !m_we, "A alone granted, A address");
        a_we = 1; #1 check(m_we && m_wdata == 12'h0A0, "A write routed");
        h_valid = 1; h_addr = 10'h300; h_we = 0; #1;
        check(!a_gnt && m_addr == 10'h300 && !m_we, "host wins, host address, no write");
        h_we = 1; #1 check(m_we && m_wdata == 12'hAAA, "host write routed");
        @(negedge clk); h_valid = 0; h_we = 0; a_we = 0; b_req = 1;
        na = 0; nb = 0;
        repeat (20) @(negedge clk);
        check(na == 10 && nb == 10, $sformatf("round robin 10/10, got %0d/%0d", na, nb));
        a_req = 0; #1 check(b_gnt && m_addr == 10'h222, "B alone granted");
        finish_test("arb");
    end
endmodule
