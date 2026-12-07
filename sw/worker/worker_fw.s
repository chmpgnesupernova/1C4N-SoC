// 1C4N Worker Firmware: CNN 합성곱 필터 하나 + FC 일부 (워커 k = 필터 k)
//
//  입력  0x300-0x37F  프레임 128워드 (1워드 8픽셀, bit 7 = 왼쪽)
//  인자  0x3F0 tile_id (= 필터 번호 k)
//  출력  0x380-0x389  클래스 0-9 부분 점수, 끝나면 0x3FF = 1, HALT
//
//  합성곱 3x3, stride 2, valid -> 15x15. 출력 (i, j) 는 입력 행 2i+r, 열 2j..2j+2 를 본다.
//  binary 입력이라 커널 행 r 의 기여는 세 픽셀 패턴(왼쪽 4, 가운데 2, 오른쪽 1)으로 표 T_r 에서 찾는다.
//  묶음 워드 w (bit 7..0) 에서 열 0, 2, 4, 6 에서 시작하는 창 4개:
//    win0 = w>>5, win1 = (w>>3) - 8(w>>6), win2 = (w>>1) - 8(w>>4), win3 = 2(w - 4(w>>2)) + (다음 워드>>7)
//  행의 마지막 워드의 win3 (j = 15) 는 acc[15] 에 쌓이고 버린다.
//  ReLU 후 5x5 합 pooling -> 특징 9개, f = min(feat >> SHIFT, 31), FC 는 MMULSW.
//  계산 순서와 값은 sw/app/golden.py 와 같다.
.INCLUDE "../map/soc_map.inc"

.EQU IMG    W_INPUT_BASE        // 0x300
.EQU OUTB   W_OUTPUT_BASE       // 0x380 점수 10
.EQU ACC    0x390               // 출력 행 하나의 누산 16
.EQU FEAT   0x3A0               // pooling 합 10 (마지막은 0, FC 쌍 맞춤)
.EQU SCR    0x3B0               // MMULSW 결과 4
.EQU TT     0x3C0               // T 표 3 x 8
.EQU VI     0x3D8               // 출력 행 i
.EQU VR     0x3D9               // 남은 커널 행
.EQU VEND   0x3DA               // 현재 입력 행의 끝 (다음 행 첫 워드 주소)
.EQU VFB    0x3DB               // 현재 pooled 행의 FEAT 주소
.EQU VPI    0x3DC               // pooled 행 안에서 남은 출력 행
.EQU VB     0x3DD               // 합성곱 bias
.EQU VFW    0x3DE               // FC 가중치 주소
.EQU VSH    0x3DF               // 특징 시프트
.EQU PTAB   0x1B0               // 워커별 가중치 블록 주소 표 4
.EQU PARAMS 0x1B4               // 가중치 블록 4 x 61 (0x1B4-0x2A7)

.ORG 0x000
    // ---- 내 가중치 블록 ----
    LIM W_ARG_TILE_ID/4
    LW t0, addr
    LIM PTAB/4
    ADD addr, t0
    LW t2, addr                 // t2 = 블록 주소 (conv_w 9, conv_b, shift, FC)
    // ---- T 표 (커널 행마다 8) ----
    LIM TT/4
    SUB sp, sp
    ADD sp, addr
    SUB m7, m7
    ADDI m7, 1                  // m7 = 1
    SUB m8, m8
    ADDI m8, 3
