// 행렬 명령어: MLWX, MMULSW(6비트 부호, 넘침), MADD/MSUB, MSWX, 예약 funct, Rs 별칭
.ORG 0x000
    LIM 0x40            // 0x100
    MLWX1 addr
    LIM 0x41            // 0x104
    MLWX2 addr
    LIM 0x80            // 0x200
    MMULSW addr
    MADD
    LIM 0x81
    MSWX1 addr          // 0x204..
    MSUB
    MSUB
    LIM 0x82
    MSWX1 addr          // 0x208..
    LIM 0x83
    MSWX2 addr          // 0x20C..
    .WORD 0x830         // MAT funct 011 (예약): NOP
    LIM 0x42            // 0x108: 6비트 넘침 값
    MLWX1 addr
    LIM 0x43
    MLWX2 addr
    LIM 0x84
    MMULSW addr         // 0x210..
    // Rs 별칭: MLWX1 m2 (m2 를 덮어쓰며 주소가 바뀜)
    LIM 0x44
    SUB m2, m2
    ADD m2, addr        // m2 = 0x110
    MLWX1 m2
    LIM 0x85
    MSWX1 addr          // 0x214..
    // MMULSW 결과 주소를 X 레지스터로 (m5 = 0x218)
    LIM 0x86
    SUB m5, m5
    ADD m5, addr
    MMULSW m5
    HALT
.DATA
.ORG 0x100
1 2 3 4
5 -6 7 8
.ORG 0x108
31 -32 32 63        // 32 -> -32, 63 -> -1 (하위 6비트)
-1 100 0x7FF 33
.ORG 0x110
0x111 0x222 0x333 0x444
0x115 0x116 0x117 0x118
