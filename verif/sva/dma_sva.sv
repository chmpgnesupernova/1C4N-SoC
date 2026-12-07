// Video DMA concurrent assertions
module dma_sva (
    input logic clk, rst_n,
    input logic full, busy, ovf, err, m_req, cam_vsync, evt_frame, evt_dma
);
    default clocking cb @(posedge clk); endclocking
    default disable iff (!rst_n);
    a_busy_full:  assert property (busy |-> full);
    a_req_busy:   assert property (m_req |-> busy);
    a_ovf_cause:  assert property ($rose(ovf) |-> $past(cam_vsync && full));
    a_frame_full: assert property (evt_frame |-> full);
    a_dma_done:   assert property (evt_dma |-> !busy);
endmodule
