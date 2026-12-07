#!/usr/bin/env python3
"""보고서용 그림과 표 데이터: 학습/시험 이미지 그림, 시험 이미지 추론 결과(golden), 혼동 행렬."""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "sw/app"))
import dataset  # noqa: E402
import golden  # noqa: E402

OUT = ROOT / "build/report"
S = 3  # 확대 배율


def tile(img, border=(200, 200, 200)):
    a = (1 - img.astype(np.uint8)) * 255          # 잉크 = 검정
    im = Image.fromarray(a, "L").resize((32 * S, 32 * S), Image.NEAREST).convert("RGB")
    out = Image.new("RGB", (32 * S + 2, 32 * S + 2), border)
    out.paste(im, (1, 1))
    return out


def grid(tiles, captions, cols, colors=None, title=""):
    tw, th = tiles[0].size
    capw = 16
    rows = (len(tiles) + cols - 1) // cols
    W, H = cols * (tw + 8) + 8, rows * (th + capw + 8) + 8 + (24 if title else 0)
    g = Image.new("RGB", (W, H), "white")
    d = ImageDraw.Draw(g)
    try:
        f = ImageFont.truetype("DejaVuSans.ttf", 12)
    except OSError:
        f = ImageFont.load_default()
    y0 = 8
    if title:
        d.text((8, 4), title, fill="black", font=f)
        y0 = 28
    for i, (t, c) in enumerate(zip(tiles, captions)):
        r, k = divmod(i, cols)
        x, y = 8 + k * (tw + 8), y0 + r * (th + capw + 8)
        g.paste(t, (x, y))
        d.text((x + 2, y + th + 1), c, fill=(colors[i] if colors else "black"), font=f)
    return g


def main():
    xs, ys, xt, yt = dataset.load()
    model = json.loads((ROOT / "sw/app/model_int.json").read_text())
    # 학습 이미지: 클래스마다 원본 1장 + 증강 4장 (데이터셋은 원본 뒤에 증강 4장 순서)
    tiles, caps = [], []
    for c in range(10):
        i0 = int(np.where(ys == c)[0][0])
        i0 -= i0 % 5
        for j in range(5):
            tiles.append(tile(xs[i0 + j]))
            caps.append(f"{c} {'orig' if j == 0 else 'aug' + str(j)}")
    grid(tiles, caps, 10).save(OUT / "train_samples.png")
    # 시험 이미지: 앞 64장 (RTL, UVM 시험이 쓰는 이미지)
    grid([tile(x) for x in xt[:64]], [f"#{i} y={yt[i]}" for i in range(64)], 16).save(OUT / "test_samples.png")
    # 추론 결과: 시험 359장 전부 golden
    preds = []
    for x in xt:
        cls, _, _ = golden.infer(dataset.pack(x), model)
        preds.append(cls)
    preds = np.array(preds)
    acc = (preds == yt).mean()
    cm = np.zeros((10, 10), int)
    for a, p in zip(yt, preds):
        cm[a, p] += 1
    n = 60
    cols = ["green" if preds[i] == yt[i] else "red" for i in range(n)]
    grid([tile(x) for x in xt[:n]], [f"#{i} {yt[i]}->{preds[i]}" for i in range(n)], 15, cols).save(OUT / "test_results.png")
    wrong = [int(i) for i in np.where(preds != yt)[0]]
    json.dump({"n_train": int(len(ys)), "n_train_orig": int(len(ys) // 5), "n_test": int(len(yt)),
               "train_class_counts": np.bincount(ys, minlength=10).tolist(),
               "test_class_counts": np.bincount(yt, minlength=10).tolist(),
               "acc": float(acc), "cm": cm.tolist(), "wrong": wrong,
               "first60": [[int(yt[i]), int(preds[i])] for i in range(60)],
               "ink_train": float(xs.mean()), "ink_test": float(xt.mean())},
              open(OUT / "results.json", "w"))
    print(f"acc {acc:.4f}, wrong {len(wrong)}, first60 wrong {[i for i in wrong if i < 60]}")
    print("per-class acc", [round(cm[c, c] / cm[c].sum(), 3) for c in range(10)])


if __name__ == "__main__":
    main()
