// =========================================================
// 8x8 행렬 연산 사례: smoothing
// 8채널 센서 스무딩: Y = ([1,2,1]*X + C - B) / 4
// 이 파일은 fc8x8/generate.py 가 생성함. 직접 고치지 말고 생성기를 수정할 것.
// 코드(.TEXT)와 주소 표는 모든 사례가 같고, W, X, C, B 데이터만 다르다.
//   W 0x100 | X 0x140 | C 0x180 | B 0x1C0 | Y 0x200 | T0~T3 0x240 | 주소 표 0x250~0x310
//   8x8 행렬은 2x2 블록 순서(블록 행 우선)로 저장, 블록 안은 행 우선
// =========================================================

.TEXT
.ORG 0x000
    LIM 0x94      // Load the table header address
    LW x9, x10    // Read the initial descriptor pointer

.ORG 0x002        // Begin the next output tile
    // T0 = W[i,0] * X[0,j]
    LW x10, x9
    ADDI x9, 1
    MLWX1 x10
    LW x10, x9
    ADDI x9, 1
    MLWX2 x10
    LIM 0x90
    MMULSW x10

    // T1 = W[i,1] * X[1,j]
    LW x10, x9
    ADDI x9, 1
    MLWX1 x10
    LW x10, x9
    ADDI x9, 1
    MLWX2 x10
    LIM 0x91
    MMULSW x10

    // T2 = W[i,2] * X[2,j]
    LW x10, x9
    ADDI x9, 1
    MLWX1 x10
    LW x10, x9
    ADDI x9, 1
    MLWX2 x10
    LIM 0x92
    MMULSW x10

    // T3 = W[i,3] * X[3,j]
    LW x10, x9
    ADDI x9, 1
    MLWX1 x10
    LW x10, x9
    ADDI x9, 1
    MLWX2 x10
    LIM 0x93
    MMULSW x10

    // Sum all four partial products in the 12-bit matrix add path.
    LIM 0x90
    MLWX1 x10
    LIM 0x91
    MLWX2 x10
    MADD
    LIM 0x92
    MLWX2 x10
    MADD
    LIM 0x93
    MLWX2 x10
    MADD

    // Add the calibration tile, then subtract the baseline tile.
    LW x10, x9
    ADDI x9, 1
    MLWX2 x10
    MADD
    LW x10, x9
    ADDI x9, 1
    MLWX2 x10
    MSUB

    // Divide each signed numerator by 4, rounding toward negative infinity.
    SRAI x1
    SRAI x1
    SRAI x2
    SRAI x2
    SRAI x3
    SRAI x3
    SRAI x4
    SRAI x4

    // Store the tile and branch if another descriptor remains.
    LW x10, x9
    ADDI x9, 1
    MSWX1 x10
    LW x10, x9
    ADDI x9, 1
    BNEZ x10, x10
    HALT

.DATA

.ORG 0x100
    // W[0,0]
    3
    1
    1
    2
    // W[0,1]
    0
    0
    1
    0
    // W[0,2]
    0
    0
    0
    0
    // W[0,3]
    0
    0
    0
    0
    // W[1,0]
    0
    1
    0
    0
    // W[1,1]
    2
    1
    1
    2
    // W[1,2]
    0
    0
    1
    0
    // W[1,3]
    0
    0
    0
    0
    // W[2,0]
    0
    0
    0
    0
    // W[2,1]
    0
    1
    0
    0
    // W[2,2]
    2
    1
    1
    2
    // W[2,3]
    0
    0
    1
    0
    // W[3,0]
    0
    0
    0
    0
    // W[3,1]
    0
    0
    0
    0
    // W[3,2]
    0
    1
    0
    0
    // W[3,3]
    2
    1
    1
    3

.ORG 0x140
    // X[0,0]
    0
    5
    3
    9
    // X[0,1]
    10
    15
    15
    21
    // X[0,2]
    20
    25
    27
    1
    // X[0,3]
    30
    3
    7
    13
    // X[1,0]
    6
    13
    9
    17
    // X[1,1]
    20
    27
    25
    1
    // X[1,2]
    2
    9
    9
    17
    // X[1,3]
    16
    23
    25
    1
    // X[2,0]
    12
    21
    15
    25
    // X[2,1]
    30
    7
    3
    13
    // X[2,2]
    16
    25
    23
    1
    // X[2,3]
    2
    11
    11
    21
    // X[3,0]
    18
    29
    21
    1
    // X[3,1]
    8
    19
    13
    25
    // X[3,2]
    30
    9
    5
    17
    // X[3,3]
    20
    31
    29
    9

.ORG 0x180
    // C[0,0]
    2
    2
    3
    3
    // C[0,1]
    2
    2
    3
    3
    // C[0,2]
    2
    2
    3
    3
    // C[0,3]
    2
    2
    3
    3
    // C[1,0]
    4
    4
    5
    5
    // C[1,1]
    4
    4
    5
    5
    // C[1,2]
    4
    4
    5
    5
    // C[1,3]
    4
    4
    5
    5
    // C[2,0]
    6
    6
    7
    7
    // C[2,1]
    6
    6
    7
    7
    // C[2,2]
    6
    6
    7
    7
    // C[2,3]
    6
    6
    7
    7
    // C[3,0]
    8
    8
    9
    9
    // C[3,1]
    8
    8
    9
    9
    // C[3,2]
    8
    8
    9
    9
    // C[3,3]
    8
    8
    9
    9

