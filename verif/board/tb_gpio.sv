// GPIO Controller unit test
`timescale 1ns/1ps
module tb_gpio;
    import soc_pkg::*;
    logic clk = 0, rst_n = 0;
    logic [9:0] reg_addr = '0;
    logic reg_we = 0;
    logic [11:0] reg_wdata = '0, reg_rdata, gpio_out, gpio_in = '0;
    always #5 clk = ~clk;
    `include "tb_util.svh"
    gpio dut (.*);
    initial begin
        repeat (2) @(negedge clk); rst_n = 1;
        check(gpio_out == 0, "GPIO_OUT resets to 0");
        @(negedge clk); reg_addr = GPIO_OUT[9:0]; reg_we = 1; reg_wdata = 12'hA5C;
        @(negedge clk); reg_we = 0;
        check(gpio_out == 12'hA5C, "GPIO_OUT drives pins");
        #1 check(reg_rdata == 12'hA5C, "GPIO_OUT readback");
        gpio_in = 12'h001;
        reg_addr = GPIO_IN[9:0];
        @(negedge clk); #1 check(reg_rdata == 0, "GPIO_IN not visible after 1 clock");
        @(negedge clk); #1 check(reg_rdata == 12'h001, "GPIO_IN visible after 2 clocks");
        @(negedge clk); reg_addr = GPIO_IN[9:0]; reg_we = 1; reg_wdata = 12'hFFF;
        @(negedge clk); reg_we = 0;
        check(gpio_out == 12'hA5C, "write to GPIO_IN ignored");
        finish_test("gpio");
    end
endmodule
