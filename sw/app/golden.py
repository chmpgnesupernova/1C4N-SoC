#!/usr/bin/env python3
"""정수 CNN golden 모델. Worker Firmware 와 Host Firmware 의 계산을 비트 단위로 같게 따라 한다.

워커 k (필터 k):
  T_r[pat] = 패턴(왼쪽 픽셀이 4, 가운데 2, 오른쪽 1) 위치의 가중치 합 (r = 커널 행)
  acc[i][j] = bias + sum_r T_r[pattern(행 2i+r, 열 2j..2j+2)]          (i, j = 0-14)
  feat[(i//5)*3 + j//5] += max(acc, 0)                                   (12-bit 순환)
  f = min(feat >> SH_k, 31)                                              (산술 시프트, 필터별 SH_k)
  out[c] = sum over feature pairs (a, b): f_a*W[a][c] + f_b*W[b][c]     (각 MMULSW 원소 12-bit)
Host: score[c] = bias[c] + sum_k out_k[c] (12-bit 순환), 부호 비트 비교로 argmax (같으면 낮은 번호).
"""
import numpy as np

NF, OH, POOL = 4, 15, 5


def w12(v):
    v = int(v) & 0xFFF
    return v - 4096 if v & 0x800 else v


def s6(v):
    v = int(v) & 0x3F
    return v - 64 if v & 0x20 else v


def tables(wk):
    """wk: 3x3 정수 가중치 -> T[3][8]"""
    return [[w12(sum(wk[r][d] for d in range(3) if (p >> (2 - d)) & 1)) for p in range(8)]
            for r in range(3)]


def worker(words, conv_w, conv_b, fc_w, sh):
    """words: 128 묶음 워드. conv_w 3x3, conv_b int, fc_w 9x10. -> out[10]"""
    img = np.zeros((33, 32), np.uint8)   # 33번째 행: 마지막 워드 다음 읽기용 0
    for i, v in enumerate(words):
        r, q = divmod(i, 4)
        for b in range(8):
            img[r, 8 * q + b] = (v >> (7 - b)) & 1
    T = tables(conv_w)
    feat = [0] * 9
    for i in range(OH):
        for j in range(OH):
            acc = conv_b
            for r in range(3):
                y = 2 * i + r
                p = 4 * img[y, 2 * j] + 2 * img[y, 2 * j + 1] + img[y, 2 * j + 2]
                acc = w12(acc + T[r][p])
            if acc > 0:
                k = (i // POOL) * 3 + j // POOL
                feat[k] = w12(feat[k] + acc)
    f = []
    for v in feat:
        for _ in range(sh):
            v >>= 1                      # 산술 시프트 (SRAI)
        f.append(31 if v > 31 else v)
    out = [0] * 10
    fp = f + [0]                         # 특징 쌍 (0,1)(2,3)(4,5)(6,7)(8,pad)
    W = [list(r) for r in fc_w] + [[0] * 10]
    for a in range(0, 10, 2):
        for c in range(0, 10, 2):
            e0 = w12(s6(fp[a]) * s6(W[a][c]) + s6(fp[a + 1]) * s6(W[a + 1][c]))
            e1 = w12(s6(fp[a]) * s6(W[a][c + 1]) + s6(fp[a + 1]) * s6(W[a + 1][c + 1]))
            out[c] = w12(out[c] + e0)
            out[c + 1] = w12(out[c + 1] + e1)
    return out


def host(outs, bias):
    score = [w12(bias[c] + sum(o[c] for o in outs)) for c in range(10)]
    best, cls = score[0], 0
    for c in range(1, 10):
        d = w12(score[c] - best)
        if d > 0:                        # 부호 비트 0 이고 0 이 아님
            best, cls = score[c], c
    return cls, score


def infer(words, model):
    outs = [worker(words, model["conv_w"][k], model["conv_b"][k], model["fc_w"][k], model["sh"][k])
            for k in range(NF)]
    cls, score = host(outs, model["bias"])
    return cls, outs, score
