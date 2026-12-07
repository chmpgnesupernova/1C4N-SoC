// CPU program runner for RTL compare against the ISS (sw/tools/iss.py).
//   +PROG=<hex>      1024-word memory image
//   +IRQ=<file>      optional, lines "start end": irq = 1 for cycles [start, end)
//   +RES=<file>      result file (same format as iss.py --result)
//   +MAXCYC=<n>      cycle limit (default 200000)
// Cycle 0 is the first cycle after reset release. Memory is asynchronous read,
// synchronous write, like the board SRAM. Clock 65 ns (chip sign-off period).
`timescale 1ns/1ps
module tb_top_cpu_check;
    logic        clk = 1'b0, rst_n = 1'b0, irq = 1'b0;
    logic [11:0] data_in, data_out;
    logic [9:0]  sram_addr;
    logic        memwrite;
    logic [11:0] mem [0:1023];

    top_cpu_synth dut (.*);

    assign data_in = mem[sram_addr];
    always #32.5 clk = ~clk;

    int cyc = 0, maxcyc = 200000, fd, n_iv = 0;
    int iv_s [0:255], iv_e [0:255];
    string prog, irqf, resf;
    bit running = 1'b0;

    function automatic bit irq_at(int c);
        for (int k = 0; k < n_iv; k++)
            if (c >= iv_s[k] && c < iv_e[k]) return 1'b1;
        return 1'b0;
    endfunction

    initial begin
        int a, b, r;
        for (int k = 0; k < 1024; k++) mem[k] = '0;
        if (!$value$plusargs("PROG=%s", prog)) $fatal(1, "+PROG missing");
        $readmemh(prog, mem);
        if (!$value$plusargs("RES=%s", resf)) resf = "rtl_result.txt";
        void'($value$plusargs("MAXCYC=%d", maxcyc));
        if ($value$plusargs("IRQ=%s", irqf)) begin
            fd = $fopen(irqf, "r");
            if (fd == 0) $fatal(1, "cannot open %s", irqf);
            while (!$feof(fd)) begin
                r = $fscanf(fd, "%d %d\n", a, b);
                if (r == 2) begin iv_s[n_iv] = a; iv_e[n_iv] = b; n_iv++; end
                else break;
            end
            $fclose(fd);
        end
        fd = $fopen(resf, "w");
        repeat (3) @(posedge clk);
        @(negedge clk);
        rst_n   = 1'b1;
        running = 1'b1;
        irq     = irq_at(0);
    end

    // Count cycles on each rising edge; memory writes happen at that edge.
    always @(posedge clk) if (running) begin
        if (memwrite) mem[sram_addr] <= data_out;
        cyc <= cyc + 1;
    end

    // Sample the stable mid-cycle state.
    always @(negedge clk) if (running) begin
        irq = irq_at(cyc);
        if (memwrite)
            $fdisplay(fd, "W %0d %03h %03h", cyc, sram_addr, data_out);
        // MMULSW product phases must keep an instruction address on the bus.
        if (dut.core.instr[11:4] == 8'h82 && !memwrite && sram_addr[9])
            $fatal(1, "cycle %0d: MMULSW drives data address %03h without a write", cyc, sram_addr);
        if (dut.core.instr[11:8] >= 4'hA) begin
            for (int i = 1; i <= 15; i++)
                $fdisplay(fd, "R %0d %03h", i, dut.regfile.rf[i]);
            $fdisplay(fd, "H %0d", cyc);
            $fclose(fd);
            $finish;
        end
        if (cyc >= maxcyc) begin
            $fdisplay(fd, "TIMEOUT %0d", cyc);
            $fclose(fd);
            $fatal(1, "no HALT within %0d cycles", maxcyc);
        end
    end
endmodule
