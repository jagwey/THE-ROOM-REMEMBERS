#!/usr/bin/env python3
"""
Build an 832x1152 (8x9 grid of 104x128) halo-free, 89px-normalized hi-bit gothic
anime sprite sheet for Shilda from the 224x224 strips in addons/trr_shilda_white/.

Zero semi-transparent pixels, unified hi-bit palette, grounded at feet_row=122,
exact Atlas_* frame layout matching assets/characters/keeper.tres.
"""

import os
from PIL import Image, ImageDraw
import numpy as np
import scipy.ndimage as ndi

REPO = "/home/jagwey/Projects/THE-ROOM-REMEMBERS"
SRC_DIR = os.path.join(REPO, "addons/trr_shilda_white/spritesheets")
STAGE_DIR = os.path.join(REPO, "docs/specs/refs/staging/shilda_trr_clean")
SCRATCH_CHECK = (
    "/home/jagwey/.lunax/app/userdata/providers/antigravity/"
    "ac0a3dfd6dddb20962cecff6ee5fe65e19d3923be20e52c5ab52ff877f7e4c32/"
    "antigravity-acp/brain/732c432a-f799-4f5d-bdbf-6fbf32817a87/scratch/trr_clean_check"
)

CELL_W = 104
CELL_H = 128
FEET_ROW = 122
TARGET_BODY_H = 89.0


def load_strip(filename: str) -> list[np.ndarray]:
    im = Image.open(os.path.join(SRC_DIR, filename)).convert("RGBA")
    n = im.width // 224
    return [np.array(im.crop((i * 224, 0, (i + 1) * 224, 224))) for i in range(n)]


def clean_edge_leaks(arr: np.ndarray, is_cast: bool = False) -> np.ndarray:
    """Remove disconnected fragments near left/right cell boundaries (neighbor leaks)."""
    out = arr.copy()
    max_x = 195 if is_cast else 204
    out[:, :18] = 0
    out[:, max_x:] = 0
    alpha = out[:, :, 3] > 20
    lbl, num = ndi.label(alpha, structure=np.ones((3, 3), dtype=int))
    if num == 0:
        return out
    sizes = np.bincount(lbl.ravel())
    sizes[0] = 0
    main_lbl = int(np.argmax(sizes))
    for k in range(1, num + 1):
        if k == main_lbl:
            continue
        ys, xs = np.where(lbl == k)
        if xs.min() < 24 or xs.max() > max_x - 2:
            out[lbl == k] = 0
        elif is_cast and xs.min() > 176 and ys.min() > 105 and sizes[k] < 160:
            out[lbl == k] = 0
        elif sizes[k] <= 24 and ys.min() < 95:
            out[lbl == k] = 0
    return out


def find_head_core(arr: np.ndarray, is_cast: bool = False) -> tuple[int, int, int, int]:
    """
    Find solid head bounding region (hx0, hx1, core_top_y, bot_y) in 224x224 frame,
    taking strictly the leftmost horizontal run near top (excludes staff head/burst on right).
    """
    alpha = arr[:, :, 3] > 35
    if is_cast:
        head_search = alpha.copy()
        head_search[:105, 130:] = False
        o9 = ndi.binary_opening(head_search, structure=np.ones((9, 9), dtype=bool))
    else:
        o9 = ndi.binary_opening(alpha, structure=np.ones((9, 9), dtype=bool))
    oy, ox = np.where(o9)
    if len(oy) == 0:
        ys, xs = np.where(alpha)
        return int(xs.min()), int(xs.max()), int(ys.min()), int(ys.max())
    core_top = int(oy.min())
    top_band = o9[core_top : min(224, core_top + 32), :]
    col_has = top_band.any(axis=0)
    # Find leftmost contiguous run >= 8px wide (Shilda's skull, NEVER the staff ring on right)
    xs_active = np.where(col_has)[0]
    hx0 = int(xs_active[0])
    hx1 = hx0
    gap = 0
    for x in range(hx0, 224):
        if col_has[x]:
            hx1 = x
            gap = 0
        else:
            gap += 1
            if gap >= 3 and (hx1 - hx0) >= 8:
                break
    ys_all = np.where(alpha)[0]
    return hx0, hx1, core_top, int(ys_all.max())


