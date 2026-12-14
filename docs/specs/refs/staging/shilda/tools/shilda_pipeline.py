#!/usr/bin/env python3
"""Shilda staging post-process: chroma key -> slice -> palette (CIELAB) -> mode downscale
(height lock 89 px) -> outline/orphan cleanup -> 104x128 cells, baseline y=122.
Usage: shilda_pipeline.py <raw.jpg|png> <anim> <n_frames> <out_dir> [ref_frame] [--fx] [--lockfirst]
"""
import sys, json
import numpy as np
from PIL import Image
from scipy import ndimage

CELL_W, CELL_H, BASE_Y, ANCHOR_X, TARGET_H = 104, 128, 122, 52, 89
KEEPER = "8E869B C5BED0 432F3D 352532 E8E4EC 523A49 261A25 5E5870 6C4754 6D3A46 622F3B 82505C 905D68 D6B2C0 9D6A74 843D4A AA767F FFFFFF 493F51 B8838B EBC5CD 9E4653 F8E8E7 8A7398 C7929A D9A3AB B85863 AB98A9".split()
CANON = "221B27 322A39 493F51 AB98A9 E1D3D1 7E2D3A 521D29".split()
EXTRA = "9C9AA0 C9C6CC 6E6B74".split()  # staff silver ramp
PAL_HEX = list(dict.fromkeys(KEEPER + CANON + EXTRA))
PAL = np.array([[int(h[i:i+2], 16) for i in (0, 2, 4)] for h in PAL_HEX], np.float64)
OUTLINE = PAL_HEX.index("221B27")
CRIMSON = {PAL_HEX.index(h) for h in "9E4653 B85863 843D4A 7E2D3A 6D3A46".split()}
BRIGHT = {PAL_HEX.index(h) for h in "FFFFFF F8E8E7 E8E4EC".split()}


def to_lab(rgb):
    c = rgb / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    M = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ M.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)

PAL_LAB = to_lab(PAL)


def key(rgb):
    r, g, b = [rgb[..., i].astype(int) for i in range(3)]
    spill = g - np.maximum(r, b)
    dist = np.sqrt(r**2 + (255 - g)**2 + b**2)
    bg = (dist < 90) | (spill > 15)
    fg = ~bg
    lab, n = ndimage.label(fg)
    if n:
        sizes = ndimage.sum(fg, lab, range(1, n + 1))
        small = np.isin(lab, np.where(sizes < 40)[0] + 1)
        fg &= ~small
    out = rgb.copy().astype(int)
    fix = fg & (spill > 0)
    out[..., 1] = np.where(fix, np.maximum(r, b), g)
    return out.astype(np.uint8), fg


def split_cc(fg, n):
    """component-based slicing; returns list of (x0, mask_crop) sorted left->right, or None."""
    lab, cnt = ndimage.label(fg, structure=np.ones((3, 3)))
    if cnt < n:
        return None
    sz = ndimage.sum(fg, lab, range(1, cnt + 1))
    order = np.argsort(-sz)
    big = order[:n]
    if sz[big[-1]] < 0.25 * sz[big[0]]:
        return None
    sl = ndimage.find_objects(lab)
    cx = {i: (sl[i][1].start + sl[i][1].stop) / 2 for i in range(cnt)}
    owner = {}
    for i in range(cnt):
        if i in big:
            owner[i] = i
        else:
            owner[i] = min(big, key=lambda b: abs(cx[b] - cx[i]))
    groups = {b: [i + 1 for i in range(cnt) if owner[i] == b] for b in big}
    res = []
    for b in big:
        m = np.isin(lab, groups[b])
        xs = np.nonzero(m.any(0))[0]
        x0, x1 = xs.min() - 4, xs.max() + 5
        x0 = max(0, x0)
        res.append((x0, m[:, x0:x1]))
    res.sort(key=lambda t: t[0])
    return res


