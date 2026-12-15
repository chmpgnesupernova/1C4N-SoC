#!/usr/bin/env python3
"""학습한 실수 모델을 정수로 바꾸고, golden 모델로 정확도와 값 범위를 확인한 뒤
Worker Firmware 가중치(.s)와 Host User Data(.s)를 만든다.

  sw/app/model_int.json         정수 모델 (저장소에 커밋)
  sw/app/weights.inc            Worker 가중치 (.DATA), worker_fw.s 가 포함
  sw/app/user_data.s            Host bias (Shared RAM 0x260~)
"""
import json
from pathlib import Path

import numpy as np

import dataset
import golden
import train

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build/app"
CONV_MAX, FC_MAX = 8, 31


def quantize(sh=6):
    m = np.load(OUT / "model_float.npz")
    wc, bc, wf, bf = m["wc"], m["bc"], m["wf"], m["bf"]       # wc (9,F), wf (36,10)
    sc = CONV_MAX / np.abs(wc).max(axis=0)                     # 필터별 스케일
    conv_w = [np.round(wc[:, k] * sc[k]).astype(int).reshape(3, 3).tolist() for k in range(golden.NF)]
    conv_b = [int(round(bc[k] * sc[k])) for k in range(golden.NF)]
    # 특징 스케일: 필터 k 의 특징은 실수 특징 * sc[k] / 2^sh. FC 는 그만큼 나눠 준다.
    wf_eff = wf.copy()
    for k in range(golden.NF):
        wf_eff[9 * k:9 * k + 9] /= sc[k] / 2 ** sh
    sf = FC_MAX / np.abs(wf_eff).max()
    fc = np.round(wf_eff * sf).astype(int)
    fc_w = [fc[9 * k:9 * k + 9].tolist() for k in range(golden.NF)]
    bias = [int(round(b * sf)) for b in bf]
    return {"conv_w": conv_w, "conv_b": conv_b, "fc_w": fc_w, "bias": bias, "sh": sh}


def int_features(conv_w, conv_b, sh, x):
    """golden.worker 의 특징과 같은 값을 numpy 로 한꺼번에. x: (N,32,32) -> (N,36), 최대 pooling 합"""
    cols = train.im2col(x.astype(np.float32)).astype(np.int64)   # (N,225,9)
    feats, mx = [], 0
    for k in range(golden.NF):
        w = np.array(conv_w[k]).reshape(9)
        z = cols @ w + conv_b[k]
        a = np.maximum(z, 0).reshape(-1, 3, 5, 3, 5).sum(axis=(2, 4)).reshape(-1, 9)
        mx = max(mx, int(a.max()))
        feats.append(np.minimum(a >> sh, 31))
    return np.concatenate(feats, axis=1), mx


def fit_fc(f, y, epochs=300, lr=0.05, l2=1e-4):
    """특징(정수) 위의 softmax 회귀. -> W (36,10), b (10)"""
    rng = np.random.default_rng(0)
    x = f.astype(np.float64) / 31.0
    W = rng.normal(0, 0.01, (x.shape[1], 10))
    b = np.zeros(10)
    for _ in range(epochs):
        z = x @ W + b
        z -= z.max(1, keepdims=True)
        p = np.exp(z); p /= p.sum(1, keepdims=True)
        p[np.arange(len(y)), y] -= 1
        p /= len(y)
        W -= lr * 10 * (x.T @ p + l2 * W)
        b -= lr * 10 * p.sum(0)
    return W / 31.0, b