def remove_halo_224(arr: np.ndarray, is_cast: bool = False) -> np.ndarray:
    """
    Surgically erase 100% of the thin circular/spiky halo around Shilda's head at 224x224
    using geometry (thin ring vs solid skull/hair core) WITHOUT misclassifying bronze halo metal as hair lily.
    """
    out = clean_edge_leaks(arr, is_cast=is_cast)
    alpha = out[:, :, 3] > 28
    hx0, hx1, core_top, _ = find_head_core(out, is_cast=is_cast)

    # Opening removes ALL thin halo arcs & spikes (2-5px wide) while keeping skull, hair, torso intact
    o8 = ndi.binary_opening(alpha, structure=np.ones((8, 8), dtype=bool))
    o6 = ndi.binary_opening(alpha, structure=np.ones((6, 6), dtype=bool))

    # Build strict skull core strictly inside top head column span (no outward radial dilation into empty halo gap)
    ys_grid, xs_grid = np.ogrid[:224, :224]
    skull_core = np.zeros_like(alpha)
    skull_core[core_top : min(224, core_top + 44), max(0, hx0 - 4) : min(224, hx1 + 4)] = o8[
        core_top : min(224, core_top + 44), max(0, hx0 - 4) : min(224, hx1 + 4)
    ]
    # Keep thicker cascading back hair & shoulders strictly BELOW ear/cheek (core_top + 26)
    hair_flow_zone = np.zeros_like(alpha)
    hair_flow_zone[min(224, core_top + 26) :, :] = o6[min(224, core_top + 26) :, :]

    # Protect ONLY genuine thick crimson spider-lily petals directly on back of skull (strictly below halo stem)
    r = out[:, :, 0].astype(np.int32)
    g = out[:, :, 1].astype(np.int32)
    b = out[:, :, 2].astype(np.int32)
    deep_crimson = alpha & ((r - g) > 48) & ((r - b) > 36)
    near_skull = ndi.binary_dilation(skull_core, iterations=3)
    lily_spot = (ys_grid >= core_top + 6) & (ys_grid <= core_top + 28) & (xs_grid >= hx0 - 4) & (xs_grid <= hx0 + 16)
    lily_core = ndi.binary_opening(deep_crimson & lily_spot, structure=np.ones((5, 5), dtype=bool))
    lily_safe = ndi.binary_dilation(lily_core & near_skull, iterations=1) & deep_crimson & lily_spot

    # Safe solid mask inside head zone: tight 1px dilation around solid skull_core + lily_safe
    safe_core = (ndi.binary_dilation(skull_core, iterations=1) & alpha) | lily_safe
    safe_core |= ndi.binary_dilation(hair_flow_zone, iterations=2) & alpha

    # Find clean vertical split column separating Shilda's head from the staff on the right
    staff_split_x = hx1 + 9
    if not is_cast:
        gap_band = alpha[max(0, core_top - 24) : min(224, core_top + 48), :]
        col_counts = gap_band.sum(axis=0)
        cand_cols = range(min(210, hx1 + 2), min(215, hx1 + 24))
        best_x, best_cnt = staff_split_x, 999
        for xx in cand_cols:
            if col_counts[xx] < best_cnt:
                best_cnt, best_x = int(col_counts[xx]), xx
        if best_cnt <= 4:
            staff_split_x = best_x
    else:
        staff_split_x = max(hx1 + 6, 128)

    # Upper circular halo ROI: spans full width from far back hair halo (hx0 - 42) up to staff_split_x,
    # from y=0 down to core_top + 40 (covers top spikes + left back arc + front-face arc)
    halo_roi = (ys_grid < min(224, core_top + 40)) & (xs_grid >= max(0, hx0 - 44)) & (xs_grid < staff_split_x)
    above_crown = (ys_grid < core_top) & (xs_grid < staff_split_x)

    erase_mask = (halo_roi & (~safe_core)) | (above_crown & (~safe_core))
    out[erase_mask] = 0

    # Shave remaining 1-3px thin halo intersection stubs sticking out of upper skull crown (y < core_top + 16)
    a_cur = out[:, :, 3] > 20
    upper_zone = (ys_grid < core_top + 16) & (xs_grid < staff_split_x) & (~lily_safe)
    upper_thick = ndi.binary_opening(a_cur, structure=np.ones((4, 4), dtype=bool))
    upper_clean = ndi.binary_dilation(upper_thick, iterations=1) & a_cur
    spur_erase = upper_zone & a_cur & (~upper_clean) & (~skull_core)
    out[spur_erase] = 0

    # Strip any detached leftover halo arcs/dots/horns around the upper figure
    alpha2 = out[:, :, 3] > 20
    lbl, num = ndi.label(alpha2, structure=np.ones((3, 3), dtype=int))
    if num > 1:
        sizes = np.bincount(lbl.ravel())
        sizes[0] = 0
        main_lbl = int(np.argmax(sizes))
        for k in range(1, num + 1):
            if k == main_lbl:
                continue
            ys, xs = np.where(lbl == k)
            if xs.max() < staff_split_x + 4 and ys.min() < core_top + 52 and sizes[k] < 240:
                out[lbl == k] = 0
            elif sizes[k] <= 24 and not (ys.min() > 125 and xs.min() > hx1):
                out[lbl == k] = 0

    return out