.ALIGN 4
TLOOP:
    LW m1, t2                   // 왼쪽 (패턴 4)
    ADDI t2, 1
    LW m2, t2                   // 가운데 (2)
    ADDI t2, 1
    LW m3, t2                   // 오른쪽 (1)
    ADDI t2, 1
    SW zero, sp
    ADDI sp, 1
    SW m3, sp
    ADDI sp, 1
    SW m2, sp
    ADDI sp, 1
    SUB m4, m4
    ADD m4, m2
    ADD m4, m3
    SW m4, sp
    ADDI sp, 1
    SW m1, sp
    ADDI sp, 1
    SUB m4, m4
    ADD m4, m1
    ADD m4, m3
    SW m4, sp
    ADDI sp, 1
    SUB m4, m4
    ADD m4, m1
    ADD m4, m2
    SW m4, sp
    ADDI sp, 1
    ADD m4, m3
    SW m4, sp
    ADDI sp, 1
    SUB m8, m7
    LIM TLOOP/4
    BNEZ m8, addr
    LW t0, t2                   // conv_b
    LIM VI/4
    ADDI addr, VB-VI
    SW t0, addr
    ADDI t2, 1
    LW t0, t2                   // shift
    ADDI addr, VSH-VB
    SW t0, addr
    ADDI t2, 1
    LIM VI/4
    ADDI addr, VFW-VI
    SW t2, addr                 // FC 가중치 주소
    // ---- 점수 10, FEAT 10 을 0 으로 ----
    LIM OUTB/4
    SUB sp, sp
    ADD sp, addr
    LIM FEAT/4
    SUB t1, t1
    ADD t1, addr
    SUB t0, t0
    ADDI t0, 10
.ALIGN 4
CLR2:
    SW zero, sp
    SW zero, t1
    ADDI sp, 1
    ADDI t1, 1
    SUB t0, m7
    LIM CLR2/4
    BNEZ t0, addr
    // ---- 행 루프 변수 ----
    LIM VI/4
    SW zero, addr               // i = 0
    LIM FEAT/4
    SUB t0, t0
    ADD t0, addr
    LIM VI/4
    ADDI addr, VFB-VI
    SW t0, addr                 // VFB = FEAT
    SUB t0, t0
    ADDI t0, 5
    ADDI addr, VPI-VFB
    SW t0, addr                 // VPI = 5

// ======== 출력 행 i ========
.ALIGN 4
ROWLOOP:
    LIM VI/4
    ADDI addr, VB-VI
    LW m1, addr                 // bias
    LIM ACC/4
    SUB sp, sp
    ADD sp, addr
    SUB t0, t0
    ADDI t0, 15
    ADDI t0, 1                  // 16
.ALIGN 4
AINIT:
    SW m1, sp
    ADDI sp, 1
    SUB t0, m7
    LIM AINIT/4
    BNEZ t0, addr
    LIM VI/4
    LW m1, addr                 // i
    SUB sp, sp
    ADD sp, m1
    ADD sp, sp
    ADD sp, sp
    ADD sp, sp                  // 8i
    LIM IMG/4
    ADD sp, addr                // sp = 입력 행 2i 의 첫 워드
    LIM TT/4
    SUB t2, t2
    ADD t2, addr                // t2 = T_0
    SUB t0, t0
    ADDI t0, 3
    LIM VI/4
    ADDI addr, VR-VI
    SW t0, addr                 // VR = 3

// ---- 커널 행 r: 입력 행 하나 (4워드, 창 16개) ----
.ALIGN 4
RLOOP:
    LIM ACC/4
    SUB ra, ra
    ADD ra, addr                // ra = acc[0]
    SUB t0, t0
    ADD t0, sp
    ADDI t0, 4
    LIM VI/4
    ADDI addr, VEND-VI
    SW t0, addr
