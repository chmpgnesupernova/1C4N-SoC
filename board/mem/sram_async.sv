// Behavioral SRAM: asynchronous read, synchronous write.
// Used for Host SRAM, Shared RAM and Local SRAM.
//   PLUSARG: if +<PLUSARG>=<hex> is given, the memory starts from that file.
// Fault injection (POST tests): +<PLUSARG>_FAULT=<addr>,<mask>,<value> forces
// the masked bits of one address to <value> on every read.
module sram_async #(
    parameter int    AW      = 10,
    parameter int    DEPTH   = 1 << AW,
    parameter string PLUSARG = ""
) (
    input  logic          clk,
    input  logic [AW-1:0] addr,
    output logic [11:0]   rdata,
    input  logic          we,
    input  logic [11:0]   wdata
);
    logic [11:0] mem [0:DEPTH-1];
    int          fault_addr = -1;
    logic [11:0] fault_mask = '0, fault_val = '0;

    initial begin
        string f, fmt;
        int a, m, v;
        for (int i = 0; i < DEPTH; i++) mem[i] = '0;
        if (PLUSARG != "") begin
            fmt = {PLUSARG, "=%s"};
            if ($value$plusargs(fmt, f)) $readmemh(f, mem);
            fmt = {PLUSARG, "_FAULT=%s"};
            if ($value$plusargs(fmt, f)) begin
                void'($sscanf(f, "%h,%h,%h", a, m, v));
                fault_addr = a; fault_mask = m[11:0]; fault_val = v[11:0];
            end
        end
    end

    always_comb begin
        rdata = mem[addr];
        if (int'(addr) == fault_addr)
            rdata = (rdata & ~fault_mask) | (fault_val & fault_mask);
    end

    always_ff @(posedge clk)
        if (we) mem[addr] <= wdata;
endmodule
