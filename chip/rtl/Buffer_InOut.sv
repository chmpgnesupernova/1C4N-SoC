module Buffer_InOut(
    input logic         switch,
    input logic [11:0]  DATA,
    output logic [11:0] IMM,
    inout wire  [11:0]  SRAM_Bus
);

    // 1. 읽기 통로 (SRAM_Bus -> IMM)
    assign IMM = SRAM_Bus;


    // 2. 쓰기 통로 (DATA -> SRAM_Bus)
    // 500nm 크리티컬 패스를 고려한 인버터 및 삼상버퍼 직결 구조
    wire [11:0] data_inv;

    // INVX1 포트 구조: input A, output Y -> 순서대로 (입력, 출력)
    // TBUFX1 포트 구조: input A, E, output Y -> 순서대로 (입력, 인에이블, 출력)

    // Bit 0
    INVX1  u_inv0   (DATA[0], data_inv[0]);
    TBUFX1 u_tbuf0  (data_inv[0], switch, SRAM_Bus[0]);

    // Bit 1
    INVX1  u_inv1   (DATA[1], data_inv[1]);
    TBUFX1 u_tbuf1  (data_inv[1], switch, SRAM_Bus[1]);

    // Bit 2
    INVX1  u_inv2   (DATA[2], data_inv[2]);
    TBUFX1 u_tbuf2  (data_inv[2], switch, SRAM_Bus[2]);

    // Bit 3
    INVX1  u_inv3   (DATA[3], data_inv[3]);
    TBUFX1 u_tbuf3  (data_inv[3], switch, SRAM_Bus[3]);

    // Bit 4
    INVX1  u_inv4   (DATA[4], data_inv[4]);
    TBUFX1 u_tbuf4  (data_inv[4], switch, SRAM_Bus[4]);

    // Bit 5
    INVX1  u_inv5   (DATA[5], data_inv[5]);
    TBUFX1 u_tbuf5  (data_inv[5], switch, SRAM_Bus[5]);

    // Bit 6
    INVX1  u_inv6   (DATA[6], data_inv[6]);
    TBUFX1 u_tbuf6  (data_inv[6], switch, SRAM_Bus[6]);

    // Bit 7
    INVX1  u_inv7   (DATA[7], data_inv[7]);
    TBUFX1 u_tbuf7  (data_inv[7], switch, SRAM_Bus[7]);

    // Bit 8
    INVX1  u_inv8   (DATA[8], data_inv[8]);
    TBUFX1 u_tbuf8  (data_inv[8], switch, SRAM_Bus[8]);

    // Bit 9
    INVX1  u_inv9   (DATA[9], data_inv[9]);
    TBUFX1 u_tbuf9  (data_inv[9], switch, SRAM_Bus[9]);

    // Bit 10
    INVX1  u_inv10  (DATA[10], data_inv[10]);
    TBUFX1 u_tbuf10 (data_inv[10], switch, SRAM_Bus[10]);

    // Bit 11
    INVX1  u_inv11  (DATA[11], data_inv[11]);
    TBUFX1 u_tbuf11 (data_inv[11], switch, SRAM_Bus[11]);

endmodule
