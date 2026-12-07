// Interrupt Controller. Three sources into the Host irq pin.
//   evt[0] FRAME, evt[1] DMA, evt[2] CLUSTER: one-cycle event pulses.
module intc import soc_pkg::*; (
    input  logic        clk, rst_n,
    input  logic [2:0]  evt,
    input  logic [9:0]  reg_addr,
    input  logic        reg_we,
    input  logic [11:0] reg_wdata,
    output logic [11:0] reg_rdata,
    output logic        irq
);
    logic [2:0] pending, enable, clr, active;
    logic [8:0] vector;

    assign clr[0] = reg_we && reg_addr == IC_CLR_FRAME[9:0];
    assign clr[1] = reg_we && reg_addr == IC_CLR_DMA[9:0];
    assign clr[2] = reg_we && reg_addr == IC_CLR_CL[9:0];

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            pending <= '0;
            enable  <= '0;
        end else begin
            pending <= (pending & ~clr) | evt;      // a new event wins over clear
            if (reg_we && reg_addr == IC_ENABLE[9:0])
                enable <= reg_wdata[2:0];
        end
    end

    assign active = pending & enable;
    assign irq    = |active;
    always_comb begin
        if (active[0])      vector = IRQ_FRAME_VEC[8:0];
        else if (active[1]) vector = IRQ_DMA_VEC[8:0];
        else if (active[2]) vector = IRQ_CLUSTER_VEC[8:0];
        else                vector = '0;
    end

    always_comb begin
        if (reg_addr == IC_VECTOR[9:0])      reg_rdata = {3'b000, vector};
        else if (reg_addr == IC_ENABLE[9:0]) reg_rdata = {9'b0, enable};
        else                                 reg_rdata = '0;
    end
endmodule
