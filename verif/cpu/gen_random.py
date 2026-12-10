#!/usr/bin/env python3
"""CPU 랜덤 테스트 프로그램 생성.

항상 HALT 로 끝나는 프로그램을 만든다: 분기는 앞쪽으로만, 메모리 쓰기는 데이터 영역
(0x200-0x3FF)에만. Interrupt 구간도 함께 만든다. ISR 은 m8 을 세고 RETI 한다.
x13-x15 와 ira 도 읽기/쓰기 대상에 넣어 '읽으면 0, 쓰기 무시' 를 확인한다.
사용: python3 gen_random.py <seed> <out.s> <out.irq>
"""
import random
import sys

SRC_REGS = ["zero", "m1", "m2", "m3", "m4", "m5", "m6", "m7", "m8", "ra", "addr", "sp",
            "x13", "x15", "ira"]
DST_REGS = ["m1", "m2", "m3", "m4", "m5", "m6", "m7", "m8", "ra", "sp", "x13", "x14"]


def gen(seed):
    rnd = random.Random(seed)
    out = [f"// random seed {seed}", ".ORG 0x000", "    LIM MAIN/4", "    BNEZ addr, addr",
           ".ORG 0x004", "    ADDI m8, 1", "    RETI", ".ALIGN 4", "MAIN:"]
    # 레지스터 초기화 (리셋되지 않으므로)
    for r in DST_REGS:
        out.append(f"    SUB {r}, {r}")
        out.append(f"    ADDI {r}, {rnd.randrange(16)}")
    n_label = 0
    count = 0
    budget = rnd.randrange(30, 75)
    while count < budget:
        k = rnd.random()
        d, s = rnd.choice(DST_REGS), rnd.choice(SRC_REGS)
        if k < 0.30:
            out.append(f"    {rnd.choice(['ADD', 'SUB'])} {d}, {s}")
        elif k < 0.40:
            out.append(f"    ADDI {d}, {rnd.randrange(16)}")
        elif k < 0.45:
            out.append(f"    SRAI {d}")
        elif k < 0.52:
            out.append(f"    LW {d}, {s}")            # 어느 주소든 읽기는 안전
        elif k < 0.60:
            out.append(f"    LIM {rnd.randrange(0x80, 0x100)}")
            out.append(f"    SW {rnd.choice(SRC_REGS)}, addr")
        elif k < 0.70:
            out.append(f"    LIM {rnd.randrange(0x70, 0xFF)}")
            out.append(f"    {rnd.choice(['MLWX1', 'MLWX2'])} addr")
        elif k < 0.76:
            out.append(f"    LIM {rnd.randrange(0x80, 0xFF)}")
            out.append(f"    {rnd.choice(['MSWX1', 'MSWX2', 'MMULSW'])} addr")
        elif k < 0.80:
            out.append(f"    {rnd.choice(['MADD', 'MSUB'])}")
        elif k < 0.88:
            out.append(f"    {rnd.choice(['EI', 'EI', 'DI'])}")
        else:                                       # 앞쪽 분기
            n_label += 1
            out.append(f"    LIM L{n_label}/4")
            out.append(f"    BNEZ {rnd.choice(SRC_REGS)}, addr")
            for _ in range(rnd.randrange(0, 3)):
                out.append(f"    ADDI {rnd.choice(DST_REGS)}, {rnd.randrange(16)}")
            out.append(".ALIGN 4")
            out.append(f"L{n_label}:")
        count += 1
    out.append("    HALT")
    out.append(".DATA")
    out.append(".ORG 0x1C0")
    out += [" ".join(str(rnd.randrange(-2048, 4096)) for _ in range(8)) for _ in range(8)]
    out.append(".ORG 0x200")
    out += [" ".join(str(rnd.randrange(0, 4096)) for _ in range(8)) for _ in range(64)]
    irq, t = [], rnd.randrange(5, 40)
    while t < 2500:
        w = rnd.choice([1, 1, 2, 3, 8])
        irq.append(f"{t} {t + w}")
        t += w + rnd.randrange(3, 60)
    return "\n".join(out) + "\n", "\n".join(irq) + "\n"


if __name__ == "__main__":
    s, i = gen(int(sys.argv[1]))
    open(sys.argv[2], "w").write(s)
    open(sys.argv[3], "w").write(i)
