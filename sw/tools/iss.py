#!/usr/bin/env python3
"""1C4N 12-bit CPU 명령어 시뮬레이터 (ISS).

RTL 과 같은 클럭 수, 같은 순서의 메모리 접근을 낸다. 클럭 번호는 리셋 해제 후
첫 클럭을 0 으로 센다. 클럭 0 은 리셋 직후의 빈 명령(IR = 0)을 실행하며 0x000 을
인출하므로, 첫 명령어는 클럭 1 에 시작한다.

명령어별 클럭 수 (마지막 클럭이 다음 명령어 인출):
  ADD SUB ADDI SRAI LIM BNEZ RETI EI DI 1, LW 2, SW 3, MADD MSUB 4,
  MLWX 5, MSWX 6, MMULSW 13, WFI 1 + 대기 클럭, opcode A-F 정지

Interrupt: 명령어의 인출 클럭 t 에 irq(t) = 1 이고 IE_eff = 1 이면
  ira <- 원래 인출할 주소, IE <- 0, 0x004 인출.
  IE_eff = EI 이면 1, DI 이면 0, RETI 이면 1, 그 외 IE.

사용
  python3 iss.py prog.hex [--irq irq.txt] [--max-cycles N] [--trace out.txt]
  irq.txt: 한 줄에 "start end" (irq = 1 인 클럭 구간 [start, end))
"""
import argparse
import sys

MASK = 0xFFF


def s6(v):
    v &= 0x3F
    return v - 64 if v & 0x20 else v


def s12(v):
    v &= MASK
    return v - 4096 if v & 0x800 else v


class FlatMem:
    """1024워드 메모리. read/write 는 클럭 번호를 받는다(주변장치 모델과 같은 형태)."""

    def __init__(self, words=None):
        self.m = [0] * 1024
        for i, w in enumerate(words or []):
            self.m[i] = w & MASK

    def read(self, addr, cycle):
        return self.m[addr & 0x3FF]

    def write(self, addr, val, cycle):
        self.m[addr & 0x3FF] = val & MASK


class IrqSchedule:
    def __init__(self, intervals=()):
        self.iv = list(intervals)

    def __call__(self, cycle):
        return any(a <= cycle < b for a, b in self.iv)

    @classmethod
    def load(cls, path):
        iv = []
        for line in open(path):
            p = line.split("#")[0].split()
            if p:
                iv.append((int(p[0], 0), int(p[1], 0)))
        return cls(iv)


NO_GPR = (0, 11, 13, 14, 15)
NARROW = (9, 12)


