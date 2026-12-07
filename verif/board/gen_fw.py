#!/usr/bin/env python3
"""보드 단위 테스트용 Flash 이미지 생성.
build/board/cc_flash.hex: 0x400 = cc_worker (첫 워드 길이), 0x800 = cc_hang
build/board/cc_worker.hex: Local SRAM 기대값 비교용 (1024워드)
"""
import sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/tools"))
import asm  # noqa: E402

def image(src):
    img = asm.assemble(src)
    words = img.to_list(img.extent())
    return [len(words)] + words, img

out = ROOT / "build/board"
out.mkdir(parents=True, exist_ok=True)
flash = [0] * 4096
w, img = image(ROOT / "verif/board/fw/cc_worker.s")
flash[0x400:0x400 + len(w)] = w
h, _ = image(ROOT / "verif/board/fw/cc_hang.s")
flash[0x800:0x800 + len(h)] = h
asm.write_hex(out / "cc_flash.hex", flash)
asm.write_hex(out / "cc_worker.hex", img.to_list(1024))
print(f"cc_worker {len(w) - 1} words, cc_hang {len(h) - 1} words")
