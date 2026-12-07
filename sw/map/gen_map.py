#!/usr/bin/env python3
"""soc_map.yaml 에서 board/pkg/soc_pkg.sv 와 sw/map/soc_map.inc 를 만든다.

사용: python3 sw/map/gen_map.py [--check]
--check 는 파일을 쓰지 않고, 저장소의 생성물이 최신인지만 확인한다.
"""
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "sw/map/soc_map.yaml"
OUT_SV = ROOT / "board/pkg/soc_pkg.sv"
OUT_INC = ROOT / "sw/map/soc_map.inc"
HEADER = "자동 생성 파일. 직접 고치지 말고 sw/map/soc_map.yaml 을 고친 뒤 gen_map.py 를 실행한다."


def load():
    with open(SRC, encoding="utf-8") as f:
        return yaml.safe_load(f)


def symbols(m):
    """(이름, 값, 주석) 목록. SV 와 어셈블리가 같은 이름을 쓴다."""
    out = []
    for k, v in m["params"].items():
        out.append((k, v, "param"))
    for sec in ("host", "shared", "worker", "flash"):
        for k, v in m[sec].items():
            out.append((f"{k}_BASE", v["base"], sec))
            out.append((f"{k}_SIZE", v["size"], sec))
    for k, v in m["worker_args"].items():
        out.append((k, v, "worker arg"))
    for k, v in m["regs"].items():
        out.append((k, v["addr"], f"{v['dev']} {v['access']}"))
        for b, (msb, lsb) in v.get("bits", {}).items():
            out.append((f"{k}_{b}_BIT", lsb, f"{k}[{msb}:{lsb}]"))
    for k, v in m["irqs"].items():
        out.append((f"IRQ_{k}_NUM", v["num"], "irq"))
        out.append((f"IRQ_{k}_VEC", v["vector"], "irq"))
    return out


def check_map(m):
    """영역 겹침, 범위, 정렬 검사."""
    errs = []
    def regions(sec, lo, hi):
        items = sorted(m[sec].items(), key=lambda kv: kv[1]["base"])
        prev = None
        for k, v in items:
            b, s = v["base"], v["size"]
            if b < lo or b + s > hi:
                errs.append(f"{sec}.{k} 범위 밖")
            if prev and prev[1] > b:
                errs.append(f"{sec}.{prev[0]} 와 {k} 겹침")
            prev = (k, b + s)
    regions("host", 0, 1024)
    regions("shared", 0x200, 0x3C0)
    regions("worker", 0, 1024)
    regions("flash", 0, m["params"]["FLASH_WORDS"])
    for k, v in m["regs"].items():
        a = v["addr"]
        if not (0x3C0 <= a <= 0x3FF) or a % 4:
            errs.append(f"레지스터 {k} 주소 {a:#x} 는 MMIO 범위의 4워드 정렬이어야 한다")
    for k, v in m["irqs"].items():
        if v["vector"] % 4:
            errs.append(f"IRQ {k} 벡터는 4워드 정렬")
    if errs:
        sys.exit("soc_map.yaml 오류:\n  " + "\n  ".join(errs))


def gen_sv(m):
    lines = [f"// {HEADER}", "package soc_pkg;"]
    for name, val, note in symbols(m):
        width = 32 if name in ("CC_TIMEOUT", "FLASH_WORDS") else 12
        lines.append(f"  localparam int unsigned {name:<24} = {val};  // {note}" if width == 32
                     else f"  localparam logic [11:0] {name:<24} = 12'h{val:03X};  // {note}")
    states = m["cc_states"]
    lines.append("  typedef enum logic [2:0] {")
    lines.append(",\n".join(f"    CC_{s} = 3'd{i}" for i, s in enumerate(states)))
    lines.append("  } cc_state_t;")
    lines.append("endpackage")
    return "\n".join(lines) + "\n"


def gen_inc(m):
    lines = [f"// {HEADER}"]
    for name, val, note in symbols(m):
        lines.append(f".EQU {name:<24} 0x{val:03X}  // {note}")
    return "\n".join(lines) + "\n"


def main():
    m = load()
    check_map(m)
    outs = {OUT_SV: gen_sv(m), OUT_INC: gen_inc(m)}
    if "--check" in sys.argv:
        stale = [str(p.relative_to(ROOT)) for p, t in outs.items()
                 if not p.exists() or p.read_text(encoding="utf-8") != t]
        if stale:
            sys.exit("생성물이 최신이 아니다: " + ", ".join(stale))
        print("soc_map OK")
        return
    for p, t in outs.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(t, encoding="utf-8")
        print(f"wrote {p.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
