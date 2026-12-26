#!/usr/bin/env python3
"""Post-process Godot 4.7.2 in-game capture frames into GIF/MP4 loops,
diagnostic foot-alignment zoom sheet, pixel-motion verification, and JSON summary."""

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path
from PIL import Image, ImageDraw


def run_ffmpeg_gif(frames_pattern: str, out_gif: Path, fps: int = 20) -> None:
    palette = out_gif.parent / f".palette_{out_gif.stem}.png"
    try:
        subprocess.run(
            [
                "ffmpeg", "-y", "-loglevel", "error",
                "-framerate", str(fps),
                "-i", frames_pattern,
                "-vf", "palettegen=max_colors=256:stats_mode=diff",
                str(palette),
            ],
            check=True,
        )
        subprocess.run(
            [
                "ffmpeg", "-y", "-loglevel", "error",
                "-framerate", str(fps),
                "-i", frames_pattern,
                "-i", str(palette),
                "-lavfi", "paletteuse=dither=none",
                "-loop", "0",
                str(out_gif),
            ],
            check=True,
        )
    finally:
        if palette.exists():
            palette.unlink()


def run_ffmpeg_mp4(frames_pattern: str, out_mp4: Path, fps: int = 20) -> None:
    subprocess.run(
        [
            "ffmpeg", "-y", "-loglevel", "error",
            "-framerate", str(fps),
            "-i", frames_pattern,
            "-c:v", "libx264",
            "-pix_fmt", "yuv420p",
            "-crf", "16",
            "-movflags", "+faststart",
            str(out_mp4),
        ],
        check=True,
    )


def world_to_screen_box(cam_x: float, cam_y: float, zoom: float, wx: float, wy: float, scale: float,
                        half_w: float, top_h: float, bot_h: float, img_w: int, img_h: int):
    sx = (wx - cam_x) * zoom + 320.0
    sy = (wy - cam_y) * zoom + 180.0
    x0 = max(0, int(round((sx - half_w) * scale)))
    y0 = max(0, int(round((sy - top_h) * scale)))
    x1 = min(img_w, int(round((sx + half_w) * scale)))
    y1 = min(img_h, int(round((sy + bot_h) * scale)))
    return (x0, y0, x1, y1)


def region_motion_stats(frames_dir: Path, frame_records: list, who: str, phase_filter: set, scale: float) -> dict:
    prev_crop = None
    changed_pairs = 0
    total_pairs = 0
    max_changed_px = 0
    for rec in frame_records:
        if rec["phase"] not in phase_filter:
            continue
        fp = frames_dir / f"f_{rec['idx']:04d}.png"
        im = Image.open(fp).convert("RGB")
        cam_x, cam_y = rec["cam_pos"]
        zoom = rec["cam_zoom"][0]
        if who == "noroi":
            wx, wy = rec["player_pos"]
            box = world_to_screen_box(cam_x, cam_y, zoom, wx, wy, scale, 36, 92, 6, im.width, im.height)
        else:
            wx, wy = rec["keeper_pos"]
            box = world_to_screen_box(cam_x, cam_y, zoom, wx, wy, scale, 48, 118, 6, im.width, im.height)
        crop = im.crop(box)
        if prev_crop is not None and crop.size == prev_crop.size:
            total_pairs += 1
            a = crop.tobytes()
            b = prev_crop.tobytes()
            # Count differing pixels (RGB triplets)
            diff = sum(1 for i in range(0, len(a), 3) if a[i:i+3] != b[i:i+3])
            if diff > 0:
                changed_pairs += 1
                if diff > max_changed_px:
                    max_changed_px = diff
        prev_crop = crop
    return {
        "pairs_checked": total_pairs,
        "changed_pairs": changed_pairs,
        "max_changed_pixels": max_changed_px,
        "has_motion": changed_pairs > 0,
    }


