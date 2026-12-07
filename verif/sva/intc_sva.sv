// Interrupt Controller concurrent assertions
module intc_sva (
    input logic clk, rst_n, irq,
    input logic [2:0] evt, pending, enable
);
    default clocking cb @(posedge clk); endclocking
    default disable iff (!rst_n);
    a_irq_level:  assert property (irq == |(pending & enable));
    a_evt_frame:  assert property (evt[0] |=> pending[0]);
    a_evt_dma:    assert property (evt[1] |=> pending[1]);
    a_evt_cl:     assert property (evt[2] |=> pending[2]);
endmodule
