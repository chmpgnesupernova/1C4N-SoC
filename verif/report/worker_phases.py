#!/usr/bin/env python3
"""보고서용: Worker Firmware 를 ISS 로 실행해 루틴(라벨)별 클럭과 반복 횟수를 센다."""
import json
import re
import sys
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/tools"))
sys.path.insert(0, str(ROOT / "sw/app"))
sys.path.insert(0, str(ROOT / "verif/app"))
import asm  # noqa: E402
import dataset  # noqa: E402
from run_app_tests import run_worker  # noqa: E402

PHASE = OrderedDict([
    ("_start", "블록 선택"), ("TLOOP", "T 표 만들기"), ("CLR2", "점수·FEAT 초기화"),
    ("ROWLOOP", "누산 초기화"), ("AINIT", "누산 초기화"), ("RLOOP", "합성곱 (창 패턴 → T 표)"),
    ("WLOOP", "합성곱 (창 패턴 → T 표)"), ("PGROUP", "ReLU + pooling"), ("PLOOP", "ReLU + pooling"),
    ("PSKIP", "ReLU + pooling"), ("NEXTROW", "다음 출력 행"), ("FLOOP", "특징 시프트·클램프"),
    ("FSH", "특징 시프트·클램프"), ("FSH_DO", "특징 시프트·클램프"), ("FSH_END", "특징 시프트·클램프"),
    ("FCHK", "특징 시프트·클램프"), ("FSTORE", "특징 시프트·클램프"), ("FCP", "FC (MMULSW)"),
    ("FCQ", "FC (MMULSW)")])


def main(img_idx=0, k=0):
    src = ROOT / "sw/worker/worker_fw.s"
    img = asm.assemble(src)
    names = set(re.findall(r"^\s*([A-Za-z_][A-Za-z0-9_]*):", src.read_text(encoding="utf-8"), re.M))
    labs = sorted((img.symbols[n], n) for n in names if n in img.symbols and img.symbols[n] < img.symbols["PTAB"])
    def lab(pc):
        best = "_start"
        for a, n in labs:
            if a <= pc:
                best = n
        return best
    _, _, xt, yt = dataset.load()
    words = dataset.pack(xt[img_idx])
    image = img.to_list(1024)
    out, done, cpu = None, None, None
    from board_model import DoneMem
    import iss
    mem = DoneMem()
    mem.m[:] = list(image)
    for i, w in enumerate(words):
        mem.m[0x300 + i] = w
    mem.m[0x3F0], mem.m[0x3F1] = k, 0
    cpu = iss.Cpu(mem)
    cpu.trace = []
    while not cpu.halted:
        cpu.step()
    cyc = OrderedDict((v, 0) for v in PHASE.values())
    entries = {}
    rows = [l.split() for l in cpu.trace]
    for i, r in enumerate(rows):
        start, pc = int(r[0]), int(r[1], 16)
        nxt = int(rows[i + 1][0]) if i + 1 < len(rows) else cpu.halt_cycle
        L = lab(pc)
        ph = PHASE.get(L, "끝 (DONE, HALT)")
        cyc[ph] = cyc.get(ph, 0) + (nxt - start)
        if pc == img.symbols.get(L) and (i == 0 or int(rows[i - 1][1], 16) != pc):
            entries[L] = entries.get(L, 0) + 1
    total = sum(cyc.values())
    print(f"image {img_idx} label {yt[img_idx]} worker {k}: DONE at {mem.done_cycle}, HALT at {cpu.halt_cycle}, total {total}")
    for ph, c in cyc.items():
        print(f"  {ph:24s} {c:6d} {100 * c / total:5.1f}%")
    print("  entries:", {n: entries.get(n, 0) for n in ("TLOOP", "ROWLOOP", "RLOOP", "WLOOP", "PLOOP", "FLOOP", "FCP", "FCQ")})


if __name__ == "__main__":
    for k in range(4):
        main(0, k)
