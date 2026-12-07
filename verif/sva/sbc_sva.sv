// System Bus Controller / arbiter concurrent assertions
module sbc_sva (
    input logic clk, rst_n,
    input logic h_shared, dma_gnt, cc_gnt, ccf_gnt, h_flash_rd,
    input logic host_rst, bus_err_set, bus_err, boot
);
    default clocking cb @(posedge clk); endclocking
    default disable iff (!rst_n);
    a_host_first:   assert property (h_shared |-> !dma_gnt && !cc_gnt);
    a_one_grant:    assert property (!(dma_gnt && cc_gnt));
    a_flash_first:  assert property (h_flash_rd |-> !ccf_gnt);
    a_rst_pulse:    assert property (host_rst |=> !host_rst);
    a_rst_once:     assert property (host_rst |-> !boot);
    a_bus_err:      assert property (bus_err_set |=> bus_err);
    a_boot_sticky:  assert property (!boot |=> !boot);
endmodule
