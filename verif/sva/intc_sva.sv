// Interrupt Controller concurrent assertions
module intc_sva (
    input logic clk, rst_n, irq,
    input logic [2:0] evt, pending, enable
);
    a_irq_level:  assert property (@(posedge clk) disable iff (!rst_n) irq == |(pending & enable));
    a_evt_frame:  assert property (@(posedge clk) disable iff (!rst_n) evt[0] |=> pending[0]);
    a_evt_dma:    assert property (@(posedge clk) disable iff (!rst_n) evt[1] |=> pending[1]);
    a_evt_cl:     assert property (@(posedge clk) disable iff (!rst_n) evt[2] |=> pending[2]);
endmodule