def split(fg, n):
    col = fg.sum(0) >= 3
    segs, x = [], 0
    W = len(col)
    while x < W:
        if col[x]:
            s = x
            while x < W and col[x]:
                x += 1
            segs.append([s, x])
        x += 1
    segs = [s for s in segs if fg[:, s[0]:s[1]].sum() > 300]
    while len(segs) > n:  # merge smallest gap
        gaps = [segs[i+1][0] - segs[i][1] for i in range(len(segs) - 1)]
        i = int(np.argmin(gaps))
        segs[i] = [segs[i][0], segs[i+1][1]]
        del segs[i+1]
    return segs


def body_metrics(m):
    """m: bool mask of one frame. returns (top_body, bottom, staff_cols)"""
    ys, xs = np.nonzero(m)
    bottom = ys.max()
    rows = np.nonzero(m.any(1))[0]
    top = rows.min()
    H = bottom - top
    band = m[top: top + max(3, int(0.05 * H))]
    sc = np.nonzero(band.any(0))[0]
    excl = np.zeros(m.shape[1], bool)
    if len(sc):
        pad = int(0.03 * m.shape[1]) + 2
        excl[max(0, sc.min() - pad): sc.max() + pad] = True
    cols_top = np.where(m.any(0), m.argmax(0), 10**9)
    cols_top[excl] = 10**9
    top_body = cols_top.min() if cols_top.min() < 10**9 else top
    return top_body, bottom, excl


def quantize(rgb):
    lab = to_lab(rgb.reshape(-1, 3).astype(np.float64))
    idx = np.empty(len(lab), np.int16)
    for i in range(0, len(lab), 200000):
        d = ((lab[i:i+200000, None, :] - PAL_LAB[None]) ** 2).sum(-1)
        idx[i:i+200000] = d.argmin(1)
    return idx.reshape(rgb.shape[:2])


