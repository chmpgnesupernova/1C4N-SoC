#!/usr/bin/env python3
"""Generate four batches of four light-sensor samples (TL, TR, BL, BR)."""
from pathlib import Path
import json
import subprocess
import sys

PROGRAM_DIR = Path(__file__).resolve().parent
ASSEMBLER = PROGRAM_DIR.parent / "tools" / "assembler.py"
SOURCE = PROGRAM_DIR / "program_fc4x4_loop.s"

W_BASE, X_BASE, Y_BASE = 0x100, 0x110, 0x120
CASES = {
    "baseline": (None, [2,0,3,1]),
    "directions": ([[15,15,0,0],[0,0,15,15],[15,0,15,0],[0,15,0,15]], [0,1,2,3]),
    "low_light": ([[3,3,0,0],[0,0,3,3],[3,0,3,0],[0,3,0,3]], [0,1,2,3]),
    "ambiguous": ([[0,0,0,0],[15,15,15,15],[15,0,0,15],[0,15,15,0]], [4,4,4,4]),
}

def blocks(m):
    return [m[2*br+r][2*bc+c] for br in range(2) for bc in range(2)
            for r in range(2) for c in range(2)]

def write_hex(path, values):
    path.write_text("".join(f"{v & 0xfff:03X}\n" for v in values), encoding="ascii")

def matrix_from_memory(mem, base):
    matrix = []
    for r in range(4):
        row = []
        for c in range(4):
            offset = 4 * (2 * (r // 2) + c // 2) + 2 * (r % 2) + c % 2
            word = mem[base + offset]
            row.append(word - 4096 if word >= 2048 else word)
        matrix.append(row)
    return matrix

def main():
    dest = PROGRAM_DIR / "light_sensor_cases"
    dest.mkdir(exist_ok=True)
    source_text = SOURCE.read_text(encoding="utf-8")
    for name, (images, labels) in CASES.items():
        # Later .ORG records replace only the sample data and output sentinels.
        overlay = [".DATA"]
        if images is not None:
            x = list(zip(*images))
            overlay += [f".ORG 0x{X_BASE:03X}", *map(str, blocks(x))]
        overlay += [f".ORG 0x{Y_BASE:03X}"] + ["0x555"] * 16
        asm = dest / f"{name}.s"
        firmware = dest / f"{name}_firmware.hex"
        asm.write_text(source_text + "\n" + "\n".join(overlay) + "\n", encoding="utf-8")
        subprocess.run([sys.executable, str(ASSEMBLER), str(asm), str(firmware)], check=True)
        mem = [int(word, 16) for word in firmware.read_text().split()]
        W = matrix_from_memory(mem, W_BASE)
        x = matrix_from_memory(mem, X_BASE)
        images = list(zip(*x))
        # Independent mathematical oracle, not a copy of the RTL MAC algorithm.
        y = [[sum(W[r][k]*x[k][c] for k in range(4)) for c in range(4)] for r in range(4)]
        assert all(-32 <= v <= 31 for row in W+x for v in row)
        assert all(-2048 <= v <= 2047 for row in y for v in row)
        for c in range(4):
            scores = [y[r][c] for r in range(4)]
            winners = [r for r in range(4) if scores[r] == max(scores)]
            assert (winners[0] if len(winners)==1 else 4) == labels[c]
        write_hex(dest/f"{name}_expected.hex", blocks(y))
        write_hex(dest/f"{name}_labels.hex", labels)
        (dest/f"{name}.json").write_text(json.dumps(dict(images=images, W=W, Y=y, labels=labels),indent=2)+"\n")
        print(f"GENERATED {name}: {SOURCE.name}, 4 sensor samples")

if __name__ == "__main__":
    main()
