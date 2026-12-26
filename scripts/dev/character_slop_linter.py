#!/usr/bin/env python3
"""Read-only character Gate A. Requires Pillow, NumPy and SciPy.

python3 scripts/dev/character_slop_linter.py --character all --json
python3 scripts/dev/character_slop_linter.py --character shilda --input candidate.png
python3 scripts/dev/character_slop_linter.py --character noroi --input assets/characters/noroi_motion

Supports source PNG candidates/sheets and Godot 4 GST2 .ctex frames (decoded
to their logical size with NEAREST sampling). Default Noroi audits read
assets/characters/noroi.tres: 107 canonical native 96×96 PNG frames (21 clips).

Exit 0 for pass, 1 for gate failures, 2 for invalid input. --strict also
rejects warnings. K1 and staff separation are estimates for native-size art.
K1 and loop jitter are checked on idle clips. Contact rows and standing
height apply on the ground; jump/fall/disappear may lift above the floor.

Per-character keys in character_palettes.json: "rules" overrides the shared
limits ("rules_basis" records the evidence behind them), "flight_frames" lists
airborne gait frames whose lowest boot row must sit inside "flight_feet_rows"
(1-3 px off the floor), "free_height_clips" lists
clips whose lunge or slash effect makes standing height meaningless, and an
"iris" ramp anchors K1 on the eyes when hair and skin share colours.
"""
import argparse
import io
import json
import re
import struct
from collections import defaultdict
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / "assets/characters"
META = ROOT / "data/meta"
CONFIG = json.loads((META / "character_palettes.json").read_text())
RULES = CONFIG["rules"]
MOTION = json.loads((META / "animations.json").read_text())


def rules_for(who):
    return {**RULES, **CONFIG[who].get("rules", {})}


NEIGHBORS = np.ones((3, 3), dtype=bool)
CROSS = np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], dtype=bool)
LOW_POSES = {"death", "dash", "carry_dash", "crouch", "land", "carry_land", "grieve", "flower"}
AIRBORNE_CLIPS = {"jump", "fall", "carry_jump", "carry_fall", "disappear"}
NEAREST = getattr(Image, "Resampling", Image).NEAREST
CTEX_MAGIC = b"GST2"
CTEX_HEADER = struct.Struct("<IIIIi3I")
CTEX_IMAGE = struct.Struct("<IHHII")
CTEX_SIZE = struct.Struct("<I")
CTEX_DATA_FORMATS = {1: "PNG", 2: "WEBP"}


def keeper_regions():
    """Respect SpriteFrames order, including flower's non-contiguous cells."""
    text = (ASSETS / "keeper.tres").read_text()
    regions = {}
    for key, rect in re.findall(r'\[sub_resource type="AtlasTexture" id="([^"]+)"\]'
                                r'[^\[]*?region = Rect2\(([^)]+)\)', text):
        x, y, w, h = map(int, rect.split(","))
        regions[key] = (x, y, x + w, y + h)
    for frames, name in re.findall(r'"frames":\s*\[(.*?)\].*?"name":\s*&"([^"]+)"', text, re.S):
        for index, key in enumerate(re.findall(r'SubResource\("([^"]+)"\)', frames)):
            yield name, index, regions[key]


def resolve_res_path(res_path: str, tres_path: Path) -> Path:
    if not res_path.startswith("res://"):
        raise ValueError(f"{tres_path}: expected res:// texture path, got {res_path!r}")
    rel = res_path.removeprefix("res://")
    for base in (tres_path.parent, *tres_path.parents):
        if (base / "project.godot").is_file():
            return base / rel
    return ROOT / rel