def downscale(idx, m, k, base_row, anchor_x):
    """mode-sample blocks of size k; grid aligned so a block ends at base_row and one starts at anchor_x."""
    H, W = m.shape
    oy = (base_row + 1) % k
    ox = anchor_x % k
    nrows = int((H - oy) // k)
    ncols = int((W - ox) // k)
    out = np.full((nrows, ncols), -1, np.int16)
    npal = len(PAL)
    for j in range(nrows):
        y0, y1 = int(round(oy + j * k)), int(round(oy + (j + 1) * k))
        for i in range(ncols):
            x0, x1 = int(round(ox + i * k)), int(round(ox + (i + 1) * k))
            bm = m[y0:y1, x0:x1]
            if bm.size == 0 or bm.mean() < 0.4:
                continue
            v = idx[y0:y1, x0:x1][bm]
            out[j, i] = np.bincount(v, minlength=npal).argmax()
    # grid coords of base row / anchor
    return out, int((base_row + 1 - oy) // k) - 1, int(round((anchor_x - ox) / k))


def cleanup(cell, fx=False):
    op = cell >= 0
    pad = np.pad(op, 1)
    nb = pad[:-2, 1:-1].astype(int) + pad[2:, 1:-1] + pad[1:-1, :-2] + pad[1:-1, 2:]
    if not fx:
        cell[op & (nb == 0)] = -1
        op = cell >= 0
        pad = np.pad(op, 1)
    up, dn, lf, rt = pad[:-2, 1:-1], pad[2:, 1:-1], pad[1:-1, :-2], pad[1:-1, 2:]
    edge = op & ~(up & dn & lf & rt)
    thin = (~lf & ~rt) | (~up & ~dn)
    exempt = np.isin(cell, list(CRIMSON)) | thin
    if fx:
        exempt |= np.isin(cell, list(BRIGHT))
    cell[edge & ~exempt] = OUTLINE
    return cell


def render(cell):
    rgba = np.zeros(cell.shape + (4,), np.uint8)
    op = cell >= 0
    rgba[op, :3] = PAL[cell[op]].astype(np.uint8)
    rgba[op, 3] = 255
    return rgba


def process(path, anim, n, out_dir, ref=0, fx=False, lockfirst=False, scale_k=None):
    rgb = np.array(Image.open(path).convert('RGB'))
    rgb, fg = key(rgb)
    idx = quantize(rgb)
    frames_src = []
    segs = split(fg, n)
    if len(segs) == n:
        for s0, s1 in segs:
            a, b = max(0, s0 - 4), min(fg.shape[1], s1 + 4)
            frames_src.append((a, fg[:, a:b], idx[:, a:b]))
    else:
        cc = split_cc(fg, n)
        if cc is None:
            raise SystemExit(f"REJECT {anim}: found {len(segs)} column segments and no {n} components")
        for a, m in cc:
            frames_src.append((a, m, idx[:, a:a + m.shape[1]]))
    # scale from reference (standing) frame
    tb, bot, _ = body_metrics(frames_src[ref][1])
    k = scale_k or (bot - tb + 1) / TARGET_H
    report = {"anim": anim, "src": str(path), "k": round(k, 3), "frames": []}
    cells = []
    lock = None
    for fi, (a, m, ix) in enumerate(frames_src):
        tb_i, bot_i, excl = body_metrics(m)
        ys = np.nonzero(m.any(1))[0]
        H = bot_i - tb_i
        r0, r1 = int(tb_i + 0.25 * H), int(tb_i + 0.55 * H)
        mm = m[r0:r1].copy(); mm[:, excl] = False
        xs = np.nonzero(mm)[1]
        ax = int(np.median(xs)) if len(xs) else m.shape[1] // 2
        if lockfirst and fi > 0:
            base, ax_abs = lock
            ax = ax_abs - a
        else:
            base = bot_i
        if lockfirst and fi == 0:
            lock = (base, ax + a)
        g, gb, gx = downscale(ix, m, k, base, ax)
        cell = np.full((CELL_H, CELL_W), -1, np.int16)
        dy, dx = BASE_Y - gb, ANCHOR_X - gx
        gh, gw = g.shape
        ys0, xs0 = max(0, dy), max(0, dx)
        ys1, xs1 = min(CELL_H, dy + gh), min(CELL_W, dx + gw)
        cell[ys0:ys1, xs0:xs1] = g[ys0 - dy: ys1 - dy, xs0 - dx: xs1 - dx]
        if not (lockfirst and fi > 0):
            rows_op = np.nonzero((cell >= 0).any(1))[0]
            if len(rows_op):
                cell = np.roll(cell, BASE_Y - rows_op.max(), 0)
        clipped = int((g >= 0).sum() - (cell >= 0).sum())
        cell = cleanup(cell, fx=fx and fi > 0)
        op = cell >= 0
        oy, ox = np.nonzero(op)
        rgbf = PAL[cell[op]] / 255.0
        mx, mn = rgbf.max(1), rgbf.min(1)
        sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-9), 0)
        neon = int(((sat > 0.72) & (mx > 0.72)).sum())
        h_body = round((bot_i - tb_i + 1) / k, 1)
        report["frames"].append({"i": fi, "bbox": [int(ox.min()), int(oy.min()), int(ox.max()), int(oy.max())] if len(ox) else None,
                                  "body_h": h_body, "clipped": clipped, "neon": neon, "opaque": int(op.sum()),
                                  "bottom_row_w": int(op[oy.max()].sum()) if len(oy) else 0})
        cells.append(cell)
    strip = np.concatenate([render(c) for c in cells], 1)
    Image.fromarray(strip).save(f"{out_dir}/{anim}_strip.png")
    np.save(f"{out_dir}/{anim}_cells.npy", np.stack(cells))
    json.dump(report, open(f"{out_dir}/{anim}_report.json", "w"), indent=1)
    return report


if __name__ == "__main__":
    a = sys.argv
    ref = int(a[5]) if len(a) > 5 and a[5].isdigit() else 0
    r = process(a[1], a[2], int(a[3]), a[4], ref=ref, fx="--fx" in a, lockfirst="--lockfirst" in a)
    print(json.dumps({"k": r["k"], "frames": [(f["i"], f["bbox"], f["body_h"], f["clipped"], f["neon"]) for f in r["frames"]]}))
