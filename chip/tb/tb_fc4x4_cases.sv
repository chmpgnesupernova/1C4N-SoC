`ifndef TB_FC4X4_UPDATED_CASES_SV
`define TB_FC4X4_UPDATED_CASES_SV
// FC application regression. External SRAM plus non-synthesizable observers.
// Classification is performed by the TB, not by the CPU.

`ifndef FC_DUT_NAME
  `define FC_DUT_NAME cpu_padded
`endif

module tb_fc4x4_cases;

    timeunit 1ns;
    timeprecision 1ps;

    localparam int W_BASE = 'h100;
    localparam int X_BASE = 'h110;
    localparam int Y_BASE = 'h120;
    localparam int T_BASE = 'h130;
    localparam int T_LAST = 'h137;

    localparam int EXPECTED_WRITES = 48;

    localparam int HALT_STABLE_CYCLES = 24;
    localparam int TIMEOUT_CYCLES     = 3000;

    logic clk   = 1'b0;
    logic rst_n = 1'b0;

    integer errors = 0;
    integer writes = 0;
    integer cycles = 0;

`ifdef SYNTHESIS
    top_if mem_if();
`else
    top_if mem_if(clk);
`endif

`ifdef POST_PNR
    `FC_DUT_NAME dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .data_bus   (mem_if.data_bus),
        .sram_adder (mem_if.sram_addr),
        .memwrite   (mem_if.memwrite),
        .inout_sw   (mem_if.inout_sw)
    );
