#!/usr/bin/env python3
"""1C4N 보드 기능 모델 (펌웨어 개발용).

Host CPU 는 iss.Cpu 로 클럭 단위까지 맞추고, 주변장치는 이벤트 단위로 근사한다.
RTL 과 같은 레지스터 의미(CLAUDE.md 10절)를 따르며, 시간은 다음처럼 근사한다.
  DMA 전송: DMA_DST 쓰기 + 129 클럭에 완료, 다음 클럭 DMA 이벤트 (중재 대기 없음)
  CC LOAD:  N + 2 클럭.  프레임: SCATTER 131 + 워커 실행(ISS) + GATHER 64 + 2 클럭
따라서 펌웨어의 동작 확인과 대략의 클럭 수 예측에 쓰고, 정확한 타이밍은 RTL 로 확인한다.

사용 (명령행):
  python3 board_model.py --bootrom boot.hex --flash flash.hex --frames frames.txt \
      [--run 1] [--max-cycles N] [--gpio-log out.txt]
  frames.txt: 한 줄에 "cycle w0 w1 ... w127" (16진, cycle 에 128워드 캡처 완료)
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import iss  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]


def load_map():
    import yaml
    with open(ROOT / "sw/map/soc_map.yaml", encoding="utf-8") as f:
        m = yaml.safe_load(f)
    regs = {k: v["addr"] for k, v in m["regs"].items()}
    return m, regs


MAP, R = load_map()
P = MAP["params"]
SH = MAP["shared"]
W = MAP["worker"]
VEC = {k: v["vector"] for k, v in MAP["irqs"].items()}


class DoneMem(iss.FlatMem):
    """Local SRAM: 워커의 0x3FF 쓰기 시각을 기록한다."""

    def __init__(self):
        super().__init__()
        self.done_cycle = None

    def write(self, addr, val, cycle):
        super().write(addr, val, cycle)
        if addr == 0x3FF and self.done_cycle is None:
            self.done_cycle = cycle


class Board:
    def __init__(self, bootrom, flash, frames=(), run_switch=1):
        self.rom = (list(bootrom) + [0] * 512)[:512]
        self.hsram = [0] * 512
        self.shared = [0] * 1024
        self.flash = (list(flash) + [0] * 4096)[:4096]
        self.boot, self.bus_err, self.flash_addr = 1, 0, 0
        self.reset_req = False
        # IC
        self.pending = [0, 0, 0]
        self.enable = 0
        # DMA
        self.frames = sorted(frames)          # [(cycle, words)]
        self.full = self.busy = self.ovf = self.err = 0
        self.buf = [0] * P["FRAME_WORDS"]
        self.dma_done_at = None
        self.dma_dst = 0
        # CC
        self.workers = [iss.Cpu(DoneMem()) for _ in range(P["WORKERS"])]
        self.loaded = self.cc_done = self.cc_timeout = 0
        self.cc_busy_until = None
        self.cc_event = None                  # ("load"|"frame"|"timeout", cycle)
        self.cc_frame = 0
        self.cc_runs = []                     # (start, worker cycles) for reports
        # GPIO
        self.gpio_out = 0
        self.gpio_in = run_switch & 1
        self.gpio_log = []                    # (cycle, value)
        self.now = 0
        self.log = []

    # ---- time ----
    def advance(self, cycle):
        if cycle < self.now:
            return
        self.now = cycle
        # 카메라: vsync 는 캡처 끝(c) 130 클럭 전. vsync 때 버퍼가 차 있으면 그 프레임은 버림(OVF).
        while self.frames and self.frames[0][0] - 130 <= cycle:
            c, words = self.frames[0]
            if not getattr(self, "_capturing", False):
                self._dma_settle(c - 130)
                if self.full:
                    self.ovf = 1
                    self.frames.pop(0)
                    self.log.append((c - 130, "frame dropped (OVF)"))
                    continue
                self._capturing = True
            if c > cycle:
                break
            self.frames.pop(0)
            self._capturing = False
            self.buf = list(words)
            self.full = 1
            self.pending[0] = 1
            self.log.append((c, "frame captured"))
        if self.dma_done_at is not None and self.dma_done_at <= cycle:
            for i, w in enumerate(self.buf):
                self.shared[self.dma_dst + i] = w & 0xFF
            self.full = self.busy = 0
            self.pending[1] = 1
            self.log.append((self.dma_done_at, "DMA done"))
            self.dma_done_at = None
        if self.cc_event and self.cc_event[1] <= cycle:
            kind, c = self.cc_event
            self.cc_event = None
            self.cc_busy_until = None
            if kind == "load":
                self.loaded = 1
            elif kind == "frame":
                for k, w in enumerate(self.workers):
                    for j in range(P["GATHER_WORDS"]):
                        self.shared[SH["PARTIAL"]["base"] + 16 * k + j] = w.bus.m[W["W_OUTPUT"]["base"] + j]
                self.cc_done = 1
                self.pending[2] = 1
            else:
                self.cc_timeout = 1
                self.pending[2] = 1
            self.log.append((c, f"CC {kind} end"))

    def _dma_settle(self, cycle):
        """vsync 시점 전에 끝나는 DMA 전송을 먼저 반영."""
        if self.dma_done_at is not None and self.dma_done_at <= cycle:
            for i, w in enumerate(self.buf):
                self.shared[self.dma_dst + i] = w & 0xFF
            self.full = self.busy = 0
            self.pending[1] = 1
            self.log.append((self.dma_done_at, "DMA done"))
            self.dma_done_at = None

    def irq(self, cycle):
        self.advance(cycle)
        return any(p and (self.enable >> i) & 1 for i, p in enumerate(self.pending))

    def vector(self):
        for i, name in enumerate(["FRAME", "DMA", "CLUSTER"]):
            if self.pending[i] and (self.enable >> i) & 1:
                return VEC[name]
        return 0

    # ---- bus ----
    def read(self, addr, cycle):
        self.advance(cycle)
        if addr < 0x200:
            return self.rom[addr] if self.boot else self.hsram[addr]
        if addr < 0x3C0:
            return self.shared[addr]
        if addr == R["BOOT_CTRL"]:
            return self.bus_err << 1 | self.boot
        if addr == R["FLASH_DATA"]:
            v = self.flash[self.flash_addr]
            self.flash_addr = (self.flash_addr + 1) & 0xFFF
            return v
        if addr == R["IC_VECTOR"]:
            return self.vector()
        if addr == R["IC_ENABLE"]:
            return self.enable
        if addr == R["DMA_STAT"]:
            return self.err << 3 | self.ovf << 2 | self.busy << 1 | self.full
        if addr == R["CC_STAT"]:
            busy = int(self.cc_busy_until is not None)
            return self.cc_timeout << 3 | self.cc_done << 2 | busy << 1 | self.loaded
        if addr == R["GPIO_OUT"]:
            return self.gpio_out
        if addr == R["GPIO_IN"]:
            return self.gpio_in
        return 0

    def write(self, addr, val, cycle):
        self.advance(cycle)
        if addr < 0x200:
            if self.boot:
                self.hsram[addr] = val
            else:
                self.bus_err = 1
            return
        if addr < 0x3C0:
            self.shared[addr] = val
            return
        if addr == R["BOOT_CTRL"]:
            if self.boot and not val & 1:
                self.boot = 0
                self.reset_req = True
            if val & 2:
                self.bus_err = 0
        elif addr == R["FLASH_ADDR"]:
            self.flash_addr = val & 0xFFF
        elif addr == R["IC_ENABLE"]:
            self.enable = val & 7
        elif addr in (R["IC_CLR_FRAME"], R["IC_CLR_DMA"], R["IC_CLR_CL"]):
            self.pending[[R["IC_CLR_FRAME"], R["IC_CLR_DMA"], R["IC_CLR_CL"]].index(addr)] = 0
        elif addr == R["DMA_DST"]:
            if self.full and not self.busy:
                dst = val & 0x3FF
                if dst < 0x200 or dst + P["FRAME_WORDS"] > 0x3C0:
                    self.err = 1
                else:
                    self.busy, self.dma_dst = 1, dst
                    self.dma_done_at = cycle + 129
        elif addr == R["DMA_STAT"]:
            if val & 1 and not self.busy:
                self.full = 0
            if val & 4:
                self.ovf = 0
            if val & 8:
                self.err = 0
        elif addr == R["CC_PROG"]:
            if self.cc_busy_until is None:
                self.cc_load(val, cycle)
        elif addr == R["CC_FRAME"]:
            self.cc_frame = val & 0x3FF
        elif addr == R["CC_START"]:
            if self.cc_busy_until is None and self.loaded:
                self.cc_start(val, cycle)
        elif addr == R["CC_STAT"]:
            if val & 4:
                self.cc_done = 0
            if val & 8:
                self.cc_timeout = 0
        elif addr == R["GPIO_OUT"]:
            self.gpio_out = val
            self.gpio_log.append((cycle, val))

    # ---- Cluster Controller ----
    def cc_load(self, prog, cycle):
        n = self.flash[prog & 0xFFF]
        for w in self.workers:
            for i in range(n):
                w.bus.m[i & 0x3FF] = self.flash[(prog + 1 + i) & 0xFFF]
        self.loaded = 0
        end = cycle + n + 2
        self.cc_busy_until = end
        self.cc_event = ("load", end)

    def cc_start(self, fid, cycle):
        self.cc_done = self.cc_timeout = 0
        for k, w in enumerate(self.workers):
            m = w.bus.m
            for i in range(P["FRAME_WORDS"]):
                m[W["W_INPUT"]["base"] + i] = self.shared[(self.cc_frame + i) & 0x3FF]
            m[0x3F0], m[0x3F1], m[0x3FF] = k, fid & 0xFFF, 0
        run_start = cycle + 1 + P["FRAME_WORDS"] + 3
        cyc = []
        timeout = False
        for w in self.workers:
            w.bus.done_cycle = None
            w.pc, w.ie, w.cycle, w.halted = 0, 0, 1, False
            while not w.halted and w.bus.done_cycle is None and w.cycle < P["CC_TIMEOUT"]:
                w.step()
            if w.bus.done_cycle is None or w.bus.done_cycle >= P["CC_TIMEOUT"]:
                timeout = True
            cyc.append(w.bus.done_cycle)
        self.cc_runs.append((cycle, cyc))
        if timeout:
            end = run_start + P["CC_TIMEOUT"]
            self.cc_event = ("timeout", end)
        else:
            end = run_start + max(cyc) + 1 + 4 * P["GATHER_WORDS"] + 2
            self.cc_event = ("frame", end)
        self.cc_busy_until = end


def run(bootrom, flash, frames, run_switch=1, max_cycles=2_000_000, until=None, trace=False):
    b = Board(bootrom, flash, frames, run_switch)
    cpu = iss.Cpu(b, b.irq)
    if trace:
        cpu.trace = []
    while cpu.step():
        if cpu.cycle > max_cycles:
            break
        if until and until(b, cpu):
            break
    return b, cpu


def load_frames(path):
    fr = []
    for line in open(path):
        p = line.split()
        if p:
            fr.append((int(p[0]), [int(x, 16) for x in p[1:]]))
    return fr


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--bootrom", required=True)
    ap.add_argument("--flash", required=True)
    ap.add_argument("--frames")
    ap.add_argument("--run", type=int, default=1)
    ap.add_argument("--max-cycles", type=int, default=2_000_000)
    ap.add_argument("--gpio-log")
    ap.add_argument("--trace")
    a = ap.parse_args()
    fr = load_frames(a.frames) if a.frames else []
    b, cpu = run(iss.load_hex(a.bootrom, 512), iss.load_hex(a.flash, 4096), fr, a.run,
                 a.max_cycles, trace=bool(a.trace))
    if a.trace:
        Path(a.trace).write_text("\n".join(cpu.trace) + "\n")
    text = "".join(f"{c} {v:03x}\n" for c, v in b.gpio_log)
    if a.gpio_log:
        Path(a.gpio_log).write_text(text)
    else:
        sys.stdout.write(text)
    print(f"[board_model] stop at cycle {cpu.cycle}, halted={cpu.halted}", file=sys.stderr)


if __name__ == "__main__":
    main()
