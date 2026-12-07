#!/usr/bin/env python3
"""
8x8 행렬 연산 어플리케이션 사례 생성기 + 정답(golden) 계산

실행 (프로젝트 루트에서, 보통은 fc8x8/run.sh 가 자동으로 실행):
    python3 fc8x8/generate.py

어플리케이션 (모든 사례 공통, 명령어 68워드):
    Y = floor( (W * X + C - B) / 4 )          W, X, C, B, Y 는 모두 8x8, 12비트 부호 있는 정수
    - 2x2 MMULSW 를 16개 출력 블록 x 부분곱 4개로 타일링
    - C - B 는 바이어스, /4 는 SRAI 2회(내림)로 하는 재양자화
    - 블록별 주소는 0x250 부터의 주소 표에서 읽고, 표의 "다음 PC" 로 BNEZ 루프를 돈다

사례 (코드와 주소 표는 같고, 데이터 W, X, C, B 만 다름):
    dense_int : 양자화 FC(Dense) 레이어. 부호 있는 정수 가중치/입력, 채널별 바이어스
    smoothing : 8채널 센서 스무딩. [1,2,1] 커널(가장자리 복제) + 보정(C) - 기준값(B)

생성물 (fc8x8/cases/):
    <case>.s              팀 툴 문법 어셈블리 (asm_verify.sh 로도 확인 가능)
    <case>_firmware.hex   SRAM 초기화 파일 1024워드 (코드 + 데이터 + 주소 표)
    <case>_expected.hex   정답 Y 64워드 (SRAM 0x200~0x23F 배치 그대로)
    <case>.json           사례 데이터와 정답 (행렬 형태, 보고서용)

어셈블은 팀 검증 툴(tools/program_verify.py)로 한다 -> assembler.sh 와 같은 인코딩.
생성 후 같은 툴(ISS)로 펌웨어를 실행해 결과 64워드가 정답과 같은지 확인한다.
정답은 칩 연산 순서를 흉내 내지 않고 수식으로 직접 계산한다.
대신 칩의 계산 순서(부분곱 -> MADD 누적 -> +C -> -B)를 따라가며 모든 중간값이
곱셈기 입력 범위와 12비트 범위 안인지 검사하고, 벗어나면 생성을 멈춘다.
"""
import json
import os
import random
import sys

APP = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(APP)
sys.path.insert(0, os.path.join(ROOT, "tools"))
from program_verify import NPUVerifier  # noqa: E402

# ===== 하드웨어 제약 (rtl/MUL.sv, 12비트 데이터 경로) ======================
MUL_MIN, MUL_MAX = -32, 31          # 곱셈기 피연산자 (6비트 부호 있음)
DATA_MIN, DATA_MAX = -2048, 2047    # 12비트 부호 있음

# ===== 메모리 맵 (코드와 주소 표가 이 배치를 가정함) =======================
W_BASE, X_BASE, C_BASE, B_BASE, Y_BASE = 0x100, 0x140, 0x180, 0x1C0, 0x200
T_BASE = 0x240                      # 임시 부분곱 T0~T3 (0x240~0x24F)
TABLE_BASE = 0x250                  # 주소 표 (0x250~0x310)
LOOP_PC = 0x002
POISON = 0x555                      # 결과 영역 초기값: 0 결과도 실제로 써야 통과

# ===== 어플리케이션 코드 (program_sensor8x8.s 의 .TEXT 부분 그대로) =========
CODE = """\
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
"""


# ===== 사례 데이터 ========================================================
def toeplitz_edge_replicate(kernel):
    """3탭 커널을 8x8 행렬로 펼침. 범위 밖 이웃은 가장자리 채널로 대체."""
    w = [[0] * 8 for _ in range(8)]
    for r in range(8):
        for d, k in zip((-1, 0, 1), kernel):
            w[r][min(7, max(0, r + d))] += k
    return w


def case_dense_int():
    """양자화 FC 레이어: Y = (W*X + bias) >> 2.
    W: 출력 뉴런 8개 x 입력 특징 8개, X: 입력 특징 8개 x 샘플 8개 (배치).
    값은 -12~12 정수 (8개 곱의 누적이 12비트를 넘지 않도록)."""
    rng = random.Random(2026)
    w = [[rng.randint(-12, 12) for _ in range(8)] for _ in range(8)]
    x = [[rng.randint(-12, 12) for _ in range(8)] for _ in range(8)]
    bias = [rng.randint(-40, 40) for _ in range(8)]
    c = [[bias[r]] * 8 for r in range(8)]          # 출력 뉴런별 바이어스
    b = [[0] * 8 for _ in range(8)]
    return dict(
        title="양자화 FC(Dense) 레이어: Y = (W*X + bias) / 4",
        rows="출력 뉴런 0~7", cols="샘플 0~7",
        W=w, X=x, C=c, B=b,
    )


