// System Bus Controller.
// Routes Host accesses at 0x200 and above to Shared RAM or the registers,
// arbitrates Shared RAM (Host, Video DMA, Cluster Controller) and Flash
// (Host FLASH_DATA reads, Cluster Controller), and holds BOOT_CTRL,
// FLASH_ADDR and FLASH_DATA. Host accesses below 0x200 stay in host_block.
module sys_bus_ctrl import soc_pkg::*; (
    input  logic        clk, rst_n,
    // Host (address on the CPU bus; every cycle with addr >= 0x200 is an access)
    input  logic [9:0]  h_addr,
    input  logic        h_we,
    input  logic [11:0] h_wdata,
    output logic [11:0] h_rdata,
    // host_block sideband
    output logic        boot,
    output logic        host_rst,
    input  logic        bus_err_set,
    // Register bus to devices
    output logic [9:0]  reg_addr,
    output logic        reg_we,
    output logic [11:0] reg_wdata,
    input  logic [11:0] reg_rdata_dev,     // OR of device read data
    // Shared RAM
    output logic [9:0]  ram_addr,
    output logic        ram_we,
    output logic [11:0] ram_wdata,
    input  logic [11:0] ram_rdata,
    // Flash
    output logic [11:0] fl_addr,
    input  logic [11:0] fl_rdata,
    // Video DMA -> Shared RAM
    input  logic        dma_req,
    input  logic [9:0]  dma_addr,
    input  logic        dma_we,
    input  logic [11:0] dma_wdata,
    output logic        dma_gnt,
    // Cluster Controller -> Shared RAM
    input  logic        cc_req,
    input  logic [9:0]  cc_addr,
    input  logic        cc_we,
    input  logic [11:0] cc_wdata,
    output logic        cc_gnt,
    // Cluster Controller -> Flash
    input  logic        ccf_req,
    input  logic [11:0] ccf_addr,
    output logic        ccf_gnt
);
    logic h_shared, h_mmio, h_flash_rd;
    logic [11:0] flash_addr_q, own_rdata;
    logic bus_err;
    logic unused_gnt;

    assign h_shared   = h_addr >= SHARED_BASE[9:0] && h_addr < MMIO_BASE[9:0];
    assign h_mmio     = h_addr >= MMIO_BASE[9:0];
    assign h_flash_rd = h_addr == FLASH_DATA[9:0] && !h_we;

    // Register bus: every MMIO cycle is visible to the devices.
    assign reg_addr  = h_addr;
    assign reg_we    = h_mmio & h_we;
    assign reg_wdata = h_wdata;

    // Shared RAM: Host first, DMA (A) and CC (B) round robin.
    shared_arb #(.AW(10)) u_ram_arb (
        .clk, .rst_n,
        .h_valid(h_shared), .h_addr(h_addr), .h_we(h_we), .h_wdata(h_wdata),
        .a_req(dma_req), .a_addr(dma_addr), .a_we(dma_we), .a_wdata(dma_wdata), .a_gnt(dma_gnt),
        .b_req(cc_req),  .b_addr(cc_addr),  .b_we(cc_we),  .b_wdata(cc_wdata),  .b_gnt(cc_gnt),
        .m_addr(ram_addr), .m_we(ram_we), .m_wdata(ram_wdata)
    );

    // Flash: Host FLASH_DATA read first, CC second (B port unused).
    logic fl_we_unused;
    logic [11:0] fl_wdata_unused;
    shared_arb #(.AW(12)) u_flash_arb (
        .clk, .rst_n,
        .h_valid(h_flash_rd), .h_addr(flash_addr_q), .h_we(1'b0), .h_wdata('0),
        .a_req(ccf_req), .a_addr(ccf_addr), .a_we(1'b0), .a_wdata('0), .a_gnt(ccf_gnt),
        .b_req(1'b0), .b_addr('0), .b_we(1'b0), .b_wdata('0), .b_gnt(unused_gnt),
        .m_addr(fl_addr), .m_we(fl_we_unused), .m_wdata(fl_wdata_unused)
    );

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            boot         <= 1'b1;
            host_rst     <= 1'b0;
            bus_err      <= 1'b0;
            flash_addr_q <= '0;
        end else begin
            host_rst <= 1'b0;
            if (h_we && h_addr == BOOT_CTRL[9:0]) begin
                if (boot && !h_wdata[0]) begin
                    boot     <= 1'b0;
                    host_rst <= 1'b1;     // one-cycle Host reset
                end
            end
            if (bus_err_set)
                bus_err <= 1'b1;
            else if (h_we && h_addr == BOOT_CTRL[9:0] && h_wdata[1])
                bus_err <= 1'b0;
            if (h_we && h_addr == FLASH_ADDR[9:0])
                flash_addr_q <= h_wdata;
            else if (h_flash_rd)
                flash_addr_q <= flash_addr_q + 12'd1;
        end
    end

    always_comb begin
        if (h_addr == BOOT_CTRL[9:0])       own_rdata = {10'b0, bus_err, boot};
        else if (h_addr == FLASH_DATA[9:0]) own_rdata = fl_rdata;
        else                                own_rdata = '0;
    end

    always_comb begin
        if (h_shared)    h_rdata = ram_rdata;
        else if (h_mmio) h_rdata = own_rdata | reg_rdata_dev;
        else             h_rdata = '0;
    end
endmodule
