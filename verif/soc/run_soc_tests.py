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


def build():
    obj = BUILD / "obj"
    cmd = ["verilator", "--binary", "--timing", "--timescale", "1ns/1ps", "-Wno-fatal",
           "-Wno-lint", "-Wno-style", "-Wno-MULTIDRIVEN", "--top-module", "tb_soc",
           "--Mdir", str(obj), "-o", "Vtb"]
    cmd += [str(ROOT / s) for s in PKG + CPU + MEM + BOARD] + [str(ROOT / "verif/soc/tb_soc.sv")]
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    (BUILD / "build.log").write_text(r.stdout + r.stderr)
    if r.returncode:
        sys.exit("build failed:\n" + (r.stdout + r.stderr)[-3000:])
    return obj / "Vtb"


def main():
    r = subprocess.run([sys.executable, str(ROOT / "verif/soc/smoke.py")], cwd=ROOT)
    if r.returncode:
        sys.exit("board model smoke failed")
    vtb = build()
    args = [f"+BOOTROM={BUILD / 'boot.hex'}", f"+FLASH={BUILD / 'flash.hex'}",
            f"+FRAMES={BUILD / 'frames.txt'}", f"+EXPECT={BUILD / 'expected.txt'}"]
    r = subprocess.run([str(vtb)] + args, cwd=ROOT, capture_output=True, text=True, timeout=1200)
    out = r.stdout + r.stderr
    (BUILD / "sim.log").write_text(out)
    print(out[-4000:])
    ok = r.returncode == 0 and "PASS soc" in out
    print("soc smoke " + ("passed" if ok else "FAILED"))
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
