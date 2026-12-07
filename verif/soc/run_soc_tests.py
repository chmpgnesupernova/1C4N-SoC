#!/usr/bin/env python3
"""보드 전체 시험 (Verilator). 보드 모델로 먼저 기대값을 확인한 뒤 RTL 을 돌린다."""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build/soc"
sys.path.insert(0, str(ROOT / "verif/board"))
from run_board_tests import CPU, PKG, MEM  # noqa: E402

BOARD = ["board/bus/shared_arb.sv", "board/bus/sys_bus_ctrl.sv", "board/periph/intc.sv",
         "board/periph/gpio.sv", "board/periph/video_dma.sv", "board/periph/cluster_ctrl.sv",
         "board/worker/worker_node.sv", "board/host/host_block.sv", "board/soc_top.sv"]


SVA = ["verif/sva/cpu_sva.sv", "verif/sva/sbc_sva.sv", "verif/sva/intc_sva.sv",
       "verif/sva/dma_sva.sv", "verif/sva/cc_sva.sv", "verif/sva/sva_bind.sv"]


def build():
    BUILD.mkdir(parents=True, exist_ok=True)
    obj = BUILD / "obj"
    cmd = ["verilator", "--binary", "--timing", "--assert", "--timescale", "1ns/1ps", "-Wno-fatal",
           "-Wno-lint", "-Wno-style", "-Wno-MULTIDRIVEN", "--top-module", "tb_soc",
           "--Mdir", str(obj), "-o", "Vtb"]
    cmd += [str(ROOT / s) for s in PKG + CPU + MEM + BOARD + SVA] + [str(ROOT / "verif/soc/tb_soc.sv")]
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    (BUILD / "build.log").write_text(r.stdout + r.stderr)
    if r.returncode:
        sys.exit("build failed:\n" + (r.stdout + r.stderr)[-3000:])
    return obj / "Vtb"


CASES = [  # (이름, smoke.py 인자, 최대 클럭)
    ("test", ["--app", "test"], 200000),
    ("cnn", ["--app", "cnn", "--gap", "45000"], 600000),
]
SCENARIOS = ["drop", "run0", "timeout", "post", "buserr"]


def main():
    vtb = build()
    fails = 0
    for name, sargs, maxcyc in CASES:
        r = subprocess.run([sys.executable, str(ROOT / "verif/soc/smoke.py")] + sargs, cwd=ROOT)
        if r.returncode:
            print(f"FAIL {name}: board model")
            fails += 1
            continue
        d = BUILD / name
        args = [f"+BOOTROM={d / 'boot.hex'}", f"+FLASH={d / 'flash.hex'}",
                f"+FRAMES={d / 'frames.txt'}", f"+EXPECT={d / 'expected.txt'}", f"+MAXCYC={maxcyc}"]
        r = subprocess.run([str(vtb)] + args, cwd=ROOT, capture_output=True, text=True, timeout=1800)
        out = r.stdout + r.stderr
        (d / "sim.log").write_text(out)
        ok = r.returncode == 0 and "PASS soc" in out
        print(f"{'PASS' if ok else 'FAIL'} {name}")
        print(out[-2500:] if not ok else "\n".join(l for l in out.splitlines() if "GPIO_OUT" in l or "boot" in l))
        fails += not ok
    r = subprocess.run([sys.executable, str(ROOT / "verif/soc/scenarios.py")], cwd=ROOT)
    if r.returncode:
        print("FAIL scenarios: board model")
        fails += 1
    for name in SCENARIOS:
        d = BUILD / name
        args = [f"+BOOTROM={d / 'boot.hex'}", f"+FLASH={d / 'flash.hex'}", f"+FRAMES={d / 'frames.txt'}",
                f"+EXPECT={d / 'expected.txt'}", f"+CHECKS={d / 'checks.txt'}", "+MAXCYC=200000"]
        args += (d / "args.txt").read_text().split()
        r = subprocess.run([str(vtb)] + args, cwd=ROOT, capture_output=True, text=True, timeout=1800)
        out = r.stdout + r.stderr
        (d / "sim.log").write_text(out)
        ok = r.returncode == 0 and "PASS soc" in out
        print(f"{'PASS' if ok else 'FAIL'} {name}")
        if not ok:
            print(out[-2500:])
        fails += not ok
    total = len(CASES) + len(SCENARIOS)
    print(f"{total - fails}/{total} soc tests passed")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
