module SRAM (
    input logic         clk,
    top_if.SRAM_if      SRAM_port
);
    import top_pkg::*;
    string data_file;

    logic [INT_WIDTH-1:0] sram [0:SRAM_WORD-1];

    logic [INT_WIDTH-1:0] indata;   // CPU가 보낸 데이터
    logic [INT_WIDTH-1:0] outdata;  // CPU로 수송될 데이터
    integer k;

    initial begin
        if (!$value$plusargs("DATA=%s", data_file))
            data_file = "./program/firmware.hex";
        for (k = 0; k < SRAM_WORD; k = k + 1)
            sram[k] = 12'd0;
        $readmemh(data_file, sram);
    end

    assign outdata = sram[SRAM_port.sram_addr];

    always @(posedge clk) begin
        if (SRAM_port.memwrite) begin
            sram[SRAM_port.sram_addr] <= indata;
        end else begin end
    end

    Buffer_InOut buffer_sram (
        .switch(~SRAM_port.memwrite),
        .DATA(outdata),
        .IMM(indata),
        .SRAM_Bus(SRAM_port.data_bus)
    );
endmodule