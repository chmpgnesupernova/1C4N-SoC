// 기본 명령어: ALU, ADDI 0-15, SRAI, LIM, LW/SW, BNEZ (bit 9 마스킹)
.ORG 0x000
    SUB m6, m6          // m6 = 0
    ADDI m6, 15         // 15
    ADDI m6, 15         // 30
    SUB m7, m7
    SUB m7, m6          // -30
    SRAI m7             // -15
    SRAI m7             // -8
    ADD m6, m7          // 22
    LIM 0x80            // addr = 0x200
    SW m6, addr
    SW m7, addr         // overwrite with -8 (0xFF8)
    ADDI addr, 1
    SW m6, addr         // 0x201 = 22
    LW m8, addr         // m8 = 22
    SUB addr, addr
    ADDI addr, 3
    LW ra, addr         // ra = 0x203 = data
    LIM BR1/4
    BNEZ zero, addr     // not taken
    BNEZ m8, addr       // taken
    HALT                // skipped
.ALIGN 4
BR1:
    LIM 0x80            // addr = 0x200
    ADD addr, addr      // addr = 0x400 (bit 10 set, wraps to 0 in 12 bits? 0x400)
    LIM BR2/4
    SUB m1, m1
    ADD m1, addr
    LIM 0x80
    ADD m1, addr        // m1 = BR2 + 0x200: bit 9 set
    BNEZ m1, m1         // target = m1[8:0] = BR2
    HALT
.ALIGN 4
BR2:
    ADDI m2, 7
    LIM 0xFF            // addr = 0x3FC
    SW m2, addr
    SW m1, m6           // write to address m6 = 22 (0x016) -- data region of code space is fine
    HALT
.DATA
.ORG 0x203
0x5A5
