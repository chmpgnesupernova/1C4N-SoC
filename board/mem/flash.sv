// Behavioral Flash, 4,096 x 12-bit, read only, asynchronous read.
// The image is loaded from +FLASH=<hex>.
module flash (
    input  logic [11:0] addr,
    output logic [11:0] rdata
);
    logic [11:0] mem [0:4095];
    initial begin
        string f;
        for (int i = 0; i < 4096; i++) mem[i] = '0;
        if ($value$plusargs("FLASH=%s", f)) $readmemh(f, mem);
    end
    assign rdata = mem[addr];
endmodule
