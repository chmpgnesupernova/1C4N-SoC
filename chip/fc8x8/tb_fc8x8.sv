// =============================================================================
// tb_fc8x8 : 8x8 행렬 연산 어플리케이션 테스트벤치
//            Y = floor((W * X + C - B) / 4)   (W, X, C, B, Y 모두 8x8)
//
//  - 칩 밖에는 SRAM(tb/SRAM.sv)만 둔다. 나머지는 관찰/비교용 코드뿐이다.
//  - DUT 내부 신호를 보지 않고 핀(addr, data_bus, memwrite, inout_sw)만 본다.
//    -> RTL / 합성 넷리스트 / P&R 넷리스트(+SDF)에 같은 파일을 그대로 쓴다.
//  - 사례(dense_int, smoothing ...)마다 펌웨어와 정답 파일만 바꿔서 실행한다.
//    펌웨어/정답은 fc8x8/generate.py 가 fc8x8/cases/ 에 생성.
//  - DUT 구성은 팀 tb(tb_fc4x4_cases.sv, walsh8x8/tb_walsh8x8.sv)와 같다.
//
//  컴파일 옵션 (fc8x8/run.sh 가 모드별로 지정)
//    (기본)              : tb_top_cpu 래퍼 (RTL 또는 합성 넷리스트 top_cpu_synth)
//    +define+POST_PNR    : Nitro 패드 포함 넷리스트. 모듈명은 +define+FC_DUT_NAME=<이름> (기본 cpu_padded)
//  실행 옵션
//    +DATA=<firmware.hex>    (SRAM.sv 가 읽음)
//    +EXPECT=<expected.hex>  정답 Y 64워드
//    +CASE=<이름>            로그 표시용
//    +VERBOSE                SRAM 쓰기 320회를 모두 출력
//    +VCD=<파일>             파형 저장
//
//  로그 메시지는 시뮬레이터 콘솔에서 글자가 깨지지 않도록 영어로 출력한다.
// =============================================================================
`ifndef FC_DUT_NAME
  `define FC_DUT_NAME cpu_padded