.ALIGN 4
WLOOP:
    LW m1, sp                   // w
    SUB m2, m2
    ADD m2, m1
    SRAI m2                     // w>>1
    SUB m3, m3
    ADD m3, m2
    SRAI m3                     // w>>2
    SUB m4, m4
    ADD m4, m3
    SRAI m4                     // w>>3
    SUB m5, m5
    ADD m5, m4
    SRAI m5                     // w>>4
    SUB m6, m6
    ADD m6, m5
    SRAI m6                     // w>>5
    SUB m8, m8
    ADD m8, m6
    SRAI m8                     // w>>6
    // win0 = w>>5
    SUB addr, addr
    ADD addr, t2
    ADD addr, m6
    LW t1, addr
    LW addr, ra
    ADD addr, t1
    SW addr, ra
    ADDI ra, 1
    // win1 = (w>>3) - 8(w>>6)
    SUB t0, t0
    ADD t0, m8
    ADD t0, t0
    ADD t0, t0
    ADD t0, t0
    SUB t1, t1
    ADD t1, m4
    SUB t1, t0
    SUB addr, addr
    ADD addr, t2
    ADD addr, t1
    LW t1, addr
    LW addr, ra
    ADD addr, t1
    SW addr, ra
    ADDI ra, 1
    // win2 = (w>>1) - 8(w>>4)
    SUB t0, t0
    ADD t0, m5
    ADD t0, t0
    ADD t0, t0
    ADD t0, t0
    SUB t1, t1
    ADD t1, m2
    SUB t1, t0
    SUB addr, addr
    ADD addr, t2
    ADD addr, t1
    LW t1, addr
    LW addr, ra
    ADD addr, t1
    SW addr, ra
    ADDI ra, 1
    // win3 = 2(w - 4(w>>2)) + (다음 워드 >> 7)
    SUB t0, t0
    ADD t0, m3
    ADD t0, t0
    ADD t0, t0
    SUB t1, t1
    ADD t1, m1
    SUB t1, t0
    ADD t1, t1
    SUB t0, t0
    ADD t0, sp
    ADDI t0, 1
    LW t0, t0
    SRAI t0
    SRAI t0
    SRAI t0
    SRAI t0
    SRAI t0
    SRAI t0
    SRAI t0
    ADD t1, t0
    SUB addr, addr
    ADD addr, t2
    ADD addr, t1
    LW t1, addr
    LW addr, ra
    ADD addr, t1
    SW addr, ra
    ADDI ra, 1
    // 다음 워드
    ADDI sp, 1
    LIM VI/4
    ADDI addr, VEND-VI
    LW t0, addr
    SUB t0, sp
    LIM WLOOP/4
    BNEZ t0, addr
    // 다음 커널 행: sp 는 이미 다음 입력 행
    ADDI t2, 8
    LIM VI/4
    ADDI addr, VR-VI
    LW t0, addr
    SUB t0, m7
    SW t0, addr
    LIM RLOOP/4
    BNEZ t0, addr

// ---- ReLU + pooling: acc[0..14] -> FEAT[VFB + j/5] ----
    LIM ACC/4
    SUB ra, ra
    ADD ra, addr
    LIM VI/4
    ADDI addr, VFB-VI
    LW t2, addr                 // t2 = FEAT 칸
    SUB m8, m8
    ADDI m8, 3
.ALIGN 4
PGROUP:
    SUB m6, m6
    ADDI m6, 5
.ALIGN 4
PLOOP:
    LW t0, ra
    ADDI ra, 1
    SUB t1, t1
    ADD t1, t0
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1                     // 0 (양수) 또는 -1 (음수)
    LIM PSKIP/4
    BNEZ t1, addr
    LW t1, t2
    ADD t1, t0
    SW t1, t2
.ALIGN 4
PSKIP:
    SUB m6, m7
    LIM PLOOP/4
    BNEZ m6, addr
    ADDI t2, 1
    SUB m8, m7
    LIM PGROUP/4
    BNEZ m8, addr
    // pooled 행: 5 출력 행마다 FEAT 3칸 이동
    LIM VI/4
    ADDI addr, VPI-VI
    LW t0, addr
    SUB t0, m7
    SW t0, addr
    LIM NEXTROW/4
    BNEZ t0, addr
    SUB t0, t0
    ADDI t0, 5
    LIM VI/4
    ADDI addr, VPI-VI
    SW t0, addr
    LIM VI/4
    ADDI addr, VFB-VI
    LW t0, addr
    ADDI t0, 3
    SW t0, addr
.ALIGN 4
NEXTROW:
    LIM VI/4
    LW t0, addr
    ADDI t0, 1
    SW t0, addr                 // i++
    SUB t1, t1
    ADDI t1, 15
    SUB t1, t0                  // 15 - i
    LIM ROWLOOP/4
    BNEZ t1, addr

