// Single-port memory arbiter. The Host has absolute priority and is served in
// the same cycle (the CPU has no wait pin). Clients A and B hold req/addr/we/
// wdata until gnt; gnt is combinational, read data is valid in the grant cycle
// and a write happens at its rising edge. When both clients request, the one
// that was not granted last wins (round robin).
module shared_arb #(parameter int AW = 10) (
    input  logic          clk, rst_n,
    // Host
    input  logic          h_valid,
    input  logic [AW-1:0] h_addr,
    input  logic          h_we,
    input  logic [11:0]   h_wdata,
    // Client A
    input  logic          a_req,
    input  logic [AW-1:0] a_addr,
    input  logic          a_we,
    input  logic [11:0]   a_wdata,
    output logic          a_gnt,
    // Client B
    input  logic          b_req,
    input  logic [AW-1:0] b_addr,
    input  logic          b_we,
    input  logic [11:0]   b_wdata,
    output logic          b_gnt,
    // Memory
    output logic [AW-1:0] m_addr,
    output logic          m_we,
    output logic [11:0]   m_wdata
);
    logic last_b;   // 1 if B was granted last

    always_comb begin
        a_gnt = 1'b0;
        b_gnt = 1'b0;
        if (!h_valid) begin
            if (a_req && b_req) begin
                a_gnt =  last_b;
                b_gnt = ~last_b;
            end else begin
                a_gnt = a_req;
                b_gnt = b_req;
            end
        end
        if (h_valid) begin
            m_addr = h_addr;  m_we = h_we;  m_wdata = h_wdata;
        end else if (b_gnt) begin
            m_addr = b_addr;  m_we = b_we;  m_wdata = b_wdata;
        end else begin
            m_addr = a_addr;  m_we = a_gnt & a_we;  m_wdata = a_wdata;
        end
    end

    always_ff @(posedge clk) begin
        if (!rst_n)      last_b <= 1'b1;   // A first after reset
        else if (a_gnt)  last_b <= 1'b0;
        else if (b_gnt)  last_b <= 1'b1;
    end
endmodule
