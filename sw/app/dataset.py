#!/usr/bin/env python3
"""32x32 binary 손글씨 숫자 데이터.

작업 환경에 네트워크가 없어 scikit-learn 에 들어 있는 digits(8x8, 0-16, 1,797장)를
32x32 로 키우고(bilinear) 임계값으로 이진화한다. 학습용은 이동·크기·두께를 무작위로 바꿔 늘린다.
"""
import numpy as np
from scipy import ndimage
from sklearn.datasets import load_digits


def to_binary32(img8, rng=None):
    """8x8(0-16) -> 32x32 {0,1}. rng 가 있으면 무작위 변형."""
    big = ndimage.zoom(img8.astype(np.float32), 4, order=1)          # 32x32
    thr = 6.0
    if rng is not None:
        s = rng.uniform(0.8, 1.1)
        big = ndimage.affine_transform(big, np.diag([1 / s, 1 / s]),
                                       offset=(16 - 16 / s, 16 - 16 / s), order=1)
        big = ndimage.shift(big, rng.integers(-3, 4, size=2), order=0)
        thr = rng.uniform(4.0, 8.0)                                  # 획 두께
    return (big > thr).astype(np.uint8)


def load(seed=0, aug=4):
    """(x_train, y_train, x_test, y_test). x: (N,32,32) uint8."""
    d = load_digits()
    rng = np.random.default_rng(seed)
    idx = rng.permutation(len(d.target))
    n_test = len(idx) // 5
    test, train = idx[:n_test], idx[n_test:]
    xt = np.stack([to_binary32(d.images[i]) for i in test])
    yt = d.target[test]
    xs, ys = [], []
    for i in train:
        xs.append(to_binary32(d.images[i]))
        ys.append(d.target[i])
        for _ in range(aug):
            xs.append(to_binary32(d.images[i], rng))
            ys.append(d.target[i])
    return np.stack(xs), np.array(ys), xt, yt


def pack(img):
    """32x32 {0,1} -> 128 워드 (1워드 8픽셀, bit 7 = 왼쪽, 행 우선)."""
    words = []
    for r in range(32):
        for q in range(4):
            v = 0
            for b in range(8):
                v = (v << 1) | int(img[r, 8 * q + b])
            words.append(v)
    return words


def unpack(words):
    img = np.zeros((32, 32), np.uint8)
    for i, v in enumerate(words):
        r, q = divmod(i, 4)
        for b in range(8):
            img[r, 8 * q + b] = (v >> (7 - b)) & 1
    return img