// ---- 특징: f = min(feat >> SHIFT, 31) ----
    LIM FEAT/4
    SUB t2, t2
    ADD t2, addr
    SUB m8, m8
    ADDI m8, 9
    SUB m5, m5
    ADDI m5, 15
    ADDI m5, 15
    ADDI m5, 1                  // 31
.ALIGN 4
FLOOP:
    LW t0, t2
    LIM VI/4
    ADDI addr, VSH-VI
    LW m6, addr                 // 시프트 횟수 (0 일 수 있음)
.ALIGN 4
FSH:
    LIM FSH_DO/4
    BNEZ m6, addr
    LIM FSH_END/4
    BNEZ m7, addr
.ALIGN 4
FSH_DO:
    SRAI t0
    SUB m6, m7
    LIM FSH/4
    BNEZ m7, addr
.ALIGN 4
FSH_END:
    SUB t1, t1
    ADD t1, t0
    SUB t1, m5                  // f - 31
    LIM FCHK/4
    BNEZ t1, addr               // 31 이 아니면 부호 확인
    LIM FSTORE/4
    BNEZ m7, addr               // 정확히 31
.ALIGN 4
FCHK:
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    SRAI t1
    LIM FSTORE/4
    BNEZ t1, addr               // f < 31 이면 그대로
    SUB t0, t0
    ADD t0, m5                  // f > 31 이면 31
.ALIGN 4
FSTORE:
    SW t0, t2
    ADDI t2, 1
    SUB m8, m7
    LIM FLOOP/4
    BNEZ m8, addr

// ---- FC: 특징 쌍 (a, b) 마다 클래스 쌍 5개, MMULSW 로 [f_a f_b; 0 0] x [W_ac W_ac+1; W_bc W_bc+1] ----
// 가중치는 한 워드에 6비트 둘. MMULSW 는 하위 6비트만 곱하므로 낮은 쪽은 그대로, 높은 쪽은 SRAI 6번.
    LIM VI/4
    ADDI addr, VFW-VI
    LW t2, addr                 // t2 = FC 가중치
    LIM FEAT/4
    SUB ra, ra
    ADD ra, addr                // ra = 특징 쌍
    SUB m3, m3
    SUB m4, m4
.ALIGN 4
FCP:
    LW m1, ra
    ADDI ra, 1
    LW m2, ra                   // 마지막 쌍은 FEAT[9] = 0
    ADDI ra, 1
    LIM OUTB/4
    SUB sp, sp
    ADD sp, addr
.ALIGN 4
FCQ:
    LW m5, t2                   // W_ac (하위 6비트)
    SUB m6, m6
    ADD m6, m5
    SRAI m6
    SRAI m6
    SRAI m6
    SRAI m6
    SRAI m6
    SRAI m6                     // W_ac+1
    ADDI t2, 1
    LW m7, t2                   // W_bc
    SUB m8, m8
    ADD m8, m7
    SRAI m8
    SRAI m8
    SRAI m8
    SRAI m8
    SRAI m8
    SRAI m8                     // W_bc+1
    ADDI t2, 1
    LIM SCR/4
    MMULSW addr
    LW t0, addr
    LW t1, sp
    ADD t1, t0
    SW t1, sp
    ADDI sp, 1
    ADDI addr, 1
    LW t0, addr
    LW t1, sp
    ADD t1, t0
    SW t1, sp
    ADDI sp, 1
    SUB t0, t0
    LIM OUTB/4
    ADDI addr, 10
    ADD t0, addr
    SUB t0, sp                  // OUTB+10 - sp
    LIM FCQ/4
    BNEZ t0, addr
    // 다음 특징 쌍 (FEAT+10 에서 끝)
    LIM FEAT/4
    ADDI addr, 10
    SUB t0, t0
    ADD t0, addr
    SUB t0, ra
    LIM FCP/4
    BNEZ t0, addr

// ---- 끝 ----
    LIM 0xFF
    ADDI addr, 3                // 0x3FF
    SW m7, addr                 // DONE = 1
    HALT

// ---- 가중치 ----
.DATA
.ORG PTAB
    .WORD WK0, WK1, WK2, WK3
.ORG PARAMS
.INCLUDE "../app/weights.inc"
