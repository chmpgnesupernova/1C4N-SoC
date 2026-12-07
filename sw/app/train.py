#!/usr/bin/env python3
"""CNN 학습 (numpy, 실수).

구조 (워커 k 가 필터 k 를 맡는다):
  입력 32x32 binary
  합성곱 3x3, stride 2, valid, 필터 4개 (+bias) -> 4 x 15x15, ReLU
  합 pooling 5x5 -> 4 x 3x3 = 특징 36개
  FC 36 -> 10 (+bias)
결과는 build/app/model_float.npz. 정수화는 quantize.py.
"""
from pathlib import Path

import numpy as np

import dataset

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build/app"
F, K, S, OH, P = 4, 3, 2, 15, 5          # 필터, 커널, stride, 출력 크기, pool


def im2col(x):
    """(N,32,32) -> (N,225,9)"""
    n = x.shape[0]
    cols = np.empty((n, OH * OH, K * K), np.float32)
    for dy in range(K):
        for dx in range(K):
            cols[:, :, dy * K + dx] = x[:, dy:dy + S * OH:S, dx:dx + S * OH:S].reshape(n, -1)
    return cols


def forward(params, cols):
    wc, bc, wf, bf = params
    z = cols @ wc + bc                                    # (N,225,F)
    a = np.maximum(z, 0)
    a4 = a.reshape(-1, 3, P, 3, P, F)
    feat = a4.sum(axis=(2, 4)).transpose(0, 3, 1, 2).reshape(-1, F * 9)   # (N,36) 필터 우선
    logits = feat @ wf + bf
    return z, a, feat, logits


def train(epochs=60, seed=0, lr=0.01):
    xs, ys, xt, yt = dataset.load(seed)
    cs, ct = im2col(xs.astype(np.float32)), im2col(xt.astype(np.float32))
    rng = np.random.default_rng(seed)
    wc = rng.normal(0, 0.5, (K * K, F)).astype(np.float32)
    bc = np.zeros(F, np.float32)
    wf = rng.normal(0, 0.05, (F * 9, 10)).astype(np.float32)
    bf = np.zeros(10, np.float32)
    params = [wc, bc, wf, bf]
    m = [np.zeros_like(p) for p in params]
    v = [np.zeros_like(p) for p in params]
    t = 0
    for ep in range(epochs):
        order = rng.permutation(len(ys))
        for i in range(0, len(order), 64):
            b = order[i:i + 64]
            c, y = cs[b], ys[b]
            z, a, feat, logits = forward(params, c)
            logits -= logits.max(1, keepdims=True)
            p = np.exp(logits)
            p /= p.sum(1, keepdims=True)
            g = p
            g[np.arange(len(y)), y] -= 1
            g /= len(y)
            gwf = feat.T @ g
            gbf = g.sum(0)
            gfeat = g @ wf.T                                     # (B,36)
            gf = gfeat.reshape(-1, F, 3, 3).transpose(0, 2, 3, 1)  # (B,3,3,F)
            ga = np.repeat(np.repeat(gf, P, axis=1), P, axis=2).reshape(-1, OH * OH, F)
            gz = ga * (z > 0)
            gwc = np.einsum("bpk,bpf->kf", c, gz)
            gbc = gz.sum((0, 1))
            grads = [gwc, gbc, gwf, gbf]
            t += 1
            for j, (pp, gg) in enumerate(zip(params, grads)):
                m[j] = 0.9 * m[j] + 0.1 * gg
                v[j] = 0.999 * v[j] + 0.001 * gg * gg
                pp -= lr * (m[j] / (1 - 0.9 ** t)) / (np.sqrt(v[j] / (1 - 0.999 ** t)) + 1e-8)
        if ep % 10 == 9 or ep == epochs - 1:
            acc = (forward(params, ct)[3].argmax(1) == yt).mean()
            print(f"epoch {ep + 1}: test accuracy {acc:.3f}")
    OUT.mkdir(parents=True, exist_ok=True)
    np.savez(OUT / "model_float.npz", wc=wc, bc=bc, wf=wf, bf=bf)
    return params


if __name__ == "__main__":
    train()
