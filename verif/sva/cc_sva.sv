// Cluster Controller concurrent assertions
module cc_sva import soc_pkg::*; (
    input logic clk, rst_n,
    input cc_state_t state,
    input logic wrst_n, m_req, m_we, f_req, timeout_bit, done_bit,
    input logic [16:0] timer
);
    a_run_only:    assert property (@(posedge clk) disable iff (!rst_n) wrst_n |-> state == CC_RUN);
    a_timer:       assert property (@(posedge clk) disable iff (!rst_n) state == CC_RUN |-> timer < 17'(CC_TIMEOUT));
    a_timeout_src: assert property (@(posedge clk) disable iff (!rst_n) $rose(timeout_bit) |-> $past(state) == CC_RUN);
    a_done_src:    assert property (@(posedge clk) disable iff (!rst_n) $rose(done_bit) |-> $past(state) == CC_DONE);
    a_gather_wr:   assert property (@(posedge clk) disable iff (!rst_n) m_req && m_we |-> state == CC_GATHER);
    a_load_flash:  assert property (@(posedge clk) disable iff (!rst_n) f_req |-> state == CC_LOAD);
endmodule
