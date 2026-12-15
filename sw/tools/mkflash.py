#!/usr/bin/env python3
"""Flash 이미지(4,096워드) 생성.

각 이미지는 "첫 워드 = 길이 N, 다음 N워드 = 내용" 형식으로 Flash 영역에 놓인다.
  --host   Host Firmware (.s, 0x000 에서 실행)          -> Flash 0x000
  --user   User Data (.s, Shared RAM 0x260 에 놓일 내용) -> Flash 0x200
  --worker Worker Firmware (.s, Local SRAM 0x000~)      -> Flash 0x400
  --extra  ADDR=file.s 추가 이미지 (시험용, 예: 0x800=hang.s)
사용: python3 mkflash.py --host h.s --user u.s --worker w.s -o flash.hex
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import asm  # noqa: E402
from board_model import MAP  # noqa: E402

FL = MAP["flash"]
USER_BASE = MAP["shared"]["USER_DATA"]["base"]
USER_SIZE = MAP["shared"]["USER_DATA"]["size"]


def image(src, base=0, limit=None, name=""):
    img = asm.assemble(src)
    if not img.words:
        return [0]
    lo, hi = min(img.words), img.extent()
    if lo < base:
        raise asm.AsmError(f"{name}: 주소 {lo:#x} 가 시작 주소 {base:#x} 보다 낮다")
    words = [img.words.get(a, 0) for a in range(base, hi)]
    if limit is not None and len(words) > limit:
        raise asm.AsmError(f"{name}: {len(words)} 워드로 한도 {limit} 초과")
    return [len(words)] + words


def build(host=None, user=None, worker=None, extra=()):
    flash = [0] * MAP["params"]["FLASH_WORDS"]
    def place(at, size, words, name):
        if len(words) > size:
            raise asm.AsmError(f"{name}: Flash 영역 {size} 워드 초과 ({len(words)})")
        flash[at:at + len(words)] = words
    if host:
        place(FL["FL_HOST_FW"]["base"], FL["FL_HOST_FW"]["size"], image(host, 0, 511, "host"), "host")
    if user:
        place(FL["FL_USER_DATA"]["base"], FL["FL_USER_DATA"]["size"],
              image(user, USER_BASE, USER_SIZE, "user"), "user")
    if worker:
        place(FL["FL_WORKER_FW"]["base"], FL["FL_WORKER_FW"]["size"], image(worker, 0, 1023, "worker"), "worker")
    for at, src in extra:
        w = image(src, 0, 1023, src)
        flash[at:at + len(w)] = w
    return flash


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--host")
    ap.add_argument("--user")
    ap.add_argument("--worker")
    ap.add_argument("--extra", action="append", default=[])
    ap.add_argument("-o", "--out", required=True)
    a = ap.parse_args()
    extra = [(int(e.split("=")[0], 0), e.split("=", 1)[1]) for e in a.extra]
    try:
        flash = build(a.host, a.user, a.worker, extra)
    except asm.AsmError as e:
        sys.exit(f"[mkflash] {e}")
    asm.write_hex(a.out, flash)
    print(f"[mkflash] {a.out}: host {flash[0]}, user {flash[0x200]}, worker {flash[0x400]} words")


if __name__ == "__main__":
    main()