`else
    tb_top_cpu dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .cpu_port (mem_if)
    );
`endif

    SRAM memory (
        .clk       (clk),
        .SRAM_port (mem_if)
    );

    always #30.0ns clk = ~clk;

    logic [11:0] expected [0:15];
    logic [11:0] initial_mem [0:1023];
    string expect_file;
    string vcd_file;
    string label_file;
    logic [11:0] labels [0:3];
    integer y_writes [0:15];

    function automatic int elem_addr (input int base, input int r, input int c);
        return base + 4 * ((r / 2) * 2 + (c / 2)) + (r % 2) * 2 + (c % 2);
    endfunction

    function automatic string class_name (input int k);
        case (k)
            0: return "TOP";
            1: return "BOTTOM";
            2: return "LEFT";
            default: return "RIGHT";
        endcase
    endfunction

    task automatic print_matrix (input string title, input int base);
        $display("%s", title);
        for (int r = 0; r < 4; r++) begin
            $display("    %6d %6d %6d %6d",
                $signed(memory.sram[elem_addr(base, r, 0)]),
                $signed(memory.sram[elem_addr(base, r, 1)]),
                $signed(memory.sram[elem_addr(base, r, 2)]),
                $signed(memory.sram[elem_addr(base, r, 3)]));
        end
    endtask

    always @(posedge clk) begin
        if (rst_n) begin
            if ($isunknown(mem_if.memwrite)) begin
                errors++;
                $display("[FAIL] memwrite contains X/Z at %0t", $time);
            end
            else if (mem_if.memwrite) begin
                writes++;
                if (!$isunknown(mem_if.sram_addr) && mem_if.sram_addr >= Y_BASE && mem_if.sram_addr < Y_BASE+16)
                    y_writes[mem_if.sram_addr-Y_BASE]++;
                $display("[WRITE] t=%0t addr=%03h data=%03h (%0d)",
                    $time, mem_if.sram_addr, mem_if.data_bus, $signed(mem_if.data_bus));

                if ($isunknown({mem_if.sram_addr, mem_if.inout_sw, mem_if.data_bus})) begin
                    errors++;
                    $display("[FAIL] Write bus contains X/Z");
                end
                else begin
                    if (mem_if.inout_sw !== 1'b1) begin
                        errors++;
                        $display("[FAIL] inout_sw must be 1 during a write");
                    end
                    if (mem_if.sram_addr < Y_BASE || mem_if.sram_addr > T_LAST) begin
                        errors++;
                        $display("[FAIL] Write outside %03h..%03h: %03h",
                            Y_BASE, T_LAST, mem_if.sram_addr);
                    end
                end
            end
        end
    end

    initial begin
        logic [9:0] halt_next_addr;
        bit saw_halt_read;
        int stable;
        bit halted;

        $timeformat(-9, 1, " ns", 10);

        if ($value$plusargs("VCD=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, tb_fc4x4_cases);
        end

        if (!$test$plusargs("DATA="))
            $fatal(1, "Supply +DATA=<FC firmware.hex> for external SRAM");
        if (!$value$plusargs("EXPECT=%s", expect_file))
            $fatal(1, "Missing +EXPECT file");
        $readmemh(expect_file, expected);
        if (!$value$plusargs("LABELS=%s", label_file))
            $fatal(1, "Missing +LABELS file");
        $readmemh(label_file, labels);
        for (int i=0; i<16; i++) y_writes[i]=0;
        for (int i=0; i<4; i++)
            if ($isunknown(labels[i]) || labels[i]>4) $fatal(1,"Invalid label file");

        #1ns;

        for (int i = 0; i < 16; i++) begin
            if ($isunknown(expected[i]))
                $fatal(1, "Cannot read expected values: %s", expect_file);
        end
        for (int i = 0; i < 1024; i++) begin
            if ($isunknown(memory.sram[i]))
                $fatal(1, "Uninitialized SRAM address %03h", i);
            initial_mem[i] = memory.sram[i];
        end
        if (memory.sram[0] === 12'h000)
            $fatal(1, "Missing program at address zero");

        $display("==================================================================");
        $display("FC application: Y = W * X");
        $display("==================================================================");
        print_matrix("W: rows TOP BOTTOM LEFT RIGHT", W_BASE);
        print_matrix("X: columns are images", X_BASE);

        repeat (4) @(negedge clk);
        rst_n = 1'b1;

        halted = 1'b0;
        stable = 0;
        saw_halt_read = 1'b0;
        halt_next_addr = '0;
        while (cycles < TIMEOUT_CYCLES) begin
            @(posedge clk);
            cycles++;
            // The core fetches HALT, then keeps the next PC on the SRAM pins.
            if (saw_halt_read && mem_if.memwrite === 1'b0 &&
                mem_if.inout_sw === 1'b0 && mem_if.sram_addr === halt_next_addr) begin
                stable++;
            end
            else if (mem_if.memwrite === 1'b0 && mem_if.inout_sw === 1'b0 &&
                     mem_if.sram_addr < W_BASE && mem_if.data_bus === 12'hF00) begin
                saw_halt_read = 1'b1;
                halt_next_addr = mem_if.sram_addr + 10'd1;
                stable = 0;
            end
            else begin
                saw_halt_read = 1'b0;
                stable = 0;
            end
            if (stable >= HALT_STABLE_CYCLES) begin
                halted = 1'b1;
                break;
            end
        end

        @(negedge clk);
        if (!halted)
            $fatal(1, "Timeout after %0d cycles; last address %03h",
                TIMEOUT_CYCLES, mem_if.sram_addr);

        $display("------------------------------------------------------------------");
        $display(" HALT fetch and stable address detected: after reset stopped about %0d clocks, Stop addr=%03h, Write %0d times",
            cycles - HALT_STABLE_CYCLES, mem_if.sram_addr, writes);

        for (int i = 0; i < 16; i++) begin
            if (memory.sram[Y_BASE + i] !== expected[i]) begin
                errors++;
                $display("[FAIL] SRAM[%03h] expected=%03h (%0d) actual=%03h (%0d)",
                    Y_BASE + i, expected[i], $signed(expected[i]),
                    memory.sram[Y_BASE + i], $signed(memory.sram[Y_BASE + i]));
            end
        end

        for (int i = 0; i < 1024; i++) begin
            if ((i < Y_BASE || i > T_LAST) && memory.sram[i] !== initial_mem[i]) begin
                errors++;
                $display("[FAIL] Memory changed at %03h: %03h -> %03h",
                    i, initial_mem[i], memory.sram[i]);
            end
        end

        if (writes != EXPECTED_WRITES) begin
            errors++;
            $display("[FAIL] Write count expected=%0d actual=%0d", EXPECTED_WRITES, writes);
        end

        print_matrix("Y: rows are classes, columns are images", Y_BASE);
        for (int c=0; c<4; c++) begin
            int best_score, score, best, ties, predicted;
            best_score = -2147483647;
            best=0;
            ties=0;
            for (int r=0; r<4; r++) begin
                score = $signed(memory.sram[elem_addr(Y_BASE,r,c)]);
                if (score > best_score) begin
                    best_score=score; best=r; ties=1;
                end else if (score == best_score) ties++;
            end
            predicted = (ties > 1) ? 4 : best;
            $display("IMAGE %0d: %s score=%0d expected_label=%0d", c,
                predicted == 4 ? "AMBIGUOUS" : class_name(predicted), best_score, labels[c]);
            if (predicted != labels[c]) begin
                errors++;
                $display("[FAIL] Classification mismatch for image %0d",c);
            end
        end
        for (int i=0; i<16; i++) begin
            if (y_writes[i] != 1) begin
                errors++;
                $display("[FAIL] Output %0d was written %0d times",i,y_writes[i]);
            end
        end
        $display("==================================================================");

        if (errors != 0)
            $fatal(1, "FC4X4 TEST FAILED: %0d errors", errors);

        $display("FC4X4 CASE PASS");
        $finish;
    end

endmodule
`endif
