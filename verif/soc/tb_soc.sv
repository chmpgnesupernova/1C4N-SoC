// 보드 전체 시험: 부트로더 -> Host Firmware -> 카메라 프레임 처리 -> GPIO_OUT.
//   +BOOTROM=<hex> +FLASH=<hex>   (메모리 모델이 읽음)
//   +FRAMES=<file>  한 줄: "cycle w0 .. w127" (16진). cycle 에 캡처가 끝나도록 앞서 보낸다
//   +EXPECT=<file>  GPIO_OUT 에 써질 값 목록 (순서대로)
//   +RUN=<0|1>      GPIO_IN[0] (기본 1)
//   +MAXCYC=<n>
//   +ENDCYC=<n>     이 클럭에서 끝내고 출력 개수와 +CHECKS 를 확인 (없으면 기대 출력을 다 받으면 끝)
//   +CHECKS=<file>  "S <addr> <val>" Shared RAM, "OVF|DMAERR|BUSERR|CCTIMEOUT <val>" (16진)
`timescale 1ns/1ps
module tb_soc;
    logic clk = 0, rst_n = 0;
    logic cam_vsync = 0, cam_valid = 0;
    logic [7:0] cam_data = '0;
    logic [11:0] gpio_out, gpio_in;
    always #32.5 clk = ~clk;

    soc_top dut (.*);

    int endcyc = 0;
    string cf;
    int cyc = 0, maxcyc = 400000, n_frames = 0, n_exp = 0, n_got = 0, errors = 0, run_sw = 1;
    int fr_cycle [0:63];
    logic [7:0] fr_word [0:63][0:127];
    logic [11:0] exp_v [0:255];
    string ff, ef;

    initial begin
        int fd, r, c, w;
        if (!$value$plusargs("FRAMES=%s", ff)) $fatal(1, "+FRAMES missing");
        if (!$value$plusargs("EXPECT=%s", ef)) $fatal(1, "+EXPECT missing");
        void'($value$plusargs("MAXCYC=%d", maxcyc));
        void'($value$plusargs("RUN=%d", run_sw));
        void'($value$plusargs("ENDCYC=%d", endcyc));
        fd = $fopen(ff, "r");
        while (!$feof(fd)) begin
            r = $fscanf(fd, "%d", c);
            if (r != 1) break;
            fr_cycle[n_frames] = c;
            for (int i = 0; i < 128; i++) begin r = $fscanf(fd, "%h", w); fr_word[n_frames][i] = w[7:0]; end
            n_frames++;
        end
        $fclose(fd);
        fd = $fopen(ef, "r");
        while (!$feof(fd)) begin
            r = $fscanf(fd, "%h", w);
            if (r != 1) break;
            exp_v[n_exp] = w[11:0]; n_exp++;
        end
        $fclose(fd);
        $display("[tb_soc] %0d frames, %0d expected outputs", n_frames, n_exp);
    end
    assign gpio_in = {11'b0, run_sw[0]};

    initial begin
        repeat (4) @(negedge clk);
        rst_n = 1;
    end
    always @(posedge clk) if (rst_n) cyc <= cyc + 1;

    // Camera: vsync, then 128 valid beats ending near fr_cycle
    initial begin
        @(posedge rst_n);
        for (int f = 0; f < 64; f++) begin
            if (f >= n_frames) break;
            while (cyc < fr_cycle[f] - 130) @(negedge clk);
            cam_vsync = 1; @(negedge clk); cam_vsync = 0;
            for (int i = 0; i < 128; i++) begin
                cam_valid = 1; cam_data = fr_word[f][i]; @(negedge clk);
            end
            cam_valid = 0;
        end
    end

    // GPIO_OUT monitor
    always @(posedge clk) if (rst_n && dut.u_gpio.reg_we && dut.u_gpio.reg_addr == 10'h3F8) begin
        logic [11:0] v = dut.u_gpio.reg_wdata;
        if (n_got >= n_exp || v !== exp_v[n_got]) begin
            errors++;
            $display("[FAIL] cycle %0d: GPIO_OUT #%0d = %03h, expected %03h", cyc, n_got, v,
                     n_got < n_exp ? exp_v[n_got] : 12'hxxx);
        end else
            $display("[tb_soc] cycle %0d: GPIO_OUT #%0d = %03h", cyc, n_got, v);
        n_got++;
        if (n_got == n_exp && endcyc == 0) begin
            repeat (2000) @(posedge clk);   // no extra writes afterwards
            if (errors == 0) $display("PASS soc");
            else $fatal(1, "FAIL soc: %0d errors", errors);
            $finish;
        end
    end

    // boot progress
    always @(posedge clk) if (rst_n && dut.u_sbc.host_rst)
        $display("[tb_soc] cycle %0d: boot done, Host Firmware starts", cyc);

    // 정해진 클럭에서 끝내고 상태 확인
    always @(posedge clk) if (endcyc != 0 && cyc == endcyc) begin
        int fd, r, a, v;
        string name;
        if (n_got != n_exp) begin
            errors++; $display("[FAIL] %0d GPIO outputs, expected %0d", n_got, n_exp);
        end
        if ($value$plusargs("CHECKS=%s", cf)) begin
            fd = $fopen(cf, "r");
            while (!$feof(fd)) begin
                r = $fscanf(fd, "%s", name);
                if (r != 1) break;
                if (name == "S") begin
                    r = $fscanf(fd, "%h %h", a, v);
                    if (dut.u_shared.mem[a] !== v[11:0]) begin
                        errors++; $display("[FAIL] shared[%03h] = %03h, expected %03h", a, dut.u_shared.mem[a], v);
                    end else $display("[tb_soc] shared[%03h] = %03h", a, v);
                end else begin
                    logic got;
                    r = $fscanf(fd, "%h", v);
                    case (name)
                        "OVF":       got = dut.u_dma.ovf;
                        "DMAERR":    got = dut.u_dma.err;
                        "BUSERR":    got = dut.u_sbc.bus_err;
                        "CCTIMEOUT": got = dut.u_cc.timeout_bit;
                        default: begin got = 1'bx; $display("[FAIL] unknown check %s", name); end
                    endcase
                    if (got !== v[0]) begin
                        errors++; $display("[FAIL] %s = %b, expected %0d", name, got, v);
                    end else $display("[tb_soc] %s = %0d", name, v);
                end
            end
            $fclose(fd);
        end
        if (errors == 0) $display("PASS soc");
        else $fatal(1, "FAIL soc: %0d errors", errors);
        $finish;
    end

    always @(posedge clk) if (cyc >= maxcyc) begin
        $display("[FAIL] timeout at cycle %0d: %0d/%0d outputs", cyc, n_got, n_exp);
        $fatal(1, "FAIL soc");
    end
endmodule
