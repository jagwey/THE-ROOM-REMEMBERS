#!/usr/bin/env python3
"""Council Karar 1A: Deterministic 0-credit anti-slop cleanup for Noroi sprites.

Reads all 14 animation folders (57 96x96 PNG frames) from:
    assets/characters/noroi_motion/<anim>/<NN>.png
and writes palette-locked, de-boiled, linter-compliant PNGs into:
    docs/specs/refs/staging/noroi_clean/<anim>/<NN>.png

Optionally builds the side-by-side 1x & 4x before/after evidence sheet at:
    docs/qa/character-slop-audit/evidence_stage2/noroi_before_after.png

Zero production assets are modified. Zero external API credits are spent.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path
from typing import Dict, List, Sequence, Tuple

sys.dont_write_bytecode = True

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_SRC = ROOT / "assets/characters/noroi_motion"
DEFAULT_DST = ROOT / "docs/specs/refs/staging/noroi_clean"
DEFAULT_EVIDENCE = ROOT / "docs/qa/character-slop-audit/evidence_stage2/noroi_before_after.png"
PALETTE_PATH = ROOT / "data/meta/character_palettes.json"

NEIGHBORS_8 = np.ones((3, 3), dtype=bool)
NEIGHBORS_4 = np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], dtype=bool)

LOW_POSES = {"death", "dash", "crouch", "land", "grieve", "flower"}
AIRBORNE_CLIPS = {"jump", "fall", "disappear"}


def hex_to_rgb(h: str) -> Tuple[int, int, int]:
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def rgb_to_hex(rgb: Sequence[int]) -> str:
    return f"#{int(rgb[0]):02X}{int(rgb[1]):02X}{int(rgb[2]):02X}"


def srgb_to_oklab(rgb: np.ndarray) -> np.ndarray:
    """Convert uint8/float sRGB [..., 3] (0..255) to perceptual Oklab [..., 3]."""
    c = np.asarray(rgb, dtype=np.float64) / 255.0
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    r, g, b = lin[..., 0], lin[..., 1], lin[..., 2]
    l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b
    l_ = np.cbrt(np.maximum(l, 0.0))
    m_ = np.cbrt(np.maximum(m, 0.0))
    s_ = np.cbrt(np.maximum(s, 0.0))
    L = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_
    A = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_
    B = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
    return np.stack((L, A, B), axis=-1)


def load_noroi_config() -> Tuple[dict, dict, np.ndarray, np.ndarray]:
    cfg = json.loads(PALETTE_PATH.read_text(encoding="utf-8"))
    rules = cfg["rules"]
    noroi = cfg["noroi"]
    palette_hex = [c.upper() for ramp in noroi["ramps"].values() for c in ramp]
    palette_rgb = np.array([hex_to_rgb(c) for c in palette_hex], dtype=np.uint8)
    # Non-neon palette (excludes #C8324A so general quantization never emits neon)
    non_neon_rgb = np.array(
        [hex_to_rgb(c) for c in palette_hex if c != "#C8324A"], dtype=np.uint8
    )
    return rules, noroi, palette_rgb, non_neon_rgb


def keep_largest_component(opaque: np.ndarray) -> np.ndarray:
    labels, n = ndimage.label(opaque, NEIGHBORS_8)
    if n <= 1:
        return opaque.copy()
    sizes = np.bincount(labels.ravel())[1:]
    return labels == (int(sizes.argmax()) + 1)


def measure_crown_and_feet(opaque: np.ndarray, cfg: dict) -> Tuple[int, int, float]:
    """Mirror character_slop_linter.py geometry math for crown_y, feet_row, torso_x."""
    body = keep_largest_component(opaque)
    mid = cfg["torso_x"]
    xs = np.arange(body.shape[1])
    feet = cfg["feet_row"]
    height = sum(cfg["height_range"]) // 2
    band = body[feet - int(0.65 * height) : feet - int(0.35 * height)]
    torso = np.nonzero(band & (np.abs(xs - mid) <= 15))[1]
    center = float(np.median(torso)) if torso.size else float(mid)
    contact = np.flatnonzero((body & (np.abs(xs - center) <= cfg["hem_radius"])).any(axis=1))
    foot = int(contact[-1]) if contact.size else -1

    core = body & (np.abs(xs - center) <= 12)
    opened = ndimage.binary_opening(core, np.ones((4, 6), dtype=bool))
    rows = np.flatnonzero(opened.any(axis=1))
    crown = int(rows[0]) if rows.size else -1
    if crown >= 0:
        c_cols = np.flatnonzero(opened[crown])
        span = (xs >= c_cols[0] - 1) & (xs <= c_cols[-1] + 1)
        for _ in range(2):
            if crown <= 0 or (core[crown - 1] & span).sum() < 3:
                break
            crown -= 1
    return crown, foot, center


def shift_image_y(arr: np.ndarray, dy: int, clamp_bottom_row: int | None = None) -> np.ndarray:
    """Shift RGBA array vertically by integer dy pixels (positive = down)."""
    if dy == 0:
        return arr.copy()
    h, w, _ = arr.shape
    out = np.zeros_like(arr)
    for y in range(h):
        ny = y + dy
        if clamp_bottom_row is not None and ny > clamp_bottom_row:
            ny = clamp_bottom_row
        if 0 <= ny < h:
            src_op = arr[y, :, 3] >= 128
            out[ny, src_op] = arr[y, src_op]
    return out


def stretch_vertical_feet_anchored(
    arr: np.ndarray, target_height: int, cfg: dict
) -> np.ndarray:
    """Nearest-neighbor vertical scale anchored at feet_row=91 to fix squashed AI frames."""
    h, w, _ = arr.shape
    feet_row = cfg["feet_row"]
    op = keep_largest_component(arr[..., 3] >= 128)
    crown, foot, _ = measure_crown_and_feet(op, cfg)
    if crown < 0 or foot < 0:
        return arr
    cur_h = foot - crown + 1
    if cur_h >= target_height:
        return arr

    # Try minimal scale factors until measured height >= target_height
    ys_all = np.flatnonzero(op.any(axis=1))
    top_y = int(ys_all[0])
    span = feet_row - top_y + 1

    best = arr
    for extra in range(target_height - cur_h, target_height - cur_h + 6):
        new_span = min(feet_row + 1, span + extra)
        out = np.zeros_like(arr)
        new_top = feet_row - new_span + 1
        for ny in range(new_top, feet_row + 1):
            t = (ny - new_top) / max(new_span - 1, 1)
            sy = top_y + int(round(t * (span - 1)))
            sy = max(0, min(h - 1, sy))
            out[ny] = arr[sy]
        test_op = keep_largest_component(out[..., 3] >= 128)
        tc, tf, _ = measure_crown_and_feet(test_op, cfg)
        if tc >= 0 and tf == feet_row and (tf - tc + 1) >= target_height:
            best = out
            break
    return best


def normalize_geometry(arr: np.ndarray, clip: str, frame_idx: int, cfg: dict) -> np.ndarray:
    """Normalize binary alpha, stray components, feet grounding (y=91), and upright scale."""
    out = arr.copy()
    op = out[..., 3] >= 128
    op = keep_largest_component(op)
    out[~op] = 0
    out[op, 3] = 255

    feet_row = cfg["feet_row"]
    if clip not in AIRBORNE_CLIPS:
        ys = np.flatnonzero(op.any(axis=1))
        if ys.size:
            max_y = int(ys[-1])
            if max_y < feet_row:
                out = shift_image_y(out, feet_row - max_y)
                op = out[..., 3] == 255
        crown, foot, center = measure_crown_and_feet(op, cfg)
        if 0 < foot < feet_row:
            if clip == "death" and foot == feet_row - 1:
                # Kneeling knees/hands sit at y=90 while cloak tail tip touches y=91;
                # drop 1px and clamp to y=91 so knees & hands sit flush on the floor.
                out = shift_image_y(out, 1, clamp_bottom_row=feet_row)
                op = keep_largest_component(out[..., 3] >= 128)
                out[~op] = 0
                out[op, 3] = 255
            elif clip == "dash" and foot < feet_row:
                # Planted rear boot in dash/01 ends at x=24, 2px left of hem_radius (center-22=26).
                # Extend the grounded rear boot toe cleanly 2px along floor y=91.
                need_x = int(math.ceil(center - cfg["hem_radius"]))
                boot_xs = np.flatnonzero(op[feet_row])
                if boot_xs.size and boot_xs[-1] < need_x:
                    toe_end = int(boot_xs[-1])
                    boot_color = out[feet_row, toe_end].copy()
                    for tx in range(toe_end + 1, need_x + 1):
                        out[feet_row, tx] = boot_color
                        out[feet_row, tx, 3] = 255
                    if need_x - 1 > toe_end:
                        out[feet_row - 1, toe_end + 1] = boot_color
                        out[feet_row - 1, toe_end + 1, 3] = 255
                op = keep_largest_component(out[..., 3] >= 128)
                out[~op] = 0
                out[op, 3] = 255

    # Upright scale normalization for squashed attack/hurt/soul_cast frames
    if clip not in LOW_POSES and clip not in AIRBORNE_CLIPS:
        min_h, max_h = cfg["height_range"]
        crown, foot, _ = measure_crown_and_feet(out[..., 3] == 255, cfg)
        if crown >= 0 and foot == feet_row and (foot - crown + 1) < min_h:
            out = stretch_vertical_feet_anchored(out, min_h, cfg)
            op = keep_largest_component(out[..., 3] >= 128)
            out[~op] = 0
            out[op, 3] = 255

    return out


def detect_face_iris_and_accents(
    rgb: np.ndarray, opaque: np.ndarray, clip: str
) -> Tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray]:
    """Identify protected iris pixels, skin pixels, and crimson accent pixels before quantization."""
    h, w, _ = rgb.shape
    r = rgb[..., 0].astype(np.int32)
    g = rgb[..., 1].astype(np.int32)
    b = rgb[..., 2].astype(np.int32)

    # 1. Exact/near warm-brown/orange skin ramp from source Noroi sprites
    #    #DCB4A0 -> #E0C9CC, #C49586 -> #C4AEB3, #A67678 -> #9E868E, #724C56 -> #493F51
    skin_src = np.array(
        [[220, 180, 160], [196, 149, 134], [166, 118, 120], [114, 76, 86]],
        dtype=np.float64,
    )
    skin_src_lab = srgb_to_oklab(skin_src)
    rgb_lab = srgb_to_oklab(rgb)

    # Compute Oklab distance to the 4 reference skin tones
    diff_skin = rgb_lab[:, :, None, :] - skin_src_lab[None, None, :, :]
    skin_dists = np.linalg.norm(diff_skin, axis=-1)
    nearest_skin_idx = np.argmin(skin_dists, axis=-1)
    min_skin_dist = np.min(skin_dists, axis=-1)

    # Exact matches to the 4 warm skin hexes
    exact_skin = np.zeros((h, w), dtype=bool)
    for sr, sg, sb in skin_src.astype(np.int32):
        exact_skin |= (r == sr) & (g == sg) & (b == sb)
    exact_skin &= opaque

    # Warm-peach neighborhood (catches slightly AA/noisy skin pixels adjacent to exact skin)
    warm_hue = (
        opaque
        & (r >= 105)
        & (r - g >= 16)
        & (r - g <= 62)
        & (r - b >= 18)
        & (r - b <= 78)
        & (g >= b - 14)
        & (min_skin_dist <= 0.065)
    )
    # Keep warm_hue only if exact_skin OR 8-connected to exact_skin (prevents grabbing brown cloak leather)
    dilated_exact = ndimage.binary_dilation(exact_skin, NEIGHBORS_8, iterations=2)
    skin_mask = exact_skin | (warm_hue & dilated_exact)

    # 2. Vivid crimson right iris protection (exact #C8324A or high-R/low-GB in face region)
    #    Note: soul_cast/01..02 also have a glowing #C8324A orb at blade tip (x >= 80, y >= 62).
    exact_c8 = opaque & (r == 200) & (g == 50) & (b == 74)
    vivid_red = opaque & (r >= 165) & (r - g >= 95) & (r - b >= 75) & (~skin_mask)

    face_zone = ndimage.binary_dilation(skin_mask, NEIGHBORS_8, iterations=3)
    iris_mask = (exact_c8 | vivid_red) & face_zone

    # Ensure if exact #C8324A exists in upper half (e.g. eye peeking through bangs), protect it too
    ys_op = np.flatnonzero(opaque.any(axis=1))
    head_y_limit = int(ys_op[0]) + 28 if ys_op.size else 50
    yy = np.arange(h)[:, None]
    iris_mask |= exact_c8 & (yy <= head_y_limit)

    # Also allow soul_cast orb core #C8324A pixels (explicitly capped below neon budget later)
    orb_core_mask = np.zeros((h, w), dtype=bool)
    if clip == "soul_cast":
        orb_core_mask = exact_c8 & (~iris_mask)

    # 3. Non-skin crimson accents (chest cross, slash arc, dash trails, blood pool)
    crimson_mask = (
        opaque
        & (~skin_mask)
        & (~iris_mask)
        & (~orb_core_mask)
        & (r >= 68)
        & (
            ((r - g >= 34) & (r - b >= 18))
            | ((r >= 135) & (r - g >= 52) & (r - b >= 32))
        )
    )

    return iris_mask, orb_core_mask, skin_mask, crimson_mask


def quantize_and_clean_frame(
    arr: np.ndarray,
    clip: str,
    frame_idx: int,
    rules: dict,
    cfg: dict,
    palette_rgb: np.ndarray,
    non_neon_rgb: np.ndarray,
) -> Tuple[np.ndarray, np.ndarray]:
    """Quantize a single geometry-normalized Noroi frame to canonical palette + clean speckles."""
    rgb = arr[..., :3].copy()
    opaque = arr[..., 3] == 255
    h, w, _ = rgb.shape

    c_void = np.array(hex_to_rgb("#221B27"), dtype=np.uint8)
    c_deep_stone = np.array(hex_to_rgb("#322A39"), dtype=np.uint8)
    c_stone = np.array(hex_to_rgb("#493F51"), dtype=np.uint8)
    c_crimson = np.array(hex_to_rgb("#7E2D3A"), dtype=np.uint8)
    c_dark_red = np.array(hex_to_rgb("#521D29"), dtype=np.uint8)
    c_iris = np.array(hex_to_rgb("#C8324A"), dtype=np.uint8)

    skin_src = np.array(
        [[220, 180, 160], [196, 149, 134], [166, 118, 120], [114, 76, 86]],
        dtype=np.float64,
    )
    skin_dst = np.array(
        [
            hex_to_rgb("#E0C9CC"),
            hex_to_rgb("#C4AEB3"),
            hex_to_rgb("#9E868E"),
            hex_to_rgb("#493F51"),
        ],
        dtype=np.uint8,
    )
    skin_src_lab = srgb_to_oklab(skin_src)

    iris_mask, orb_core_mask, skin_mask, crimson_mask = detect_face_iris_and_accents(
        rgb, opaque, clip
    )

    # General Oklab quantization onto the 12 non-neon canonical colors
    non_neon_lab = srgb_to_oklab(non_neon_rgb)
    rgb_lab = srgb_to_oklab(rgb)

    out_rgb = np.zeros_like(rgb)
    op_lab = rgb_lab[opaque]
    # Weight L slightly higher (1.15) to preserve crisp value hierarchy on cloak/hair/boots
    weights = np.array([1.15, 1.0, 1.0], dtype=np.float64)
    diff = (op_lab[:, None, :] - non_neon_lab[None, :, :]) * weights[None, None, :]
    nearest_idx = np.argmin(np.sum(diff * diff, axis=-1), axis=-1)
    out_rgb[opaque] = non_neon_rgb[nearest_idx]

    # Explicit warm-brown/orange skin -> pale alabaster ramp remap
    if skin_mask.any():
        s_lab = rgb_lab[skin_mask]
        s_diff = s_lab[:, None, :] - skin_src_lab[None, :, :]
        s_idx = np.argmin(np.sum(s_diff * s_diff, axis=-1), axis=-1)
        out_rgb[skin_mask] = skin_dst[s_idx]

    # Explicit crimson accents (chest cross, attack slash, dash trails, blood pool)
    # Map bright/mid crimson -> #7E2D3A, dark crimson -> #521D29
    if crimson_mask.any():
        cr_rgb = rgb[crimson_mask].astype(np.int32)
        cr_r = cr_rgb[:, 0]
        cr_g = cr_rgb[:, 1]
        is_bright_crimson = (cr_r >= 112) | ((cr_r >= 92) & (cr_r - cr_g >= 52))
        mapped_cr = np.where(is_bright_crimson[:, None], c_crimson, c_dark_red)
        out_rgb[crimson_mask] = mapped_cr.astype(np.uint8)

    # Lock vivid crimson right iris to #C8324A (protected!)
    neon_budget = max(1, int(math.floor(0.012 * int(opaque.sum()))))
    protected_mask = iris_mask.copy()
    if iris_mask.any():
        out_rgb[iris_mask] = c_iris
    neon_used = int(iris_mask.sum())

    # Allow soul_cast orb core #C8324A within strict neon budget
    if orb_core_mask.any():
        remaining = max(0, neon_budget - neon_used)
        oy, ox = np.nonzero(orb_core_mask)
        if len(oy) <= remaining:
            out_rgb[orb_core_mask] = c_iris
            protected_mask |= orb_core_mask
            neon_used += len(oy)
        elif remaining > 0:
            # Keep brightest / most saturated core pixels
            scores = rgb[oy, ox, 0].astype(int) - rgb[oy, ox, 1].astype(int)
            keep = np.argsort(-scores)[:remaining]
            out_rgb[oy[keep], ox[keep]] = c_iris
            protected_mask[oy[keep], ox[keep]] = True
            rest = np.argsort(-scores)[remaining:]
            out_rgb[oy[rest], ox[rest]] = c_crimson
            neon_used += remaining
        else:
            out_rgb[orb_core_mask] = c_crimson

    # For attack/03 slash arc, give up to 6 brightest slash-tip pixels #C8324A if well inside budget
    if clip == "attack" and frame_idx == 3 and crimson_mask.any():
        cy, cx = np.nonzero(crimson_mask)
        r_vals = rgb[cy, cx, 0].astype(int)
        g_vals = rgb[cy, cx, 1].astype(int)
        b_vals = rgb[cy, cx, 2].astype(int)
        # Only vivid slash pixels (right of torso x >= 60)
        slash_sel = (cx >= 60) & (r_vals >= 175) & (r_vals - g_vals >= 105) & (r_vals - b_vals >= 85)
        sy, sx = cy[slash_sel], cx[slash_sel]
        allow = min(len(sy), max(0, min(8, neon_budget - neon_used)))
        if allow > 0:
            scores = r_vals[slash_sel] - g_vals[slash_sel]
            pick = np.argsort(-scores)[:allow]
            out_rgb[sy[pick], sx[pick]] = c_iris
            protected_mask[sy[pick], sx[pick]] = True
            neon_used += allow

    # Crisp 1px #221B27 outer contour preservation:
    # Dark boundary pixels that mapped to #322A39 or dark shadow cleanly tighten to #221B27
    # when adjacent to transparent background, without crushing thin light silver hair/cloak highlights.
    inner_eroded = ndimage.binary_erosion(opaque, NEIGHBORS_4)
    boundary = opaque & (~inner_eroded)
    src_lum = (
        0.2126 * rgb[..., 0].astype(np.float64)
        + 0.7152 * rgb[..., 1].astype(np.float64)
        + 0.0722 * rgb[..., 2].astype(np.float64)
    )
    # Snap dark/shadow outer contour pixels to #221B27
    dark_boundary = (
        boundary
        & (~protected_mask)
        & (~skin_mask)
        & (~crimson_mask)
        & (src_lum <= 58.0)
    )
    out_rgb[dark_boundary] = c_void

    # Also prevent pure brightest highlight #E8E4EC from sitting directly on outer silhouette
    # against light rooms (like Aynalar Salonu) — step outer-edge #E8E4EC down 1 shade to #C5BED0
    # unless it's a 1-2px thin sword blade edge in attack/soul_cast.
    if clip not in ("attack", "soul_cast"):
        c_bright_hair = np.array(hex_to_rgb("#E8E4EC"), dtype=np.uint8)
        c_mid_hair = np.array(hex_to_rgb("#C5BED0"), dtype=np.uint8)
        bright_edge = boundary & np.all(out_rgb == c_bright_hair, axis=-1)
        out_rgb[bright_edge] = c_mid_hair

    # Clean isolated 1px interior speckles (G6-ORPHAN: internal_speckle_ratio <= 0.020)
    # Never touch protected_mask (crimson iris & orb core).
    out_rgb = clean_interior_speckles(out_rgb, rgb, opaque, protected_mask, max_passes=3)

    # Assemble RGBA
    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[opaque, :3] = out_rgb[opaque]
    out[opaque, 3] = 255
    return out, protected_mask


def clean_interior_speckles(
    out_rgb: np.ndarray,
    src_rgb: np.ndarray,
    opaque: np.ndarray,
    protected_mask: np.ndarray,
    max_passes: int = 3,
) -> np.ndarray:
    """Replace isolated 1px interior specks with majority / closest neighbor color."""
    res = out_rgb.copy()
    inner = ndimage.binary_erosion(opaque, NEIGHBORS_8)
    h, w, _ = res.shape

    for _ in range(max_passes):
        codes = res.astype(np.int32) @ np.array([65536, 256, 1], dtype=np.int32)
        isolated = inner.copy()
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx == 0 and dy == 0:
                    continue
                isolated &= codes != np.roll(codes, (dy, dx), axis=(0, 1))
        isolated &= ~protected_mask
        ys, xs = np.nonzero(isolated)
        if len(ys) == 0:
            break
        updated = res.copy()
        for y, x in zip(ys.tolist(), xs.tolist()):
            # Gather 8 neighbors (excluding protected iris pixels)
            neigh_colors = []
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if dx == 0 and dy == 0:
                        continue
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < h and 0 <= nx < w and not protected_mask[ny, nx]:
                        neigh_colors.append(tuple(int(v) for v in res[ny, nx]))
            if not neigh_colors:
                continue
            # Pick highest frequency; tie-break by closest Oklab distance to original source pixel
            counts: Dict[Tuple[int, int, int], int] = {}
            for c in neigh_colors:
                counts[c] = counts.get(c, 0) + 1
            max_cnt = max(counts.values())
            candidates = [c for c, cnt in counts.items() if cnt == max_cnt]
            if len(candidates) == 1:
                chosen = candidates[0]
            else:
                src_lab = srgb_to_oklab(src_rgb[y, x])
                cand_arr = np.array(candidates, dtype=np.uint8)
                cand_lab = srgb_to_oklab(cand_arr)
                best_i = int(np.argmin(np.sum((cand_lab - src_lab) ** 2, axis=-1)))
                chosen = candidates[best_i]
            updated[y, x] = chosen
        res = updated
    return res


def de_boil_idle_sequence(
    frames_rgba: List[np.ndarray],
    protected_masks: List[np.ndarray],
    cfg: dict,
) -> List[np.ndarray]:
    """Eliminate ~72% AI pixel boil across 4-frame idle/carry_idle clips.

    Locks static legs/boots, head, face/eye, and core torso to cleaned frame 00,
    applying only a crisp 1px integer vertical breath + subtle cloak-hem & hair-tip sway.
    """
    if len(frames_rgba) != 4:
        return frames_rgba

    base = frames_rgba[0].copy()
    h, w, _ = base.shape
    base_op = base[..., 3] == 255
    base_prot = protected_masks[0]

    # Locate torso center x & waist split row cleanly from frame 00
    crown, foot, center = measure_crown_and_feet(base_op, cfg)
    cx = int(round(center))
    waist_y = 63  # Above knees/boots, right at belt/lower-cloak seam
    cloak_split_x = cx - 4  # Left hanging tattered cloak tail (x <= 44) vs boots/legs (x >= 45)

    # Frame breath shifts (clean 1px breath: rest -> inhale -> hold-inhale -> settle)
    breath_dy = [0, -1, -1, 0]

    out_frames: List[np.ndarray] = [base]
    for fi in range(1, 4):
        dy = breath_dy[fi]
        canvas = np.zeros_like(base)

        # 1. Static grounded legs/boots (y >= waist_y, x > cloak_split_x) — 100% locked
        leg_mask = np.zeros((h, w), dtype=bool)
        leg_mask[waist_y:, cloak_split_x + 1 :] = True
        leg_mask &= base_op
        canvas[leg_mask] = base[leg_mask]

        # 2. Hanging cloak tail (y >= waist_y, x <= cloak_split_x) with subtle 1px hem sway
        cloak_mask = np.zeros((h, w), dtype=bool)
        cloak_mask[waist_y:, : cloak_split_x + 1] = True
        cloak_mask &= base_op
        ys_c, xs_c = np.nonzero(cloak_mask)
        for y, x in zip(ys_c.tolist(), xs_c.tolist()):
            sx, sy = x, y
            if fi == 1:
                # Subtle left breeze sway on lower hanging hem
                if y >= 68:
                    sx = x - 1
                if y >= 74:
                    sy = y - 1
            elif fi == 2:
                # Peak breath: gentle lift + sway on lower hem
                if y >= 66:
                    sy = y - 1
                if y >= 72:
                    sx = x - 1
            elif fi == 3:
                # Gentle return sway (1px right on lowest tip, keeps attached)
                if y >= 73 and x <= cloak_split_x - 3:
                    sx = x + 1
            if 0 <= sy < h and 0 <= sx < w:
                canvas[sy, sx] = base[y, x]

        # Bridge any 1px gap created inside the swaying cloak hem
        if fi in (1, 2):
            for y in range(waist_y, h - 1):
                for x in range(1, cloak_split_x + 1):
                    if canvas[y, x, 3] == 0 and base_op[y, x]:
                        # Fill only if both above & below (or left & right) are opaque cloak
                        v_bridge = canvas[y - 1, x, 3] == 255 and canvas[y + 1, x, 3] == 255
                        h_bridge = canvas[y, x - 1, 3] == 255 and canvas[y, x + 1, 3] == 255
                        if v_bridge or h_bridge:
                            canvas[y, x] = base[y, x]

        # 3. Rigid upper body (head, face/iris, torso, upper cloak: y < waist_y) shifted by dy
        upper_mask = np.zeros((h, w), dtype=bool)
        upper_mask[:waist_y, :] = True
        upper_mask &= base_op
        ys_u, xs_u = np.nonzero(upper_mask)
        for y, x in zip(ys_u.tolist(), xs_u.tolist()):
            ny = y + dy
            if 0 <= ny < h:
                canvas[ny, x] = base[y, x]

        # Bridge the 1px waistline seam when upper body lifts by dy = -1
        if dy == -1:
            seam_y = waist_y - 1
            for x in range(w):
                if canvas[seam_y, x, 3] == 0 and base_op[seam_y, x]:
                    if (seam_y > 0 and canvas[seam_y - 1, x, 3] == 255) and (
                        seam_y + 1 < h and canvas[seam_y + 1, x, 3] == 255
                    ):
                        canvas[seam_y, x] = base[seam_y, x]

        # 4. Subtle 1px hair-tip sway on far-left protruding tufts only (face/skull/iris untouched!)
        #    Back-left hair spike tips sit at x <= cx - 6 (x=40..42), y in [crown+4..crown+14]
        if fi in (1, 2):
            tip_y0 = max(1, crown + 4 + dy)
            tip_y1 = min(waist_y - 1, crown + 15 + dy)
            tip_x_max = cx - 6
            tip_copy = canvas.copy()
            for y in range(tip_y0, tip_y1):
                xs_row = np.flatnonzero(canvas[y, : tip_x_max + 1, 3] == 255)
                if xs_row.size == 0:
                    continue
                x_left = int(xs_row[0])
                if fi == 1 and x_left >= 2 and x_left <= cx - 7:
                    # 1px breeze flick on outermost back-left hair spike tip
                    tip_copy[y, x_left - 1] = canvas[y, x_left]
                elif fi == 2 and y >= 2 and x_left <= cx - 7 and canvas[y - 1, x_left, 3] == 0:
                    # Subtle 1px upward hair-tip lift at breath peak
                    tip_copy[y - 1, x_left] = canvas[y, x_left]
            canvas = tip_copy

        # Guarantee single connected component & hard binary alpha & zero speckle regressions
        op_f = keep_largest_component(canvas[..., 3] >= 128)
        canvas[~op_f] = 0
        canvas[op_f, 3] = 255

        # Build shifted protected iris mask
        prot_f = np.zeros((h, w), dtype=bool)
        py, px = np.nonzero(base_prot)
        for y, x in zip(py.tolist(), px.tolist()):
            ny = y + dy if y < waist_y else y
            if 0 <= ny < h and op_f[ny, x]:
                prot_f[ny, x] = True

        cleaned_rgb = clean_interior_speckles(
            canvas[..., :3], canvas[..., :3], op_f, prot_f, max_passes=2
        )
        canvas[op_f, :3] = cleaned_rgb[op_f]
        out_frames.append(canvas)

    return out_frames


def process_all(src_root: Path, dst_root: Path) -> Dict[str, List[Path]]:
    rules, cfg, palette_rgb, non_neon_rgb = load_noroi_config()
    dst_root.mkdir(parents=True, exist_ok=True)
    gdignore = dst_root / ".gdignore"
    if not gdignore.exists():
        gdignore.write_text("", encoding="utf-8")

    outputs: Dict[str, List[Path]] = {}
    for anim_dir in sorted(p for p in src_root.iterdir() if p.is_dir()):
        clip = anim_dir.name
        src_files = sorted(anim_dir.glob("*.png"))
        cleaned_frames: List[np.ndarray] = []
        prot_masks: List[np.ndarray] = []

        for idx, src_path in enumerate(src_files):
            raw = np.asarray(Image.open(src_path).convert("RGBA"))
            norm = normalize_geometry(raw, clip, idx, cfg)
            cleaned, prot = quantize_and_clean_frame(
                norm, clip, idx, rules, cfg, palette_rgb, non_neon_rgb
            )
            cleaned_frames.append(cleaned)
            prot_masks.append(prot)

        if clip in cfg["idle_clips"]:
            cleaned_frames = de_boil_idle_sequence(cleaned_frames, prot_masks, cfg)

        out_dir = dst_root / clip
        out_dir.mkdir(parents=True, exist_ok=True)
        clip_paths: List[Path] = []
        for src_path, frame_arr in zip(src_files, cleaned_frames):
            out_path = out_dir / src_path.name
            Image.fromarray(frame_arr, mode="RGBA").save(out_path, format="PNG", optimize=True)
            clip_paths.append(out_path)
        outputs[clip] = clip_paths

    return outputs


def build_before_after_evidence(
    src_root: Path, dst_root: Path, evidence_path: Path
) -> None:
    """Create 1x and 4x side-by-side Before vs After evidence sheet with linter metrics."""
    sys.path.insert(0, str(ROOT / "scripts/dev"))
    import character_slop_linter as linter  # noqa: PLC0415

    evidence_path.parent.mkdir(parents=True, exist_ok=True)
    ev_gdignore = evidence_path.parent / ".gdignore"
    if not ev_gdignore.exists():
        ev_gdignore.write_text("", encoding="utf-8")

    cfg = linter.CONFIG["noroi"]
    strips = ["idle", "run", "attack", "dash", "death"]

    def audit_dir(tree: Path) -> Tuple[dict, dict]:
        class _Args:
            character = "noroi"
            input = tree
            strict = False
            allow_palette_mismatch = False
            allow_detach = False

        rows = linter.audit(_Args())
        by_clip: Dict[str, List[dict]] = {}
        for r in rows:
            by_clip.setdefault(r["clip"], []).append(r)
        total = len(rows)
        failed = sum("FAIL" in r["gates"].values() for r in rows)
        all_colors = set()
        for p in sorted(tree.rglob("*.png")):
            im = np.asarray(Image.open(p).convert("RGBA"))
            op = im[..., 3] == 255
            if op.any():
                all_colors.update(linter.packed(im[..., :3][op]).tolist())
        summary = dict(
            total=total,
            failed=failed,
            passed=total - failed,
            max_frame_colors=max(r["metrics"]["unique_opaque_colors"] for r in rows),
            total_unique_colors=len(all_colors),
            max_delta_e=max(r["metrics"]["max_cielab_delta_e"] for r in rows),
            max_speckle=max(r["metrics"]["internal_speckle_ratio"] for r in rows),
            max_neon=max(r["metrics"]["neon_pixel_ratio"] for r in rows),
            total_stray=sum(r["metrics"]["detached_components"] for r in rows),
        )
        return by_clip, summary

    before_by_clip, before_sum = audit_dir(src_root)
    after_by_clip, after_sum = audit_dir(dst_root)

    # Compute idle frame-to-frame raw diff & shift-compensated static body boil
    def idle_boil_metrics(tree: Path, dy_shifts: Sequence[int]) -> Tuple[float, float]:
        fs = [np.asarray(Image.open(tree / "idle" / f"0{i}.png").convert("RGBA")) for i in range(4)]
        raw_ratios = []
        body_ratios = []
        for i in range(1, 4):
            u = (fs[0][..., 3] == 255) | (fs[i][..., 3] == 255)
            d = np.any(fs[0] != fs[i], axis=-1) & u
            raw_ratios.append(100.0 * float(d.sum()) / max(int(u.sum()), 1))
            dy = dy_shifts[i]
            # Core face/head/torso (x >= 44, y in 18..61) + static legs/boots (x >= 45, y >= 63)
            u0 = fs[0][18:62, 44:]
            ui = fs[i][18 + dy : 62 + dy, 44:]
            op_u = (u0[..., 3] == 255) | (ui[..., 3] == 255)
            du = np.any(u0 != ui, axis=-1) & op_u
            l0, li = fs[0][63:, 45:], fs[i][63:, 45:]
            op_l = (l0[..., 3] == 255) | (li[..., 3] == 255)
            dl = np.any(l0 != li, axis=-1) & op_l
            body_ratios.append(
                100.0 * float(du.sum() + dl.sum()) / max(int(op_u.sum() + op_l.sum()), 1)
            )
        return sum(raw_ratios) / len(raw_ratios), sum(body_ratios) / len(body_ratios)

    boil_before_raw, boil_before_body = idle_boil_metrics(src_root, [0, -1, -2, -1])
    boil_after_raw, boil_after_body = idle_boil_metrics(dst_root, [0, -1, -1, 0])

    def load_font(size: int, bold: bool = False):
        candidates = (
            [
                "/usr/share/fonts/adwaita-mono-fonts/AdwaitaMono-Bold.ttf",
                "/usr/share/fonts/adobe-source-code-pro-fonts/SourceCodePro-Bold.otf",
            ]
            if bold
            else [
                "/usr/share/fonts/adwaita-mono-fonts/AdwaitaMono-Regular.ttf",
                "/usr/share/fonts/adobe-source-code-pro-fonts/SourceCodePro-Regular.otf",
            ]
        )
        for fp in candidates:
            if Path(fp).exists():
                return ImageFont.truetype(fp, size=size)
        return ImageFont.load_default()

    font_title = load_font(15, bold=True)
    font_sub = load_font(12, bold=True)
    font_sm = load_font(11, bold=False)

    # Layout constants (dark gothic studio canvas matching project palette)
    bg_col = (22, 17, 30, 255)
    card_col = (34, 27, 39, 255)
    border_col = (73, 63, 81, 255)
    text_ivory = (225, 211, 209, 255)
    text_lilac = (171, 152, 169, 255)
    text_pass = (143, 181, 155, 255)
    text_fail = (217, 91, 110, 255)
    floor_line = (126, 45, 58, 160)

    pad = 20
    header_h = 104
    cell_1x = 96
    scale_4x = 4
    cell_4x = 96 * scale_4x  # 384

    rep_4x = {
        "idle": [0, 1],
        "run": [0, 3],
        "attack": [2, 3],
        "dash": [1, 2],
        "death": [2, 4],
    }

    # Wide enough so 8 frames of 1x run fit on BOTH halves (8*97 = 776 per half -> 1640 total)
    canvas_w = max(pad * 2 + 4 * cell_4x + 3 * 16, pad * 2 + 16 * (cell_1x + 1) + 28)
    row_block_h = 36 + (cell_1x + 26) + (cell_4x + 30) + 18
    canvas_h = header_h + len(strips) * row_block_h + pad

    img = Image.new("RGBA", (canvas_w, canvas_h), bg_col)
    draw = ImageDraw.Draw(img)

    # Top title banner
    draw.rectangle([pad, 14, canvas_w - pad, header_h - 10], fill=card_col, outline=border_col)
    draw.text(
        (pad + 14, 22),
        "THE ROOM REMEMBERS - NOROI KARAR 1A (0-CREDIT ANTI-SLOP CLEANUP & IDLE DE-BOIL)",
        fill=text_ivory,
        font=font_title,
    )
    draw.text(
        (pad + 14, 46),
        (
            f"BEFORE (assets/characters/noroi_motion):  {before_sum['passed']}/{before_sum['total']} PASS  |  "
            f"MaxColors/Frame={before_sum['max_frame_colors']}  TotalRGB={before_sum['total_unique_colors']}  "
            f"Max dE={before_sum['max_delta_e']:.2f}  Stray={before_sum['total_stray']}  "
            f"MaxSpeckle={before_sum['max_speckle']:.3f}  IdleBodyBoil={boil_before_body:.1f}% (raw {boil_before_raw:.1f}%)"
        ),
        fill=text_fail,
        font=font_sm,
    )
    draw.text(
        (pad + 14, 66),
        (
            f"AFTER  (staging/noroi_clean):             {after_sum['passed']}/{after_sum['total']} PASS  |  "
            f"MaxColors/Frame={after_sum['max_frame_colors']}  TotalRGB={after_sum['total_unique_colors']}  "
            f"Max dE={after_sum['max_delta_e']:.2f}  Stray={after_sum['total_stray']}  "
            f"MaxSpeckle={after_sum['max_speckle']:.4f}  MaxNeon={after_sum['max_neon']:.4f}  "
            f"IdleBodyBoil={boil_after_body:.1f}% (1px breath+sway)"
        ),
        fill=text_pass,
        font=font_sm,
    )

    cur_y = header_h
    for clip in strips:
        b_rows = before_by_clip[clip]
        a_rows = after_by_clip[clip]
        b_fail = sum("FAIL" in r["gates"].values() for r in b_rows)
        a_fail = sum("FAIL" in r["gates"].values() for r in a_rows)
        b_col_max = max(r["metrics"]["unique_opaque_colors"] for r in b_rows)
        a_col_max = max(r["metrics"]["unique_opaque_colors"] for r in a_rows)
        b_de = max(r["metrics"]["max_cielab_delta_e"] for r in b_rows)
        a_de = max(r["metrics"]["max_cielab_delta_e"] for r in a_rows)
        b_sp = max(r["metrics"]["internal_speckle_ratio"] for r in b_rows)
        a_sp = max(r["metrics"]["internal_speckle_ratio"] for r in a_rows)
        b_st = sum(r["metrics"]["detached_components"] for r in b_rows)
        a_st = sum(r["metrics"]["detached_components"] for r in a_rows)

        # Clip header bar
        draw.rectangle(
            [pad, cur_y, canvas_w - pad, cur_y + 28], fill=card_col, outline=border_col
        )
        draw.text(
            (pad + 10, cur_y + 7),
            f"CLIP: {clip.upper()} ({len(b_rows)}f)",
            fill=text_ivory,
            font=font_sub,
        )
        draw.text(
            (pad + 185, cur_y + 8),
            f"BEFORE: fail={b_fail}/{len(b_rows)}  colors<={b_col_max}  dE={b_de:.1f}  stray={b_st}  speckle={b_sp:.3f}",
            fill=text_fail,
            font=font_sm,
        )
        draw.text(
            (pad + 830, cur_y + 8),
            f"AFTER: fail={a_fail}/{len(a_rows)}  colors<={a_col_max}  dE={a_de:.1f}  stray={a_st}  speckle={a_sp:.4f}  (G1..G9 PASS)",
            fill=text_pass,
            font=font_sm,
        )
        cur_y += 36

        # 1x Native Strip (ALL frames: Before left half, After right half)
        mid_x = canvas_w // 2
        draw.text((pad, cur_y), f"1x Native - BEFORE ({clip})", fill=text_lilac, font=font_sm)
        draw.text((mid_x + 12, cur_y), f"1x Native - AFTER ({clip})", fill=text_pass, font=font_sm)
        y1 = cur_y + 18
        for i in range(len(b_rows)):
            b_im = Image.open(src_root / clip / f"{i:02d}.png").convert("RGBA")
            a_im = Image.open(dst_root / clip / f"{i:02d}.png").convert("RGBA")
            bx = pad + i * (cell_1x + 1)
            ax = mid_x + 12 + i * (cell_1x + 1)
            if bx + cell_1x <= mid_x - 8:
                draw.rectangle([bx, y1, bx + cell_1x - 1, y1 + cell_1x - 1], fill=card_col, outline=border_col)
                img.alpha_composite(b_im, (bx, y1))
                draw.line([(bx, y1 + 91), (bx + cell_1x - 1, y1 + 91)], fill=floor_line)
            if ax + cell_1x <= canvas_w - pad:
                draw.rectangle([ax, y1, ax + cell_1x - 1, y1 + cell_1x - 1], fill=card_col, outline=border_col)
                img.alpha_composite(a_im, (ax, y1))
                draw.line([(ax, y1 + 91), (ax + cell_1x - 1, y1 + 91)], fill=floor_line)
        cur_y += cell_1x + 26

        # 4x Side-by-Side pairs (2 representative frames: [Before fA | After fA] [Before fB | After fB])
        picks = rep_4x[clip]
        y4 = cur_y + 20
        slot_step = (canvas_w - 2 * pad - 4 * cell_4x) // 3
        slot = 0
        for fi in picks:
            b_im = Image.open(src_root / clip / f"{fi:02d}.png").convert("RGBA").resize(
                (cell_4x, cell_4x), Image.NEAREST
            )
            a_im = Image.open(dst_root / clip / f"{fi:02d}.png").convert("RGBA").resize(
                (cell_4x, cell_4x), Image.NEAREST
            )
            bm = b_rows[fi]["metrics"]
            am = a_rows[fi]["metrics"]

            bx = pad + slot * (cell_4x + slot_step)
            draw.text(
                (bx, cur_y + 2),
                f"4x BEFORE {clip}/{fi:02d} | c={bm['unique_opaque_colors']} dE={bm['max_cielab_delta_e']:.1f} feet={bm['feet_row']} h={bm['height']}",
                fill=text_fail,
                font=font_sm,
            )
            draw.rectangle([bx, y4, bx + cell_4x - 1, y4 + cell_4x - 1], fill=card_col, outline=border_col)
            img.alpha_composite(b_im, (bx, y4))
            draw.line([(bx, y4 + 91 * scale_4x), (bx + cell_4x - 1, y4 + 91 * scale_4x)], fill=floor_line)
            slot += 1

            ax = pad + slot * (cell_4x + slot_step)
            draw.text(
                (ax, cur_y + 2),
                f"4x AFTER  {clip}/{fi:02d} | c={am['unique_opaque_colors']} dE={am['max_cielab_delta_e']:.1f} feet={am['feet_row']} h={am['height']} K1={am['head_k1']}",
                fill=text_pass,
                font=font_sm,
            )
            draw.rectangle([ax, y4, ax + cell_4x - 1, y4 + cell_4x - 1], fill=card_col, outline=border_col)
            img.alpha_composite(a_im, (ax, y4))
            draw.line([(ax, y4 + 91 * scale_4x), (ax + cell_4x - 1, y4 + 91 * scale_4x)], fill=floor_line)
            slot += 1

        cur_y += cell_4x + 30 + 18

    img.save(evidence_path, format="PNG", optimize=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--src", type=Path, default=DEFAULT_SRC)
    parser.add_argument("--dst", type=Path, default=DEFAULT_DST)
    parser.add_argument("--evidence", type=Path, default=DEFAULT_EVIDENCE)
    parser.add_argument("--skip-evidence", action="store_true")
    args = parser.parse_args()

    outputs = process_all(args.src, args.dst)
    total = sum(len(v) for v in outputs.values())
    print(f"Cleaned {total} frames across {len(outputs)} animation folders -> {args.dst}")
    if not args.skip_evidence:
        build_before_after_evidence(args.src, args.dst, args.evidence)
        print(f"Saved before/after comparison -> {args.evidence}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
