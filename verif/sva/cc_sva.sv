// Cluster Controller concurrent assertions
module cc_sva import soc_pkg::*; (
    input logic clk, rst_n,
    input cc_state_t state,
    input logic wrst_n, m_req, m_we, f_req, timeout_bit, done_bit,
    input logic [16:0] timer
);
    default clocking cb @(posedge clk); endclocking
    default disable iff (!rst_n);
    a_run_only:    assert property (wrst_n |-> state == CC_RUN);
    a_timer:       assert property (state == CC_RUN |-> timer < 17'(CC_TIMEOUT));
    a_timeout_src: assert property ($rose(timeout_bit) |-> $past(state) == CC_RUN);
    a_done_src:    assert property ($rose(done_bit) |-> $past(state) == CC_DONE);
    a_gather_wr:   assert property (m_req && m_we |-> state == CC_GATHER);
    a_load_flash:  assert property (f_req |-> state == CC_LOAD);
endmodule