`endif

module tb_fc8x8;

    timeunit 1ns;
    timeprecision 1ps;

    // ---- 메모리 맵 (program/fc8x8_gen.py 와 같아야 함) -----------------------
    localparam int W_BASE = 'h100;      // 가중치   64워드
    localparam int X_BASE = 'h140;      // 입력     64워드
    localparam int C_BASE = 'h180;      // 더하는 값 64워드
    localparam int B_BASE = 'h1C0;      // 빼는 값   64워드
    localparam int Y_BASE = 'h200;      // 결과     64워드
    localparam int T_LAST = 'h24F;      // 임시 T0~T3 (0x240~0x24F) 끝

    // 출력 블록 16개 x (MMULSW 4회 x 4워드 + MSWX1 4워드)
    localparam int EXPECTED_WRITES = 320;

    // HALT(0xF00)를 읽은 뒤 주소가 이만큼 그대로면 정지로 판단 (팀 tb 와 같은 방식)
    localparam int HALT_STABLE_CYCLES = 24;
    // 정상 실행은 약 3,220클럭
    localparam int TIMEOUT_CYCLES     = 8000;

    logic clk   = 1'b0;
    logic rst_n = 1'b0;

    integer errors = 0;
    integer writes = 0;
    integer cycles = 0;
    bit     verbose = 1'b0;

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

    // 65ns 주기 = 16.67MHz
    always #32.5ns clk = ~clk;

    // ---- 정답 / 초기 메모리 사본 ---------------------------------------------
    logic [11:0] expected [0:63];
    logic [11:0] initial_mem [0:1023];
    string expect_file;
    string case_name;
    string vcd_file;

    // 8x8 행렬의 (r,c) 원소 주소: 2x2 블록 순서(블록 행 우선), 블록 안은 행 우선
    function automatic int elem_addr (input int base, input int r, input int c);
        return base + 4 * ((r / 2) * 4 + (c / 2)) + (r % 2) * 2 + (c % 2);
    endfunction

    task automatic print_matrix (input string title, input int base);
        $display("%s", title);
        for (int r = 0; r < 8; r++) begin
            $display("    %6d %6d %6d %6d %6d %6d %6d %6d",
                $signed(memory.sram[elem_addr(base, r, 0)]),
                $signed(memory.sram[elem_addr(base, r, 1)]),
                $signed(memory.sram[elem_addr(base, r, 2)]),
                $signed(memory.sram[elem_addr(base, r, 3)]),
                $signed(memory.sram[elem_addr(base, r, 4)]),
                $signed(memory.sram[elem_addr(base, r, 5)]),
                $signed(memory.sram[elem_addr(base, r, 6)]),
                $signed(memory.sram[elem_addr(base, r, 7)]));
        end
    endtask

    // ---- 버스 감시: SRAM 이 실제로 쓰는 순간(클럭 상승)을 그대로 본다 ----------
    always @(posedge clk) begin
        if (rst_n) begin
            if ($isunknown(mem_if.memwrite)) begin
                errors++;
                $display("[FAIL] memwrite is X/Z: time=%0t", $time);
            end
            else if (mem_if.memwrite) begin
                writes++;
                if (verbose)
                    $display("[WRITE] t=%0t addr=%03h data=%03h (%0d)",
                        $time, mem_if.sram_addr, mem_if.data_bus, $signed(mem_if.data_bus));

                if ($isunknown({mem_if.sram_addr, mem_if.inout_sw, mem_if.data_bus})) begin
                    errors++;
                    $display("[FAIL] X/Z on bus during write: time=%0t", $time);
                end
                else begin
                    if (mem_if.inout_sw !== 1'b1) begin
                        errors++;
                        $display("[FAIL] inout_sw is not 1 during write: time=%0t", $time);
                    end
                    if (mem_if.sram_addr < Y_BASE || mem_if.sram_addr > T_LAST) begin
                        errors++;
                        $display("[FAIL] write outside %03h-%03h: addr=%03h",
                            Y_BASE, T_LAST, mem_if.sram_addr);
                    end
                end
            end
        end
    end

    // ---- 본 시나리오 ----------------------------------------------------------
    initial begin
        logic [9:0] halt_next_addr;
        bit saw_halt_read;
        int stable;
        bit halted;
        int mismatches;

        $timeformat(-9, 1, " ns", 10);

        verbose = $test$plusargs("VERBOSE");
        if (!$value$plusargs("CASE=%s", case_name))
            case_name = "(unnamed)";
        if ($value$plusargs("VCD=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, tb_fc8x8);
        end
        if (!$value$plusargs("EXPECT=%s", expect_file))
            $fatal(1, "Give the expected result file: +EXPECT=<case>_expected.hex");
        $readmemh(expect_file, expected);

        // SRAM 의 초기 파일 읽기가 끝날 때까지 대기
        #1ns;

        for (int i = 0; i < 64; i++) begin
            if ($isunknown(expected[i]))
                $fatal(1, "Could not read 64 words from %s", expect_file);
        end
        for (int i = 0; i < 1024; i++) begin
            if ($isunknown(memory.sram[i]))
                $fatal(1, "SRAM[%03h] initial value is X. Check +DATA firmware file.", i);
            initial_mem[i] = memory.sram[i];
        end
        if (memory.sram[0] === 12'h000)
            $fatal(1, "No program at address 0. Give +DATA=<case>_firmware.hex");

        $display("==================================================================");
        $display(" 8x8 matrix application  Y = floor((W*X + C - B) / 4)");
        $display(" case: %s", case_name);
        $display("==================================================================");
        print_matrix(" W:", W_BASE);
        print_matrix(" X (columns = samples):", X_BASE);
        print_matrix(" C:", C_BASE);
        print_matrix(" B:", B_BASE);

        // 클럭 하강 순간에 리셋 해제
        repeat (4) @(negedge clk);
        rst_n = 1'b1;

        // HALT 대기: 코드 영역에서 HALT(0xF00)를 읽은 뒤,
        // 쓰기 없이 다음 PC 주소가 HALT_STABLE_CYCLES 동안 유지되면 정지로 판단
        halted = 1'b0;
        stable = 0;
        saw_halt_read = 1'b0;
        halt_next_addr = '0;
        while (cycles < TIMEOUT_CYCLES) begin
            @(posedge clk);
            cycles++;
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
            $fatal(1, "Timeout: no HALT within %0d clocks (last addr=%03h)",
                TIMEOUT_CYCLES, mem_if.sram_addr);

        $display("------------------------------------------------------------------");
        $display(" HALT detected: about %0d clocks after reset, stop addr=%03h, %0d writes",
            cycles - HALT_STABLE_CYCLES, mem_if.sram_addr, writes);

        // 1) 결과 64워드 비교
        mismatches = 0;
        for (int i = 0; i < 64; i++) begin
            if (memory.sram[Y_BASE + i] !== expected[i]) begin
                errors++;
                mismatches++;
                $display("[FAIL] SRAM[%03h] expected=%03h (%0d) actual=%03h (%0d)",
                    Y_BASE + i, expected[i], $signed(expected[i]),
                    memory.sram[Y_BASE + i], $signed(memory.sram[Y_BASE + i]));
            end
        end
        $display(" result check: %0d / 64 words match", 64 - mismatches);

        // 2) 결과/임시 영역 밖은 그대로여야 함 (프로그램, W, X, C, B, 주소 표 보존)
        for (int i = 0; i < 1024; i++) begin
            if ((i < Y_BASE || i > T_LAST) && memory.sram[i] !== initial_mem[i]) begin
                errors++;
                $display("[FAIL] SRAM[%03h] changed: %03h -> %03h",
                    i, initial_mem[i], memory.sram[i]);
            end
        end

        // 3) 쓰기 횟수
        if (writes != EXPECTED_WRITES) begin
            errors++;
            $display("[FAIL] write count: expected=%0d actual=%0d", EXPECTED_WRITES, writes);
        end

        print_matrix(" Y = floor((W*X + C - B) / 4):", Y_BASE);
        $display("==================================================================");

        if (errors != 0)
            $fatal(1, "FC8X8 TEST FAILED (%s): %0d errors", case_name, errors);

        $display("FC8X8 TEST PASS (%s)", case_name);
        $finish;
    end

endmodule
