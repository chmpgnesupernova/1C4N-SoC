module tb_top_cpu_check;

    timeunit 1ns;
    timeprecision 1ps;

    logic clk = 1'b0;
    logic rst_n = 1'b0;

    integer errors = 0;
    integer writes = 0;
    bit halted = 1'b0;

    logic [8:0] halt_pc;

    // 실행 스크립트에서 인터페이스의 clocking block을 비활성화한다.
`ifdef SYNTHESIS
    top_if mem_if();
`else
    top_if mem_if(clk);
`endif

    tb_top_cpu dut (
        .clk(clk), .rst_n(rst_n), .cpu_port(mem_if)
    );

    SRAM memory (
        .clk       (clk),
        .SRAM_port (mem_if)
    );

    // 50ns 주기 = 20MHz
    always #27.5ns clk = ~clk;

    // 1. 메모리의 실제 값과 정답 비교 태스크
    task automatic check_memory (
        input integer address,
        input logic [11:0] expected
    );
        if (memory.sram[address] !== expected) begin
            errors = errors + 1;
            $display(
                "[Fail] SRAM[%03h]: expected=%03h (signed %0d) actual=%03h (signed %0d)",
                address, expected, $signed(expected), memory.sram[address], $signed(memory.sram[address])
            );
        end
        else begin
            $display(
                "[정상] SRAM[%03h] = %03h (signed %0d)",
                address, memory.sram[address], $signed(memory.sram[address])
            );
        end
    endtask

    // 2. 레지스터 파일(x1~x10) 실제 값과 정답 비교 태스크
    task automatic check_register (
        input integer reg_idx,
        input logic [11:0] expected
    );
        if (dut.cpu.regfile.rf[reg_idx] !== expected) begin
            errors = errors + 1;
            $display(
                "[Fail] Reg x%0d: expected=%03h (signed %0d) actual=%03h (signed %0d)",
                reg_idx, expected, $signed(expected), dut.cpu.regfile.rf[reg_idx], $signed(dut.cpu.regfile.rf[reg_idx])
            );
        end
        else begin
            $display(
                "[정상] Reg x%0d = %03h (signed %0d)",
                reg_idx, dut.cpu.regfile.rf[reg_idx], $signed(dut.cpu.regfile.rf[reg_idx])
            );
        end
    endtask

    // 3. SRAM이 데이터를 저장하는 클럭 상승 순간의 버스 검사
    always @(posedge clk) begin
        if (rst_n) begin
            if ($isunknown(mem_if.memwrite)) begin
                errors = errors + 1;
                $display("[Fail] memwrite is unknown: time=%0t", $time);
            end
            else if (mem_if.memwrite) begin
                writes = writes + 1;

                $display(
                    "[메모리 쓰기 #%02d] 시간=%0t 주소=%03h 데이터=%03h (signed %0d)",
                    writes, $time, mem_if.sram_addr, mem_if.data_bus, $signed(mem_if.data_bus)
                );

                if ($isunknown({
                    mem_if.sram_addr,
                    mem_if.inout_sw,
                    mem_if.data_bus
                })) begin
                    errors = errors + 1;
                    $display("[실패] 쓰기 버스에 X 또는 Z 발생");
                end

                if (mem_if.inout_sw !== 1'b1) begin
                    errors = errors + 1;
                    $display("[실패] 쓰기 중 CPU 버스 출력이 활성화되지 않음");
                end

                // test_all_isa.s의 유효 쓰기 주소 범위:
                // - 스칼라 SW: 0x200
                // - 행렬 MSWX2 / MSWX1 / MMULSW: 0x204 ~ 0x213
                if (
                    !(mem_if.sram_addr == 10'h200 ||
                     (mem_if.sram_addr >= 10'h204 && mem_if.sram_addr <= 10'h213))
                ) begin
                    errors = errors + 1;
                    $display(
                        "[실패] 예상 범위 밖의 주소에 쓰기: %03h",
                        mem_if.sram_addr
                    );
                end
            end
        end
    end

    initial begin
        $timeformat(-9, 1, " ns", 10);

        $dumpfile("build/cpu_check/wave.vcd");
        $dumpvars(0, tb_top_cpu_check);
        $dumpvars(0, mem_if.sram_addr, mem_if.data_bus, mem_if.inout_sw, mem_if.memwrite);
        $dumpvars(0, tb_top_cpu_check.dut);
        $dumpvars(0, tb_top_cpu_check.memory);

        // SRAM의 초기 파일 읽기가 끝날 때까지 대기
        #1ns;

        // 첫 명령어(0x000: LIM 0x42 -> 12'h742) 및 마지막 명령어(0x01D: HALT -> 12'hf00) 로드 확인
        if (
            memory.sram['h000] !== 12'h742 ||
            memory.sram['h01d] !== 12'hf00
        ) begin
            $fatal(
                1,
                "프로그램 확인 필요: test_all_isa.s로 생성한 program/firmware.hex를 사용하세요. (sram[0]=%03h, sram[1d]=%03h)",
                memory.sram['h000], memory.sram['h01d]
            );
        end

        $display("=== [1] 초기 .DATA 영역 로드 상태 확인 ===");
        // 입력 행렬 A = [[10, -4], [6, -8]]
        check_memory('h100, 12'd10);
        check_memory('h101, -12'sd4);   // 12'hffc
        check_memory('h102, 12'd6);
        check_memory('h103, -12'sd8);   // 12'hff8

        // 입력 행렬 B = [[3, 5], [-2, 7]]
        check_memory('h104, 12'd3);
        check_memory('h105, 12'd5);
        check_memory('h106, -12'sd2);   // 12'hffe
        check_memory('h107, 12'd7);

        // 스칼라 테스트 상수 = [3, 1, -16]
        check_memory('h108, 12'd3);
        check_memory('h109, 12'd1);
        check_memory('h10a, -12'sd16);  // 12'hff0

        if (errors != 0)
            $fatal(1, "초기 .DATA 메모리 로드 실패");

        // 클럭 하강 순간에 리셋 해제
        repeat (4) @(negedge clk);
        rst_n = 1'b1;

        // 최대 1000클럭 동안 HALT 명령어 대기
        for (integer cycle = 0; cycle < 1000; cycle = cycle + 1) begin
            @(posedge clk);
            #1ns;

            if (dut.cpu.core.instr[11:8] === 4'hf) begin
                halted = 1'b1;
                halt_pc = dut.cpu.core.PC;
                break;
            end
        end

        if (!halted) begin
            $fatal(
                1,
                "timeout: no HALT. PC=%h IR=%h",
                dut.cpu.core.PC, dut.cpu.core.instr
            );
        end

        // HALT 이후 PC가 멈추고 쓰기가 꺼지는지 검사
        repeat (4) begin
            @(posedge clk);
            #1ns;

            if (
                dut.cpu.core.PC !== halt_pc ||
                dut.cpu.core.instr !== 12'hf00 ||
                dut.cpu.regwrite !== 1'b0 ||
                mem_if.memwrite !== 1'b0
            ) begin
                errors = errors + 1;
                $display(
                    "[Fail] HALT: PC=%h stopAddress=%h IR=%h RegWrite=%b MemWrite=%b",
                    dut.cpu.core.PC, halt_pc, dut.cpu.core.instr,
                    dut.cpu.regwrite, mem_if.memwrite
                );
            end
        end

        $display("=== [2] 전 명령어(16종) SRAM 연산 결과 검증 ===");
        // 1) 스칼라 및 BNEZ 루프 결과 (0x200): (-16 >>> 1) + 3 + 2 + 1 = -2
        check_memory('h200, -12'sd2);   // 12'hffe

        // 2) MSWX2 결과 (0x204~0x207): 행렬 B = [3, 5, -2, 7]
        check_memory('h204, 12'd3);
        check_memory('h205, 12'd5);
        check_memory('h206, -12'sd2);   // 12'hffe
        check_memory('h207, 12'd7);

        // 3) MADD + MSWX1 결과 (0x208~0x20B): A + B = [13, 1, 4, -1]
        check_memory('h208, 12'd13);
        check_memory('h209, 12'd1);
        check_memory('h20a, 12'd4);
        check_memory('h20b, -12'sd1);   // 12'hfff

        // 4) MSUB + MSWX1 결과 (0x20C~0x20F): (A + B) - B = [10, -4, 6, -8]
        check_memory('h20c, 12'd10);
        check_memory('h20d, -12'sd4);   // 12'hffc
        check_memory('h20e, 12'd6);
        check_memory('h20f, -12'sd8);   // 12'hff8

        // 5) MMULSW 결과 (0x210~0x213): A * B = [38, 22, 34, -26]
        check_memory('h210, 12'd38);    // 12'h026
        check_memory('h211, 12'd22);    // 12'h016
        check_memory('h212, 12'd34);    // 12'h022
        check_memory('h213, -12'sd26);  // 12'hfe6

        $display("=== [3] 원본 입력 데이터(.DATA) 보존 여부 검사 ===");
        check_memory('h100, 12'd10);
        check_memory('h101, -12'sd4);
        check_memory('h102, 12'd6);
        check_memory('h103, -12'sd8);
        check_memory('h104, 12'd3);
        check_memory('h105, 12'd5);
        check_memory('h106, -12'sd2);
        check_memory('h107, 12'd7);
        check_memory('h108, 12'd3);
        check_memory('h109, 12'd1);
        check_memory('h10a, -12'sd16);

        $display("=== [4] 최종 레지스터 파일(x1~x10) 상태 검증 ===");
        check_register(1,  12'd10);
        check_register(2,  -12'sd4);
        check_register(3,  12'd6);
        check_register(4,  -12'sd8);
        check_register(5,  12'd3);
        check_register(6,  12'd5);
        check_register(7,  -12'sd2);
        check_register(8,  12'd7);
        check_register(9,  -12'sd2);
        check_register(10, 12'h210);

        // 총 메모리 쓰기 횟수 검증:
        // SW(1회) + MSWX2(4회) + MSWX1(4회) + MSWX1(4회) + MMULSW(4회) = 총 17회
        if (writes != 17) begin
            errors = errors + 1;
            $display(
                "[Fail] write count: expected=17 actual=%0d",
                writes
            );
        end
        else begin
            $display("[정상] 총 메모리 쓰기 횟수 = %0d회", writes);
        end

        if (errors != 0)
            $fatal(1, "ALL ISA CPU TEST FAILED: %0d errors", errors);

        $display("========================================");
        $display("   ALL 16 ISA INSTRUCTIONS TEST PASS!   ");
        $display("========================================");
        $finish;
    end

    // 리셋 해제 후 HALT 도달 시점까지(최대 150클럭) 실행 상태 출력
    initial begin : trace_cpu
        wait (rst_n === 1'b1);

        repeat (150) begin
            if (halted) break;
            @(posedge clk);
            #2ns;

            $display(
                "TRACE t=%0t PC=%h IR=%h addr=%h bus=%h ctrl=%b we=%b regwe=%b rd=%h wd=%h",
                $time,
                dut.cpu.core.PC,
                dut.cpu.core.instr,
                mem_if.sram_addr,
                mem_if.data_bus,
                mem_if.inout_sw,
                mem_if.memwrite,
                dut.cpu.regwrite,
                dut.cpu.rd_regfile,
                dut.cpu.WD_regfile
            );
        end
    end
endmodule
