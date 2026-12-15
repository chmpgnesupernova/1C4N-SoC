// Behavioral Boot ROM, 512 x 12-bit, asynchronous read.
// The bootloader image is loaded from +BOOTROM=<hex>.
module boot_rom (
    input  logic [8:0]  addr,
    output logic [11:0] rdata
);
    logic [11:0] mem [0:511];
    initial begin
        string f;
        for (int i = 0; i < 512; i++) mem[i] = '0;
        if ($value$plusargs("BOOTROM=%s", f)) $readmemh(f, mem);
    end
    assign rdata = mem[addr];
endmodule
