#!/usr/bin/env python3
"""1C4N 12-bit CPU 어셈블러.

문법
  주석        //, #, ;
  라벨        NAME:            (같은 줄에 명령어를 이어 써도 된다)
  .TEXT/.DATA 다음 줄을 명령어/데이터로 해석
  .ORG e      다음 워드 주소
  .EQU N e    상수 정의
  .INCLUDE "f" 다른 파일 포함 (현재 파일 기준 경로)
  .WORD e,... 워드 직접 배치 (모드 무관)
  .FILL n, v  v 를 n 번 배치
  .ALIGN n    주소를 n 의 배수로
  수식        + - * / % ( ) 와 단항 -. '/' 는 나누어떨어지지 않으면 오류
  레지스터    zero m1-m8 ra addr ira sp t0-t2 또는 x0-x15

사용
  python3 asm.py in.s -o out.hex [--size 1024] [--list out.lst]
라이브러리
  assemble(path) -> Image(words: dict addr->word, symbols: dict, text_addrs: set)
"""
import argparse
import ast
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

REGS = {"zero": 0, "m1": 1, "m2": 2, "m3": 3, "m4": 4, "m5": 5, "m6": 6, "m7": 7,
        "m8": 8, "ra": 9, "addr": 10, "ira": 11, "sp": 12, "t0": 13, "t1": 14, "t2": 15}
REGS.update({f"x{i}": i for i in range(16)})

R_OPS = {"ADD": 0x0, "SUB": 0x1, "LW": 0x2, "SW": 0x3, "BNEZ": 0x4}
MAT_FUNCT = {"MADD": 0b000, "MSUB": 0b001, "MMULSW": 0b010, "MLWX2": 0b100,
             "MLWX1": 0b101, "MSWX1": 0b110, "MSWX2": 0b111}
SYS_FUNCT = {"RETI": 0x0, "EI": 0x1, "DI": 0x2, "WFI": 0x3}
MNEMONICS = set(R_OPS) | set(MAT_FUNCT) | set(SYS_FUNCT) | {"ADDI", "SRAI", "LIM", "HALT"}
PC_LIMIT = 0x200


class AsmError(Exception):
    pass


@dataclass
class Image:
    words: dict = field(default_factory=dict)      # addr -> 12-bit word
    symbols: dict = field(default_factory=dict)
    text_addrs: set = field(default_factory=set)   # 명령어가 놓인 주소
    listing: list = field(default_factory=list)    # (addr, word, source)

    def to_list(self, size):
        out = [0] * size
        for a, w in self.words.items():
            if a >= size:
                raise AsmError(f"주소 {a:#x} 가 출력 크기 {size} 를 넘는다")
            out[a] = w
        return out

    def extent(self):
        """사용한 주소의 끝 + 1 (0 부터 연속 이미지 길이)."""
        return max(self.words) + 1 if self.words else 0


def eval_expr(text, symbols, where):
    text = text.strip()
    try:
        tree = ast.parse(text, mode="eval")
    except SyntaxError:
        raise AsmError(f"{where}: 수식 오류 '{text}'")

    def ev(n):
        if isinstance(n, ast.Expression):
            return ev(n.body)
        if isinstance(n, ast.Constant) and isinstance(n.value, int):
            return n.value
        if isinstance(n, ast.Name):
            if n.id not in symbols:
                raise AsmError(f"{where}: 정의되지 않은 기호 '{n.id}'")
            return symbols[n.id]
        if isinstance(n, ast.UnaryOp) and isinstance(n.op, (ast.USub, ast.UAdd)):
            v = ev(n.operand)
            return -v if isinstance(n.op, ast.USub) else v
        if isinstance(n, ast.BinOp):
            a, b = ev(n.left), ev(n.right)
            if isinstance(n.op, ast.Add):
                return a + b
            if isinstance(n.op, ast.Sub):
                return a - b
            if isinstance(n.op, ast.Mult):
                return a * b
            if isinstance(n.op, (ast.Div, ast.FloorDiv)):
                if b == 0 or a % b:
                    raise AsmError(f"{where}: '{text}' = {a}/{b} 가 나누어떨어지지 않는다")
                return a // b
            if isinstance(n.op, ast.Mod):
                return a % b
        raise AsmError(f"{where}: 지원하지 않는 수식 '{text}'")
    return ev(tree)


def split_operands(s):
    return [p.strip() for p in s.split(",")] if s.strip() else []


def parse_reg(tok, where):
    r = REGS.get(tok.strip().lower())
    if r is None:
        raise AsmError(f"{where}: 레지스터가 아니다 '{tok}'")
    return r


