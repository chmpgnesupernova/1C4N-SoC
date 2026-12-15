// Host block: Host CPU, Host SRAM, Boot ROM and Interrupt Controller.
// Accesses below 0x200 are decoded here (Boot ROM is not on the system bus);
// accesses at 0x200 and above go to sys_bus_ctrl.
module host_block (
    input  logic        clk, rst_n,
    // sys_bus_ctrl
    output logic [9:0]  h_addr,
    output logic        h_we,
    output logic [11:0] h_wdata,
    input  logic [11:0] h_rdata,
    input  logic        boot,
    input  logic        host_rst,
    output logic        bus_err_set,
    // Register bus (for the Interrupt Controller)
    input  logic [9:0]  reg_addr,
    input  logic        reg_we,
    input  logic [11:0] reg_wdata,
    output logic [11:0] ic_rdata,
    // Interrupt sources: [0] FRAME, [1] DMA, [2] CLUSTER
    input  logic [2:0]  irq_evt
);
    logic        cpu_rst_n, irq, cpu_we, local_acc;
    logic [9:0]  cpu_addr;
    logic [11:0] cpu_din, cpu_dout, sram_rdata, rom_rdata;

    assign cpu_rst_n = rst_n & ~host_rst;

    top_cpu_synth u_cpu (
        .clk(clk), .rst_n(cpu_rst_n), .irq(irq),
        .data_in(cpu_din), .data_out(cpu_dout),
        .sram_addr(cpu_addr), .memwrite(cpu_we)
    );

    assign local_acc = ~cpu_addr[9];          // 0x000-0x1FF

    sram_async #(.AW(9), .PLUSARG("HOSTSRAM")) u_hsram (
        .clk(clk), .addr(cpu_addr[8:0]), .rdata(sram_rdata),
        .we(local_acc & cpu_we & boot), .wdata(cpu_dout)
    );

    boot_rom u_rom (.addr(cpu_addr[8:0]), .rdata(rom_rdata));

    assign bus_err_set = local_acc & cpu_we & ~boot;

    assign h_addr  = cpu_addr;
    assign h_we    = cpu_we & ~local_acc;
    assign h_wdata = cpu_dout;

    assign cpu_din = !local_acc ? h_rdata : (boot ? rom_rdata : sram_rdata);

    intc u_intc (
        .clk(clk), .rst_n(rst_n), .evt(irq_evt),
        .reg_addr(reg_addr), .reg_we(reg_we), .reg_wdata(reg_wdata),
        .reg_rdata(ic_rdata), .irq(irq)
    );
endmodule