class Cpu:
    def __init__(self, bus, irq=None):
        self.bus = bus
        self.irq = irq or (lambda c: False)
        self.r = [0] * 16
        self.pc = 0          # 다음에 실행할 명령어 주소
        self.ie = 0
        self.cycle = 1       # 다음 명령어가 시작하는 클럭
        self.halted = False
        self.writes = []     # (cycle, addr, data)
        self.trace = None
        self.irq_taken = []  # 진입 클럭
        self.max_cycle = None  # WFI 가 이 클럭까지 깨지 않으면 멈춤

    # 레지스터: x0, x11(ira), x13-x15 는 읽으면 0, 쓰기 무시. ra(x9), sp(x12) 는 10비트.
    def rd(self, i):
        return 0 if i in NO_GPR else self.r[i]

    def wr(self, i, v):
        if i not in NO_GPR:
            self.r[i] = v & (0x3FF if i in NARROW else MASK)

    def mread(self, addr, cyc):
        return self.bus.read(addr & 0x3FF, cyc) & MASK

    def mwrite(self, addr, val, cyc):
        self.bus.write(addr & 0x3FF, val & MASK, cyc)
        self.writes.append((cyc, addr & 0x3FF, val & MASK))

    def step(self):
        if self.halted:
            return False
        start = self.cycle
        pc = self.pc
        ins = self.bus.read(pc, start - 1) & MASK   # 앞 명령어의 인출 클럭에 읽힘
        op, rd, rs = ins >> 8, (ins >> 4) & 0xF, ins & 0xF
        nxt = (pc + 1) & 0x1FF
        n = 1
        ie_eff = self.ie

        if op == 0x0:
            self.wr(rd, self.rd(rd) + self.rd(rs))
        elif op == 0x1:
            self.wr(rd, self.rd(rd) - self.rd(rs))
        elif op == 0x2:
            self.wr(rd, self.mread(self.rd(rs), start))
            n = 2
        elif op == 0x3:
            self.mwrite(self.rd(rs), self.rd(rd), start + 1)
            n = 3
        elif op == 0x4:
            if self.rd(rd):
                nxt = self.rd(rs) & 0x1FF
        elif op == 0x5:
            self.wr(rd, self.rd(rd) + rs)
        elif op == 0x6:
            self.wr(rd, s12(self.rd(rd)) >> 1)
        elif op == 0x7:
            self.wr(10, (ins & 0xFF) << 2)
        elif op == 0x8:
            n = self.mat((ins >> 4) & 0x7, rs, start)
        elif op == 0x9:
            f = (ins >> 4) & 0xF
            if f == 0x0:      # RETI
                nxt = self.r[11] & 0x1FF
                ie_eff = 1
            elif f == 0x1:    # EI
                ie_eff = 1
            elif f == 0x2:    # DI
                ie_eff = 0
            elif f == 0x3:    # WFI
                t = start
                while not self.irq(t):
                    t += 1
                    if self.max_cycle is not None and t >= self.max_cycle:
                        self.cycle = t          # 시뮬레이션 끝까지 잠든 채로 멈춤
                        return False
                    if t - start > 10_000_000:
                        raise RuntimeError("WFI 대기 한도 초과")
                n = t - start + 1
        else:                 # HALT, opcode A-E
            self.halted = True
            self.halt_cycle = start
            self._log(start, pc, ins, "HALT")
            return False

        fetch = start + n - 1
        if getattr(self.bus, "reset_req", False):
            # Host reset pulse (BOOT_CTRL 1->0) during this instruction's fetch
            # cycle: the next cycle runs the empty instruction, then 0x000.
            self.bus.reset_req = False
            self._log(start, pc, ins, "RESET")
            self.pc, self.ie, self.cycle = 0, 0, start + n + 1
            return True
        if self.irq(fetch) and ie_eff:
            self.r[11] = nxt
            nxt = 0x004
            self.ie = 0
            self.irq_taken.append(fetch)
        else:
            self.ie = ie_eff
        self._log(start, pc, ins, "")
        self.pc = nxt
        self.cycle = start + n
        return True

    def mat(self, funct, rs, start):
        X1, X2 = (1, 2, 3, 4), (5, 6, 7, 8)
        if funct in (0b000, 0b001):           # MADD, MSUB
            for i in range(4):
                a, b = self.rd(X1[i]), self.rd(X2[i])
                self.wr(X1[i], a - b if funct else a + b)
            return 4
        if funct == 0b010:                     # MMULSW
            for e in range(4):
                row, col = e >> 1, e & 1
                acc = 0
                for k in range(2):
                    acc += s6(self.rd(X1[2 * row + k])) * s6(self.rd(X2[2 * k + col]))
                self.mwrite(self.rd(rs) + e, acc, start + 3 * e + 2)
            return 13
        if funct in (0b100, 0b101):            # MLWX2, MLWX1
            regs = X2 if funct == 0b100 else X1
            for c in range(4):                 # 주소는 매 클럭 Rs 를 다시 읽는다
                self.wr(regs[c], self.mread(self.rd(rs) + c, start + c))
            return 5
        if funct in (0b110, 0b111):            # MSWX1, MSWX2
            regs = X1 if funct == 0b110 else X2
            for c in range(4):
                self.mwrite(self.rd(rs) + c, self.rd(regs[c]), start + 1 + c)
            return 6
        return 1                               # 011 예약: 1클럭 NOP

    def _log(self, start, pc, ins, note):
        if self.trace is not None:
            regs = " ".join(f"{v:03x}" for v in self.r[1:])
            self.trace.append(f"{start:7d} {pc:03x} {ins:03x} ie={self.ie} {regs} {note}")

    def run(self, max_cycles=1_000_000):
        while self.step():
            if self.cycle > max_cycles:
                raise RuntimeError(f"{max_cycles} 클럭 안에 HALT 하지 않았다")
        return self


def load_hex(path, size=1024):
    words = []
    for line in open(path):
        t = line.split("//")[0].strip()
        if t:
            words.append(int(t, 16))
    return (words + [0] * size)[:size]


def main():
    ap = argparse.ArgumentParser(description="1C4N ISS")
    ap.add_argument("hex")
    ap.add_argument("--irq")
    ap.add_argument("--max-cycles", type=int, default=1_000_000)
    ap.add_argument("--trace")
    ap.add_argument("--result", help="CPU 테스트 비교용 결과 파일")
    a = ap.parse_args()
    mem = FlatMem(load_hex(a.hex))
    cpu = Cpu(mem, IrqSchedule.load(a.irq) if a.irq else None)
    if a.trace:
        cpu.trace = []
    try:
        cpu.run(a.max_cycles)
    finally:
        if a.trace:
            open(a.trace, "w").write("\n".join(cpu.trace) + "\n")
    text = result_text(cpu)
    if a.result:
        open(a.result, "w").write(text)
    else:
        sys.stdout.write(text)


def result_text(cpu):
    """RTL 테스트벤치와 같은 형식의 결과."""
    lines = [f"W {c} {a:03x} {d:03x}" for c, a, d in cpu.writes]
    # x11 은 일반 읽기로는 0 이지만, 테스트벤치처럼 ira 값을 그대로 적는다.
    lines += [f"R {i} {(cpu.r[11] if i == 11 else cpu.rd(i)):03x}" for i in range(1, 16)]
    lines.append(f"H {cpu.halt_cycle}")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    main()