def remove_offered_flower_224(arr: np.ndarray) -> np.ndarray:
    """
    For grieve (from shilda_flower kneeling frames f3..f5), cleanly erase ONLY the blooming red
    flower sitting above her outstretched palm & falling red petals, and bridge the 2px vertical
    staff shaft continuously behind where the flower was.
    """
    out = arr.copy()
    alpha = out[:, :, 3] > 20
    r = out[:, :, 0].astype(np.int32)
    g = out[:, :, 1].astype(np.int32)
    b = out[:, :, 2].astype(np.int32)
    ys_grid, xs_grid = np.ogrid[:224, :224]

    # Sample vertical staff shaft columns right above flower (y=115..124, x=142..162) BEFORE erasing
    staff_band = out[112:124, 140:166]
    sb_a = staff_band[:, :, 3] > 60
    staff_xs = np.where(sb_a.sum(axis=0) >= 6)[0]
    staff_x0 = int(staff_xs.min()) + 140 if len(staff_xs) else -1
    staff_x1 = int(staff_xs.max()) + 140 if len(staff_xs) else -1
    staff_col_colors = staff_band[sb_a]

    # Detect dark/bright red petals of held blossom above palm (r - g > 16), protecting pale skin (g > 140 and b > 140)
    saturated_red = alpha & ((r - g) > 16) & ((r - b) > 12)
    blossom_box = (ys_grid >= 130) & (ys_grid <= 176) & (xs_grid >= 135) & (xs_grid <= 176)
    warm_skin = (g > 135) & (b > 130) & ((r - b) < 28)
    erase = ndi.binary_dilation(saturated_red & blossom_box, iterations=1) & alpha & blossom_box & (~warm_skin)
    # In blossom core x=138..174, y=134..147 also strip dark petal outline pixels not on hand skin or staff
    petal_core = (ys_grid >= 134) & (ys_grid <= 147) & (xs_grid >= 140) & (xs_grid <= 174) & (~warm_skin)
    out[erase | petal_core] = 0

    # Bridge the continuous vertical grey staff shaft across the gap (y=124..160) if gap opened
    if staff_x0 >= 140 and staff_x1 - staff_x0 <= 6:
        mid_col = staff_col_colors.mean(axis=0).astype(np.uint8) if len(staff_col_colors) else np.array([150, 140, 148, 255], dtype=np.uint8)
        mid_col[3] = 255
        for yy in range(124, 162):
            if out[yy, staff_x0 : staff_x1 + 1, 3].max() < 60:
                for xx in range(staff_x0, staff_x1 + 1):
                    edge = xx == staff_x0 or xx == staff_x1
                    out[yy, xx] = (54, 42, 52, 255) if edge and (staff_x1 - staff_x0 >= 2) else mid_col

    # Clean detached small petals in the lower-right air
    alpha2 = out[:, :, 3] > 20
    lbl, num = ndi.label(alpha2, structure=np.ones((3, 3), dtype=int))
    if num > 1:
        sizes = np.bincount(lbl.ravel())
        sizes[0] = 0
        main_lbl = int(np.argmax(sizes))
        for k in range(1, num + 1):
            if k == main_lbl:
                continue
            ys, xs = np.where(lbl == k)
            if sizes[k] < 110 and ys.min() > 110:
                out[lbl == k] = 0
    return out


