// Video DMA unit test (spec: CLAUDE.md 10절 video_dma)
`timescale 1ns/1ps
module tb_dma;
    import soc_pkg::*;
    logic clk = 0, rst_n = 0;
    logic cam_vsync = 0, cam_valid = 0;
    logic [7:0] cam_data = '0;
    logic [9:0] reg_addr = 10'h3E4; logic reg_we = 0; logic [11:0] reg_wdata = '0, reg_rdata;
    logic m_req, m_we, m_gnt, evt_frame, evt_dma;
    logic [9:0] m_addr; logic [11:0] m_wdata;
    always #5 clk = ~clk;
    `include "tb_util.svh"
    video_dma dut (.*);

    // memory with random grant stalls
    logic [11:0] mem [0:1023];
    bit stall_en = 0;
    int n_frame = 0, n_dma = 0, n_writes = 0;
    assign m_gnt = m_req && !(stall_en && ($urandom % 3 == 0));
    always @(posedge clk) begin
        if (m_req && m_gnt) begin mem[m_addr] <= m_wdata; n_writes++; end
        if (evt_frame) n_frame++;
        if (evt_dma) n_dma++;
    end

    task automatic wr(input logic [11:0] a, input logic [11:0] d);
        @(negedge clk); reg_addr = a[9:0]; reg_we = 1; reg_wdata = d;
        @(negedge clk); reg_we = 0; reg_addr = DMA_STAT[9:0]; #1;
    endtask
    // reg_addr rests on DMA_STAT, so reg_rdata always shows the status.
    function automatic logic [3:0] stat();
        return reg_rdata[3:0];
    endfunction
    // send a frame of n words with value base+i, valid gaps random
    task automatic frame(input int n, input logic [7:0] base);
        @(negedge clk); cam_vsync = 1; @(negedge clk); cam_vsync = 0;
        for (int i = 0; i < n; i++) begin
            repeat ($urandom % 3) @(negedge clk);
            cam_valid = 1; cam_data = base + 8'(i);
            @(negedge clk); cam_valid = 0;
        end
    endtask
    task automatic wait_dma();
        int t = 0;
        while (stat() & 4'b0010) begin @(negedge clk); t++; if (t > 2000) break; end
        @(negedge clk);
    endtask

    initial begin
        repeat (2) @(negedge clk); rst_n = 1;
        check(stat() == 0, "reset status 0");
        wr(DMA_DST, 12'h300);
        check(stat() == 0, "DMA_DST without a frame is ignored");
        frame(127, 8'h10);
        check(stat() == 0 && n_frame == 0, "127 words: not full");
        frame(128, 8'h20);                 // vsync restarts: full 128 words
        @(negedge clk);
        check(stat() == 4'b0001 && n_frame == 1, "128 words: FULL, one FRAME event");
        // extra valid after full is ignored
        cam_valid = 1; cam_data = 8'hEE; @(negedge clk); cam_valid = 0;
        // out of range destinations
        wr(DMA_DST, 12'h1FF);
        check(stat() == 4'b1001, "dst 0x1FF -> ERR, still FULL");
        wr(DMA_STAT, 12'h008);
        check(stat() == 4'b0001, "ERR cleared by writing 1");
        wr(DMA_DST, 12'h341);
        check(stat() == 4'b1001, "dst 0x341 (end 0x3C1) -> ERR");
        wr(DMA_STAT, 12'h008);
        // valid transfer with stalls
        stall_en = 1; n_writes = 0;
        wr(DMA_DST, 12'h340);
        check((stat() & 4'b0010) != 0, "BUSY after DMA_DST");
        // a new frame during the transfer is dropped (OVF)
        frame(128, 8'h40);
        wait_dma();
        @(negedge clk);
        check(stat() == 4'b0100, "after transfer: FULL=0 BUSY=0, OVF=1 from dropped frame");
        check(n_dma == 1 && n_writes == 128, $sformatf("one DMA event, 128 writes (%0d)", n_writes));
        for (int i = 0; i < 128; i++)
            check(mem[10'h340 + 10'(i)] == {4'h0, 8'h20 + 8'(i)}, $sformatf("word %0d", i));
        wr(DMA_STAT, 12'h004);
        check(stat() == 0, "OVF cleared");
        // flush
        frame(128, 8'h60);
        @(negedge clk);
        check(stat() == 4'b0001 && n_frame == 2, "second frame full");
        wr(DMA_STAT, 12'h001);
        check(stat() == 0, "flush empties buffer");
        frame(128, 8'h80);
        @(negedge clk);
        stall_en = 0;
        wr(DMA_DST, 12'h200);
        wait_dma();
        check(mem[10'h200] == 12'h080 && mem[10'h27F] == 12'h0FF, "transfer to 0x200 after flush");
        check(n_dma == 2, "two DMA events total");
        finish_test("dma");
    end
endmodule