def quantize_qat(conv_max, xs, ys):
    """합성곱은 실수 모델을 정수화, 필터별 시프트를 고르고, FC 는 정수 특징 위에서 다시 학습해 정수화."""
    import itertools
    m = np.load(OUT / "model_float.npz")
    wc, bc = m["wc"], m["bc"]
    sc = conv_max / np.abs(wc).max(axis=0)
    conv_w = [np.round(wc[:, k] * sc[k]).astype(int).reshape(3, 3).tolist() for k in range(golden.NF)]
    conv_b = [int(round(bc[k] * sc[k])) for k in range(golden.NF)]
    cols = train.im2col(xs.astype(np.float32)).astype(np.int64)
    pools = []
    for k in range(golden.NF):
        w = np.array(conv_w[k]).reshape(9)
        pools.append(np.maximum(cols @ w + conv_b[k], 0).reshape(-1, 3, 5, 3, 5).sum(axis=(2, 4)).reshape(-1, 9))
    mx = max(int(p.max()) for p in pools)
    n = len(ys) * 4 // 5                      # 학습용 일부로 시프트를 고르고 나머지로 평가
    best = None
    for shs in itertools.product(range(0, 4), repeat=golden.NF):
        F = np.concatenate([np.minimum(pools[k] >> shs[k], 31) for k in range(golden.NF)], 1)
        W, b = fit_fc(F[:n], ys[:n], epochs=40)
        acc = ((F[n:] @ W + b).argmax(1) == ys[n:]).mean()
        if best is None or acc > best[0]:
            best = (acc, list(shs))
    shs = best[1]
    F = np.concatenate([np.minimum(pools[k] >> shs[k], 31) for k in range(golden.NF)], 1)
    W, b = fit_fc(F, ys)
    # 정수 점수가 12비트 안에 머물도록: 가중치 최대 FC_MAX, 학습 데이터 점수 최대 1400
    smax = np.abs(F @ W + b).max()
    sf = min(FC_MAX / np.abs(W).max(), 1400 / smax)
    fc = np.round(W * sf).astype(int)
    return {"conv_w": conv_w, "conv_b": conv_b,
            "fc_w": [fc[9 * k:9 * k + 9].tolist() for k in range(golden.NF)],
            "bias": [int(round(v * sf)) for v in b], "sh": shs, "max_pool": mx}


def evaluate(model, x, y):
    ok, mx = 0, 0
    for img, lab in zip(x, y):
        cls, outs, score = golden.infer(dataset.pack(img), model)
        ok += cls == lab
        mx = max(mx, max(abs(v) for v in score))
    return ok / len(y), mx


def write_files(model):
    lines = ["// quantize.py 가 만든 Worker 가중치. 직접 고치지 말 것.",
             "// 워커 k 블록 (61워드): conv_w 9 (행 우선), conv_b, shift, FC 25블록 x 2",
             "// FC 블록 (특징 쌍 p, 클래스 쌍 q), a=2p b=2p+1 c=2q, 한 워드에 6비트 둘:",
             "//   [W[a][c+1]<<6 | W[a][c], W[b][c+1]<<6 | W[b][c]]  (특징 8 의 짝 b 는 0)"]
    for k in range(golden.NF):
        cw = sum(model["conv_w"][k], [])
        lines.append(f"WK{k}:")
        lines.append("    .WORD " + ", ".join(str(v) for v in cw + [model["conv_b"][k], model["sh"][k]]))
        W = model["fc_w"][k] + [[0] * 10]
        for p in range(5):
            a, b = 2 * p, 2 * p + 1
            for q in range(5):
                c = 2 * q
                pk = lambda lo, hi: ((hi & 0x3F) << 6) | (lo & 0x3F)
                lines.append(f"    .WORD 0x{pk(W[a][c], W[a][c + 1]):03X}, 0x{pk(W[b][c], W[b][c + 1]):03X}")
    (ROOT / "sw/app/weights.inc").write_text("\n".join(lines) + "\n", encoding="utf-8")
    ud = ["// quantize.py 가 만든 Host User Data: 클래스별 bias (Shared RAM 0x260~)",
          '.INCLUDE "../map/soc_map.inc"', ".DATA", ".ORG USER_DATA_BASE",
          " ".join(str(b) for b in model["bias"])]
    (ROOT / "sw/app/user_data.s").write_text("\n".join(ud) + "\n", encoding="utf-8")


def main():
    if not (OUT / "model_float.npz").exists():
        train.train()
    xs, ys, xt, yt = dataset.load()
    best = None
    for cm in (10, 15):
        model = quantize_qat(cm, xs, ys)
        sh = (cm, model["sh"])
        if model["max_pool"] > 2047:
            print(f"conv max {cm}: pooling 합 {model['max_pool']} > 2047, 제외")
            continue
        acc, mx = evaluate(model, xt, yt)
        print(f"conv max, shifts {sh}: integer test accuracy {acc:.3f}, max |score| {mx}")
        if mx < 1800 and (best is None or acc > best[0]):
            best = (acc, model)
    acc, model = best
    print(f"chosen shifts {model['sh']} accuracy {acc:.3f}")
    print("conv_w", model["conv_w"], "conv_b", model["conv_b"], "bias", model["bias"])
    (ROOT / "sw/app/model_int.json").write_text(json.dumps(model))
    write_files(model)


if __name__ == "__main__":
    main()
