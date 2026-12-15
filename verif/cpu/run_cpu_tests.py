#!/usr/bin/env python3
"""CPU RTL 과 ISS 비교 테스트.

directed: verif/cpu/tests/*.s (같은 이름의 .irq 가 있으면 사용)
random:   gen_random.py 로 시드 N 개
각 프로그램을 어셈블해 ISS 결과와 RTL(Verilator) 결과를 비교한다: 메모리 쓰기(클럭, 주소, 값),
최종 레지스터, HALT 클럭.
사용: python3 verif/cpu/run_cpu_tests.py [--random N] [--iss-only]
"""
import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/tools"))
sys.path.insert(0, str(ROOT / "verif/cpu"))
import asm  # noqa: E402
import iss  # noqa: E402
import gen_random  # noqa: E402

BUILD = ROOT / "build/cpu"
RTL = ["chip/top/top_pkg.sv", "chip/rtl/cpu_pkg.sv", "chip/pnrSrc/etri050_std.v",
       "chip/rtl/ADDER.sv", "chip/rtl/MUL.sv", "chip/rtl/ALU_CORE.sv",
       "chip/rtl/REGFILE_banked.sv", "chip/rtl/CPU_CONTROL.sv", "chip/rtl/CORE.sv",
       "chip/rtl/top_cpu_synth.sv", "chip/tb/tb_top_cpu_check.sv"]


def build():
    BUILD.mkdir(parents=True, exist_ok=True)
    cmd = ["verilator", "--binary", "--timing", "--timescale", "1ns/1ps", "-Wno-fatal",
           "-Wno-lint", "-Wno-style", "--top-module", "tb_top_cpu_check",
           "--Mdir", str(BUILD / "obj"), "-o", "Vtb"] + [str(ROOT / f) for f in RTL]
    r = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
    (BUILD / "build.log").write_text(r.stdout + r.stderr)
    if r.returncode:
        print(r.stdout[-3000:], r.stderr[-3000:])
        sys.exit("verilator build failed")
    return BUILD / "obj/Vtb"


def run_one(name, src, irqf, binary):
    d = BUILD / name
    d.mkdir(parents=True, exist_ok=True)
    hexf = d / "prog.hex"
    img = asm.assemble(src)
    asm.write_hex(hexf, img.to_list(1024))
    cpu = iss.Cpu(iss.FlatMem(img.to_list(1024)),
                  iss.IrqSchedule.load(irqf) if irqf else None)
    cpu.trace = []
    cpu.run(200000)
    expect = iss.result_text(cpu)
    (d / "iss.txt").write_text(expect)
    (d / "iss_trace.txt").write_text("\n".join(cpu.trace) + "\n")
    if binary is None:
        return True, ""
    args = [str(binary), f"+PROG={hexf}", f"+RES={d / 'rtl.txt'}"]
    if irqf:
        args.append(f"+IRQ={irqf}")
    r = subprocess.run(args, capture_output=True, text=True, timeout=300)
    (d / "sim.log").write_text(r.stdout + r.stderr)
    got = (d / "rtl.txt").read_text() if (d / "rtl.txt").exists() else ""
    if got == expect:
        return True, ""
    el, gl = expect.splitlines(), got.splitlines()
    for i in range(max(len(el), len(gl))):
        e = el[i] if i < len(el) else "<none>"
        g = gl[i] if i < len(gl) else "<none>"
        if e != g:
            return False, f"line {i + 1}: iss '{e}' rtl '{g}'"
    return False, "?"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--random", type=int, default=200)
    ap.add_argument("--iss-only", action="store_true")
    a = ap.parse_args()
    binary = None if a.iss_only else build()
    cases = []
    for s in sorted((ROOT / "verif/cpu/tests").glob("*.s")):
        irq = s.with_suffix(".irq")
        cases.append((s.stem, s, irq if irq.exists() else None))
    rdir = BUILD / "random_src"
    rdir.mkdir(parents=True, exist_ok=True)
    for seed in range(a.random):
        src, irq = gen_random.gen(seed)
        sp, ip = rdir / f"r{seed}.s", rdir / f"r{seed}.irq"
        sp.write_text(src)
        ip.write_text(irq)
        cases.append((f"r{seed}", sp, ip))
    fails = 0
    for name, src, irq in cases:
        ok, why = run_one(name, src, irq, binary)
        if not ok:
            fails += 1
            print(f"FAIL {name}: {why}")
    print(f"{len(cases) - fails}/{len(cases)} passed")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
