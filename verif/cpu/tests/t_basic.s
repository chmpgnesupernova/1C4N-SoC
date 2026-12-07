// 기본 명령어: ALU, ADDI 0-15, SRAI, LIM, LW/SW, BNEZ (bit 9 마스킹)
.ORG 0x000
    SUB t0, t0          // t0 = 0
    ADDI t0, 15         // 15
    ADDI t0, 15         // 30
    SUB t1, t1
    SUB t1, t0          // -30
    SRAI t1             // -15
    SRAI t1             // -8
    ADD t0, t1          // 22
    LIM 0x80            // addr = 0x200
    SW t0, addr
    SW t1, addr         // overwrite with -8 (0xFF8)
    ADDI addr, 1
    SW t0, addr         // 0x201 = 22
    LW t2, addr         // t2 = 22
    SUB addr, addr
    ADDI addr, 3
    LW ra, addr         // ra = 0x203 = data
    LIM BR1/4
    BNEZ zero, addr     // not taken
    BNEZ t2, addr       // taken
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
    SW m1, t0           // write to address t0 = 22 (0x016) -- data region of code space is fine
    HALT
.DATA
.ORG 0x203
0x5A5
