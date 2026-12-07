// GPIO Controller. GPIO_OUT drives the output pins, GPIO_IN reads the input
// pins through a two-stage synchronizer.
module gpio import soc_pkg::*; (
    input  logic        clk, rst_n,
    input  logic [9:0]  reg_addr,
    input  logic        reg_we,
    input  logic [11:0] reg_wdata,
    output logic [11:0] reg_rdata,
    output logic [11:0] gpio_out,
    input  logic [11:0] gpio_in
);
    logic [11:0] in_meta, in_sync;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            gpio_out <= '0;
            in_meta  <= '0;
            in_sync  <= '0;
        end else begin
            if (reg_we && reg_addr == GPIO_OUT[9:0])
                gpio_out <= reg_wdata;
            in_meta <= gpio_in;
            in_sync <= in_meta;
        end
    end

    always_comb begin
        if (reg_addr == GPIO_OUT[9:0])     reg_rdata = gpio_out;
        else if (reg_addr == GPIO_IN[9:0]) reg_rdata = in_sync;
        else                               reg_rdata = '0;
    end
endmodule