def measure_upright_height(arr: np.ndarray, is_cast: bool = False) -> tuple[float, int]:
    """Measure clean body height (head crown -> feet) and feet_y after halo removal."""
    alpha = arr[:, :, 3] > 60
    if is_cast:
        sub = alpha.copy()
        sub[:105, 130:] = False
        ys = np.where(sub)[0]
        ys_all = np.where(alpha)[0]
        return float(ys_all.max() - ys.min() + 1), int(ys_all.max())
    ys = np.where(alpha)[0]
    return float(ys.max() - ys.min() + 1), int(ys.max())


def scale_and_place(arr: np.ndarray, scale: float, x_shift: int = 0, shear_x: float = 0.0) -> Image.Image:
    """
    Downscale 224x224 cleaned frame cleanly with LANCZOS, binarize alpha cleanly (no blur halo),
    optional forward dash shear anchored at feet, and place on 104x128 anchored at FEET_ROW=122.
    """
    im = Image.fromarray(arr, "RGBA")
    arr_f = np.array(im)
    ys, xs = np.where(arr_f[:, :, 3] > 20)
    if len(ys) == 0:
        return Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))

    # Premultiply RGB with white-free dark halo protection: compute tight crop
    crop = im.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    nw = max(1, int(round(crop.width * scale)))
    nh = max(1, int(round(crop.height * scale)))

    # Premultiplied-like color safety: bleed opaque RGB into transparent pixels before LANCZOS
    # so black 0,0,0,0 background never creates dark fringes on pale silver hair!
    ca = np.array(crop)
    op = ca[:, :, 3] > 180
    if op.any():
        _, nearest_idx = ndi.distance_transform_edt(~op, return_indices=True)
        for ch in range(3):
            ca[~op, ch] = ca[nearest_idx[0][~op], nearest_idx[1][~op], ch]
    rgb_scaled = Image.fromarray(ca[:, :, :3], "RGB").resize((nw, nh), Image.LANCZOS)
    a_scaled = crop.split()[3].resize((nw, nh), Image.LANCZOS)
    scaled = Image.merge("RGBA", (*rgb_scaled.split(), a_scaled))

    if abs(shear_x) > 1e-4:
        # Shear forward around bottom feet edge (x' = x + (nh - 1 - y) * shear_x)
        pad_x = int(abs(shear_x) * nh) + 6
        sa = np.array(scaled)
        canvas_sh = np.zeros((nh, nw + pad_x * 2, 4), dtype=np.uint8)
        for yy in range(nh):
            dx = int(round((nh - 1 - yy) * shear_x))
            dst_x0 = pad_x + dx
            if 0 <= dst_x0 and dst_x0 + nw <= canvas_sh.shape[1]:
                canvas_sh[yy, dst_x0 : dst_x0 + nw] = sa[yy]
        scaled = Image.fromarray(canvas_sh, "RGBA")

    # Binary alpha threshold for thematic_canon_audit (semi == 0)
    sa = np.array(scaled)
    # Use high-confidence cut with tiny dark-edge cleanup
    keep = sa[:, :, 3] >= 100
    sa[:, :, 3] = np.where(keep, 255, 0).astype(np.uint8)
    sa[~keep, :3] = 0

    # Remove tiny 1-2px isolated exterior dust
    lbl, num = ndi.label(keep, structure=np.ones((3, 3), dtype=int))
    if num > 1:
        sizes = np.bincount(lbl.ravel())
        sizes[0] = 0
        main_lbl = int(np.argmax(sizes))
        for k in range(1, num + 1):
            if k != main_lbl and sizes[k] <= 2:
                sa[lbl == k] = 0

    ys2, xs2 = np.where(sa[:, :, 3] > 0)
    if len(ys2) == 0:
        return Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    tight = Image.fromarray(sa, "RGBA").crop((int(xs2.min()), int(ys2.min()), int(xs2.max()) + 1, int(ys2.max()) + 1))

    # Center horizontally around chest/feet mass (~52), clamp cleanly inside 104x128, bottom at FEET_ROW=122
    out = Image.new("RGBA", (CELL_W, CELL_H), (0, 0, 0, 0))
    ta = np.array(tight)
    ay, ax = np.where(ta[:, :, 3] > 0)
    com_x = int(round(float(ax.mean())))
    paste_x = 52 - com_x + x_shift
    paste_x = max(0, min(CELL_W - tight.width, paste_x))
    paste_y = FEET_ROW - tight.height + 1
    paste_y = max(0, paste_y)
    out.paste(tight, (paste_x, paste_y), tight)
    return out


