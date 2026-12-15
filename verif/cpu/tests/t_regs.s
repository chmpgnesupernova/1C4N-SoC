// 레지스터 폭과 미구현 레지스터: ra, sp 는 10비트, ira 는 일반 읽기 0, x13-x15 는 없음
.ORG 0x000
    LIM 0xFF
    SUB ra, ra
    ADD ra, addr        // ra = 0x3FC
    ADDI ra, 15         // 0x40B -> 10비트 0x00B
    SUB sp, sp
    SUB sp, addr        // -0x3FC = 0xC04 -> 0x004
    SUB m1, m1
    ADDI m1, 7
    ADD x13, m1         // 쓰기 무시
    ADD x14, m1
    ADD x15, m1
    SUB m2, m2
    ADD m2, x13         // 0
    ADD m2, x15         // 0
    ADD m2, ira         // 0
    SUB ira, ira
    ADDI ira, 5         // 쓰기 무시
    LIM 0x80            // addr = 0x200
    SW ra, addr
    ADDI addr, 1
    SW sp, addr
    ADDI addr, 1
    SW m2, addr
    ADDI addr, 1
    SW x14, addr        // 0
    ADDI addr, 1
    SW ira, addr        // 0
    SRAI sp             // 0x002
    SUB ra, ra
    SUB ra, m1          // -7 = 0xFF9 -> 0x3F9
    SRAI ra             // 양수 0x1FC
    ADDI addr, 1
    SW ra, addr
    ADDI addr, 1
    SW sp, addr
    HALT