def noroi_tres_entries(tres_path: Path, require_canonical: bool = False):
    """Parse Noroi SpriteFrames .tres into (clip, index, resolved_path) tuples."""
    text = tres_path.read_text(encoding="utf-8")
    ext = {}
    for body in re.findall(r'\[ext_resource\s+([^\]]+)\]', text):
        attrs = dict(re.findall(r'(\w+)="([^"]+)"', body))
        if "id" in attrs and "path" in attrs:
            ext[attrs["id"]] = attrs
    entries = []
    seen_clips = {}
    for frames_block, name in re.findall(
        r'"frames":\s*\[(.*?)\].*?"name":\s*&"([^"]+)"', text, re.S
    ):
        if name in seen_clips:
            raise ValueError(f"{tres_path}: duplicate animation {name!r}")
        tokens = re.findall(r'"texture"\s*:\s*([^,}]+)', frames_block)
        if not tokens:
            raise ValueError(f"{tres_path}: animation {name!r} has no frames")
        seen_clips[name] = len(tokens)
        for index, raw_token in enumerate(tokens):
            match = re.fullmatch(r'ExtResource\("([^"]+)"\)', raw_token.strip())
            if not match:
                raise ValueError(f"{tres_path}: invalid frame texture {raw_token.strip()!r} in {name!r}[{index:02}]")
            key = match.group(1)
            if key not in ext:
                raise ValueError(f"{tres_path}: missing ExtResource {key!r} in {name!r}[{index:02}]")
            path = resolve_res_path(ext[key]["path"], tres_path)
            if not path.is_file():
                raise ValueError(f"{path}: missing frame referenced by {tres_path.name} ({name}[{index:02}])")
            entries.append((name, index, path))
    if not entries:
        raise ValueError(f"{tres_path}: no SpriteFrames animations found")
    if require_canonical:
        missing = sorted(set(MOTION["noroi"]["animations"]) - set(seen_clips))
        if missing:
            raise ValueError(f"{tres_path}: missing canonical Noroi clips: {', '.join(missing)}")
    return entries


def decode_ctex(path: Path) -> Image.Image:
    """Decode a Godot 4 GST2 CompressedTexture2D (.ctex) to logical nearest RGBA."""
    raw = path.read_bytes()
    header_end = 4 + CTEX_HEADER.size + CTEX_IMAGE.size + CTEX_SIZE.size
    if len(raw) < header_end or raw[:4] != CTEX_MAGIC:
        raise ValueError(f"{path}: invalid or truncated GST2 .ctex header")
    version, lw, lh, _flags, _limit, _r0, _r1, _r2 = CTEX_HEADER.unpack_from(raw, 4)
    if version != 1:
        raise ValueError(f"{path}: unsupported .ctex version {version}")
    if lw <= 0 or lh <= 0:
        raise ValueError(f"{path}: invalid .ctex logical size {lw}×{lh}")
    data_format, pw, ph, mipmaps, _img_format = CTEX_IMAGE.unpack_from(raw, 4 + CTEX_HEADER.size)
    expected_fmt = CTEX_DATA_FORMATS.get(data_format)
    if expected_fmt is None:
        raise ValueError(f"{path}: unsupported .ctex data format {data_format}")
    if pw <= 0 or ph <= 0:
        raise ValueError(f"{path}: invalid .ctex physical size {pw}×{ph}")
    (payload_size,) = CTEX_SIZE.unpack_from(raw, 4 + CTEX_HEADER.size + CTEX_IMAGE.size)
    payload_end = header_end + payload_size
    if payload_size <= 0 or payload_end > len(raw):
        raise ValueError(f"{path}: truncated .ctex payload")
    if mipmaps == 0 and payload_end != len(raw):
        raise ValueError(f"{path}: corrupt .ctex payload length ({len(raw) - header_end} != {payload_size})")
    payload = raw[header_end:payload_end]
    try:
        with Image.open(io.BytesIO(payload)) as src:
            if src.format != expected_fmt:
                raise ValueError(f"{path}: expected {expected_fmt} payload inside .ctex, got {src.format}")
            src.load()
            if src.size != (pw, ph):
                raise ValueError(f"{path}: .ctex image size {src.size} does not match header {(pw, ph)}")
            rgba = src.convert("RGBA")
    except ValueError:
        raise
    except Exception as exc:
        raise ValueError(f"{path}: corrupt .ctex image payload ({exc})") from exc
    if rgba.size != (lw, lh):
        rgba = rgba.resize((lw, lh), NEAREST)
    return rgba


