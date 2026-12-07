// Worker node: one CPU chip and its Local SRAM.
// While wrst_n = 0 the Cluster Controller owns the Local SRAM port; while
// wrst_n = 1 the Worker CPU does. The Worker irq pin is tied to 0.
module worker_node #(parameter string PLUSARG = "") (
    input  logic        clk,
    input  logic        wrst_n,
    // Cluster Controller port (used while wrst_n = 0)
    input  logic [9:0]  cc_addr,
    input  logic        cc_we,
    input  logic [11:0] cc_wdata,
    output logic [11:0] cc_rdata,
    // Bus monitor: CPU writes the DONE flag (0x3FF)
    output logic        done_wr
);
    logic [11:0] cpu_din, cpu_dout, m_rdata, m_wdata;
    logic [9:0]  cpu_addr, m_addr;
    logic        cpu_we, m_we;

    top_cpu_synth u_cpu (
        .clk(clk), .rst_n(wrst_n), .irq(1'b0),
        .data_in(cpu_din), .data_out(cpu_dout),
        .sram_addr(cpu_addr), .memwrite(cpu_we)
    );

    assign m_addr  = wrst_n ? cpu_addr : cc_addr;
    assign m_we    = wrst_n ? cpu_we   : cc_we;
    assign m_wdata = wrst_n ? cpu_dout : cc_wdata;

    sram_async #(.AW(10), .PLUSARG(PLUSARG)) u_lsram (
        .clk(clk), .addr(m_addr), .rdata(m_rdata), .we(m_we), .wdata(m_wdata)
    );

    assign cpu_din  = m_rdata;
    assign cc_rdata = m_rdata;
    assign done_wr  = wrst_n & cpu_we & (cpu_addr == 10'h3FF);
endmodule