def make_dash_frames(walk_clean: list[np.ndarray], cast_clean: list[np.ndarray], flower_clean: list[np.ndarray], s_walk: float, s_flower: float, s_cast: float) -> list[Image.Image]:
    """
    Build 6 dash frames aligned with keeper_controller contract:
    - f0: gather upright
    - f1: initial crouch lean
    - f2: deep crouch windup hold frame (held during CHARGE_WINDUP)
    - f3..f4: high-speed forward wind-swept dash loop (trailing burgundy/silver wisps)
    - f5: braking stance
    """
    frames = [
        scale_and_place(walk_clean[0], s_walk, x_shift=-2),
        scale_and_place(flower_clean[1], s_flower, x_shift=1, shear_x=0.06),
        scale_and_place(flower_clean[2], s_flower, x_shift=3, shear_x=0.11),
        scale_and_place(walk_clean[3], s_walk, x_shift=4, shear_x=0.16),
        scale_and_place(walk_clean[4], s_walk, x_shift=4, shear_x=0.18),
        scale_and_place(walk_clean[6], s_walk, x_shift=1, shear_x=-0.04),
    ]
    # Add short wind-swept hair/hem motion wisps flush with trailing hair/hem edge (no dotted bars)
    for fi in (3, 4):
        arr = np.array(frames[fi])
        for wy in (78, 92, 108):
            row_xs = np.where(arr[wy, :, 3] > 0)[0]
            if len(row_xs):
                lx = int(row_xs.min())
                col = (197, 190, 208, 255) if wy < 95 else (126, 45, 58, 255)
                for dx in range(1, 5):
                    if lx - dx >= 1 and (dx != 3 or wy == 92):
                        arr[wy, lx - dx] = col
        frames[fi] = Image.fromarray(arr, "RGBA")
    return frames