def load_png(path: Path) -> Image.Image:
    with Image.open(path) as src:
        if src.format != "PNG":
            raise ValueError(f"{path}: expected PNG")
        src.load()
        return src.convert("RGBA")


def load_texture(path: Path) -> Image.Image:
    suffix = path.suffix.lower()
    if suffix == ".ctex":
        return decode_ctex(path)
    if suffix == ".png":
        return load_png(path)
    raise ValueError(f"{path}: expected PNG or .ctex")


def iter_dir_inputs(directory: Path):
    """Yield .ctex frames when present in a clip dir (skipping gallery PNGs), else PNGs."""
    by_parent = defaultdict(list)
    for p in sorted(directory.rglob("*")):
        if p.is_file() and p.suffix.lower() in (".ctex", ".png"):
            by_parent[p.parent].append(p)
    for parent in sorted(by_parent):
        files = by_parent[parent]
        ctex_files = [p for p in files if p.suffix.lower() == ".ctex"]
        yield from (ctex_files if ctex_files else files)


def inputs(args):
    if args.input is None:
        if args.character != "noroi":
            yield ASSETS / "keeper_sheet.png"
        if args.character != "shilda":
            yield ASSETS / "noroi.tres"
    elif args.input.is_dir():
        yield from iter_dir_inputs(args.input)
    else:
        yield args.input


