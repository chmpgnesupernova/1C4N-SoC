// tb_cc 용 Worker Firmware: out[j] = in[j] + tile_id + frame_id (j = 0-15), DONE, HALT
.INCLUDE "../../../sw/map/soc_map.inc"
.ORG 0x000
    LIM W_ARG_TILE_ID/4     // 0x3F0
    LW t0, addr
    ADDI addr, 1
    LW t1, addr             // frame_id
    LIM W_INPUT_BASE/4
    SUB ra, ra
    ADD ra, addr            // src
    LIM W_OUTPUT_BASE/4
    SUB sp, sp
    ADD sp, addr            // dst
    SUB m1, m1
    ADDI m1, 15
    ADDI m1, 1              // count 16
    SUB m2, m2
    ADDI m2, 1
.ALIGN 4
LOOP:
    LW t2, ra
    ADD t2, t0
    ADD t2, t1
    SW t2, sp
    ADDI ra, 1
    ADDI sp, 1
    SUB m1, m2
    LIM LOOP/4
    BNEZ m1, addr
    LIM 0xFF
    ADDI addr, 3            // 0x3FF
    SW m2, addr             // DONE
    HALT
.DATA
.ORG 0x200
0x123 0x456                 // 가중치 영역에 데이터가 실리는지 확인용
