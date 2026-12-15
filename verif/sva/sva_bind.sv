// Bind the checkers into the RTL (no RTL change needed)
bind CORE cpu_sva u_cpu_sva (
    .clk, .rst_n, .instr_en, .take_irq, .IE, .is_di, .is_ei, .sram_addr, .instr, .PC
);
bind sys_bus_ctrl sbc_sva u_sbc_sva (
    .clk, .rst_n, .h_shared, .dma_gnt, .cc_gnt, .ccf_gnt, .h_flash_rd,
    .host_rst, .bus_err_set, .bus_err, .boot
);
bind intc intc_sva u_intc_sva (.clk, .rst_n, .irq, .evt, .pending, .enable);
bind video_dma dma_sva u_dma_sva (
    .clk, .rst_n, .full, .busy, .ovf, .err, .m_req, .cam_vsync, .evt_frame, .evt_dma
);
bind cluster_ctrl cc_sva u_cc_sva (
    .clk, .rst_n, .state, .wrst_n, .m_req, .m_we, .f_req, .timeout_bit, .done_bit, .timer
);
