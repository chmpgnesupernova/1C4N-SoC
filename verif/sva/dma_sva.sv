// Video DMA concurrent assertions
module dma_sva (
    input logic clk, rst_n,
    input logic full, busy, ovf, err, m_req, cam_vsync, evt_frame, evt_dma
);
    a_busy_full:  assert property (@(posedge clk) disable iff (!rst_n) busy |-> full);
    a_req_busy:   assert property (@(posedge clk) disable iff (!rst_n) m_req |-> busy);
    a_ovf_cause:  assert property (@(posedge clk) disable iff (!rst_n) $rose(ovf) |-> $past(cam_vsync && full));
    a_frame_full: assert property (@(posedge clk) disable iff (!rst_n) evt_frame |-> full);
    a_dma_done:   assert property (@(posedge clk) disable iff (!rst_n) evt_dma |-> !busy);
endmodule