def frames(path, character, sheets):
    suffix = path.suffix.lower()
    if suffix == ".tres":
        if character == "shilda":
            return
        require_canonical = path.resolve() == (ASSETS / "noroi.tres").resolve()
        cell = tuple(CONFIG["noroi"]["cell"])
        for clip, index, frame_path in noroi_tres_entries(path, require_canonical=require_canonical):
            img = load_texture(frame_path)
            if img.size != cell:
                raise ValueError(f"{frame_path}: expected {cell[0]}×{cell[1]} logical Noroi frame, got {img.size[0]}×{img.size[1]}")
            yield "noroi", frame_path.parent, clip, index, img, frame_path
        return

    src = load_texture(path)
    if suffix == ".png" and src.size == tuple(MOTION["keeper"]["sheet_size"]) and character != "noroi":
        # G2 counts the entire physical sheet, including unused cells.
        rgba = np.asarray(src)
        opaque = rgba[:, :, 3] == 255
        sheets["shilda", path].update(np.unique(packed(rgba[opaque, :3])).tolist())
        count = 0
        for name, index, rect in keeper_regions():
            yield "shilda", path, name, index, src.crop(rect), path
            count += 1
        if count != sum(anim["frames"] for anim in MOTION["keeper"]["animations"].values()):
            raise ValueError("Incomplete keeper.tres atlas mapping")
        return

    for who, resource in (("shilda", "keeper"), ("noroi", "noroi")):
        w, h = CONFIG[who]["cell"]
        if character not in ("all", who) or src.height != h or src.width % w:
            continue
        # Recognise clips by longest name first (carry_idle vs idle).
        names = [*MOTION[resource]["animations"], "crouch"]
        clip = next((c for c in sorted(names, key=len, reverse=True)
                     if c == path.parent.name or re.search(rf"(^|_){c}(_|$)", path.stem.lower())),
                    CONFIG[who]["idle_clips"][0])
        numbered = re.search(r"(?:^|_)(\d+)$", path.stem)
        base = int(numbered[1]) if numbered else 0
        group = path.parent if numbered and src.width == w else path
        for i in range(src.width // w):
            yield who, group, clip, base + i, src.crop((i*w, 0, (i+1)*w, h)), path
        return
    raise ValueError(f"{path}: expected a native 96×96 or 104×128 cell/strip, keeper sheet, or valid .ctex")


def lab(rgb):
    """sRGB -> CIE L*a*b* (D65), for Euclidean Delta E 1976."""
    c = np.asarray(rgb, dtype=float) / 255
    linear = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    xyz = linear @ np.array([[.4124564, .2126729, .0193339],
                             [.3575761, .7151522, .1191920],
                             [.1804375, .0721750, .9503041]])
    v = xyz / [.95047, 1, 1.08883]
    x, y, z = np.where(v > (6/29)**3, np.cbrt(v), v * (29/6)**2 / 3 + 4/29).T
    return np.column_stack((116*y - 16, 500*(x-y), 200*(y-z)))


def packed(rgb):
    return rgb.astype(np.int32) @ [65536, 256, 1]


def color_metrics(rgb, opaque, ramp, limits=RULES):
    pixels = rgb[opaque]
    colors, counts = np.unique(packed(pixels), return_counts=True)
    outside = ~np.isin(colors, ramp)
    delta = 0.0
    if outside.any():
        def unpack(values):
            return (values[:, None] >> [16, 8, 0]) & 255
        diff = lab(unpack(colors[outside]))[:, None] - lab(unpack(ramp))
        delta = float(np.linalg.norm(diff, axis=2).min(axis=1).max())
    value = pixels.max(axis=1)
    neon = ((value - pixels.min(axis=1) > limits["neon_saturation"] * value)
            & (value > limits["neon_value"] * 255))
    return colors, int(counts[outside].sum()), round(delta, 5), int(neon.sum())


def silhouette(opaque, rgb):
    labels, n = ndimage.label(opaque, NEIGHBORS)
    sizes = np.bincount(labels.ravel())[1:]
    body = labels == sizes.argmax() + 1 if n else opaque
    # An interior speck has eight opaque neighbours, none its own colour.
    inner = ndimage.binary_erosion(opaque, NEIGHBORS)
    codes = packed(rgb)
    isolated = inner.copy()
    for dy, dx in np.argwhere(NEIGHBORS) - 1:
        if dx or dy:
            isolated &= codes != np.roll(codes, (dy, dx), (0, 1))
    return body, max(0, n - 1), int((sizes == 1).sum()), int(isolated.sum())


def iris_chin(sub_rgb, head, cfg):
    """K1 from the eyes: first dark row below them, within one pixel of the face axis, is the chin shadow."""
    iris = [int(c[1:], 16) for c in cfg["ramps"].get("iris", [])]
    ys, xs = np.nonzero(head & np.isin(packed(sub_rgb), iris))
    if not ys.size:
        return 0
    axis = int(round((xs.min() + xs.max()) / 2))
    for y in range(int(ys.max()) + 2, len(head)):
        if sub_rgb[y, axis - 1:axis + 2].max(axis=1).min() < 120:
            return y
    return 0


def geometry(body, opaque, rgb, cfg):
    """Use a central torso band, excluding the peripheral staff and effects."""
    mid = cfg["torso_x"]
    xs = np.arange(body.shape[1])
    feet = cfg["feet_row"]
    height = sum(cfg["height_range"]) // 2
    band = body[feet - int(.65*height):feet - int(.35*height)]
    torso = np.nonzero(band & (abs(xs - mid) <= 15))[1]
    center = float(np.median(torso)) if torso.size else float(mid)
    contact = np.flatnonzero((body & (abs(xs - center) <= cfg["hem_radius"])).any(axis=1))
    foot = int(contact[-1]) if contact.size else -1

    # A solid 6×4 patch removes thin halos, hair tips and isolated dots.
    # Recover up to two narrower rows strictly above the solid skull span.
    core = body & (abs(xs - center) <= 12)
    opened = ndimage.binary_opening(core, np.ones((4, 6)))
    rows = np.flatnonzero(opened.any(axis=1))
    crown = int(rows[0]) if rows.size else -1
    if crown >= 0:
        c_cols = np.flatnonzero(opened[crown])
        span = (xs >= c_cols[0] - 1) & (xs <= c_cols[-1] + 1)
        for _ in range(2):
            if crown <= 0 or (core[crown - 1] & span).sum() < 3:
                break
            crown -= 1
    above = 0
    staff_top = -1
    k1 = 0
    if crown >= 0:
        # A genuine staff stands outside hem_radius, continues down into the
        # hand/lower shaft with narrow shaft width, and has an air gap from the
        # head across the upper band (unlike hair attached directly to the head).
        side_mask = opaque & (abs(xs - center) > cfg["hem_radius"])
        labels, n_side = ndimage.label(side_mask, NEIGHBORS)
        staff_ids = []
        shaft_hi = min(opaque.shape[0], crown + 16)
        shaft_lo = min(opaque.shape[0], crown + 34)
        cx_i = int(round(center))
        for lid in range(1, n_side + 1):
            comp = labels == lid
            ys_c = np.flatnonzero(comp.any(axis=1))
            if ys_c.size == 0 or ys_c[0] > crown + 12 or ys_c[-1] < shaft_lo:
                continue
            mid_widths = comp[shaft_hi:shaft_lo].sum(axis=1)
            mid_widths = mid_widths[mid_widths > 0]
            if mid_widths.size < 8 or float(np.median(mid_widths)) > 10.0:
                continue
            on_right = float(np.nonzero(comp)[1].mean()) > center
            gap_rows = 0
            for y in range(crown + 6, min(opaque.shape[0], crown + 18)):
                cols_y = np.flatnonzero(comp[y])
                if not cols_y.size:
                    continue
                lo_x, hi_x = (cx_i, int(cols_y[0])) if on_right else (int(cols_y[-1]) + 1, cx_i + 1)
                if hi_x > lo_x and not opaque[y, lo_x:hi_x].all():
                    gap_rows += 1
            if gap_rows >= 4:
                staff_ids.append(lid)
        staff_mask = np.isin(labels, staff_ids) if staff_ids else np.zeros_like(opaque)
        if staff_mask.any():
            staff_top = int(np.flatnonzero(staff_mask.any(axis=1))[0])
        above = int((opaque[:crown] & ~staff_mask[:crown]).sum())

        # K1: skull crown to chin bottom pixel (ignoring halo and staff).
        # Prefer warm cheek (off-palette peach), then exact palette skin, then
        # porcelain skin (legacy off-ramp) using 4-connectivity so a dark chin
        # outline cleanly separates face from neck/collar.
        head_end = min(opaque.shape[0], crown + 26)
        head = body[crown:head_end] & (abs(xs - center) <= 14) & ~staff_mask[crown:head_end]
        sub_rgb = rgb[crown:head_end]
        skin = [int(c[1:], 16) for c in cfg["ramps"]["skin"]]
        exact_face = head & np.isin(packed(sub_rgb), skin)
        red, green, blue = sub_rgb.astype(int).transpose(2, 0, 1)
        warm = head & (red > 205) & (red - green > 28) & (green >= blue) & (green > 155)
        porcelain = (head & (red >= 195) & (green >= 165) & (blue >= 155)
                     & (red - green >= 12) & (red - blue >= 12))

        chosen = None
        for cand in (warm, exact_face, porcelain):
            patches, count = ndimage.label(cand, CROSS)
            if not count:
                continue
            sizes = np.bincount(patches.ravel())[1:]
            best, best_sz = 0, -1
            for pid in range(1, count + 1):
                ys_p = np.nonzero(patches == pid)[0]
                if ys_p.max() >= 8 and ys_p.min() <= 18 and sizes[pid - 1] >= 4:
                    if sizes[pid - 1] > best_sz:
                        best_sz = sizes[pid - 1]
                        best = pid
            if best:
                chosen = patches == best
                break
        eye_chin = iris_chin(sub_rgb, head, cfg)
        if eye_chin:
            k1 = eye_chin
        elif chosen is not None:
            chin_rel = int(np.nonzero(chosen)[0].max())
            k1 = chin_rel + 1
            if chin_rel + 1 < head.shape[0]:
                chin_xs = np.nonzero(chosen[chin_rel])[0]
                below_rgb = sub_rgb[chin_rel + 1, chin_xs]
                if ((below_rgb.max(axis=1) < 120) & head[chin_rel + 1, chin_xs]).any():
                    k1 = chin_rel + 2
        elif len(head) > 10:
            widths = head.sum(axis=1)
            peak = int(widths[:15].argmax())
            start = max(7, peak + 1)
            if start < len(widths):
                k1 = start + int(widths[start:].argmin())
    width = int(np.ptp(np.nonzero(opaque)[1])) + 1 if opaque.any() else 0
    return dict(feet_row=foot, crown_y=crown, height=foot-crown+1 if crown >= 0 else 0,
                head_k1=k1, staff_top_y=staff_top, width=width, torso_median_x=center,
                non_staff_above_crown=above)


def measure(frame, cfg):
    data = np.asarray(frame)
    rgb, alpha = data[:, :, :3], data[:, :, 3]
    opaque = alpha == 255
    ramp = np.array([int(c[1:], 16) for colors in cfg["ramps"].values() for c in colors])
    colors, outside, delta, neon = color_metrics(rgb, opaque, ramp, {**RULES, **cfg.get("rules", {})})
    body, detached, dots, specks = silhouette(opaque, rgb)
    total = int(opaque.sum())
    metrics = dict(opaque_pixels=total, semi_transparent_pixels=int(((alpha > 0) & ~opaque).sum()),
                   unique_opaque_colors=len(colors), out_of_palette_px=outside,
                   max_cielab_delta_e=delta, neon_pixel_ratio=neon/max(total, 1),
                   detached_components=detached, exterior_orphans=dots,
                   internal_speckle_ratio=specks/max(total, 1),
                   **geometry(body, opaque, rgb, cfg))
    return metrics, colors


def gates(who, clip, m, args, index=0):
    cfg = CONFIG[who]
    limits = rules_for(who)
    flight = index in cfg.get("flight_frames", {}).get(clip, [])
    airborne = clip in AIRBORNE_CLIPS or flight
    free_height = clip in LOW_POSES or airborne or clip in cfg.get("free_height_clips", [])
    idle = clip in cfg["idle_clips"]
    def within(key, bounds):
        low, high = cfg[bounds]
        return low <= m[key] <= high

    def result(ok, waive=False):
        return "PASS" if ok else "WARN" if waive and not args.strict else "FAIL"

    waive = args.allow_detach and clip in ("attack", "attack2", "attack3", "disappear")
    return {
        "G1-ALPHA": result(not m["semi_transparent_pixels"]),
        "G2-COLORS": result(m["unique_opaque_colors"] <= limits["max_frame_colors"]
                            and m["sheet_colors"] <= limits["max_sheet_colors"]),
        "G3-DELTAE": result(not m["out_of_palette_px"], args.allow_palette_mismatch),
        "G4-NEON": result(m["neon_pixel_ratio"] <= limits["max_neon_ratio"]),
        "G5-STRAY": result(not m["detached_components"], waive),
        "G6-ORPHAN": result(not m["exterior_orphans"]
                            and m["internal_speckle_ratio"] <= limits["max_speckle_ratio"]),
        "G7-FEET": result(within("feet_row", "flight_feet_rows") if flight
                          else 0 < m["feet_row"] <= cfg["feet_row"] if airborne
                          else m["feet_row"] == cfg["feet_row"]),
        "G8-SCALE": result(0 < m["width"] <= cfg["max_width"]
                           and (free_height or within("height", "height_range"))
                           and (not idle or within("head_k1", "head_k1_range"))
                           and (m["staff_top_y"] < 0 or m["staff_top_y"] >= cfg.get("min_staff_top_y", 0))),
        "G9-CANON": result(not idle or (m["torso_jitter"] <= limits["max_idle_jitter"]
                                        and (who != "shilda" or not m["non_staff_above_crown"]))),
    }


def audit(args):
    groups = defaultdict(list)
    sheets = defaultdict(set)
    for path in inputs(args):
        for who, sheet, clip, index, image, frame_path in frames(path, args.character, sheets):
            m, colors = measure(image, CONFIG[who])
            sheets[who, sheet].update(colors.tolist())
            groups[who, sheet, clip].append(dict(path=str(frame_path), character=who, clip=clip,
                                                 frame=index, metrics=m))
    if not groups:
        raise ValueError("No character frames found")
    report = []
    for (who, sheet, clip), rows in groups.items():
        rows.sort(key=lambda r: r["frame"])
        indices = [r["frame"] for r in rows]
        if len(set(indices)) != len(indices):
            raise ValueError(f"{who}/{clip}: duplicate frame index in {sheet}")
        if (args.input is None or args.input.is_dir()) and sheet.is_dir() and indices != list(range(len(rows))):
            raise ValueError(f"{who}/{clip}: missing or non-contiguous frames in {sheet} ({indices})")
        for i, row in enumerate(rows):
            m = row["metrics"]
            m["sheet_colors"] = len(sheets[who, sheet])
            m["torso_jitter"] = abs(m["torso_median_x"] - rows[i-1]["metrics"]["torso_median_x"])
            row["gates"] = gates(who, clip, m, args, row["frame"])
            report.append(row)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--character", choices=["all", "shilda", "noroi"], default="all")
    parser.add_argument("--input", type=Path, help="PNG, .ctex, SpriteFrames .tres, animation directory or character tree")
    parser.add_argument("--json", action="store_true", help="emit machine-readable results on stdout")
    parser.add_argument("--strict", action="store_true", help="treat even waived violations as failures")
    parser.add_argument("--allow-palette-mismatch", action="store_true", help="warn on G3")
    parser.add_argument("--allow-detach", action="store_true", help="warn on G5 for attack/disappear")
    args = parser.parse_args()
    try:
        rows = audit(args)
    except (OSError, ValueError, KeyError) as exc:
        parser.error(str(exc))
    failed = sum("FAIL" in row["gates"].values() for row in rows)
    if args.json:
        print(json.dumps(dict(frames=rows, total=len(rows), failed=failed)))
    else:
        for row in rows:
            m = row["metrics"]
            issues = " ".join(f"{gate}={s}" for gate, s in row["gates"].items() if s != "PASS")
            print(f"{Path(row['path']).name} {row['character']}/{row['clip']}[{row['frame']:02}] {issues or 'PASS'} "
                  f"semi={m['semi_transparent_pixels']} colors={m['unique_opaque_colors']}/{m['sheet_colors']} "
                  f"ΔE={m['max_cielab_delta_e']:.2f} neon={m['neon_pixel_ratio']:.4f} "
                  f"stray={m['detached_components']} dots={m['exterior_orphans']} "
                  f"speckle={m['internal_speckle_ratio']:.4f} feet={m['feet_row']} "
                  f"size={m['width']}×{m['height']} K1≈{m['head_k1']} "
                  f"staff={m['staff_top_y']} jitter={m['torso_jitter']} above={m['non_staff_above_crown']}")
        for gate in rows[0]["gates"]:
            print(gate, *(f"{s}={sum(r['gates'][gate] == s for r in rows)}" for s in ("PASS", "WARN", "FAIL")))
        print(f"{'FAIL' if failed else 'PASS'}: {failed}/{len(rows)} frames failed")
    return int(bool(failed))


if __name__ == "__main__":
    raise SystemExit(main())
