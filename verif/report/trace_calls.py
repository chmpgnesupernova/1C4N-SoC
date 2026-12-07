#!/usr/bin/env python3
"""보고서용 호출 추적: 보드 모델로 부팅과 프레임 처리를 돌려 Host 와 Worker 의 루틴 진입/복귀를
클럭과 함께 뽑는다. 루틴은 어셈블리 라벨을 묶은 것이다(어셈블리라 하드웨어 콜 스택은 없다:
서브루틴은 ra 로 복귀, Interrupt 는 ira 로 복귀)."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/tools"))
sys.path.insert(0, str(ROOT / "sw/app"))
import asm  # noqa: E402
import board_model  # noqa: E402
import iss  # noqa: E402
import mkflash  # noqa: E402
import dataset  # noqa: E402

BOOT_FN = {"POST": "POST", "POST_W": "POST", "POST_R": "POST", "POST_FAIL": "POST_FAIL",
           "COPY": "COPY", "COPY_LOOP": "COPY"}
HOST_FN = {"ISR": "ISR", "ISR_EXIT": "ISR_EXIT", "H_FRAME": "H_FRAME", "HF_DROP": "H_FRAME",
           "HF_END": "H_FRAME", "H_DMA": "H_DMA", "HD_RET": "H_DMA", "H_CLUSTER": "H_CLUSTER",
           "HC_TIMEOUT": "H_CLUSTER", "HC_END": "H_CLUSTER", "TRY_START": "TRY_START",
           "INIT": "INIT", "INIT_CLR": "INIT", "WAIT_LOAD": "INIT", "MAIN": "MAIN", "M_RET": "MAIN",
           "DO_OUT": "DO_OUT", "DO_OUT_W": "DO_OUT", "DO_FC": "DO_FC", "FC_LOOP": "DO_FC",
           "FC_SIGN": "DO_FC", "FC_TAKE": "DO_FC", "FC_NEXT": "DO_FC", "FC_T1": "DO_FC",
           "FC_T2": "DO_FC", "FC_T3": "DO_FC"}


def label_map(img, src, fnmap, default):
    """pc -> 루틴 이름. 라벨은 소스의 'NAME:' 줄에서만 (.EQU 상수 제외). fnmap 에 없는 라벨은 자기 이름."""
    import re
    names = set(re.findall(r"^\s*([A-Za-z_][A-Za-z0-9_]*):", Path(src).read_text(encoding="utf-8"), re.M))
    labs = sorted((img.symbols[n], n) for n in names if n in img.symbols)
    def fn(pc):
        if pc >= 0x1F0 and default == "MAIN":
            return "VECTOR"
        best = default
        for a, n in labs:
            if a <= pc:
                best = fnmap.get(n, n)
        return best
    return fn


def run():
    boot_img = asm.assemble(ROOT / "sw/boot/bootloader.s")
    host_img = asm.assemble(ROOT / "sw/host/host_fw.s")
    flash = mkflash.build(ROOT / "sw/host/host_fw.s", ROOT / "sw/app/user_data.s", ROOT / "sw/worker/worker_fw.s")
    model = json.loads((ROOT / "sw/app/model_int.json").read_text())
    _, _, xt, yt = dataset.load()
    frames = [(30000, dataset.pack(xt[0])), (75000, dataset.pack(xt[1]))]
    b = board_model.Board(boot_img.to_list(512), flash, frames, 1)
    cpu = iss.Cpu(b, b.irq)
    cpu.trace = []
    cpu.max_cycle = 130000
    while cpu.step() and cpu.cycle < 130000:
        pass
    return boot_img, host_img, b, cpu


def calls(trace, boot_fn, host_fn):
    """trace 줄: '<start> <pc> <ins> ie=..' -> 루틴 진입 사건 (cycle, depth, name, note)"""
    ev, stack, phase, prev = [], ["boot"], "boot", None
    for line in trace:
        p = line.split()
        cyc, pc, ins = int(p[0]), int(p[1], 16), int(p[2], 16)
        if phase == "boot":
            f = boot_fn(pc)
            if f in ("_start", "POST_PASS", "COPY_HOST", "COPY_USER", "START") and stack == ["boot"] \
                    and (not ev or ev[-1][2] != f):
                ev.append((cyc, 1, f))
            if f in ("POST", "COPY", "POST_FAIL") and stack[-1] != f:
                stack.append(f)
                ev.append((cyc, len(stack) - 1, f))
            elif f not in ("POST", "COPY", "POST_FAIL") and stack[-1] in ("POST", "COPY"):
                stack.pop()
            if line.endswith("RESET"):
                ev.append((cyc, 1, "BOOT_CTRL=0 -> Host reset"))
                phase, stack = "host", ["host"]
                prev = None
            continue
        f = host_fn(pc)
        if pc == 0x004 and prev is not None and prev != 0x003:
            stack.append("ISR")
            ev.append((cyc, len(stack) - 1, "ISR (interrupt)"))
        elif f in ("H_FRAME", "H_DMA", "H_CLUSTER") and stack[-1] not in (f,):
            if stack[-1] in ("ISR",):
                stack.append(f)
                ev.append((cyc, len(stack) - 1, f))
        elif f == "TRY_START" and stack[-1] != "TRY_START":
            stack.append("TRY_START")
            ev.append((cyc, len(stack) - 1, "TRY_START"))
        elif f != "TRY_START" and stack[-1] == "TRY_START":
            stack.pop()
        if f == "ISR_EXIT" and stack[-1] in ("H_FRAME", "H_DMA", "H_CLUSTER"):
            stack.pop()
        if (ins >> 8) == 0x9 and ((ins >> 4) & 0xF) == 0 and stack[-1] == "ISR":
            stack.pop()
        if stack[-1] == "host" or (len(stack) == 1):
            if f in ("INIT", "MAIN", "DO_FC", "DO_OUT") and (not ev or ev[-1][2] != f):
                if not (f == "MAIN" and ev and ev[-1][2] == "MAIN"):
                    ev.append((cyc, 1, f))
        prev = pc
    return ev


if __name__ == "__main__":
    boot_img, host_img, b, cpu = run()
    bf = label_map(boot_img, ROOT / "sw/boot/bootloader.s", BOOT_FN, "_start")
    hf = label_map(host_img, ROOT / "sw/host/host_fw.s", HOST_FN, "MAIN")
    for e in calls(cpu.trace, bf, hf)[:120]:
        print(e)
    print("log:", b.log[:12])
    print("gpio:", b.gpio_log, "cc_runs:", b.cc_runs)
