#!/usr/bin/env python3
"""Noroi N2 production sprite baker (v1.24 · Anim V4).

Source:
  N2 V4 229x229 RGBA frames (21 clips, 115 frames) + carry_arm (4 clips, 20 frames)
  + body_carried (229x153 -> 96x64) + body_echo (derived cleanly from baked death/04).
Target:
  - 7.00-head proportion (+11.5385% head scale around per-frame neck pivot, body scale 1.000)
  - Hairless neutral height ~72.01 logical px (171.77 source px in 229x229 -> 96x96 logical)
  - Fixed foot pivot at (48, 92) logical / y_bot = 219 source (0 px drift on all grounded clips)
  - Pose-adapted per-frame segmentation across all clips (no fixed frame-00 mask); only carry_idle,
    fall, land/00, carry_fall and carry_land/00 reuse the idle/00 head registered through
    LOCKED_NECK_OFFSETS so forward-leaning run, walk, carry_run, push, attack/attack2/attack3 and
    carry_dash preserve 100% of their own angled heads, 1-frame head drag/nod and dynamic hair flow.
  - Single-piece unified 229x229 frames (eliminates 2-Sprite2D 1x snap neck gap on all frames)
  - EPX/Scale2x palette-preserving head rescale + ahoge pinch stabilizer (calmer hair/collar edges)
  - Preserve N2 iris samples through the same rescale as the face (eye detection is metadata only)
  - Minimal 96x96 NEAREST thin-line bridge (preserves connected hair/cloak/slash strands without deleting VFX)
  - Lossless WebP CompressedTexture2D (.ctex) with logical size 96x96 -> preserves full 229x229 N2 detail
  - Foreground CarryArm overlay: 20 lossless WebP .ctex (idle/run/dash/air) + noroi_carry_arm.tres
  - Updated 96x96 idle/00.png (room_polish.gd GLASS_BODY), 96x64 assets/props/body_echo.png,
    and 96x64 assets/props/body_carried.png (corpse.gd carried state)

Usage:
  python3 docs/qa/v124/proportions/production/noroi/bake_noroi_n2.py [assets/_src/noroi_n2] [--apply] [--stage-dir /tmp/trr_noroi_prod_stage] [--export-zip /path/to/sheets.zip]
"""
import argparse
from collections import deque
import io
import json
import struct
from tempfile import NamedTemporaryFile
from pathlib import Path
import zipfile

import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import breadth_first_order, maximum_flow

ROOT = Path(__file__).resolve().parents[6]
SCALE_7H = 145.0 / 130.0  # +11.53846% -> 7.00 heads, 72.01 logical px neutral hairless height
LOGICAL_FRAME = (96, 96)
NEIGHBORS_8 = np.ones((3, 3), dtype=bool)

CLIPS_META = {
    "idle":       (16,  9.0, True),
    "walk":       ( 8, 10.0, True),
    "run":        ( 8, 14.0, True),
    "jump":       ( 3, 12.0, False),
    "fall":       ( 3, 12.0, False),
    "land":       ( 3, 12.0, False),
    "attack":     ( 6, 16.0, False),
    "attack2":    ( 6, 16.0, False),
    "attack3":    ( 8, 16.0, False),
    "dash":       ( 3, 16.0, False),
    "hurt":       ( 2, 10.0, False),
    "death":      ( 5, 10.0, False),
    "soul_cast":  ( 4, 12.0, False),
    "interact":   ( 4, 12.0, False),
    "push":       ( 8,  8.0, True),
    "carry_idle": ( 8, 10.0, True),
    "carry_run":  ( 8, 12.0, True),
    "carry_dash": ( 3, 16.0, False),
    "carry_jump": ( 3, 12.0, False),
    "carry_fall": ( 3, 12.0, False),
    "carry_land": ( 3, 12.0, False),
}

CLIP_DURATIONS = {
    "attack3": [1.0, 1.0, 0.5, 1.25, 1.25, 1.25, 0.625, 0.625],
}

CARRY_ARM_META = {
    "idle": (8, 10.0, True),
    "run":  (8, 12.0, True),
    "dash": (3, 16.0, False),
    "air":  (1,  1.0, True),
}