def encode(mn, ops, symbols, where):
    def need(n):
        if len(ops) != n:
            raise AsmError(f"{where}: {mn} 피연산자 {n}개 필요, {len(ops)}개")
    def num(e, lo, hi, what):
        v = eval_expr(e, symbols, where)
        if not lo <= v <= hi:
            raise AsmError(f"{where}: {mn} {what} {v} 가 범위 {lo}-{hi} 밖")
        return v
    if mn in R_OPS:
        need(2)
        return (R_OPS[mn] << 8) | (parse_reg(ops[0], where) << 4) | parse_reg(ops[1], where)
    if mn == "ADDI":
        need(2)
        return (0x5 << 8) | (parse_reg(ops[0], where) << 4) | num(ops[1], 0, 15, "immediate")
    if mn == "SRAI":
        if len(ops) == 2 and eval_expr(ops[1], symbols, where) != 1:
            raise AsmError(f"{where}: SRAI 는 1비트 시프트만 한다")
        if len(ops) not in (1, 2):
            need(1)
        return (0x6 << 8) | (parse_reg(ops[0], where) << 4)
    if mn == "LIM":
        need(1)
        return (0x7 << 8) | num(ops[0], 0, 255, "immediate")
    if mn == "HALT":
        need(0)
        return 0xF00
    if mn in ("MADD", "MSUB"):
        need(0)
        return (0x8 << 8) | (MAT_FUNCT[mn] << 4)
    if mn in MAT_FUNCT:
        need(1)
        return (0x8 << 8) | (MAT_FUNCT[mn] << 4) | parse_reg(ops[0], where)
    if mn in SYS_FUNCT:
        need(0)
        return (0x9 << 8) | (SYS_FUNCT[mn] << 4)
    raise AsmError(f"{where}: 알 수 없는 명령어 '{mn}'")


LABEL_RE = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*)\s*:(.*)$")


def read_lines(path, seen=None):
    """(파일, 줄번호, 내용) 목록. .INCLUDE 를 펼친다."""
    path = Path(path).resolve()
    seen = seen or []
    if path in seen:
        raise AsmError(f"{path}: .INCLUDE 순환")
    out = []
    for no, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = re.split(r"//|#|;", raw, maxsplit=1)[0].strip()
        if not line:
            continue
        m = re.match(r'^\.INCLUDE\s+"([^"]+)"$', line, re.I)
        if m:
            out += read_lines(path.parent / m.group(1), seen + [path])
        else:
            out.append((path.name, no, line))
    return out


def assemble(path, predefined=None):
    lines = read_lines(path)
    symbols = dict(predefined or {})

    # 1 패스: 주소 배정, 라벨과 .EQU 수집
    items = []  # (addr, kind, payload, where, src)
    addr, mode = 0, "TEXT"
    for fname, no, line in lines:
        where = f"{fname}:{no}"
        while True:
            m = LABEL_RE.match(line)
            if not m:
                break
            name = m.group(1)
            if name in symbols:
                raise AsmError(f"{where}: 기호 '{name}' 중복 정의")
            symbols[name] = addr
            line = m.group(2).strip()
        if not line:
            continue
        head, _, rest = line.partition(" ")
        h = head.upper()
        if h in (".TEXT", ".DATA"):
            mode = h[1:]
        elif h == ".ORG":
            addr = eval_expr(rest, symbols, where)
        elif h == ".EQU":
            name, _, e = rest.strip().partition(" ")
            if name in symbols:
                raise AsmError(f"{where}: 기호 '{name}' 중복 정의")
            symbols[name] = eval_expr(e, symbols, where)
        elif h == ".ALIGN":
            n = eval_expr(rest, symbols, where)
            addr = (addr + n - 1) // n * n
        elif h == ".FILL":
            n_e, v_e = split_operands(rest)
            n = eval_expr(n_e, symbols, where)
            for _ in range(n):
                items.append((addr, "data", v_e, where, line))
                addr += 1
        elif h == ".WORD" or mode == "DATA":
            vals = split_operands(rest) if h == ".WORD" else line.replace(",", " ").split()
            for v in vals:
                items.append((addr, "data", v, where, line))
                addr += 1
        elif h.startswith("."):
            raise AsmError(f"{where}: 알 수 없는 지시어 '{head}'")
        else:
            items.append((addr, "inst", (h, split_operands(rest)), where, line))
            addr += 1

    # 2 패스: 인코딩
    img = Image(symbols=symbols)
    for a, kind, payload, where, src in items:
        if not 0 <= a < 4096:
            raise AsmError(f"{where}: 주소 {a:#x} 범위 밖")
        if a in img.words:
            raise AsmError(f"{where}: 주소 {a:#x} 에 이미 내용이 있다")
        if kind == "inst":
            if a >= PC_LIMIT:
                raise AsmError(f"{where}: 명령어 주소 {a:#x} 는 PC 범위(0x000-0x1FF) 밖")
            w = encode(payload[0], payload[1], symbols, where)
            img.text_addrs.add(a)
        else:
            v = eval_expr(payload, symbols, where)
            if not -2048 <= v <= 4095:
                raise AsmError(f"{where}: 데이터 {v} 가 12비트 범위 밖")
            w = v & 0xFFF
        img.words[a] = w
        img.listing.append((a, w, f"{where}  {src}"))
    return img


def write_hex(path, words):
    Path(path).write_text("".join(f"{w:03x}\n" for w in words), encoding="utf-8")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("src")
    ap.add_argument("-o", "--out", required=True)
    ap.add_argument("--size", type=lambda s: int(s, 0), default=1024)
    ap.add_argument("--list")
    a = ap.parse_args()
    try:
        img = assemble(a.src)
        write_hex(a.out, img.to_list(a.size))
    except AsmError as e:
        sys.exit(f"[asm] {e}")
    if a.list:
        Path(a.list).write_text("".join(f"{ad:03x}  {w:03x}  {s}\n" for ad, w, s in sorted(img.listing)),
                                encoding="utf-8")
    print(f"[asm] {a.src} -> {a.out} ({len(img.words)} words)")


if __name__ == "__main__":
    main()
