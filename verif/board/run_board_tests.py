#!/usr/bin/env python3
"""보드 모듈 단위 테스트 (Verilator). 사용: python3 verif/board/run_board_tests.py [이름...]"""
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build/board"
CPU = ["chip/top/top_pkg.sv", "chip/rtl/cpu_pkg.sv", "chip/pnrSrc/etri050_std.v",
       "chip/rtl/ADDER.sv", "chip/rtl/MUL.sv", "chip/rtl/ALU_CORE.sv",
       "chip/rtl/REGFILE_banked.sv", "chip/rtl/CPU_CONTROL.sv", "chip/rtl/CORE.sv",
       "chip/rtl/top_cpu_synth.sv"]
PKG = ["board/pkg/soc_pkg.sv"]
MEM = ["board/mem/sram_async.sv", "board/mem/flash.sv", "board/mem/boot_rom.sv"]
TESTS = {
    "intc": (PKG + ["board/periph/intc.sv"], []),
    "gpio": (PKG + ["board/periph/gpio.sv"], []),
    "arb":  (["board/bus/shared_arb.sv"], []),
    "sbc":  (PKG + MEM + ["board/bus/shared_arb.sv", "board/bus/sys_bus_ctrl.sv"], []),
    "dma":  (PKG + ["board/periph/video_dma.sv"], []),
    "cc":   (PKG + CPU + MEM + ["board/bus/shared_arb.sv", "board/worker/worker_node.sv",
                                "board/periph/cluster_ctrl.sv"],
             ["+FLASH=build/board/cc_flash.hex", "+WIMG=build/board/cc_worker.hex"]),
}


def run(name):
    srcs, args = TESTS[name]
    obj = BUILD / f"obj_{name}"
    cmd = ["verilator", "--binary", "--timing", "--timescale", "1ns/1ps", "-Wno-fatal",
           "-Wno-lint", "-Wno-style", "-Wno-MULTIDRIVEN", "--top-module", f"tb_{name}",
           "-I" + str(ROOT / "verif/board"), "--Mdir", str(obj), "-o", "Vtb"]
    cmd += [str(ROOT / s) for s in srcs] + [str(ROOT / f"verif/board/tb_{name}.sv")]
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    (BUILD / f"{name}_build.log").write_text(r.stdout + r.stderr)
    if r.returncode:
        return False, "build failed:\n" + (r.stdout + r.stderr)[-2500:]
    r = subprocess.run([str(obj / "Vtb")] + args, cwd=ROOT, capture_output=True, text=True,
                       timeout=600)
    out = r.stdout + r.stderr
    (BUILD / f"{name}_sim.log").write_text(out)
    ok = r.returncode == 0 and f"PASS {name}" in out
    return ok, "" if ok else out[:4000]


def main():
    BUILD.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, str(ROOT / "verif/board/gen_fw.py")], check=True)
    names = sys.argv[1:] or list(TESTS)
    fails = []
    for n in names:
        ok, why = run(n)
        print(("PASS " if ok else "FAIL ") + n)
        if not ok:
            print(why[-6000:])
            fails.append(n)
    print(f"{len(names) - len(fails)}/{len(names)} board tests passed")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
