#!/usr/bin/env python3
"""보드 오류 시나리오 준비. 시나리오마다 build/soc/<이름>/ 에 이미지와 기대값을 만들고,
보드 모델로 같은 결과가 나오는지 먼저 확인한다.

  drop     프레임이 빨리 와서 DMA 가 바쁠 때 OVF, 클러스터가 바쁠 때 Host 가 버림(DROP_CNT)
  run0     RUN = 0: 첫 프레임은 READY 로 대기, 이후 프레임은 버림, 출력 없음
  timeout  DONE 을 쓰지 않는 Worker Firmware: TIMEOUT -> ERR_CNT, 출력 없음
  post     Shared RAM 비트 고장 주입: POST 실패, GPIO_OUT = 0xFFF
  buserr   Host 가 0x100 에 쓰기(BUS_ERR), 범위 밖 DMA_DST(DMA ERR)

각 디렉터리: boot.hex flash.hex frames.txt expected.txt checks.txt args.txt
checks.txt 형식: "S <addr> <val>" Shared RAM, "OVF/DMAERR/BUSERR/CCTIMEOUT <val>" 내부 상태
"""
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/tools"))
import asm  # noqa: E402
import board_model  # noqa: E402
import mkflash  # noqa: E402

OUT = ROOT / "build/soc"
HOST, BOOT = ROOT / "sw/host/host_fw.s", ROOT / "sw/boot/bootloader.s"
USER, TESTW = ROOT / "verif/soc/user_smoke.s", ROOT / "verif/board/fw/cc_worker.s"
HANG = ROOT / "verif/board/fw/cc_hang.s"
SV = {"SLOT0_ST": 0x2E0, "FRAME_ID": 0x2E6, "DROP_CNT": 0x2E9, "ERR_CNT": 0x2EA}
FIRST = 30000


def frames(n, gap, seed=7):
    rnd = random.Random(seed)
    return [(FIRST + i * gap, [rnd.randrange(256) for _ in range(128)]) for i in range(n)]


def test_class(words, bias, fid):
    scores = [bias[c] + 4 * words[c] for c in range(10)]
    return ((fid & 0xFF) << 4) | scores.index(max(scores))


SCEN = {}


def scen(f):
    SCEN[f.__name__] = f
    return f


@scen
def drop():
    fl = mkflash.build(HOST, USER, TESTW)
    fr = frames(3, 250)
    bias = [board_model.iss.s12(w) for w in fl[0x201:0x211]]
    exp = [test_class(fr[0][1], bias, 0)]
    checks = [("OVF", 1), ("S", SV["DROP_CNT"], 1), ("S", SV["FRAME_ID"], 1)]
    return fl, fr, exp, checks, {"ENDCYC": FIRST + 6000}, 1


@scen
def run0():
    fl = mkflash.build(HOST, USER, TESTW)
    fr = frames(3, 6000)
    checks = [("S", SV["DROP_CNT"], 2), ("S", SV["FRAME_ID"], 1), ("S", SV["SLOT0_ST"], 2), ("OVF", 0)]
    return fl, fr, [], checks, {"ENDCYC": FIRST + 3 * 6000 + 3000, "RUN": 0}, 0


@scen
def timeout():
    fl = mkflash.build(HOST, USER, HANG)
    fr = frames(1, 1000)
    checks = [("S", SV["ERR_CNT"], 1), ("S", SV["SLOT0_ST"], 0), ("CCTIMEOUT", 0)]
    return fl, fr, [], checks, {"ENDCYC": FIRST + 65536 + 3000}, 1


@scen
def post():
    fl = mkflash.build(HOST, USER, TESTW)
    return fl, [], [0xFFF], [], {"SHARED_FAULT": "2a0,004,000", "ENDCYC": 40000}, 1


@scen
def buserr():
    fl = mkflash.build(ROOT / "sw/tests/host_bad_addr.s", USER, TESTW)
    fr = frames(1, 1000)
    checks = [("BUSERR", 1), ("DMAERR", 1)]
    return fl, fr, [0x002, 0x009], checks, {"ENDCYC": FIRST + 3000}, 1


def model_check(name, boot, fl, fr, exp, checks, args, run):
    b = board_model.Board(boot, fl, list(fr), run)
    if "SHARED_FAULT" in args:            # 보드 모델: 읽을 때 마스크 비트 강제
        a, m, v = (int(x, 16) for x in args["SHARED_FAULT"].split(","))
        orig = b.read
        b.read = lambda addr, cyc: ((orig(addr, cyc) & ~m) | (v & m)) if addr == a else orig(addr, cyc)
    cpu = board_model.iss.Cpu(b, b.irq)
    cpu.max_cycle = args["ENDCYC"]
    while cpu.step() and cpu.cycle < args["ENDCYC"]:
        pass
    got = [v for _, v in b.gpio_log]
    errs = []
    if got != exp:
        errs.append(f"GPIO {got} != {exp}")
    for c in checks:
        if c[0] == "S" and b.shared[c[1]] != c[2]:
            errs.append(f"shared[{c[1]:#x}] = {b.shared[c[1]]} != {c[2]}")
        if c[0] == "OVF" and b.ovf != c[1]:
            errs.append(f"OVF {b.ovf} != {c[1]}")
        if c[0] == "BUSERR" and b.bus_err != c[1]:
            errs.append(f"BUSERR {b.bus_err}")
        if c[0] == "DMAERR" and b.err != c[1]:
            errs.append(f"DMAERR {b.err}")
    return errs


def main():
    boot = asm.assemble(BOOT).to_list(512)
    names = sys.argv[1:] or list(SCEN)
    bad = 0
    for name in names:
        fl, fr, exp, checks, args, run = SCEN[name]()
        d = OUT / name
        d.mkdir(parents=True, exist_ok=True)
        asm.write_hex(d / "boot.hex", boot)
        asm.write_hex(d / "flash.hex", fl)
        (d / "frames.txt").write_text("".join(f"{c} " + " ".join(f"{w:02x}" for w in ws) + "\n" for c, ws in fr))
        (d / "expected.txt").write_text("".join(f"{v:03x}\n" for v in exp))
        (d / "checks.txt").write_text("".join(" ".join(str(x) if i == 0 else f"{x:x}" for i, x in enumerate(c)) + "\n"
                                              for c in checks))
        targs = [f"+RUN={run}"] + [f"+{k}={v}" for k, v in args.items()]
        (d / "args.txt").write_text("\n".join(targs) + "\n")
        errs = model_check(name, boot, fl, fr, exp, checks, args, run)
        print(f"{'OK  ' if not errs else 'BAD '} board model {name}: {'; '.join(errs)}")
        bad += bool(errs)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