def make_disappear_frames(base_idle: Image.Image) -> list[Image.Image]:
    """Build 5 organic upward Bayer pixel-dissolve departure frames with rising ruby petals (semi == 0)."""
    bayer4 = (
        np.array(
            [
                [0, 8, 2, 10],
                [12, 4, 14, 6],
                [3, 11, 1, 9],
                [15, 7, 13, 5],
            ],
            dtype=np.float32,
        )
        + 0.5
    ) / 16.0
    bayer_full = np.tile(bayer4, (CELL_H // 4, CELL_W // 4))

    base = np.array(base_idle)
    alpha_orig = base[:, :, 3] > 0
    ys, xs = np.where(alpha_orig)
    y_min, y_max = int(ys.min()), int(ys.max())
    # h_frac: 0 at feet (bottom), 1 at crown (top)
    h_frac = (y_max - np.arange(CELL_H)[:, None]) / max(1.0, float(y_max - y_min))

    rng = np.random.default_rng(42)
    petal_pts = [(int(rng.integers(int(xs.min()), int(xs.max()) + 1)), int(rng.integers(y_min + 6, y_max - 6))) for _ in range(16)]

    # Steep wipe-front progression rising bottom -> top (dress hem dissolves cleanly upward)
    wipe_fronts = [0.0, 0.34, 0.62, 0.88, 1.12]
    out_frames: list[Image.Image] = []
    for step_i, front in enumerate(wipe_fronts):
        if step_i == 0:
            out_frames.append(base_idle.copy())
            continue
        arr = base.copy()
        # Below front - 0.16 = 100% gone; transition band across 0.24 width uses Bayer
        prob_clear = np.clip((front - h_frac) / 0.26 + 0.35, 0.0, 1.0)
        erase = alpha_orig & (bayer_full < prob_clear)
        arr[erase] = 0
        # Crisp rising crimson & silver petals floating up from dissolve edge
        n_petals = min(len(petal_pts), 5 + step_i * 3)
        for pi in range(n_petals):
            px, py = petal_pts[pi]
            py_now = max(10, py - step_i * 8 - (pi % 3) * 2)
            px_now = max(2, min(CELL_W - 3, px + ((pi % 2) * 2 - 1) * step_i * 2))
            col = (201, 70, 92, 255) if pi % 3 != 0 else (232, 228, 236, 255)
            arr[py_now, px_now] = col
            if step_i < 4 and py_now + 1 < CELL_H:
                arr[py_now + 1, px_now] = (126, 45, 58, 255) if pi % 3 != 0 else (197, 190, 208, 255)
        out_frames.append(Image.fromarray(arr, "RGBA"))
    return out_frames


def quantize_hibit_sheet(sheet: Image.Image, max_colors: int = 56) -> Image.Image:
    """
    Quantize opaque pixels across the whole 832x1152 sheet cleanly to `max_colors`
    harmonious hi-bit tones with ZERO dithering and ZERO semi-transparent pixels,
    and clamp any accidental neon pixels (HSV S>0.72 and V>0.72).
    """
    arr = np.array(sheet)
    op_mask = arr[:, :, 3] == 255
    op_rgb = arr[op_mask][:, :3]
    # Use PIL FASTOCTREE on packed 1D image strip of opaque pixels
    n_op = len(op_rgb)
    side = int(np.ceil(np.sqrt(n_op)))
    buf = np.zeros((side * side, 3), dtype=np.uint8)
    buf[:n_op] = op_rgb
    flat_img = Image.fromarray(buf.reshape(side, side, 3), "RGB")
    q_pal = flat_img.quantize(colors=max_colors, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
    pal_rgb = np.array(q_pal.getpalette(), dtype=np.uint8).reshape(-1, 3)[:max_colors]

    # Clamp any neon color in palette (thematic_canon MAX_NEON_RATIO <= 0.015)
    for i in range(len(pal_rgb)):
        r, g, b = pal_rgb[i] / 255.0
        mx, mn = max(r, g, b), min(r, g, b)
        v = mx
        s = 0.0 if mx == 0 else (mx - mn) / mx
        if s > 0.70 and v > 0.70:
            # Desaturate subtly and pull value to keep rich dark crimson without neon clip
            scale_v = 0.68 / v
            r, g, b = r * scale_v, g * scale_v, b * scale_v
            pal_rgb[i] = [int(round(r * 255)), int(round(g * 255)), int(round(b * 255))]

    # Map every opaque pixel to nearest quantized palette color cleanly
    q_idx = np.array(q_pal).ravel()[:n_op]
    out = arr.copy()
    out[~op_mask] = 0
    mapped = pal_rgb[q_idx]
    out[op_mask, 0] = mapped[:, 0]
    out[op_mask, 1] = mapped[:, 1]
    out[op_mask, 2] = mapped[:, 2]
    out[op_mask, 3] = 255
    return Image.fromarray(out, "RGBA")


def save_halo_inspection(strips_before: dict, strips_after: dict):
    """Save 224x224 zoom proof showing BEFORE vs AFTER halo removal on key poses."""
    os.makedirs(SCRATCH_CHECK, exist_ok=True)
    picks = [
        ("idle", 0),
        ("walk", 3),
        ("talk", 2),
        ("warning", 4),
        ("cast", 4),
        ("flower", 0),
        ("flower", 4),
    ]
    w = len(picks) * 224
    h = 224 * 2 + 40
    bg = Image.new("RGBA", (w, h), (22, 18, 28, 255))
    d = ImageDraw.Draw(bg)
    for idx, (clip, fi) in enumerate(picks):
        x0 = idx * 224
        d.text((x0 + 8, 8), f"{clip}[{fi}]", fill=(232, 228, 236, 255))
        bg.alpha_composite(Image.fromarray(strips_before[clip][fi], "RGBA"), (x0, 28))
        bg.alpha_composite(Image.fromarray(strips_after[clip][fi], "RGBA"), (x0, 28 + 224))
        d.line([(x0, 28 + 224), (x0 + 224, 28 + 224)], fill=(201, 70, 92, 255), width=2)
    path = os.path.join(SCRATCH_CHECK, "halo_check.png")
    bg.save(path)
    print("Saved halo check:", path)


def save_scaled_zoom_sheet(placed: dict):
    """Save 4x preview of one representative frame per animation."""
    picks = [
        ("observe", placed["observe"][0]),
        ("walk", placed["walk"][3]),
        ("attack", placed["attack"][4]),
        ("grieve", placed["grieve"][4]),
        ("talk", placed["talk"][2]),
        ("warn", placed["warn"][4]),
        ("dash", placed["dash"][3]),
        ("flower", placed["flower"][4]),
        ("disappear", placed["disappear"][2]),
    ]
    cw, ch = CELL_W * 4, CELL_H * 4
    sheet = Image.new("RGBA", (cw * 5, ch * 2 + 60), (22, 18, 28, 255))
    d = ImageDraw.Draw(sheet)
    for idx, (name, im) in enumerate(picks):
        col = idx % 5
        row = idx // 5
        ox = col * cw
        oy = row * (ch + 30)
        d.text((ox + 10, oy + 6), name, fill=(212, 180, 166, 255))
        sheet.alpha_composite(im.resize((cw, ch), Image.NEAREST), (ox, oy + 24))
        fy = oy + 24 + FEET_ROW * 4
        d.line([(ox + 10, fy), (ox + cw - 10, fy)], fill=(217, 91, 110, 255), width=2)
        h89 = oy + 24 + (FEET_ROW - 88) * 4
        d.line([(ox + 10, h89), (ox + cw - 10, h89)], fill=(158, 176, 201, 255), width=1)
    p = os.path.join(SCRATCH_CHECK, "scaled_clips_4x.png")
    sheet.save(p)
    print("Saved scaled_clips_4x:", p)


def main():
    os.makedirs(STAGE_DIR, exist_ok=True)
    with open(os.path.join(STAGE_DIR, ".gdignore"), "w") as f:
        pass

    raw = {
        "idle": load_strip("shilda_idle.png"),
        "walk": load_strip("shilda_walk.png"),
        "cast": load_strip("shilda_cast.png"),
        "talk": load_strip("shilda_talk.png"),
        "warning": load_strip("shilda_warning.png"),
        "flower": load_strip("shilda_flower.png"),
    }

    clean = {}
    for k, frames in raw.items():
        clean[k] = [remove_halo_224(fr, is_cast=(k == "cast")) for fr in frames]

    save_halo_inspection(raw, clean)

    # Measure upright body scale per strip AFTER halo removal
    scales = {}
    for k in ("idle", "walk", "cast", "talk", "warning", "flower"):
        h_body, bot_y = measure_upright_height(clean[k][0], is_cast=(k == "cast"))
        scales[k] = TARGET_BODY_H / h_body
        print(f"Strip {k:8s}: upright h_src={h_body:.1f} bot={bot_y} -> scale={scales[k]:.4f}")

    # Build grieved (kneeling without offered flower blossom) from clean["flower"]
    flower_no_blossom = [remove_offered_flower_224(fr) for fr in clean["flower"]]

    placed = {
        "observe": [scale_and_place(fr, scales["idle"]) for fr in clean["idle"]],
        "walk": [scale_and_place(fr, scales["walk"]) for fr in clean["walk"]],
        "attack": [scale_and_place(fr, scales["cast"]) for fr in clean["cast"]],
        "grieve": [scale_and_place(flower_no_blossom[i], scales["flower"]) for i in (0, 1, 2, 3, 4, 5, 4, 3)],
        "talk": [scale_and_place(fr, scales["talk"]) for fr in clean["talk"]],
        "warn": [scale_and_place(fr, scales["warning"]) for fr in clean["warning"]],
        "flower": [scale_and_place(fr, scales["flower"]) for fr in clean["flower"]],
        "dash": make_dash_frames(clean["walk"], clean["cast"], clean["flower"], scales["walk"], scales["flower"], scales["cast"]),
    }
    placed["disappear"] = make_disappear_frames(placed["observe"][0])
    placed["human_idle"] = [fr.copy() for fr in placed["observe"]]

    # Assemble 832x1152 sheet matching keeper.tres Atlas_* positions exactly!
    sheet = Image.new("RGBA", (832, 1152), (0, 0, 0, 0))
    row_clips = [
        (0, placed["observe"]),
        (1, placed["walk"]),
        (2, placed["attack"]),
        (3, placed["grieve"]),
        (4, placed["talk"]),
        (5, placed["warn"]),
        (6, placed["dash"]),
        (7, placed["disappear"]),
        (8, placed["human_idle"]),
    ]
    for r, frames in row_clips:
        for c, im in enumerate(frames):
            sheet.paste(im, (c * CELL_W, r * CELL_H))

    # Place flower at cols 6..7 of rows 4, 5, 6 (Atlas_64..69)
    flower_coords = [
        (6 * CELL_W, 4 * CELL_H),
        (7 * CELL_W, 4 * CELL_H),
        (6 * CELL_W, 5 * CELL_H),
        (7 * CELL_W, 5 * CELL_H),
        (6 * CELL_W, 6 * CELL_H),
        (7 * CELL_W, 6 * CELL_H),
    ]
    for im, (px, py) in zip(placed["flower"], flower_coords):
        sheet.paste(im, (px, py))

    sheet_q = quantize_hibit_sheet(sheet, max_colors=56)
    out_sheet = os.path.join(STAGE_DIR, "keeper_sheet.png")
    sheet_q.save(out_sheet)

    # Re-extract placed frames from quantized sheet to verify final metrics + preview
    final_placed = {}
    for r, cname in [(0, "observe"), (1, "walk"), (2, "attack"), (3, "grieve"), (4, "talk"), (5, "warn"), (6, "dash"), (7, "disappear"), (8, "human_idle")]:
        cnt = len(placed[cname])
        final_placed[cname] = [sheet_q.crop((c * CELL_W, r * CELL_H, (c + 1) * CELL_W, (r + 1) * CELL_H)) for c in range(cnt)]
    final_placed["flower"] = [sheet_q.crop((px, py, px + CELL_W, py + CELL_H)) for px, py in flower_coords]
    save_scaled_zoom_sheet(final_placed)

    # Metrics audit
    sarr = np.array(sheet_q)
    op = sarr[sarr[:, :, 3] == 255][:, :3]
    semi = int(((sarr[:, :, 3] > 0) & (sarr[:, :, 3] < 255)).sum())
    uniq_sheet = len(np.unique(op.reshape(-1, 3), axis=0))
    hsv = np.array(Image.fromarray(op.reshape(1, -1, 3), "RGB").convert("HSV")).reshape(-1, 3) / 255.0
    neon_ratio = float(((hsv[:, 1] > 0.72) & (hsv[:, 2] > 0.72)).sum()) / float(len(op))
    print(f"\nSHEET AUDIT: size={sheet_q.size} opaque={len(op)} semi={semi} colors={uniq_sheet} neon_ratio={neon_ratio:.5f}")
    for cname, frames in final_placed.items():
        hs, feets = [], []
        for fr in frames:
            fa = np.array(fr)
            ys = np.where(fa[:, :, 3] > 0)[0]
            hs.append(int(ys.max() - ys.min() + 1) if len(ys) else 0)
            feets.append(int(ys.max()) if len(ys) else -1)
        print(f"  {cname:11s} ({len(frames)}f): heights={hs}, feet_rows={feets}")


if __name__ == "__main__":
    main()
