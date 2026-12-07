// 1C4N board top: Host block, System Bus Controller, Shared RAM, Flash,
// Video DMA, Cluster Controller with four Worker nodes, GPIO Controller.
module soc_top (
    input  logic        clk, rst_n,
    input  logic        cam_vsync,
    input  logic        cam_valid,
    input  logic [7:0]  cam_data,
    output logic [11:0] gpio_out,
    input  logic [11:0] gpio_in
);
    // Host <-> System Bus Controller
    logic [9:0]  h_addr;
    logic        h_we, boot, host_rst, bus_err_set;
    logic [11:0] h_wdata, h_rdata;
    // Register bus
    logic [9:0]  reg_addr;
    logic        reg_we;
    logic [11:0] reg_wdata, ic_rdata, dma_rdata, cc_rdata, gpio_rdata;
    // Shared RAM and Flash
    logic [9:0]  ram_addr;
    logic        ram_we;
    logic [11:0] ram_wdata, ram_rdata, fl_addr, fl_rdata;
    // Clients
    logic        dma_req, dma_we, dma_gnt, cc_req, cc_we, cc_gnt, ccf_req, ccf_gnt;
    logic [9:0]  dma_addr, cc_addr;
    logic [11:0] dma_wdata, cc_wdata, ccf_addr;
    // Interrupt events
    logic        evt_frame, evt_dma, evt_cluster;
    // Workers
    logic        wrst_n, l_we;
    logic [9:0]  l_addr;
    logic [11:0] l_wdata [4], l_rdata [4];
    logic [3:0]  done_wr;

    host_block u_host (
        .clk, .rst_n,
        .h_addr, .h_we, .h_wdata, .h_rdata, .boot, .host_rst, .bus_err_set,
        .reg_addr, .reg_we, .reg_wdata, .ic_rdata,
        .irq_evt({evt_cluster, evt_dma, evt_frame})
    );

    sys_bus_ctrl u_sbc (
        .clk, .rst_n,
        .h_addr, .h_we, .h_wdata, .h_rdata, .boot, .host_rst, .bus_err_set,
        .reg_addr, .reg_we, .reg_wdata,
        .reg_rdata_dev(ic_rdata | dma_rdata | cc_rdata | gpio_rdata),
        .ram_addr, .ram_we, .ram_wdata, .ram_rdata,
        .fl_addr, .fl_rdata,
        .dma_req, .dma_addr, .dma_we, .dma_wdata, .dma_gnt,
        .cc_req, .cc_addr, .cc_we, .cc_wdata, .cc_gnt,
        .ccf_req, .ccf_addr, .ccf_gnt
    );

    sram_async #(.AW(10), .PLUSARG("SHARED")) u_shared (
        .clk, .addr(ram_addr), .rdata(ram_rdata), .we(ram_we), .wdata(ram_wdata)
    );

    flash u_flash (.addr(fl_addr), .rdata(fl_rdata));

    video_dma u_dma (
        .clk, .rst_n, .cam_vsync, .cam_valid, .cam_data,
        .reg_addr, .reg_we, .reg_wdata, .reg_rdata(dma_rdata),
        .m_req(dma_req), .m_addr(dma_addr), .m_we(dma_we), .m_wdata(dma_wdata), .m_gnt(dma_gnt),
        .evt_frame, .evt_dma
    );

    cluster_ctrl u_cc (
        .clk, .rst_n,
        .reg_addr, .reg_we, .reg_wdata, .reg_rdata(cc_rdata),
        .f_req(ccf_req), .f_addr(ccf_addr), .f_gnt(ccf_gnt), .f_rdata(fl_rdata),
        .m_req(cc_req), .m_addr(cc_addr), .m_we(cc_we), .m_wdata(cc_wdata),
        .m_gnt(cc_gnt), .m_rdata(ram_rdata),
        .wrst_n, .l_addr, .l_we, .l_wdata, .l_rdata, .done_wr,
        .evt_cluster
    );

    for (genvar k = 0; k < 4; k++) begin : g_worker
        worker_node u_w (
            .clk, .wrst_n,
            .cc_addr(l_addr), .cc_we(l_we), .cc_wdata(l_wdata[k]), .cc_rdata(l_rdata[k]),
            .done_wr(done_wr[k])
        );
    end

    gpio u_gpio (
        .clk, .rst_n,
        .reg_addr, .reg_we, .reg_wdata, .reg_rdata(gpio_rdata),
        .gpio_out, .gpio_in
    );
endmodule
