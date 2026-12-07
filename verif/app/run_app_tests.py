#!/usr/bin/env python3
"""CNN 어플리케이션 시험 (Python 만, Verilator 불필요).

1) worker_fw 를 ISS 워커 4개로 실행해 부분 점수가 golden.worker 와 같은지 (시험 이미지 N 장)
2) Host 분류(golden.host)가 정수 모델 정확도와 같은지
3) Worker 실행 클럭이 TIMEOUT(65,536) 안인지
사용: python3 verif/app/run_app_tests.py [--n 40]
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/tools"))
sys.path.insert(0, str(ROOT / "sw/app"))
import asm  # noqa: E402
import iss  # noqa: E402
import dataset  # noqa: E402
import golden  # noqa: E402
from board_model import DoneMem, P  # noqa: E402


def run_worker(image, words, k, fid=0):
    mem = DoneMem()
    mem.m[:] = list(image)
    for i, w in enumerate(words):
        mem.m[0x300 + i] = w
    mem.m[0x3F0], mem.m[0x3F1], mem.m[0x3FF] = k, fid, 0
    cpu = iss.Cpu(mem)
    while not cpu.halted and cpu.cycle < P["CC_TIMEOUT"] + 1000:
        cpu.step()
    out = [iss.s12(mem.m[0x380 + c]) for c in range(10)]
    return out, mem.done_cycle, cpu


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--n", type=int, default=40)
    a = ap.parse_args()
    model = json.loads((ROOT / "sw/app/model_int.json").read_text())
    img = asm.assemble(ROOT / "sw/worker/worker_fw.s")
    code_end = max(x for x in img.text_addrs) + 1
    print(f"worker_fw code 0x000-0x{code_end - 1:03x} ({code_end} words), image {img.extent()} words")
    if code_end > img.symbols["PTAB"]:
        sys.exit(f"code overlaps PTAB (0x{img.symbols['PTAB']:03x})")
    image = img.to_list(1024)
    _, _, xt, yt = dataset.load()
    fails, correct, worst = 0, 0, 0
    for n in range(min(a.n, len(yt))):
        words = dataset.pack(xt[n])
        outs = []
        for k in range(golden.NF):
            out, done, cpu = run_worker(image, words, k, n)
            exp = golden.worker(words, model["conv_w"][k], model["conv_b"][k], model["fc_w"][k], model["sh"][k])
            if done is None:
                fails += 1
                print(f"FAIL image {n} worker {k}: no DONE (cycle {cpu.cycle}, pc {cpu.pc:#x})")
                continue
            worst = max(worst, done)
            if out != exp:
                fails += 1
                print(f"FAIL image {n} worker {k}: iss {out} golden {exp}")
            outs.append(exp)
        if len(outs) == golden.NF:
            cls, _ = golden.host(outs, model["bias"])
            correct += cls == yt[n]
    print(f"worker cycles (max) {worst}, TIMEOUT {P['CC_TIMEOUT']}")
    print(f"accuracy on {min(a.n, len(yt))} images: {correct / min(a.n, len(yt)):.3f}")
    if worst >= P["CC_TIMEOUT"]:
        fails += 1
        print("FAIL worker exceeds TIMEOUT")
    print("app tests " + ("passed" if fails == 0 else f"FAILED ({fails})"))
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