# Pose-adapted per-frame neck pivot & segmentation table for every frame outside LOCKED_NECK_OFFSETS
PARAMS = {
    "idle": [
        [115.0, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 00
        [115.0, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 01
        [115.0, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 02
        [115.0, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 03
        [115.0, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 04
        [115.0, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 05
        [115.0, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 06
        [115.5, 75.0, 95.0, 73.5, 75.5, 111.0, 0.25], # 07
        [116.0, 74.5, 95.0, 73.5, 75.5, 111.0, 0.22], # 08
        [116.0, 74.5, 95.0, 73.5, 75.5, 111.0, 0.22], # 09
        [116.0, 74.5, 95.0, 73.5, 75.5, 112.0, 0.22], # 10
        [116.0, 74.5, 95.0, 72.5, 75.5, 111.0, 0.28], # 11
        [116.0, 74.5, 95.0, 72.5, 75.5, 111.0, 0.28], # 12
        [116.0, 74.5, 95.0, 72.5, 75.5, 111.0, 0.28], # 13
        [115.5, 74.5, 95.0, 72.5, 75.5, 111.0, 0.28], # 14
        [115.5, 75.0, 95.0, 72.5, 75.5, 111.0, 0.30], # 15
    ],
    "walk": [
        [121.5, 82.5, 99.5, 80.5, 83.5, 117.5, 0.25], # 00
        [128.5, 86.5, 106.5, 84.5, 87.5, 124.5, 0.25], # 01
        [128.5, 85.5, 106.5, 83.5, 86.5, 124.5, 0.25], # 02
        [130.5, 82.5, 108.5, 80.5, 83.5, 126.5, 0.25], # 03
        [125.5, 81.5, 103.5, 79.5, 82.5, 121.5, 0.25], # 04
        [118.5, 87.5, 96.5, 85.5, 88.5, 114.5, 0.25], # 05
        [126.5, 89.5, 104.5, 87.5, 90.5, 122.5, 0.25], # 06
        [131.5, 82.5, 109.5, 80.5, 83.5, 127.5, 0.25], # 07
    ],
    "run": [
        [142.5, 88.5, 120.5, 86.5, 89.5, 138.5, 0.25], # 00
        [142.5, 97.5, 120.5, 95.5, 98.5, 138.5, 0.25], # 01
        [140.5, 96.5, 118.5, 94.5, 97.5, 136.5, 0.25], # 02
        [146.5, 89.5, 124.5, 87.5, 90.5, 142.5, 0.25], # 03
        [140.5, 88.5, 118.5, 86.5, 89.5, 136.5, 0.25], # 04
        [140.5, 92.5, 118.5, 90.5, 93.5, 136.5, 0.25], # 05
        [141.5, 98.5, 119.5, 96.5, 99.5, 137.5, 0.25], # 06
        [145.5, 90.5, 123.5, 88.5, 91.5, 141.5, 0.25], # 07
    ],
    "jump": [
        [129.0, 98.0, 112.0, 94.0, 100.0, 120.0, 0.40],
        [128.0, 82.0, 110.0, 78.0, 84.0, 118.0, 0.40],
        [124.0, 76.0, 106.0, 73.0, 78.0, 115.0, 0.35],
    ],
    "fall": [
        [128.0, 81.0, 108.0, 78.5, 81.5, 124.0, 0.25],
        [128.0, 81.0, 108.0, 78.5, 81.5, 124.0, 0.25],
        [128.0, 82.0, 108.0, 79.5, 82.5, 124.0, 0.25],
    ],
    "land": [
        None,  # 00: canonical head (LOCKED_NECK_OFFSETS)
        [131.0, 125.0, 114.0, 120.0, 127.5, 121.0, 0.45],
        [124.0, 104.0, 107.0, 101.0, 106.0, 116.0, 0.35],
    ],
    "attack": [
        [106.0, 96.0, 86.0, 93.0, 98.0, 98.0, 0.35],
        [116.0, 91.0, 96.0, 88.0, 93.0, 108.0, 0.35],
        [124.0, 95.0, 106.0, 92.0, 98.0, 116.0, 0.38, 144.0],
        [126.0, 101.0, 107.0, 98.0, 104.0, 118.0, 0.38, 144.0],
        [130.0, 121.0, 110.0, 117.0, 124.0, 122.0, 0.42],
        [112.0, 85.0, 92.0, 82.0, 87.0, 106.0, 0.28],
    ],
    "attack2": [
        [130.0, 121.0, 110.0, 117.0, 124.0, 122.0, 0.42],
        [124.0, 122.0, 104.0, 118.0, 125.0, 116.0, 0.42],
        [101.0, 94.0, 82.0, 91.0, 97.0, 94.0, 0.35, 123.0],
        [103.0, 93.0, 84.0, 90.0, 96.0, 96.0, 0.35, 121.0],
        [106.0, 91.0, 86.0, 88.0, 94.0, 98.0, 0.35, 123.0],
        [112.0, 74.0, 92.0, 72.0, 76.0, 106.0, 0.28],
    ],
    "attack3": [
        [106.0, 91.0, 86.0, 88.0, 94.0, 98.0, 0.35, 123.0],
        [108.0, 88.0, 90.0, 85.0, 91.0, 102.0, 0.32],
        [110.0, 84.0, 92.0, 81.0, 87.0, 104.0, 0.35],
        [126.0, 111.0, 106.0, 107.0, 114.0, 118.0, 0.40, 148.0],
        [157.0, 134.0, 136.0, 129.0, 138.0, 148.0, 0.44, 180.0],
        [130.0, 114.0, 110.0, 110.0, 117.0, 122.0, 0.42],
        [130.0, 113.0, 110.0, 109.0, 116.0, 122.0, 0.42],
        [122.0, 76.0, 102.0, 73.0, 78.0, 114.0, 0.28],
    ],
    "dash": [
        [158.0, 129.0, 142.0, 124.0, 132.0, 150.0, 0.50],
        [163.0, 131.0, 147.0, 126.0, 134.0, 155.0, 0.50],
        [168.0, 126.0, 152.0, 121.0, 129.0, 160.0, 0.50],
    ],
    "hurt": [
        [111.0, 75.0, 93.0, 73.5, 77.0, 105.0, 0.25],
        [108.0, 75.0, 90.0, 73.5, 77.0, 102.0, 0.25],
    ],
    "death": [
        [102.0, 76.0, 84.0, 74.5, 78.0, 95.0, 0.30],
        ["tilted", 134.0, 142.0, 131.0, 130.0, 170.0, 128.0, 165.0],
        ["tilted", 139.0, 161.0, 135.0, 142.0, 175.0, 142.0, 182.0],
        ["prone",  148.0, 198.0, 146.0, 176.0, 178.0, 207.0],
        ["prone",  145.0, 198.0, 143.0, 176.0, 175.0, 207.0],
    ],
    "soul_cast": [
        [111.0, 75.0, 93.0, 73.5, 77.0, 105.0, 0.28],
        [111.0, 75.0, 93.0, 73.5, 77.0, 105.0, 0.28],
        [123.0, 77.0, 106.0, 75.0, 79.0, 117.0, 0.30],
        [112.0, 75.0, 94.0, 73.5, 77.0, 106.0, 0.28],
    ],
    "interact": [
        [124.0, 76.0, 106.0, 74.0, 78.0, 118.0, 0.30],
        [132.0, 77.0, 114.0, 75.0, 79.5, 125.0, 0.35],
        [128.0, 77.0, 110.0, 75.0, 79.5, 121.0, 0.35],
        [119.0, 75.0, 101.0, 73.5, 77.0, 113.0, 0.30],
    ],
    "push": [
        [114.4, 111.0,  97.4, 107.5, 113.5, 107.4, 0.42, 136.4],
        [114.7, 117.0,  97.7, 113.5, 119.5, 107.7, 0.42, 136.7],
        [114.4, 111.0,  97.4, 107.5, 113.5, 107.4, 0.42, 136.4],
        [114.0, 111.0,  97.0, 107.5, 113.5, 107.0, 0.42, 136.0],
        [114.4, 111.0,  97.4, 107.5, 113.5, 107.4, 0.42, 136.4],
        [116.1, 116.0,  99.1, 112.5, 118.5, 109.1, 0.42, 138.1],
        [116.0, 115.0,  99.0, 111.5, 117.5, 109.0, 0.42, 138.0],
        [114.4, 111.0,  97.4, 107.5, 113.5, 107.4, 0.42, 136.4],
    ],
    "carry_run": [
        [115.0, 95.0, 97.0, 93.0, 96.5, 111.0, 0.30],
        [116.0, 102.0, 98.0, 100.0, 103.5, 112.0, 0.30],
        [118.0, 103.0, 100.0, 101.0, 104.5, 114.0, 0.30],
        [117.0, 98.0, 99.0, 96.0, 99.5, 113.0, 0.30],
        [115.0, 96.0, 97.0, 94.0, 97.5, 111.0, 0.30],
        [116.0, 105.0, 98.0, 103.0, 106.5, 112.0, 0.30],
        [118.0, 102.5, 100.0, 100.5, 104.0, 114.0, 0.30],
        [117.0, 98.0, 99.0, 96.0, 99.5, 113.0, 0.30],
    ],
    "carry_dash": [
        [127.7, 125.0, 110.7, 121.5, 127.5, 120.7, 0.48],
        [131.8, 132.0, 114.8, 128.5, 134.5, 124.8, 0.48],
        [117.8, 119.0, 100.8, 115.5, 121.5, 110.8, 0.48],
    ],
    "carry_jump": [
        [129.0, 98.0, 112.0, 94.0, 100.0, 120.0, 0.40],
        [128.0, 82.0, 110.0, 78.0, 84.0, 118.0, 0.40],
        [124.0, 76.0, 106.0, 73.0, 78.0, 115.0, 0.35],
    ],
    "carry_fall": [
        [128.0, 81.0, 108.0, 78.5, 81.5, 124.0, 0.25],
        [128.0, 81.0, 108.0, 78.5, 81.5, 124.0, 0.25],
        [128.0, 82.0, 108.0, 79.5, 82.5, 124.0, 0.25],
    ],
    "carry_land": [
        None,  # 00: canonical head (LOCKED_NECK_OFFSETS)
        [131.0, 125.0, 114.0, 120.0, 127.5, 121.0, 0.45],
        [124.0, 104.0, 107.0, 101.0, 106.0, 116.0, 0.35],
    ],
}

# Verified exact eye coordinates where source iris had low red or sat far right
EYE_OVERRIDES = {
    ("soul_cast", 2): (140.5, 68.5),
    ("soul_cast", 3): (130.0, 66.5),
    ("death", 1):     (142.0, 155.0),
    ("death", 2):     (146.5, 168.5),
    ("death", 3):     None,
    ("death", 4):     None,
}

# Frames that wear the canonical idle/00 head: per-frame neck offset (dx, dy) from the idle/00 pivot
# (115, 75). Restricted to carry_idle, fall, land/00, carry_fall and carry_land/00 so run, walk,
# carry_run, push, attack/attack2/attack3 and carry_dash preserve 100% of their own forward-angled
# heads and 1-frame head drag/nod.
LOCKED_NECK_OFFSETS = {
    "carry_idle": [(0, 2), (0, 2), (0, 3), (0, 4), (0, 4), (0, 4), (0, 3), (0, 2)],
    "fall": [(13, 6), (13, 6), (13, 7)],
    "land": [(13, 28), None, None],
    "carry_fall": [(13, 6), (13, 6), (13, 7)],
    "carry_land": [(13, 28), None, None],
}
# The billowing cloak rises behind the skull here: the head is laid over it instead of replacing
# every row above the collar.
HEAD_OVERLAY_CLIPS = {"fall", "land", "carry_fall", "carry_land"}


# Secondary motion for locked-head clips only: back hair, crown and ahoge come from idle/00..15 sway.
HAIR_PHASES = {
    "carry_idle": [0, 2, 4, 6, 8, 10, 12, 14],
    "fall": [12, 13, 14],
    "land": [13, None, None],
    "carry_fall": [12, 13, 14],
    "carry_land": [13, None, None],
}
HAIR_OFFSETS = {}
HAIR_WIND = {}
# Falling air lifts the crown and ahoge (source px at the ahoge tip).
HAIR_LIFT = {
    "fall": [1, 2, 3],
    "land": [2, 0, 0],
    "carry_fall": [1, 2, 3],
    "carry_land": [2, 0, 0],
}


def hair_seam_mask(clip: str, heads: list, idles: list) -> np.ndarray:
    """One hair/face seam per clip (idle space): the minimum cut over every frame's hair phase, so
    the locked side is pixel-identical in all frames and the seam runs where the strands agree."""
    x0, y0, x1, y1 = 92, 38, 140, 76
    yy, xx = np.mgrid[y0:y1, x0:x1]
    h, w = yy.shape
    low = 66
    hair = ((yy <= low) & (xx <= 108)) | (yy <= 49) | ((yy <= 52) & (xx <= 119))
    face = (yy >= low + 4) | ((xx >= 119) & (yy >= 56)) | ((xx >= 124) & (yy >= 52))
    cost = np.zeros((h, w))
    for idx, head in enumerate(heads):
        if HAIR_PHASES[clip][idx] is None:
            continue
        phase = idles[HAIR_PHASES[clip][idx]][y0:y1, x0:x1].astype(int)
        cost += np.abs(phase - head[y0:y1, x0:x1].astype(int)).sum(axis=2)
    cost = np.rint(cost / len(heads)).astype(np.int32) + 4
    ids = np.arange(h * w).reshape(h, w)
    src, dst, big = h * w, h * w + 1, 10 ** 7
    a = np.concatenate([ids[:, :-1].ravel(), ids[:-1].ravel()])
    b = np.concatenate([ids[:, 1:].ravel(), ids[1:].ravel()])
    c = np.concatenate([(cost[:, :-1] + cost[:, 1:]).ravel(), (cost[:-1] + cost[1:]).ravel()])
    hs, fs = ids[hair & ~face], ids[face]
    rows = np.concatenate([a, b, np.full(len(hs), src), fs])
    cols = np.concatenate([b, a, hs, np.full(len(fs), dst)])
    caps = np.concatenate([c, c, np.full(len(hs) + len(fs), big)]).astype(np.int32)
    graph = csr_matrix((caps, (rows, cols)), shape=(h * w + 2, h * w + 2))
    residual = graph - maximum_flow(graph, src, dst).flow
    residual.data = np.maximum(residual.data, 0)
    residual.eliminate_zeros()
    reach = breadth_first_order(residual, src, return_predecessors=False)
    side = np.zeros(h * w + 2, dtype=bool)
    side[reach] = True
    mask = np.zeros((229, 229), dtype=bool)
    mask[y0:y1, x0:x1] = side[:h * w].reshape(h, w)
    return mask


def wind_swept(idle: np.ndarray, tuft: int, tip: int) -> np.ndarray:
    """Nearest-pixel wind drag: stretch the back-left tufts and bend the ahoge tip backwards."""
    yy, xx = np.mgrid[0:229, 0:229]
    shift = np.where((xx < 108) & (yy > 50), tuft * (108 - xx) / 10.0, 0.0)
    shift = np.where(yy <= 49, tip * (50 - yy) / 6.0, shift)
    return idle[yy, np.clip(np.rint(xx + shift).astype(int), 0, 228)]


def lifted(idle: np.ndarray, lift: float) -> np.ndarray:
    """Nearest-pixel upward stretch of the crown above row 52."""
    yy, xx = np.mgrid[0:229, 0:229]
    shift = np.where(yy <= 52, lift * (52 - yy) / (10.0 + lift), 0.0)
    return idle[np.clip(np.rint(yy + shift).astype(int), 0, 228), xx]


def widen_thin_ahoge(phase: np.ndarray, mask: np.ndarray) -> None:
    """Keep every ahoge row under the tip 3 px wide, so 1x and 0.9x NEAREST sampling never skips it."""
    solid = mask & (phase[..., 3] > 0)
    top = int(np.where(solid.any(axis=1))[0][0])
    for y in range(top + 1, top + 12):
        xs = np.where(solid[y])[0]
        if xs[-1] - xs[0] >= 2:
            continue
        for x in range(xs[-1] - 2, xs[0]):
            phase[y, x] = phase[y, xs[0]]


def lag_hair(clip: str, idx: int, frame: np.ndarray, mask: np.ndarray, idles: list) -> np.ndarray:
    """Replace only the hair side of the seam with the frame's lagged idle phase."""
    dx, dy = HAIR_OFFSETS[clip][idx] if clip in HAIR_OFFSETS else (0, 0)
    phase = idles[HAIR_PHASES[clip][idx]].copy()
    # The sway art has a lone skin-tone speck on the crown; take the neighbouring hair pixel instead.
    r, g, b = (phase[..., k].astype(int) for k in range(3))
    for y, x in zip(*np.where(mask & (phase[..., 3] > 0) & (r - b > 50) & (g > 100))):
        if x < 112:
            phase[y, x] = phase[y, x + 1]
    if clip in HAIR_WIND:
        phase = wind_swept(phase, *HAIR_WIND[clip][idx])
    if clip in HAIR_LIFT:
        phase = lifted(phase, HAIR_LIFT[clip][idx])
    widen_thin_ahoge(phase, mask)
    out = np.roll(frame, (-dy, -dx), axis=(0, 1))
    out[mask] = phase[mask]
    return np.roll(out, (dy, dx), axis=(0, 1))


def make_mask(h: int, w: int, p: list) -> np.ndarray:
    yy, xx = np.mgrid[0:h, 0:w]
    if isinstance(p[0], str):
        mode = p[0]
        if mode == "tilted":
            _, px, py, x_min, y_min, x_max, _y_top_cut, y_max = p
            left_edge = (px - 4.0) + (yy - (py - 6.0)) * 0.25
            return (xx >= left_edge) & (xx >= x_min) & (xx <= x_max) & (yy >= y_min) & (yy <= y_max)
        if mode == "prone":
            _, _px, _py, x_min, x_max, y_min, y_max = p
            return (xx >= x_min) & (xx <= x_max) & (yy >= y_min) & (yy <= y_max)
    _px, _py, x_min, y_left, y_right, x_slope, slope = p[:7]
    x_max = p[7] if len(p) > 7 else w
    edge = np.clip(y_left + (xx - x_slope) * slope, min(y_left, y_right), max(y_left, y_right))
    return (yy < edge) & (xx >= x_min) & (xx <= x_max)


def detect_eye(clip: str, idx: int, a: np.ndarray, mask: np.ndarray, p: list):
    if (clip, idx) in EYE_OVERRIDES:
        return EYE_OVERRIDES[(clip, idx)]
    if isinstance(p[0], str) and p[0] == "prone":
        return None
    px, py = (p[1], p[2]) if isinstance(p[0], str) else (p[0], p[1])
    r, g, b, al = a[..., 0].astype(float), a[..., 1].astype(float), a[..., 2].astype(float), a[..., 3]
    yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    roi = mask & (al > 0) & (xx >= px + 2) & (xx <= px + 20) & (yy >= py - 18) & (yy <= py - 4)
    score = np.where(roi & (g < 85) & (r > g + 22) & (r >= 60), (r - g) * 2.0 + (r - b) * 0.8 + (90 - g), 0.0)
    if score.max() < 40:
        score = np.where(roi & (g < 95) & (r > g + 15) & (r >= 50), (r - g) * 2.0 + (100 - g), 0.0)
    if score.max() <= 0:
        return None
    peak_y, peak_x = np.unravel_index(np.argmax(score), score.shape)
    sub = score[max(0, peak_y - 2):peak_y + 3, max(0, peak_x - 2):peak_x + 3]
    sy, sx = np.mgrid[max(0, peak_y - 2):peak_y + 3, max(0, peak_x - 2):peak_x + 3]
    wsum = sub.sum()
    return (float((sx * sub).sum() / wsum), float((sy * sub).sum() / wsum))


def scale2x_rgba(a: np.ndarray) -> np.ndarray:
    """EPX / Scale2x upscaling: smooths diagonals while keeping 100% original palette colors."""
    H, W, _ = a.shape
    out = np.zeros((H * 2, W * 2, 4), dtype=np.uint8)
    p = np.pad(a, ((1, 1), (1, 1), (0, 0)), mode="edge")
    C = p[1:-1, 1:-1]
    U = p[0:-2, 1:-1]
    D = p[2:,   1:-1]
    L = p[1:-1, 0:-2]
    R = p[1:-1, 2:]
    eq = lambda X, Y: np.all(X == Y, axis=-1)
    ul_eq = eq(U, L) & (~eq(U, D)) & (~eq(L, R))
    ur_eq = eq(U, R) & (~eq(U, D)) & (~eq(L, R))
    dl_eq = eq(D, L) & (~eq(U, D)) & (~eq(L, R))
    dr_eq = eq(D, R) & (~eq(U, D)) & (~eq(L, R))
    out[0::2, 0::2] = np.where(ul_eq[..., None], U, C)
    out[0::2, 1::2] = np.where(ur_eq[..., None], U, C)
    out[1::2, 0::2] = np.where(dl_eq[..., None], D, C)
    out[1::2, 1::2] = np.where(dr_eq[..., None], D, C)
    return out


def clean_lone_white_outliers(a: np.ndarray, mask_region: np.ndarray) -> np.ndarray:
    out = a.copy()
    lum = 0.3 * a[..., 0] + 0.59 * a[..., 1] + 0.11 * a[..., 2]
    bright = mask_region & (a[..., 3] > 0) & (a[..., :3].min(axis=2) > 225)
    H, W = a.shape[:2]
    for y, x in zip(*np.where(bright)):
        nb = a[max(0, y - 1):min(H, y + 2), max(0, x - 1):min(W, x + 2)]
        op = nb[..., 3] > 0
        if op.sum() <= 3:
            out[y, x] = 0
        else:
            n_lum = (0.3 * nb[..., 0] + 0.59 * nb[..., 1] + 0.11 * nb[..., 2])[op]
            if (n_lum > lum[y, x] - 30).sum() <= 1 and lum[y, x] - np.median(n_lum) > 65:
                out[y, x, :3] = nb[op][np.argmin(np.abs(n_lum - np.median(n_lum))), :3]
    return out


def stabilize_ahoge_pinches(head_scaled: np.ndarray, py: float) -> np.ndarray:
    """Reinforce 1-px vertical neck pinch points in the top hair ahoge so it never detaches at 1x."""
    out = head_scaled.copy()
    al = out[..., 3] > 0
    ys = np.where(al.any(axis=1))[0]
    if len(ys) == 0:
        return out
    y_top = int(ys[0])
    # Only inspect the thin top ahoge rows (first 6 rows above skull crown)
    for y in range(y_top + 1, min(int(py) - 24, y_top + 6)):
        xs = np.where(al[y])[0]
        if len(xs) == 1:
            x = int(xs[0])
            # Widen pinch point by 1 px toward the center of the row directly below
            xs_below = np.where(al[y + 1])[0]
            if len(xs_below) > 0:
                dx = 1 if np.mean(xs_below) >= x else -1
                if 0 <= x + dx < out.shape[1] and out[y, x + dx, 3] == 0:
                    out[y, x + dx] = out[y, x]
    return out


def preserve_nearest_thin_lines(rgba: np.ndarray, grid: int = 96, y_max: int = 228):
    """Reconnect thin 229x229 strands (hair tips, cloak wisps, slash arcs) that detach under
    96x96 NEAREST sampling (2.385x stride) using a minimal 0-1 BFS bridge in logical 96x96 space.
    - Strictly restricted to detached 96x96 components already 8-connected to the main body in 229x229
      (never connects or deletes genuine detached VFX such as soul_cast[01] spell embers).
    - Every reinforced pixel is a 96x96 sample center (S[gy], S[gx]) within Chebyshev distance 1 of
      the real 229x229 strand, colored by the median-luminance adjacent strand pixel (zero new colors).
    - Never places pixels below orig_ymax so grounded foot baselines remain invariant.
    grid=86 with y_max limits the same repair to strands above y_max on the 0.9x stress grid."""
    out = rgba.copy()
    H, W = out.shape[:2]
    if H != 229 or W != 229:
        return out, []
    orig_op = out[..., 3] == 255
    if not orig_op.any():
        return out, []
    orig_ymax = int(np.where(orig_op.any(axis=1))[0].max())
    S = np.floor((np.arange(grid) + 0.5) * 229.0 / grid).astype(int)
    cell_of = np.array([int(np.argmin(np.abs(S - x))) for x in range(229)], dtype=int)
    added = []

    for _ in range(12):
        op229 = out[..., 3] == 255
        lab229, n229 = nd.label(op229, NEIGHBORS_8)
        if n229 == 0:
            break
        main229 = lab229 == (int(np.bincount(lab229.ravel())[1:].argmax()) + 1)

        op96 = op229[np.ix_(S, S)]
        lab96, n96 = nd.label(op96, NEIGHBORS_8)
        if n96 <= 1:
            break
        main96_id = int(np.bincount(lab96.ravel())[1:].argmax()) + 1

        ys_m, xs_m = np.where(main229)
        traversed = np.zeros((grid, grid), dtype=bool)
        traversed[cell_of[ys_m], cell_of[xs_m]] = True
        for gy in range(grid):
            if S[gy] > orig_ymax:
                traversed[gy, :] = False

        target_comps = []
        for cid in range(1, n96 + 1):
            if cid == main96_id:
                continue
            ys96, xs96 = np.where(lab96 == cid)
            if S[ys96.max()] <= y_max and all(main229[S[y], S[x]] for y, x in zip(ys96, xs96)):
                target_comps.append((cid, ys96, xs96))
        if not target_comps:
            break

        dist = np.full((grid, grid), 10**9, dtype=np.int32)
        parent = {}
        dq = deque()
        for gy, gx in zip(*np.where(lab96 == main96_id)):
            dist[gy, gx] = 0
            dq.append((int(gy), int(gx)))

        while dq:
            gy, gx = dq.popleft()
            d = int(dist[gy, gx])
            for dy in (-1, 0, 1):
                ny = gy + dy
                if ny < 0 or ny >= grid:
                    continue
                for dx in (-1, 0, 1):
                    if dy == 0 and dx == 0:
                        continue
                    nx = gx + dx
                    if 0 <= nx < grid and traversed[ny, nx]:
                        w = 0 if op96[ny, nx] else 1
                        ndist = d + w
                        if ndist < dist[ny, nx]:
                            dist[ny, nx] = ndist
                            parent[(ny, nx)] = (gy, gx)
                            if w == 0:
                                dq.appendleft((ny, nx))
                            else:
                                dq.append((ny, nx))

        changed = 0
        for _cid, ys96, xs96 in target_comps:
            best_cell, best_d = None, 10**9
            for gy, gx in zip(ys96, xs96):
                d = int(dist[gy, gx])
                if d < best_d:
                    best_d, best_cell = d, (int(gy), int(gx))
            if best_cell is None or best_d >= 10**9:
                continue
            cur = best_cell
            while cur in parent:
                gy, gx = cur
                sy, sx = int(S[gy]), int(S[gx])
                if out[sy, sx, 3] == 0:
                    color = None
                    for offs in (
                        ((-1, 0), (1, 0), (0, -1), (0, 1)),
                        ((-1, -1), (-1, 1), (1, -1), (1, 1)),
                    ):
                        nbrs = []
                        for dy, dx in offs:
                            ny, nx = sy + dy, sx + dx
                            if 0 <= ny < H and 0 <= nx < W and main229[ny, nx]:
                                nbrs.append(out[ny, nx])
                        if nbrs:
                            nbrs.sort(key=lambda c: 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2])
                            color = nbrs[len(nbrs) // 2]
                            break
                    if color is not None:
                        out[sy, sx] = color
                        added.append((sy, sx, gy, gx))
                        changed += 1
                cur = parent[cur]

        if changed == 0:
            break

    return out, added


def bake_frame(clip: str, idx: int, src_rgba: np.ndarray, p: list, head_layer: np.ndarray = None):
    """head_layer: optional separate head art; src_rgba is then a headless body kept complete behind it."""
    H, W = src_rgba.shape[:2]
    is_custom = isinstance(p[0], str)
    mode = p[0] if is_custom else "upright"
    px, py = (p[1], p[2]) if is_custom else (p[0], p[1])

    src = src_rgba.copy()
    head_mask = make_mask(H, W, p)
    src = clean_lone_white_outliers(src, head_mask)

    # 1) Base body layer with 2px collar/neck overlap strip preserved underneath scaled head
    body = src.copy()
    if head_layer is not None:
        src = clean_lone_white_outliers(head_layer, head_mask)
    elif mode == "upright":
        yy, xx = np.mgrid[0:H, 0:W]
        _, _, x_min, y_left, y_right, x_slope, slope = p[:7]
        x_max = p[7] if len(p) > 7 else W
        edge = np.clip(y_left + (xx - x_slope) * slope, min(y_left, y_right), max(y_left, y_right))
        body[(yy < (edge - 2.0)) & (xx >= x_min) & (xx <= (x_max - 1.0 if len(p) > 7 else W))] = 0
    else:
        erase_mask = nd.binary_erosion(head_mask, structure=np.ones((3, 3)), iterations=1)
        body[erase_mask] = 0

    # 2) Extract clean head layer (+0.5px overlap into neck)
    head_src = np.zeros_like(src)
    if mode == "upright":
        yy, xx = np.mgrid[0:H, 0:W]
        _, _, x_min, y_left, y_right, x_slope, slope = p[:7]
        x_max = p[7] if len(p) > 7 else W
        edge = np.clip(y_left + (xx - x_slope) * slope, min(y_left, y_right), max(y_left, y_right))
        extract_mask = (yy < (edge + 0.5)) & (xx >= x_min) & (xx <= x_max)
        head_src[extract_mask] = src[extract_mask]
    else:
        head_src[head_mask] = src[head_mask]

    # 3) Resample head by SCALE_7H around (px, py) via EPX/Scale2x intermediate
    yy, xx = np.mgrid[0:H, 0:W]
    sx = px + (xx - px) / SCALE_7H
    sy = py + (yy - py) / SCALE_7H
    up = scale2x_rgba(head_src)
    ux = np.rint(sx * 2.0 + 0.5).astype(int)
    uy = np.rint(sy * 2.0 + 0.5).astype(int)
    valid = (ux >= 0) & (ux < W * 2) & (uy >= 0) & (uy < H * 2)
    ux = np.clip(ux, 0, W * 2 - 1)
    uy = np.clip(uy, 0, H * 2 - 1)
    head_scaled = np.zeros_like(src)
    head_scaled[valid] = up[uy[valid], ux[valid]]

    # Remove tiny detached floating fragments from scaled head
    lab, ncomp = nd.label(head_scaled[..., 3] > 0, np.ones((3, 3)))
    if ncomp > 1:
        sizes = nd.sum(head_scaled[..., 3] > 0, lab, range(1, ncomp + 1))
        main_id = 1 + int(np.argmax(sizes))
        for cid in range(1, ncomp + 1):
            if cid != main_id and sizes[cid - 1] < 8:
                head_scaled[lab == cid] = 0

    if mode == "upright":
        head_scaled = stabilize_ahoge_pinches(head_scaled, py)

    # 4) Composite scaled head over intact body
    out = body.copy()
    h_opaque = head_scaled[..., 3] > 0
    out[h_opaque] = head_scaled[h_opaque]

    # 5) Close any 1px transparent seam pinhole around neck-collar junction
    ny0, ny1 = max(1, int(py) - 6), min(H - 1, int(py) + 6)
    nx0, nx1 = max(1, int(px) - 14), min(W - 1, int(px) + 14)
    for y in range(ny0, ny1):
        for x in range(nx0, nx1):
            if out[y, x, 3] == 0:
                u = out[y - 1, x, 3] > 0
                d = out[y + 1, x, 3] > 0
                l = out[y, x - 1, 3] > 0
                r = out[y, x + 1, 3] > 0
                if (u and d) or (l and r):
                    nbrs = [out[yy_, xx_, :3] for yy_, xx_ in [(y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)] if out[yy_, xx_, 3] > 0]
                    darkest = min(nbrs, key=lambda c: 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2])
                    out[y, x, :3] = darkest
                    out[y, x, 3] = 255

    out[out[..., 3] < 128] = 0
    out[out[..., 3] >= 128, 3] = 255

    # 6) Preserve thin connected strands across 229->96 NEAREST sampling without touching VFX
    out, bridge_px = preserve_nearest_thin_lines(out)
    return out, bridge_px


def remove_source_head(body: np.ndarray, idle_rgba: np.ndarray, p: list) -> np.ndarray:
    """Erase the frame's own head (canonical silhouette + 3 px, above the collar edge) and continue
    whatever lies behind it: cloak next to cloak, sky next to sky."""
    neck = make_mask(229, 229, p)
    head = nd.binary_dilation((idle_rgba[..., 3] > 0) & neck, NEIGHBORS_8, iterations=3) & neck
    near = nd.distance_transform_edt(head, return_distances=False, return_indices=True)
    out = body[near[0], near[1]]
    labels, count = nd.label(out[..., 3] > 0, NEIGHBORS_8)
    sizes = np.bincount(labels.ravel(), minlength=count + 1)
    out[(labels > 0) & (labels != 1 + int(sizes[1:].argmax())) & (sizes[labels] < 40)] = 0
    return out


def bake_locked_frame(clip: str, idx: int, src_rgba: np.ndarray, idle_rgba: np.ndarray, head_rgba: np.ndarray):
    """Bake a frame with the locked idle/00 face + lagged hair (head_rgba): register the torso in idle
    space, reuse the idle neck mask, then move the finished frame back to its own position."""
    name = f"{clip}/{idx:02d}"
    params = PARAMS["idle"][0]
    dx, dy = LOCKED_NECK_OFFSETS[clip][idx]
    body = np.roll(src_rgba, (-dy, -dx), axis=(0, 1))
    reference, _ = bake_frame("idle", 0, idle_rgba, params)
    if clip in HEAD_OVERLAY_CLIPS:
        baked, _ = bake_frame("idle", 0, remove_source_head(body, idle_rgba, params), params, head_rgba)
    else:
        assert not body[:76, :90, 3].any(), f"{name}: cloak above the collar row, use HEAD_OVERLAY_CLIPS"
        body[:76] = head_rgba[:76]
        baked, _ = bake_frame("idle", 0, body, params)
    # Face, iris, front bangs and chin (right of the hair seam) stay pixel-locked to idle/00.
    assert np.array_equal(baked[58:74, 121:], reference[58:74, 121:]), f"{name}: face differs from idle/00"
    assert set(np.unique(baked[..., 3])) <= {0, 255}, f"{name}: semi-transparent pixels"
    placed = np.roll(baked, (dy, dx), axis=(0, 1))
    # Re-evaluate thin lines on the final nearest-neighbour sampling grid.
    placed, bridge_px = preserve_nearest_thin_lines(placed)
    img = Image.fromarray(placed, "RGBA")
    if clip not in ("fall", "carry_fall"):
        assert img.getbbox()[3] == 220, f"{name}: not grounded at y=219"
        assert downsample_binary_alpha(img, LOGICAL_FRAME).getbbox()[3] == 92, f"{name}: 96px feet row"
    neck = int(round((params[1] + dy) * 96 / 229))
    for size in (LOGICAL_FRAME, (86, 86)):
        rows = np.array(downsample_binary_alpha(img, size))[..., 3].any(axis=1)
        k = int(round(neck * size[1] / 96))
        assert rows[k - 4:k + 5].all(), f"{name}: neck gap at {size[0]}px"
    return placed, bridge_px


def encode_ctex(img: Image.Image, logical: tuple) -> bytes:
    buf = io.BytesIO()
    img.convert("RGBA").save(buf, "WEBP", lossless=True, quality=100, method=6, exact=True)
    data = buf.getvalue()
    head = b"GST2" + struct.pack("<IIIIi3I", 1, *logical, 0x0D000000, -1, 0, 0, 0)
    return head + struct.pack("<IHHII", 2, img.width, img.height, 0, 5) + struct.pack("<I", len(data)) + data


def downsample_binary_alpha(img: Image.Image, size: tuple) -> Image.Image:
    im = img.convert("RGBA").resize(size, Image.NEAREST)
    a = np.array(im)
    a[a[..., 3] < 128] = 0
    a[a[..., 3] >= 128, 3] = 255
    return Image.fromarray(a, "RGBA")


def build_noroi_tres() -> str:
    ext, anims = [], []
    for clip, (count, fps, loop) in CLIPS_META.items():
        durs = CLIP_DURATIONS.get(clip)
        assert durs is None or len(durs) == count, f"{clip}: duration length mismatch"
        rows = []
        for i in range(count):
            key = f"{clip}_{i:02d}"
            dur = durs[i] if durs is not None else 1.0
            ext.append(
                f'[ext_resource type="CompressedTexture2D" path="res://assets/characters/noroi_motion/{clip}/{i:02d}.ctex" id="{key}"]'
            )
            rows.append(f'{{"duration": {dur}, "texture": ExtResource("{key}")}}')
        anims.append(
            f'{{"frames": [{", ".join(rows)}], "loop": {str(loop).lower()}, "name": &"{clip}", "speed": {fps}}}'
        )
    return (
        f'[gd_resource type="SpriteFrames" load_steps={len(ext) + 1} format=3]\n\n'
        + "\n".join(ext)
        + "\n\n[resource]\nanimations = ["
        + ",\n".join(anims)
        + "]\n"
    )


def build_carry_arm_tres() -> str:
    ext, anims = [], []
    for clip, (count, fps, loop) in CARRY_ARM_META.items():
        rows = []
        for i in range(count):
            key = f"carry_arm_{clip}_{i:02d}"
            ext.append(
                f'[ext_resource type="CompressedTexture2D" path="res://assets/characters/noroi_carry_arm/{clip}/{i:02d}.ctex" id="{key}"]'
            )
            rows.append(f'{{"duration": 1.0, "texture": ExtResource("{key}")}}')
        anims.append(
            f'{{"frames": [{", ".join(rows)}], "loop": {str(loop).lower()}, "name": &"{clip}", "speed": {fps}}}'
        )
    return (
        f'[gd_resource type="SpriteFrames" load_steps={len(ext) + 1} format=3]\n\n'
        + "\n".join(ext)
        + "\n\n[resource]\nanimations = ["
        + ",\n".join(anims)
        + "]\n"
    )


def build_strip_image(frame_paths: list) -> Image.Image:
    imgs = [Image.open(p).convert("RGBA") for p in frame_paths]
    w, h = imgs[0].size
    strip = Image.new("RGBA", (w * len(imgs), h), (0, 0, 0, 0))
    for idx, im in enumerate(imgs):
        assert im.size == (w, h), f"Inconsistent frame size {im.size} != {(w, h)}"
        strip.paste(im, (idx * w, 0))
    return strip


def export_master_spritesheet_zip(stage: Path, zip_path: Path, meta: dict) -> None:
    zip_path.parent.mkdir(parents=True, exist_ok=True)
    sheets_dir = stage / "master_sheets"
    sheets_dir.mkdir(parents=True, exist_ok=True)
    sheet_manifest = {"noroi": {}, "carry_arm": {}, "props": {}}

    with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
        for clip, (count, fps, loop) in CLIPS_META.items():
            fpaths = [stage / clip / f"{i:02d}.png" for i in range(count)]
            strip = build_strip_image(fpaths)
            out_png = sheets_dir / f"noroi_{clip}_sheet.png"
            strip.save(out_png)
            zf.write(out_png, arcname=f"noroi/noroi_{clip}_sheet.png")
            entry = {
                "file": f"noroi/noroi_{clip}_sheet.png",
                "frames": count,
                "fps": fps,
                "loop": loop,
                "cell_size": [229, 229],
                "sheet_size": [strip.width, strip.height],
            }
            if clip in CLIP_DURATIONS:
                entry["durations"] = CLIP_DURATIONS[clip]
            sheet_manifest["noroi"][clip] = entry

        for clip, (count, fps, loop) in CARRY_ARM_META.items():
            fpaths = [stage / "carry_arm" / clip / f"{i:02d}.png" for i in range(count)]
            strip = build_strip_image(fpaths)
            out_png = sheets_dir / f"noroi_carry_arm_{clip}_sheet.png"
            strip.save(out_png)
            zf.write(out_png, arcname=f"carry_arm/noroi_carry_arm_{clip}_sheet.png")
            sheet_manifest["carry_arm"][clip] = {
                "file": f"carry_arm/noroi_carry_arm_{clip}_sheet.png",
                "frames": count,
                "fps": fps,
                "loop": loop,
                "cell_size": [229, 229],
                "sheet_size": [strip.width, strip.height],
            }

        for src_name, arc_name in (
            ("body_carried_229x153.png", "props/body_carried_229x153.png"),
            ("body_carried_96x64.png", "props/body_carried_96x64.png"),
        ):
            p = stage / src_name
            if p.is_file():
                im = Image.open(p)
                zf.write(p, arcname=arc_name)
                sheet_manifest["props"][src_name] = {
                    "file": arc_name,
                    "size": [im.width, im.height],
                }

        zf.writestr("manifest.json", json.dumps(sheet_manifest, indent=2))
    print(f"Exported master sprite sheet ZIP ({len(CLIPS_META)} Noroi + {len(CARRY_ARM_META)} carry_arm + body_carried) -> {zip_path}")


def replace_asset(path: Path, data: bytes) -> None:
    """Keep the previous asset readable until its replacement is complete."""
    with NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        pending = Path(tmp.name)
        try:
            tmp.write(data)
            tmp.close()
            pending.chmod(0o644)
            pending.replace(path)
        finally:
            pending.unlink(missing_ok=True)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "src_dir",
        type=Path,
        nargs="?",
        default=ROOT / "assets/_src/noroi_n2",
        help="Path to N2 source directory (default: assets/_src/noroi_n2)",
    )
    ap.add_argument("--stage-dir", type=Path, default=Path("/tmp/trr_noroi_prod_stage"))
    ap.add_argument("--export-zip", type=Path, default=None, help="Optional output ZIP of uniform sprite sheets for all 21 clips + carry_arm + body_carried")
    ap.add_argument("--apply", action="store_true", help="Write production assets into repository")
    args = ap.parse_args()

    src_dir = args.src_dir
    stage = args.stage_dir
    stage.mkdir(parents=True, exist_ok=True)

    meta = {"scale_7h": SCALE_7H, "clips": {}}
    total_frames = 0
    total_bridge_px = 0

    idle_rgba = np.array(Image.open(src_dir / "idle/00.png").convert("RGBA"))

    idles = [np.array(Image.open(src_dir / f"idle/{i:02d}.png").convert("RGBA")) for i in range(16)]
    hair_masks = {}
    for clip in HAIR_PHASES:
        heads = [idle_rgba] * CLIPS_META[clip][0]
        if clip in HAIR_OFFSETS:
            heads = [np.roll(np.array(Image.open(src_dir / clip / f"{i:02d}.png").convert("RGBA")), (-dy, -dx), axis=(0, 1))
                     for i, (dx, dy) in enumerate(HAIR_OFFSETS[clip])]
        hair_masks[clip] = hair_seam_mask(clip, heads, idles)

    for clip, (count, fps, loop) in CLIPS_META.items():
        locked = LOCKED_NECK_OFFSETS.get(clip, [None] * count)
        plist = PARAMS.get(clip, [None] * count)
        assert len(locked) == count, f"{clip}: expected {count} neck offsets, got {len(locked)}"
        assert len(plist) == count, f"{clip}: expected {count} params, got {len(plist)}"
        (stage / clip).mkdir(parents=True, exist_ok=True)
        meta["clips"][clip] = []
        for idx, p in enumerate(plist):
            src_png = src_dir / clip / f"{idx:02d}.png"
            a = np.array(Image.open(src_png).convert("RGBA"))
            if locked[idx] is not None:
                eye = None  # head pixels come from idle/00 + lagged idle hair
                head = lag_hair(clip, idx, idle_rgba, hair_masks[clip], idles)
                baked, bridge_px = bake_locked_frame(clip, idx, a, idle_rgba, head)
            else:
                if clip in HAIR_OFFSETS:
                    a = lag_hair(clip, idx, a, hair_masks[clip], idles)
                eye = detect_eye(clip, idx, a, make_mask(229, 229, p), p)
                baked, bridge_px = bake_frame(clip, idx, a, p)
            if clip in HAIR_PHASES:
                # The ahoge must also survive the 0.9x stress size (86 px nearest).
                top = int(np.where(baked[..., 3].any(axis=1))[0][0])
                baked, stress_px = preserve_nearest_thin_lines(baked, 86, top + 24)
                bridge_px = bridge_px + stress_px
            total_bridge_px += len(bridge_px)
            im = Image.fromarray(baked, "RGBA")
            im.save(stage / clip / f"{idx:02d}.png")
            ctex_bytes = encode_ctex(im, LOGICAL_FRAME)
            (stage / clip / f"{idx:02d}.ctex").write_bytes(ctex_bytes)
            ys, xs = np.where(baked[..., 3] > 0)
            semi = int(((baked[..., 3] > 0) & (baked[..., 3] < 255)).sum())
            meta["clips"][clip].append({
                "idx": idx,
                "eye_src": [round(eye[0], 2), round(eye[1], 2)] if eye else None,
                "bbox_229": [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())],
                "semi_alpha": semi,
                "bridge_px": len(bridge_px),
                "ctex_bytes": len(ctex_bytes),
            })
            total_frames += 1

    meta["total_bridge_px"] = total_bridge_px

    # Stage CarryArm foreground overlay (4 clips, 20 frames -> lossless WebP .ctex 96x96 logical)
    meta["carry_arm"] = {}
    arm_total = 0
    for clip, (count, _fps, _loop) in CARRY_ARM_META.items():
        (stage / "carry_arm" / clip).mkdir(parents=True, exist_ok=True)
        meta["carry_arm"][clip] = []
        for idx in range(count):
            src_png = src_dir / "carry_arm" / clip / f"{idx:02d}.png"
            arr = np.array(Image.open(src_png).convert("RGBA"))
            arr[arr[..., 3] < 128] = 0
            arr[arr[..., 3] >= 128, 3] = 255
            im = Image.fromarray(arr, "RGBA")
            im.save(stage / "carry_arm" / clip / f"{idx:02d}.png")
            ctex_bytes = encode_ctex(im, LOGICAL_FRAME)
            (stage / "carry_arm" / clip / f"{idx:02d}.ctex").write_bytes(ctex_bytes)
            ys, xs = np.where(arr[..., 3] > 0)
            meta["carry_arm"][clip].append({
                "idx": idx,
                "bbox_229": [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())] if len(xs) else None,
                "semi_alpha": int(((arr[..., 3] > 0) & (arr[..., 3] < 255)).sum()),
                "ctex_bytes": len(ctex_bytes),
            })
            arm_total += 1

    # Stage body_carried (96x64 binary alpha, 0 stray components; preserves body_echo.png untouched)
    bc229_src = src_dir / "body_carried_229x153.png"
    bc96_src = src_dir / "body_carried.png"
    if bc229_src.is_file():
        im_bc229 = Image.open(bc229_src).convert("RGBA")
        im_bc229.save(stage / "body_carried_229x153.png")
        im_bc96 = downsample_binary_alpha(im_bc229, (96, 64))
    else:
        im_bc96 = downsample_binary_alpha(Image.open(bc96_src).convert("RGBA"), (96, 64))
    bc_arr = np.array(im_bc96)
    assert int(((bc_arr[..., 3] > 0) & (bc_arr[..., 3] < 255)).sum()) == 0, "body_carried.png has semi-alpha"
    _, bc_comp = nd.label(bc_arr[..., 3] == 255, NEIGHBORS_8)
    assert bc_comp == 1, f"body_carried.png has {bc_comp} components (expected 1)"
    im_bc96.save(stage / "body_carried_96x64.png")

    # Derive body_echo identically from baked death/04 shifted up 108 px into 229x153
    d4 = np.array(Image.open(stage / "death/04.png").convert("RGBA"))
    be229 = np.zeros((153, 229, 4), dtype=np.uint8)
    be229[50:121, :] = d4[158:229, :]
    im_be229 = Image.fromarray(be229, "RGBA")
    im_be229.save(stage / "body_echo_229x153.png")
    (stage / "body_echo.ctex").write_bytes(encode_ctex(im_be229, (96, 64)))
    im_be96 = downsample_binary_alpha(im_be229, (96, 64))
    im_be96.save(stage / "body_echo_96x64.png")

    # Crisp 96x96 idle/00.png for room_polish.gd GLASS_BODY
    im_i0_96 = downsample_binary_alpha(Image.open(stage / "idle/00.png"), (96, 96))
    im_i0_96.save(stage / "idle_00_96x96.png")

    (stage / "bake_meta.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"Staged {total_frames} Noroi frames ({len(CLIPS_META)} clips) + {arm_total} carry_arm frames ({len(CARRY_ARM_META)} clips) + body_carried + body_echo into {stage}")

    if args.export_zip is not None:
        export_master_spritesheet_zip(stage, args.export_zip, meta)

    if args.apply:
        motion_dir = ROOT / "assets/characters/noroi_motion"
        # Clean legacy unused .png and .png.import in noroi_motion (preserving idle/00.png + idle/00.png.import for room_polish.gd)
        removed = 0
        for clip in CLIPS_META:
            clip_dir = motion_dir / clip
            if not clip_dir.is_dir():
                continue
            for p in clip_dir.glob("*.png*"):
                if not p.name.endswith((".png", ".png.import")):
                    continue
                if clip == "idle" and p.name in ("00.png", "00.png.import"):
                    continue
                p.unlink()
                removed += 1
        # Copy every staged Noroi .ctex frame (21 clips / 115 frames)
        for clip, (count, _, _) in CLIPS_META.items():
            (motion_dir / clip).mkdir(parents=True, exist_ok=True)
            for idx in range(count):
                frame = Path(clip) / f"{idx:02d}.ctex"
                replace_asset(motion_dir / frame, (stage / frame).read_bytes())
        # Update idle/00.png (96x96 for room_polish.gd)
        im_i0_96.save(motion_dir / "idle/00.png")
        # Update assets/characters/noroi.tres
        replace_asset(ROOT / "assets/characters/noroi.tres", build_noroi_tres().encode("utf-8"))
        # Copy every staged CarryArm .ctex frame (4 clips / 20 frames) + noroi_carry_arm.tres
        arm_dir = ROOT / "assets/characters/noroi_carry_arm"
        for clip, (count, _, _) in CARRY_ARM_META.items():
            (arm_dir / clip).mkdir(parents=True, exist_ok=True)
            for idx in range(count):
                frame = Path("carry_arm") / clip / f"{idx:02d}.ctex"
                replace_asset(arm_dir / clip / f"{idx:02d}.ctex", (stage / frame).read_bytes())
        replace_asset(ROOT / "assets/characters/noroi_carry_arm.tres", build_carry_arm_tres().encode("utf-8"))
        # Write assets/props/body_carried.png (96x64 for corpse.gd carried pose) without modifying body_echo.png
        im_bc96.save(ROOT / "assets/props/body_carried.png")
        print(
            f"Applied to repo: {total_frames} Noroi .ctex ({len(CLIPS_META)} clips) + noroi.tres + "
            f"{arm_total} carry_arm .ctex ({len(CARRY_ARM_META)} clips) + noroi_carry_arm.tres + "
            f"idle/00.png (96x96) + body_carried.png (96x64); removed {removed} legacy files."
        )


if __name__ == "__main__":
    main()