def case_smoothing():
    """8채널 센서 스무딩 (program_sensor8x8.s 의 원래 데이터)."""
    x_cols_tiles = {  # program_sensor8x8.s 의 X 블록 (행 우선 4원소)
        (0, 0): [0, 5, 3, 9], (0, 1): [10, 15, 15, 21], (0, 2): [20, 25, 27, 1], (0, 3): [30, 3, 7, 13],
        (1, 0): [6, 13, 9, 17], (1, 1): [20, 27, 25, 1], (1, 2): [2, 9, 9, 17], (1, 3): [16, 23, 25, 1],
        (2, 0): [12, 21, 15, 25], (2, 1): [30, 7, 3, 13], (2, 2): [16, 25, 23, 1], (2, 3): [2, 11, 11, 21],
        (3, 0): [18, 29, 21, 1], (3, 1): [8, 19, 13, 25], (3, 2): [30, 9, 5, 17], (3, 3): [20, 31, 29, 9],
    }
    x = from_tiles(x_cols_tiles)
    c = [[2 * (r // 2) + 2 + (r % 2)] * 8 for r in range(8)]      # 2,3,4,5,6,7,8,9
    b = [[4 * (r // 2) + 24 + 2 * (r % 2)] * 8 for r in range(8)]  # 24,26,28,30,32,34,36,38
    return dict(
        title="8채널 센서 스무딩: Y = ([1,2,1]*X + C - B) / 4",
        rows="채널 0~7", cols="샘플 0~7",
        W=toeplitz_edge_replicate((1, 2, 1)), X=x, C=c, B=b,
    )


CASES = {
    "dense_int": case_dense_int,
    "smoothing": case_smoothing,
}


# ===== 행렬 <-> 메모리 배치 ===============================================
def to_tiles(m):
    """8x8 행렬 -> 64워드: 2x2 블록을 블록 행 우선, 블록 안은 행 우선."""
    out = []
    for ti in range(4):
        for tj in range(4):
            out += [m[2 * ti][2 * tj], m[2 * ti][2 * tj + 1], m[2 * ti + 1][2 * tj], m[2 * ti + 1][2 * tj + 1]]
    return out


def from_tiles(tiles):
    m = [[0] * 8 for _ in range(8)]
    for (ti, tj), v in tiles.items():
        m[2 * ti][2 * tj], m[2 * ti][2 * tj + 1], m[2 * ti + 1][2 * tj], m[2 * ti + 1][2 * tj + 1] = v
    return m


def tile_addr(base, ti, tj):
    return base + 4 * (4 * ti + tj)


def address_table():
    """출력 블록 16개 x (W/X 4쌍, C, B, Y, 다음 PC) + 맨 앞 시작 위치 1워드."""
    words = [TABLE_BASE + 1]
    for ti in range(4):
        for tj in range(4):
            for k in range(4):
                words += [tile_addr(W_BASE, ti, k), tile_addr(X_BASE, k, tj)]
            last = (ti, tj) == (3, 3)
            words += [tile_addr(C_BASE, ti, tj), tile_addr(B_BASE, ti, tj),
                      tile_addr(Y_BASE, ti, tj), 0 if last else LOOP_PC]
    return words


# ===== 정답 및 범위 검사 =================================================
def golden(case):
    w, x, c, b = case["W"], case["X"], case["C"], case["B"]
    return [[(sum(w[r][k] * x[k][col] for k in range(8)) + c[r][col] - b[r][col]) // 4
             for col in range(8)] for r in range(8)]


def check_ranges(name, case):
    """칩의 계산 순서대로 중간값을 따라가며 하드웨어 범위를 검사."""
    w, x, c, b = case["W"], case["X"], case["C"], case["B"]
    for label, m in (("W", w), ("X", x)):
        for row in m:
            for v in row:
                if not MUL_MIN <= v <= MUL_MAX:
                    sys.exit(f"[{name}] {label} 값 {v} 가 곱셈기 입력 범위({MUL_MIN}~{MUL_MAX}) 밖")
    for label, m in (("C", c), ("B", b)):
        for row in m:
            for v in row:
                if not DATA_MIN <= v <= DATA_MAX:
                    sys.exit(f"[{name}] {label} 값 {v} 가 12비트 범위 밖")
    worst = 0
    for r in range(8):
        for col in range(8):
            acc = 0
            for k in range(4):  # 부분곱 T_k (MMULSW: 곱 2개의 합) -> MADD 누적
                part = w[r][2 * k] * x[2 * k][col] + w[r][2 * k + 1] * x[2 * k + 1][col]
                acc += part
                for v in (part, acc):
                    worst = max(worst, abs(v))
                    if not DATA_MIN <= v <= DATA_MAX:
                        sys.exit(f"[{name}] Y[{r},{col}] 계산 중 12비트 오버플로우 ({v})")
            for v in (acc + c[r][col], acc + c[r][col] - b[r][col]):
                worst = max(worst, abs(v))
                if not DATA_MIN <= v <= DATA_MAX:
                    sys.exit(f"[{name}] Y[{r},{col}] 보정 중 12비트 오버플로우 ({v})")
    return worst


# ===== 생성 ===============================================================
def make_asm(name, case, table):
    lines = [
        "// =========================================================",
        f"// 8x8 행렬 연산 사례: {name}",
        f"// {case['title']}",
        "// 이 파일은 fc8x8/generate.py 가 생성함. 직접 고치지 말고 생성기를 수정할 것.",
        "// 코드(.TEXT)와 주소 표는 모든 사례가 같고, W, X, C, B 데이터만 다르다.",
        "//   W 0x100 | X 0x140 | C 0x180 | B 0x1C0 | Y 0x200 | T0~T3 0x240 | 주소 표 0x250~0x310",
        "//   8x8 행렬은 2x2 블록 순서(블록 행 우선)로 저장, 블록 안은 행 우선",
        "// =========================================================",
        "",
        CODE.rstrip(),
        "",
        ".DATA",
    ]
    for base, label in ((W_BASE, "W"), (X_BASE, "X"), (C_BASE, "C"), (B_BASE, "B")):
        words = to_tiles(case[label])
        lines += ["", f".ORG 0x{base:03X}"]
        for i in range(16):
            lines.append(f"    // {label}[{i // 4},{i % 4}]")
            lines += [f"    {v}" for v in words[4 * i:4 * i + 4]]
    lines += ["", f".ORG 0x{Y_BASE:03X}", "    // 결과 영역 초기값 (0x555): 칩이 실제로 써야 정답과 일치"]
    lines += [f"    0x{POISON:03X}"] * 64
    lines += ["", f".ORG 0x{TABLE_BASE:03X}", f"    0x{table[0]:03X}  // 첫 블록 위치"]
    for blk in range(16):
        ti, tj = divmod(blk, 4)
        lines.append(f"    // Y[{ti},{tj}]: W/X 4쌍, C, B, Y, 다음 PC")
        lines += [f"    0x{v:03X}" for v in table[1 + 12 * blk:1 + 12 * blk + 12]]
    return "\n".join(lines) + "\n"


def assemble(asm_path):
    """팀 검증 툴로 어셈블 (assembler.sh 와 같은 경로)."""
    v = NPUVerifier(trace=False)
    v.load_s_file(asm_path)
    return [w & 0xFFF for w in v.sram]


def main():
    out_dir = os.path.join(APP, "cases")
    os.makedirs(out_dir, exist_ok=True)
    table = address_table()
    for name, make in CASES.items():
        case = make()
        worst = check_ranges(name, case)
        y = golden(case)

        asm_path = os.path.join(out_dir, f"{name}.s")
        with open(asm_path, "w", encoding="utf-8", newline="\n") as f:
            f.write(make_asm(name, case, table))
        mem = assemble(asm_path)

        # 어셈블 결과가 의도한 배치와 같은지 확인
        for base, label in ((W_BASE, "W"), (X_BASE, "X"), (C_BASE, "C"), (B_BASE, "B")):
            if mem[base:base + 64] != [v & 0xFFF for v in to_tiles(case[label])]:
                sys.exit(f"[{name}] {label} 배치가 어셈블 결과와 다름")
        if mem[TABLE_BASE:TABLE_BASE + len(table)] != table:
            sys.exit(f"[{name}] 주소 표가 어셈블 결과와 다름")
        code_words = max(a for a in range(W_BASE) if mem[a]) + 1

        with open(os.path.join(out_dir, f"{name}_firmware.hex"), "w", encoding="ascii", newline="\n") as f:
            f.write("".join(f"{w:03X}\n" for w in mem))
        with open(os.path.join(out_dir, f"{name}_expected.hex"), "w", encoding="ascii", newline="\n") as f:
            f.write("".join(f"{v & 0xFFF:03X}\n" for v in to_tiles(y)))
        with open(os.path.join(out_dir, f"{name}.json"), "w", encoding="utf-8", newline="\n") as f:
            json.dump(dict(title=case["title"], rows=case["rows"], cols=case["cols"],
                           W=case["W"], X=case["X"], C=case["C"], B=case["B"], Y=y),
                      f, ensure_ascii=False, indent=1)

        # ISS(팀 검증 툴)로 실행해 결과 확인
        iss = NPUVerifier(trace=False)
        iss.sram = list(mem)
        while not iss.halted and iss.step_count < 5000:
            iss.step()
        got = [iss.to_signed12(v) for v in iss.sram[Y_BASE:Y_BASE + 64]]
        if iss.errors or not iss.halted or got != to_tiles(y):
            sys.exit(f"[{name}] ISS CHECK FAILED")

        print(f"[{name}] {case['title']}  (ISS PASS, {iss.step_count} instructions)")
        print(f"  명령어 {code_words}워드, 주소 표 {len(table)}워드, 계산 중 최대 크기 {worst} (한계 2047)")
        print(f"  정답 Y (행 = {case['rows']}, 열 = {case['cols']}):")
        for row in y:
            print("   " + "".join(f"{v:6d}" for v in row))


if __name__ == "__main__":
    main()