def build_foot_zoom_diagnostic(
    still_640_idle: Path,
    still_1280_idle: Path,
    still_640_walk: Path,
    still_1280_walk: Path,
    still_640_run: Path,
    still_1280_run: Path,
    meta_640: dict,
    meta_1280: dict,
    out_path: Path,
) -> None:
    """Create a 3-row nearest-neighbor diagnostic crop (Idle + Walk + Run) from the real 640x360 and 1280x720
    renders with a 1px translucent crimson floor reference line at world y = floor_top_y (288)."""
    floor_y = meta_640["floor_top_y"]
    crop_w, crop_h = 360, 132

    def crop_one(img_path: Path, rec: dict, img_scale: int):
        im = Image.open(img_path).convert("RGBA")
        cam_x, cam_y = rec["cam_pos"]
        zoom = rec["cam_zoom"][0]
        px = rec["player_pos"][0]
        kx = rec["keeper_pos"][0]
        mid_sx = ((px + kx) * 0.5 - cam_x) * zoom + 320.0
        floor_sy = (floor_y - cam_y) * zoom + 180.0
        x0 = max(0, min(640 - crop_w, int(round(mid_sx - crop_w * 0.5))))
        y0 = max(0, min(360 - crop_h, int(round(floor_sy - 112))))
        x1 = x0 + crop_w
        y1 = y0 + crop_h
        floor_in_crop = int(round(floor_sy)) - y0
        cropped = im.crop((x0 * img_scale, y0 * img_scale, x1 * img_scale, y1 * img_scale)).resize(
            (crop_w * 3, crop_h * 3), Image.Resampling.NEAREST
        )
        return cropped, floor_in_crop

    def pick_walk_rec(meta: dict) -> dict:
        idx = meta.get("still_walk_idx", -1)
        return next(
            (r for r in meta["frames"] if r["idx"] == idx),
            next((r for r in reversed(meta["frames"]) if r["phase"] == "walk_right" and r["player_anim"] == "walk"), meta["frames"][0]),
        )

    def pick_run_rec(meta: dict) -> dict:
        idx = meta.get("still_run_idx", -1)
        return next(
            (r for r in meta["frames"] if r["idx"] == idx),
            next((r for r in meta["frames"] if r["phase"] == "run_right" and r["player_pos"][0] >= 555.0), meta["frames"][-1]),
        )

    i640, i_floor_640 = crop_one(still_640_idle, meta_640["frames"][0], 1)
    i1280, i_floor_1280 = crop_one(still_1280_idle, meta_1280["frames"][0], 2)
    w640, w_floor_640 = crop_one(still_640_walk, pick_walk_rec(meta_640), 1)
    w1280, w_floor_1280 = crop_one(still_1280_walk, pick_walk_rec(meta_1280), 2)
    r640, r_floor_640 = crop_one(still_640_run, pick_run_rec(meta_640), 1)
    r1280, r_floor_1280 = crop_one(still_1280_run, pick_run_rec(meta_1280), 2)

    pad = 16
    hdr = 30
    pw, ph = i640.size
    sheet = Image.new("RGBA", (pw * 2 + pad * 3, ph * 3 + hdr * 3 + pad * 3), (21, 20, 31, 255))
    y_row1 = hdr
    y_row2 = hdr * 2 + ph + pad
    y_row3 = hdr * 3 + ph * 2 + pad * 2
    sheet.paste(i640, (pad, y_row1))
    sheet.paste(i1280, (pad * 2 + pw, y_row1))
    sheet.paste(w640, (pad, y_row2))
    sheet.paste(w1280, (pad * 2 + pw, y_row2))
    sheet.paste(r640, (pad, y_row3))
    sheet.paste(r1280, (pad * 2 + pw, y_row3))

    overlay = Image.new("RGBA", sheet.size, (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    for y_base, fl_left, fl_right in (
        (y_row1, i_floor_640, i_floor_1280),
        (y_row2, w_floor_640, w_floor_1280),
        (y_row3, r_floor_640, r_floor_1280),
    ):
        ly_l = y_base + fl_left * 3
        ly_r = y_base + fl_right * 3
        od.rectangle([pad, ly_l, pad + pw - 1, ly_l + 1], fill=(255, 72, 112, 185))
        od.rectangle([pad * 2 + pw, ly_r, pad * 2 + pw * 2 - 1, ly_r + 1], fill=(255, 72, 112, 185))
    sheet = Image.alpha_composite(sheet, overlay)

    draw = ImageDraw.Draw(sheet)
    draw.text((pad, 8), f"IDLE  |  640x360 (1x -> 3x nearest)  |  zemin y={int(floor_y)} (kizil cizgi)", fill=(240, 229, 235, 255))
    draw.text((pad * 2 + pw, 8), "IDLE  |  1280x720 (2x -> 1.5x nearest)  |  Noroi + Insan Shilda", fill=(240, 229, 235, 255))
    draw.text((pad, y_row2 - 22), f"WALK  |  640x360 (1x -> 3x nearest)  |  Noroi yavas yuruyus (~87 px/s) + zemin y={int(floor_y)}", fill=(240, 229, 235, 255))
    draw.text((pad * 2 + pw, y_row2 - 22), "WALK  |  1280x720 (2x -> 1.5x nearest)  |  zemin temasi ve hiza", fill=(240, 229, 235, 255))
    draw.text((pad, y_row3 - 22), "RUN   |  640x360 (1x -> 3x nearest)  |  Noroi kosu (175 px/s) + Shilda human_idle", fill=(240, 229, 235, 255))
    draw.text((pad * 2 + pw, y_row3 - 22), "RUN   |  1280x720 (2x -> 1.5x nearest)  |  zemin temasi ve hiza", fill=(240, 229, 235, 255))
    sheet.convert("RGB").save(out_path)


def main() -> int:
    if len(sys.argv) < 3:
        print("Usage: postprocess.py <raw_dir> <out_dir>", file=sys.stderr)
        return 2
    raw_dir = Path(sys.argv[1])
    out_dir = Path(sys.argv[2])
    out_dir.mkdir(parents=True, exist_ok=True)

    audit_path = raw_dir / "audit_640x360.json"
    audit_1280 = json.loads((raw_dir / "audit_1280x720.json").read_text(encoding="utf-8"))
    meta_640_path = raw_dir / "capture_640x360.json"
    meta_1280_path = raw_dir / "capture_1280x720.json"

    audit = json.loads(audit_path.read_text(encoding="utf-8"))
    meta_640 = json.loads(meta_640_path.read_text(encoding="utf-8"))
    meta_1280 = json.loads(meta_1280_path.read_text(encoding="utf-8"))

    # Copy clean stills
    stills = {}
    for tag in ("640x360", "1280x720"):
        for kind in ("idle", "walk", "run"):
            src = raw_dir / f"still_{tag}_{kind}.png"
            dst = out_dir / f"still_{tag}_{kind}.png"
            shutil.copy2(src, dst)
            stills[f"{tag}_{kind}"] = str(dst)

    # Encode both resolutions in both formats.
    mp4_640 = out_dir / "loop_640x360_idle_run.mp4"
    gif_640 = out_dir / "loop_640x360_idle_run.gif"
    gif_1280 = out_dir / "loop_1280x720_idle_run.gif"
    mp4_1280 = out_dir / "loop_1280x720_idle_run.mp4"

    run_ffmpeg_gif(str(raw_dir / "frames_640x360" / "f_%04d.png"), gif_640, fps=meta_640["fps"])
    run_ffmpeg_gif(str(raw_dir / "frames_1280x720" / "f_%04d.png"), gif_1280, fps=meta_1280["fps"])
    run_ffmpeg_mp4(str(raw_dir / "frames_640x360" / "f_%04d.png"), mp4_640, fps=meta_640["fps"])
    run_ffmpeg_mp4(str(raw_dir / "frames_1280x720" / "f_%04d.png"), mp4_1280, fps=meta_1280["fps"])

    # Diagnostic zoom crop (idle + walk + run)
    foot_zoom = out_dir / "foot_alignment_zoom.png"
    build_foot_zoom_diagnostic(
        out_dir / "still_640x360_idle.png",
        out_dir / "still_1280x720_idle.png",
        out_dir / "still_640x360_walk.png",
        out_dir / "still_1280x720_walk.png",
        out_dir / "still_640x360_run.png",
        out_dir / "still_1280x720_run.png",
        meta_640,
        meta_1280,
        foot_zoom,
    )

    # Verify actual pixel motion in rendered frames for BOTH characters
    motion = {
        "640x360": {
            "noroi_idle": region_motion_stats(raw_dir / "frames_640x360", meta_640["frames"], "noroi", {"idle"}, 1.0),
            "noroi_run": region_motion_stats(raw_dir / "frames_640x360", meta_640["frames"], "noroi", {"run_right", "run_left"}, 1.0),
            "shilda_human_idle": region_motion_stats(raw_dir / "frames_640x360", meta_640["frames"], "keeper", {"idle"}, 1.0),
        },
        "1280x720": {
            "noroi_idle": region_motion_stats(raw_dir / "frames_1280x720", meta_1280["frames"], "noroi", {"idle"}, 2.0),
            "noroi_run": region_motion_stats(raw_dir / "frames_1280x720", meta_1280["frames"], "noroi", {"run_right", "run_left"}, 2.0),
            "shilda_human_idle": region_motion_stats(raw_dir / "frames_1280x720", meta_1280["frames"], "keeper", {"idle"}, 2.0),
        },
    }

    # Gate checks
    noroi_anims = audit["noroi"]["animations"]
    keeper_anims = audit["keeper"]["animations"]
    noroi_idle_anim = noroi_anims.get("idle")
    noroi_run_anim = noroi_anims.get("run")
    shilda_hi_anim = keeper_anims.get("human_idle")
    # Koşuda temas kareleri tam zeminde (max <= 1 px, gömülme yok) ve uçuş fazı makul kalkışta (min >= -10 px) olmalı:
    noroi_run_contact_ok = (
        noroi_run_anim is not None
        and abs(float(noroi_run_anim["foot_err_max_px"])) <= 1.0
        and float(noroi_run_anim["foot_err_min_px"]) >= -10.0
    )

    def covers_full_cycle(meta: dict, key: str, expected_count: int) -> bool:
        if expected_count <= 0:
            return False
        distinct_ok = int(meta.get("distinct_frames", {}).get(key, 0)) == expected_count
        indices = meta.get("captured_frame_indices", {}).get(key)
        if indices is not None:
            return distinct_ok and [int(x) for x in indices] == list(range(expected_count))
        return distinct_ok

    noroi_idle_expected = int(noroi_idle_anim["frame_count"]) if noroi_idle_anim is not None else 0
    noroi_run_expected = int(noroi_run_anim["frame_count"]) if noroi_run_anim is not None else 0
    shilda_hi_expected = int(shilda_hi_anim["frame_count"]) if shilda_hi_anim is not None else 0

    checks = {
        "all_animations_loaded": bool(audit["pair_summary"]["all_animations_loaded"]),
        "size_640x360_exact": bool(meta_640["size_match"]),
        "size_1280x720_exact": bool(meta_1280["size_match"]),
        "on_floor_640x360": bool(meta_640["all_on_floor"]) and float(meta_640["max_player_y_dev_px"]) <= 0.5,
        "on_floor_1280x720": bool(meta_1280["all_on_floor"]) and float(meta_1280["max_player_y_dev_px"]) <= 0.5,
        "noroi_idle_foot_aligned": noroi_idle_anim is not None and float(noroi_idle_anim["foot_err_max_abs_px"]) <= 1.0,
        "noroi_run_contact_aligned": noroi_run_contact_ok,
        "shilda_human_idle_foot_aligned": shilda_hi_anim is not None and float(shilda_hi_anim["foot_err_max_abs_px"]) <= 1.0,
        "pair_foot_delta_le_1px": float(audit["pair_summary"]["pair_foot_delta_px"]) <= 1.0,
        "noroi_idle_full_cycle_640": noroi_idle_expected >= 16 and covers_full_cycle(meta_640, "noroi_idle", noroi_idle_expected),
        "noroi_idle_full_cycle_1280": noroi_idle_expected >= 16 and covers_full_cycle(meta_1280, "noroi_idle", noroi_idle_expected),
        "noroi_run_full_cycle_640": covers_full_cycle(meta_640, "noroi_run", noroi_run_expected),
        "noroi_run_full_cycle_1280": covers_full_cycle(meta_1280, "noroi_run", noroi_run_expected),
        "shilda_human_idle_full_cycle_640": covers_full_cycle(meta_640, "shilda_human_idle_during_idle", shilda_hi_expected),
        "shilda_human_idle_full_cycle_1280": covers_full_cycle(meta_1280, "shilda_human_idle_during_idle", shilda_hi_expected),
        "motion_noroi_idle_640": bool(motion["640x360"]["noroi_idle"]["has_motion"]),
        "motion_noroi_run_640": bool(motion["640x360"]["noroi_run"]["has_motion"]),
        "motion_shilda_human_idle_640": bool(motion["640x360"]["shilda_human_idle"]["has_motion"]),
        "motion_noroi_idle_1280": bool(motion["1280x720"]["noroi_idle"]["has_motion"]),
        "motion_noroi_run_1280": bool(motion["1280x720"]["noroi_run"]["has_motion"]),
        "motion_shilda_human_idle_1280": bool(motion["1280x720"]["shilda_human_idle"]["has_motion"]),
    }
    for meta, report, width in ((meta_640, audit, 640), (meta_1280, audit_1280, 1280)):
        tag = meta["tag"]
        noroi = report["noroi"]
        walk = noroi["animations"].get("walk", {})
        walk_expected = int(walk.get("frame_count", 0))
        expected_total_frames = sum(int(a.get("frame_count", 0)) for a in noroi["animations"].values())
        feet = {int(f["frame"]): float(f["foot_err_px"]) for f in walk.get("frames", [])}
        records = meta["frames"]
        walking = [r for r in records if r["phase"].startswith("walk_") and r["player_anim"] == "walk"]
        motion[tag]["noroi_walk"] = region_motion_stats(
            raw_dir / f"frames_{tag}", walking, "noroi", {"walk_left", "walk_right"}, width / 640
        )
        checks[f"noroi_21_clips_dynamic_frames_{width}"] = (
            bool(noroi["all_loaded"])
            and int(noroi["total_animations"]) == 21
            and int(noroi["total_frames"]) == expected_total_frames
            and int(noroi["total_frames"]) > 0
        )
        checks[f"noroi_115_frames_{width}"] = expected_total_frames == 115
        run_feet = {int(f["frame"]): float(f["foot_err_px"])
                    for f in noroi["animations"].get("run", {}).get("frames", [])}
        checks[f"noroi_run_ground_and_flight_{width}"] = (
            set(run_feet) == set(range(8))
            and all(-3 <= error <= 0 if i in (3, 7) else error == 0
                    for i, error in run_feet.items())
        )
        checks[f"noroi_walk_full_cycle_{width}"] = (
            walk_expected == 8
            and covers_full_cycle(meta, "noroi_walk", walk_expected)
            and all(
                {
                    int(r["player_frame"])
                    for r in walking
                    if abs(float(r["axis"]) - axis) < 1e-6
                    and abs(float(r["player_vel_x"]) - 175.0 * axis) <= 0.05
                }
                == set(range(walk_expected))
                for axis in (-0.5, 0.5)
            )
        )
        checks[f"noroi_walk_foot_aligned_{width}"] = (
            walk_expected == 8
            and set(feet) == set(range(walk_expected))
            and max(map(abs, feet.values())) == 0.0
            and bool(walking)
            and all(
                bool(r["player_on_floor"])
                and abs(float(r["player_pos"][1]) + feet[int(r["player_frame"])] - float(meta["floor_top_y"])) < 0.5
                for r in walking
            )
        )
        checks[f"motion_noroi_walk_{width}"] = bool(motion[tag]["noroi_walk"]["has_motion"])
        checks[f"noroi_run_speed_{width}"] = all(
            any(
                r["phase"] == phase
                and r["player_anim"] == "run"
                and abs(float(r["player_vel_x"]) - speed) <= 0.05
                for r in records
            )
            for phase, speed in (("run_left", -175.0), ("run_right", 175.0))
        )
        checks[f"noroi_run_flip_h_{width}"] = (
            any(r["phase"] == "run_left" and r["player_anim"] == "run" and bool(r["player_flip_h"]) for r in records)
            and any(r["phase"] == "run_right" and r["player_anim"] == "run" and not bool(r["player_flip_h"]) for r in records)
        )
        checks[f"continuous_route_{width}"] = (
            all(
                abs(float(a["player_pos"][0]) - float(b["player_pos"][0])) <= 175.0 / float(meta["fps"]) + 0.02
                for a, b in zip(records, records[1:] + records[:1])
            )
            and all(
                r["keeper_anim"] == "human_idle"
                and abs(float(r["keeper_pos"][1]) - float(meta["floor_top_y"])) <= 1.0
                for r in records
            )
        )
    all_pass = all(checks.values())

    summary = {
        "status": "PASS" if all_pass else "FAIL",
        "checks": checks,
        "audit": audit,
        "audit_1280": audit_1280,
        "captures": {
            "640x360": {k: v for k, v in meta_640.items() if k != "frames"},
            "1280x720": {k: v for k, v in meta_1280.items() if k != "frames"},
        },
        "motion_verification": motion,
        "outputs": {
            "stills": stills,
            "gif_640x360": str(gif_640),
            "gif_1280x720": str(gif_1280),
            "mp4_640x360": str(mp4_640),
            "mp4_1280x720": str(mp4_1280),
            "foot_alignment_zoom": str(foot_zoom),
        },
    }
    summary_path = out_dir / "summary.json"
    summary_path.write_text(json.dumps(summary, indent=2, ensure_ascii=False), encoding="utf-8")

    # Compact console report
    print(f"=== CAPTURE & AUDIT SUMMARY: {summary['status']} ===")
    for k, v in checks.items():
        print(f"  [{'OK' if v else 'FAIL'}] {k}")
    ps = audit["pair_summary"]
    print(
        f"  Noroi idle f0 foot={ps['noroi_idle_f0_foot_world_y']} | "
        f"Shilda human_idle f0 foot={ps['shilda_human_idle_f0_foot_world_y']} | "
        f"delta={ps['pair_foot_delta_px']} px | "
        f"full_h={ps['noroi_idle_f0_full_opaque_h_px']}/{ps['shilda_human_idle_f0_full_opaque_h_px']} px "
        f"(ratio={ps['full_opaque_height_ratio']})"
    )
    print(f"  Noroi anims: {audit['noroi']['total_animations']} ({audit['noroi']['total_frames']} frames)")
    print(f"  Keeper anims: {audit['keeper']['total_animations']} ({audit['keeper']['total_frames']} frames)")
    print(f"  Outputs: {out_dir}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
