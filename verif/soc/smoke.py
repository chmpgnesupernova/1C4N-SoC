#!/usr/bin/env python3
"""보드 전체 시험 준비와 보드 모델 실행.

--app test: 시험용 Worker Firmware (아래 설명), --app cnn: 실제 CNN (worker_fw.s + user_data.s,
기대값은 sw/app/golden.py, 입력은 시험 이미지).

부트로더 + Host Firmware + 시험용 Worker Firmware(out[j] = in[j] + tile_id + frame_id)로
프레임 N 장을 처리한다. 기대 출력: class = argmax_c(bias[c] + 4*in[c]) (같으면 낮은 번호),
GPIO_OUT = frame_id[7:0] << 4 | class.
build/soc/ 에 boot.hex, flash.hex, frames.txt, expected.txt 를 만들고, 보드 모델로 먼저 확인한다.
사용: python3 verif/soc/smoke.py [--frames N] [--gap CYCLES] [--seed S]
"""
import argparse
import random
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/tools"))
import asm  # noqa: E402
import board_model  # noqa: E402
import mkflash  # noqa: E402

sys.path.insert(0, str(ROOT / "sw/app"))
OUT = ROOT / "build/soc"


def s12(v):
    v &= 0xFFF
    return v - 4096 if v & 0x800 else v


def build_images(app):
    OUT.mkdir(parents=True, exist_ok=True)
    boot = asm.assemble(ROOT / "sw/boot/bootloader.s").to_list(512)
    if app == "cnn":
        flash = mkflash.build(ROOT / "sw/host/host_fw.s", ROOT / "sw/app/user_data.s",
                              ROOT / "sw/worker/worker_fw.s")
    else:
        flash = mkflash.build(ROOT / "sw/host/host_fw.s", ROOT / "verif/soc/user_smoke.s",
                              ROOT / "verif/board/fw/cc_worker.s")
    asm.write_hex(OUT / "boot.hex", boot)
    asm.write_hex(OUT / "flash.hex", flash)
    return boot, flash


def expected(frames, bias):
    exp = []
    for fid, (_, words) in enumerate(frames):
        scores = [bias[c] + 4 * words[c] for c in range(10)]
        cls = scores.index(max(scores))
        exp.append(((fid & 0xFF) << 4) | cls)
    return exp


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--frames", type=int, default=6)
    ap.add_argument("--gap", type=int, default=6000)
    ap.add_argument("--first", type=int, default=30000)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--app", choices=["test", "cnn"], default="test")
    a = ap.parse_args()
    global OUT
    OUT = OUT / a.app
    rnd = random.Random(a.seed)
    boot, flash = build_images(a.app)
    frames = []
    if a.app == "cnn":
        import json
        import dataset
        import golden
        model = json.loads((ROOT / "sw/app/model_int.json").read_text())
        _, _, xt, yt = dataset.load()
        exp, right = [], 0
        for i in range(a.frames):
            words = dataset.pack(xt[i])
            frames.append((a.first + i * a.gap, words))
            cls, _, _ = golden.infer(words, model)
            right += cls == yt[i]
            exp.append(((i & 0xFF) << 4) | cls)
        print(f"golden: {right}/{a.frames} frames match labels {list(yt[:a.frames])}")
    else:
        bias = [s12(w) for w in flash[0x201:0x201 + 10]]
        for i in range(a.frames):
            frames.append((a.first + i * a.gap, [rnd.randrange(256) for _ in range(128)]))
        exp = expected(frames, bias)
    (OUT / "frames.txt").write_text("".join(
        f"{c} " + " ".join(f"{w:02x}" for w in words) + "\n" for c, words in frames))
    (OUT / "expected.txt").write_text("".join(f"{v:03x}\n" for v in exp))
    b, cpu = board_model.run(boot, flash, frames, 1,
                             max_cycles=a.first + a.frames * a.gap + 20000,
                             until=lambda b, c: len(b.gpio_log) >= len(exp))
    got = [v for _, v in b.gpio_log]
    print("board model GPIO:", " ".join(f"{v:03x}" for v in got))
    print("expected        :", " ".join(f"{v:03x}" for v in exp))
    print("cluster runs (start, worker DONE cycles):", b.cc_runs[:3])
    if got != exp:
        sys.exit("board model mismatch")
    print(f"board model OK, last output at cycle {b.gpio_log[-1][0]}")


if __name__ == "__main__":
    main()