.ORG 0x1C0
    // B[0,0]
    24
    24
    26
    26
    // B[0,1]
    24
    24
    26
    26
    // B[0,2]
    24
    24
    26
    26
    // B[0,3]
    24
    24
    26
    26
    // B[1,0]
    28
    28
    30
    30
    // B[1,1]
    28
    28
    30
    30
    // B[1,2]
    28
    28
    30
    30
    // B[1,3]
    28
    28
    30
    30
    // B[2,0]
    32
    32
    34
    34
    // B[2,1]
    32
    32
    34
    34
    // B[2,2]
    32
    32
    34
    34
    // B[2,3]
    32
    32
    34
    34
    // B[3,0]
    36
    36
    38
    38
    // B[3,1]
    36
    36
    38
    38
    // B[3,2]
    36
    36
    38
    38
    // B[3,3]
    36
    36
    38
    38

.ORG 0x200
    // 결과 영역 초기값 (0x555): 칩이 실제로 써야 정답과 일치
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555
    0x555

.ORG 0x250
    0x251  // 첫 블록 위치
    // Y[0,0]: W/X 4쌍, C, B, Y, 다음 PC
    0x100
    0x140
    0x104
    0x150
    0x108
    0x160
    0x10C
    0x170
    0x180
    0x1C0
    0x200
    0x002
    // Y[0,1]: W/X 4쌍, C, B, Y, 다음 PC
    0x100
    0x144
    0x104
    0x154
    0x108
    0x164
    0x10C
    0x174
    0x184
    0x1C4
    0x204
    0x002
    // Y[0,2]: W/X 4쌍, C, B, Y, 다음 PC
    0x100
    0x148
    0x104
    0x158
    0x108
    0x168
    0x10C
    0x178
    0x188
    0x1C8
    0x208
    0x002
    // Y[0,3]: W/X 4쌍, C, B, Y, 다음 PC
    0x100
    0x14C
    0x104
    0x15C
    0x108
    0x16C
    0x10C
    0x17C
    0x18C
    0x1CC
    0x20C
    0x002
    // Y[1,0]: W/X 4쌍, C, B, Y, 다음 PC
    0x110
    0x140
    0x114
    0x150
    0x118
    0x160
    0x11C
    0x170
    0x190
    0x1D0
    0x210
    0x002
    // Y[1,1]: W/X 4쌍, C, B, Y, 다음 PC
    0x110
    0x144
    0x114
    0x154
    0x118
    0x164
    0x11C
    0x174
    0x194
    0x1D4
    0x214
    0x002
    // Y[1,2]: W/X 4쌍, C, B, Y, 다음 PC
    0x110
    0x148
    0x114
    0x158
    0x118
    0x168
    0x11C
    0x178
    0x198
    0x1D8
    0x218
    0x002
    // Y[1,3]: W/X 4쌍, C, B, Y, 다음 PC
    0x110
    0x14C
    0x114
    0x15C
    0x118
    0x16C
    0x11C
    0x17C
    0x19C
    0x1DC
    0x21C
    0x002
    // Y[2,0]: W/X 4쌍, C, B, Y, 다음 PC
    0x120
    0x140
    0x124
    0x150
    0x128
    0x160
    0x12C
    0x170
    0x1A0
    0x1E0
    0x220
    0x002
    // Y[2,1]: W/X 4쌍, C, B, Y, 다음 PC
    0x120
    0x144
    0x124
    0x154
    0x128
    0x164
    0x12C
    0x174
    0x1A4
    0x1E4
    0x224
    0x002
    // Y[2,2]: W/X 4쌍, C, B, Y, 다음 PC
    0x120
    0x148
    0x124
    0x158
    0x128
    0x168
    0x12C
    0x178
    0x1A8
    0x1E8
    0x228
    0x002
    // Y[2,3]: W/X 4쌍, C, B, Y, 다음 PC
    0x120
    0x14C
    0x124
    0x15C
    0x128
    0x16C
    0x12C
    0x17C
    0x1AC
    0x1EC
    0x22C
    0x002
    // Y[3,0]: W/X 4쌍, C, B, Y, 다음 PC
    0x130
    0x140
    0x134
    0x150
    0x138
    0x160
    0x13C
    0x170
    0x1B0
    0x1F0
    0x230
    0x002
    // Y[3,1]: W/X 4쌍, C, B, Y, 다음 PC
    0x130
    0x144
    0x134
    0x154
    0x138
    0x164
    0x13C
    0x174
    0x1B4
    0x1F4
    0x234
    0x002
    // Y[3,2]: W/X 4쌍, C, B, Y, 다음 PC
    0x130
    0x148
    0x134
    0x158
    0x138
    0x168
    0x13C
    0x178
    0x1B8
    0x1F8
    0x238
    0x002
    // Y[3,3]: W/X 4쌍, C, B, Y, 다음 PC
    0x130
    0x14C
    0x134
    0x15C
    0x138
    0x16C
    0x13C
    0x17C
    0x1BC
    0x1FC
    0x23C
    0x000
