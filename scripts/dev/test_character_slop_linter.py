#!/usr/bin/env python3
"""Unit tests for scripts/dev/character_slop_linter.py."""
import io
import json
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace

import numpy as np
from PIL import Image

DEV_DIR = Path(__file__).resolve().parent
ROOT = DEV_DIR.parents[1]
LINTER_PATH = DEV_DIR / "character_slop_linter.py"

sys.path.insert(0, str(DEV_DIR))
import character_slop_linter as linter  # noqa: E402


def make_ctex_bytes(img: Image.Image, logical=(96, 96), *, data_format=2,
                    version=1, magic=b"GST2", phys_override=None,
                    payload_override=None, trailing=b"") -> bytes:
    rgba = img.convert("RGBA")
    if payload_override is not None:
        data = payload_override
    else:
        buf = io.BytesIO()
        if data_format == 2:
            rgba.save(buf, "WEBP", lossless=True, quality=100, method=6, exact=True)
        else:
            rgba.save(buf, "PNG")
        data = buf.getvalue()
    pw, ph = phys_override or rgba.size
    head = magic + struct.pack("<IIIIi3I", version, logical[0], logical[1], 0x0D000000, -1, 0, 0, 0)
    return head + struct.pack("<IHHII", data_format, pw, ph, 0, 5) + struct.pack("<I", len(data)) + data + trailing


def make_noroi_sprite(size=(96, 96), color=(0x32, 0x2A, 0x39, 255)) -> Image.Image:
    arr = np.zeros((size[1], size[0], 4), dtype=np.uint8)
    # Solid standing silhouette matching Noroi feet_row=91, height=74 (y=18..91)
    arr[18:92, 38:58] = color
    return Image.fromarray(arr, "RGBA")


GATE_ARGS = SimpleNamespace(strict=True, allow_detach=False, allow_palette_mismatch=False)
NOROI_PNGS = sorted((linter.ASSETS / "noroi_motion").glob("*/*.png"))
NOROI_LUT = np.array([[int(c[i:i + 2], 16) for i in (1, 3, 5)]
                      for ramp in linter.CONFIG["noroi"]["ramps"].values() for c in ramp], dtype=np.uint8)


def noroi_gates(img, clip, index=0):
    m, colors = linter.measure(img, linter.CONFIG["noroi"])
    m.update(sheet_colors=len(colors), torso_jitter=0.0)
    return linter.gates("noroi", clip, m, GATE_ARGS, index)


def shifted(img, dy):
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img, (0, dy))
    return out


def speckle(arr):
    return linter.measure(Image.fromarray(arr), linter.CONFIG["noroi"])[0]["internal_speckle_ratio"]


def add_noise(arr, share, seed):
    """Salt-pepper noise in LUT colours over `share` of the opaque pixels (test input only)."""
    rng = np.random.default_rng(seed)
    out = arr.copy()
    mask = (out[..., 3] == 255) & (rng.random(out.shape[:2]) < share)
    out[mask, :3] = NOROI_LUT[rng.integers(0, len(NOROI_LUT), mask.sum())]
    return out


def add_dither(arr):
    """2x2 ordered dither: every fourth opaque pixel takes a far tone."""
    out = arr.copy()
    yy, xx = np.indices(out.shape[:2])
    mask = (out[..., 3] == 255) & (yy % 2 == 0) & (xx % 2 == 0)
    light = out[mask, :3].sum(axis=1, keepdims=True) > 300
    out[mask, :3] = np.where(light, [0x22, 0x15, 0x1E], [0xE4, 0xC7, 0xCA])
    return out


def clip_frames(clip):
    return [np.array(linter.load_png(p)) for p in sorted((linter.ASSETS / "noroi_motion" / clip).glob("*.png"))]


def volumes(clip):
    return np.array([(a[..., 3] > 0).sum() for a in clip_frames(clip)], dtype=float)


def head_x(arr):
    """Mean column of the art above row 30 (hair, face, collar)."""
    return float(np.nonzero(arr[:30, :, 3])[1].mean())


def run_cli(*extra_args: str) -> subprocess.CompletedProcess:
    return subprocess.run(
        [sys.executable, str(LINTER_PATH), *extra_args],
        capture_output=True,
        text=True,
        check=False,
    )


class TestCharacterSlopLinter(unittest.TestCase):
    def test_default_all_audits_69_shilda_and_107_noroi_png(self):
        proc = run_cli("--character", "all", "--json")
        self.assertIn(proc.returncode, (0, 1), proc.stderr)
        data = json.loads(proc.stdout)
        self.assertEqual(data["total"], 176)

        shilda = [r for r in data["frames"] if r["character"] == "shilda"]
        noroi = [r for r in data["frames"] if r["character"] == "noroi"]
        self.assertEqual(len(shilda), 69)
        self.assertEqual(len(noroi), 107)
        self.assertTrue(all(r["path"].endswith(".png") for r in noroi))

        clips = {}
        for r in noroi:
            clips[r["clip"]] = clips.get(r["clip"], 0) + 1
        self.assertEqual(len(clips), 21)
        self.assertEqual(clips["idle"], 8)
        self.assertEqual(clips["walk"], 8)
        self.assertEqual(clips["push"], 8)
        self.assertEqual(clips["attack2"], 6)
        self.assertEqual(clips["attack3"], 8)
        self.assertEqual(clips["carry_dash"], 3)
        self.assertEqual(clips["carry_jump"], 3)
        self.assertEqual(clips["carry_fall"], 3)
        self.assertEqual(clips["carry_land"], 3)

    def test_noroi_dir_input_matches_default_and_passes_every_gate(self):
        default_proc = run_cli("--character", "noroi", "--json")
        dir_proc = run_cli("--character", "noroi", "--input", str(linter.ASSETS / "noroi_motion"), "--json")
        self.assertEqual(default_proc.returncode, 0, default_proc.stderr)
        self.assertEqual(dir_proc.returncode, 0, dir_proc.stderr)

        d_default = json.loads(default_proc.stdout)
        d_dir = json.loads(dir_proc.stdout)
        self.assertEqual(d_default["total"], 107)
        self.assertEqual(d_dir["total"], 107)

        key = lambda r: (r["clip"], r["frame"])
        self.assertEqual(
            sorted(d_default["frames"], key=key),
            sorted(d_dir["frames"], key=key),
        )

    def test_decode_ctex_round_trips_real_noroi_frame(self):
        png_img = linter.load_png(linter.ASSETS / "noroi_motion/idle/00.png")
        with tempfile.TemporaryDirectory(prefix="trr_linter_round_") as tmp:
            path = Path(tmp) / "00.ctex"
            path.write_bytes(make_ctex_bytes(png_img))
            ctex_img = linter.decode_ctex(path)
        self.assertEqual(ctex_img.size, (96, 96))
        self.assertTrue(np.array_equal(np.asarray(ctex_img), np.asarray(png_img)))

    def test_noroi_overrides_do_not_loosen_shilda(self):
        self.assertEqual(linter.rules_for("shilda"), linter.RULES)
        self.assertEqual(linter.rules_for("noroi")["max_sheet_colors"], 41)
        noroi = linter.rules_for("noroi")
        self.assertEqual((noroi["neon_saturation"], noroi["neon_value"], noroi["max_neon_ratio"]), (0.70, 0.0, 0.0))
        self.assertEqual(noroi["max_speckle_ratio"], 0.20)

    def test_only_listed_flight_frames_may_leave_the_floor(self):
        frame = make_noroi_sprite()
        lifted = Image.new("RGBA", frame.size, (0, 0, 0, 0))
        lifted.paste(frame, (0, -2))
        m, _ = linter.measure(lifted, linter.CONFIG["noroi"])
        m.update(sheet_colors=1, torso_jitter=0.0)
        args = SimpleNamespace(strict=False, allow_detach=False, allow_palette_mismatch=False)
        self.assertEqual(linter.gates("noroi", "run", m, args, 3)["G7-FEET"], "PASS")
        self.assertEqual(linter.gates("noroi", "run", m, args, 2)["G7-FEET"], "FAIL")
        self.assertEqual(linter.gates("noroi", "walk", m, args, 3)["G7-FEET"], "FAIL")

    def test_g7_flight_frames_must_stay_within_three_pixels_of_the_floor(self):
        frame = linter.load_png(linter.ASSETS / "noroi_motion/run/03.png")
        base = linter.measure(frame, linter.CONFIG["noroi"])[0]["feet_row"]
        for clip in ("run", "carry_run"):
            for index in (3, 7):
                for row in (88, 89, 90):
                    self.assertEqual(noroi_gates(shifted(frame, row - base), clip, index)["G7-FEET"], "PASS", (clip, index, row))
                for row in (87, 84, 91):
                    self.assertEqual(noroi_gates(shifted(frame, row - base), clip, index)["G7-FEET"], "FAIL", (clip, index, row))
        # Row 1 leaves only a sliver of art, so drive the gate with the metric itself.
        m, _ = linter.measure(frame, linter.CONFIG["noroi"])
        m.update(sheet_colors=1, torso_jitter=0.0, feet_row=1)
        self.assertEqual(linter.gates("noroi", "run", m, GATE_ARGS, 3)["G7-FEET"], "FAIL")
        # Real jumps keep their free height.
        self.assertEqual(noroi_gates(shifted(frame, 84 - base), "jump", 1)["G7-FEET"], "PASS")

    def test_g4_one_saturated_pixel_fails_noroi(self):
        clean = np.array(linter.load_png(linter.ASSETS / "noroi_motion/idle/00.png"))
        self.assertEqual(noroi_gates(Image.fromarray(clean), "idle")["G4-NEON"], "PASS")
        for value in (240, 200, 80):  # S = 0.75 at bright, middle and dark values
            bad = clean.copy()
            bad[60, 48] = (value, value // 4, value // 4, 255)
            self.assertEqual(noroi_gates(Image.fromarray(bad), "idle")["G4-NEON"], "FAIL", value)

    def test_g6_threshold_separates_clean_art_from_noise_and_dither(self):
        limit = linter.rules_for("noroi")["max_speckle_ratio"]
        frames = [np.array(linter.load_png(p)) for p in NOROI_PNGS]
        clean = [speckle(a) for a in frames]
        salt = [speckle(add_noise(a, 0.25, seed)) for seed, a in enumerate(frames)]
        dither = [speckle(add_dither(a)) for a in frames]
        self.assertEqual(len(frames), 107)
        self.assertLess(max(clean), limit)
        self.assertGreater(min(salt), limit)
        self.assertGreater(min(dither), limit)
        for bad in (add_noise(frames[0], 0.25, 0), add_dither(frames[0])):
            self.assertEqual(noroi_gates(Image.fromarray(bad), "idle")["G6-ORPHAN"], "FAIL")
        # Light noise hides below a per-frame limit but moves the whole set.
        self.assertLess(np.mean(clean), 0.13)
        self.assertGreater(np.mean([speckle(add_noise(a, 0.05, s)) for s, a in enumerate(frames)]), 0.13)

    def test_source_png_candidates_and_dirs_still_supported(self):
        with tempfile.TemporaryDirectory(prefix="trr_linter_png_") as tmp:
            root = Path(tmp)
            # Single 96x96 Noroi PNG candidate
            noroi_png = root / "noroi_run_00.png"
            make_noroi_sprite().save(noroi_png, format="PNG")
            proc = run_cli("--character", "noroi", "--input", str(noroi_png), "--json")
            self.assertIn(proc.returncode, (0, 1), proc.stderr)
            d = json.loads(proc.stdout)
            self.assertEqual(d["total"], 1)
            self.assertEqual(d["frames"][0]["clip"], "run")
            self.assertEqual(d["frames"][0]["metrics"]["feet_row"], 91)

            # 2-frame horizontal PNG strip
            strip = Image.new("RGBA", (192, 96), (0, 0, 0, 0))
            cell = make_noroi_sprite()
            strip.paste(cell, (0, 0))
            strip.paste(cell, (96, 0))
            strip_path = root / "noroi_walk_attack.png"
            strip.save(strip_path, format="PNG")
            proc = run_cli("--character", "noroi", "--input", str(strip_path), "--json")
            self.assertIn(proc.returncode, (0, 1), proc.stderr)
            d = json.loads(proc.stdout)
            self.assertEqual(d["total"], 2)
            self.assertEqual(d["frames"][0]["clip"], "attack")

            # Single 104x128 Shilda PNG candidate
            shilda_png = root / "shilda_observe.png"
            arr = np.zeros((128, 104, 4), dtype=np.uint8)
            arr[34:123, 40:64] = (0x26, 0x1A, 0x25, 255)
            Image.fromarray(arr, "RGBA").save(shilda_png, format="PNG")
            proc = run_cli("--character", "shilda", "--input", str(shilda_png), "--json")
            self.assertIn(proc.returncode, (0, 1), proc.stderr)
            d = json.loads(proc.stdout)
            self.assertEqual(d["total"], 1)
            self.assertEqual(d["frames"][0]["character"], "shilda")

            # Pure-PNG directory tree
            png_tree = root / "png_tree" / "idle"
            png_tree.mkdir(parents=True)
            cell.save(png_tree / "00.png", format="PNG")
            cell.save(png_tree / "01.png", format="PNG")
            proc = run_cli("--character", "noroi", "--input", str(root / "png_tree"), "--json")
            self.assertIn(proc.returncode, (0, 1), proc.stderr)
            d = json.loads(proc.stdout)
            self.assertEqual(d["total"], 2)
            self.assertEqual([r["frame"] for r in d["frames"]], [0, 1])

    def test_single_ctex_candidate_and_nearest_sampling(self):
        with tempfile.TemporaryDirectory(prefix="trr_linter_ctex_") as tmp:
            root = Path(tmp)
            hi = Image.new("RGBA", (229, 229), (0, 0, 0, 0))
            arr = np.zeros((229, 229, 4), dtype=np.uint8)
            arr[44:219, 90:138] = (0x32, 0x2A, 0x39, 255)
            hi = Image.fromarray(arr, "RGBA")
            ctex_path = root / "run_00.ctex"
            ctex_path.write_bytes(make_ctex_bytes(hi, logical=(96, 96)))

            decoded = linter.decode_ctex(ctex_path)
            expected = hi.resize((96, 96), linter.NEAREST)
            self.assertTrue(np.array_equal(np.asarray(decoded), np.asarray(expected)))

            proc = run_cli("--character", "noroi", "--input", str(ctex_path), "--json")
            self.assertIn(proc.returncode, (0, 1), proc.stderr)
            d = json.loads(proc.stdout)
            self.assertEqual(d["total"], 1)
            self.assertEqual(d["frames"][0]["clip"], "run")

    def test_rejects_missing_frame_in_tres_even_when_gallery_png_exists(self):
        with tempfile.TemporaryDirectory(prefix="trr_linter_missing_") as tmp:
            proj = Path(tmp)
            (proj / "project.godot").write_text("[application]\n", encoding="utf-8")
            idle_dir = proj / "assets/characters/noroi_motion/idle"
            idle_dir.mkdir(parents=True)
            cell = make_noroi_sprite()
            # Gallery 00.png exists, 01.ctex exists, but 00.ctex is MISSING!
            cell.save(idle_dir / "00.png", format="PNG")
            (idle_dir / "01.ctex").write_bytes(make_ctex_bytes(cell, logical=(96, 96)))
            tres = proj / "assets/characters/noroi.tres"
            tres.write_text(
                '[gd_resource type="SpriteFrames" load_steps=3 format=3]\n'
                '[ext_resource type="CompressedTexture2D" path="res://assets/characters/noroi_motion/idle/00.ctex" id="idle_00"]\n'
                '[ext_resource type="CompressedTexture2D" path="res://assets/characters/noroi_motion/idle/01.ctex" id="idle_01"]\n'
                '[resource]\n'
                'animations = [{"frames": [{"duration": 1.0, "texture": ExtResource("idle_00")}, '
                '{"duration": 1.0, "texture": ExtResource("idle_01")}], "loop": true, "name": &"idle", "speed": 9.0}]\n',
                encoding="utf-8",
            )
            proc = run_cli("--character", "noroi", "--input", str(tres), "--json")
            self.assertEqual(proc.returncode, 2)
            self.assertIn("missing frame", proc.stderr)

            # Directory mode must also reject missing 00.ctex instead of falling back to gallery 00.png
            proc_dir = run_cli("--character", "noroi", "--input", str(proj / "assets/characters/noroi_motion"), "--json")
            self.assertEqual(proc_dir.returncode, 2)
            self.assertIn("missing or non-contiguous", proc_dir.stderr)

    def test_rejects_non_contiguous_clip_and_null_tres_texture(self):
        with tempfile.TemporaryDirectory(prefix="trr_linter_gap_") as tmp:
            root = Path(tmp)
            run_dir = root / "run"
            run_dir.mkdir()
            cell = make_noroi_sprite()
            (run_dir / "00.ctex").write_bytes(make_ctex_bytes(cell, logical=(96, 96)))
            (run_dir / "02.ctex").write_bytes(make_ctex_bytes(cell, logical=(96, 96)))
            proc = run_cli("--character", "noroi", "--input", str(root), "--json")
            self.assertEqual(proc.returncode, 2)
            self.assertIn("missing or non-contiguous", proc.stderr)

            tres = root / "broken.tres"
            tres.write_text(
                '[gd_resource type="SpriteFrames" load_steps=1 format=3]\n'
                '[resource]\n'
                'animations = [{"frames": [{"duration": 1.0, "texture": null}], "loop": true, "name": &"idle", "speed": 9.0}]\n',
                encoding="utf-8",
            )
            proc_tres = run_cli("--character", "noroi", "--input", str(tres), "--json")
            self.assertEqual(proc_tres.returncode, 2)
            self.assertIn("invalid frame texture", proc_tres.stderr)

    def test_rejects_corrupt_ctex_and_png_files(self):
        cell = make_noroi_sprite()
        valid_bytes = make_ctex_bytes(cell, logical=(96, 96))
        cases = {
            "empty.ctex": b"",
            "bad_magic.ctex": make_ctex_bytes(cell, magic=b"NOPE"),
            "bad_ver.ctex": make_ctex_bytes(cell, version=2),
            "bad_fmt.ctex": make_ctex_bytes(cell, data_format=9),
            "truncated.ctex": valid_bytes[:-10],
            "trailing.ctex": make_ctex_bytes(cell, trailing=b"\x00\x01"),
            "corrupt_webp.ctex": make_ctex_bytes(cell, payload_override=b"RIFF\x10\x00\x00\x00WEBPbadbytes"),
            "phys_mismatch.ctex": make_ctex_bytes(cell, phys_override=(100, 100)),
            "wrong_logical.ctex": make_ctex_bytes(cell, logical=(64, 64)),
            "png_as_ctex.ctex": b"\x89PNG\r\n\x1a\n" + b"\x00" * 64,
            "corrupt.png": b"\x89PNG\r\n\x1a\ncorruptdata",
        }
        with tempfile.TemporaryDirectory(prefix="trr_linter_corrupt_") as tmp:
            root = Path(tmp)
            for name, payload in cases.items():
                p = root / name
                p.write_bytes(payload)
                proc = run_cli("--character", "noroi", "--input", str(p), "--json")
                self.assertEqual(proc.returncode, 2, f"{name} should exit 2, got {proc.returncode}: {proc.stderr}")

    def test_real_noroi_tres_missing_canonical_clip_rejected(self):
        with tempfile.TemporaryDirectory(prefix="trr_linter_canon_") as tmp:
            proj = Path(tmp)
            (proj / "project.godot").write_text("[application]\n", encoding="utf-8")
            idle_dir = proj / "assets/characters/noroi_motion/idle"
            idle_dir.mkdir(parents=True)
            shutil.copy2(linter.ASSETS / "noroi_motion/idle/00.png", idle_dir / "00.png")
            tres = proj / "assets/characters/noroi.tres"
            tres.write_text(
                '[gd_resource type="SpriteFrames" load_steps=2 format=3]\n'
                '[ext_resource type="CompressedTexture2D" path="res://assets/characters/noroi_motion/idle/00.png" id="idle_00"]\n'
                '[resource]\n'
                'animations = [{"frames": [{"duration": 1.0, "texture": ExtResource("idle_00")}], "loop": true, "name": &"idle", "speed": 9.0}]\n',
                encoding="utf-8",
            )
            with self.assertRaises(ValueError) as ctx:
                linter.noroi_tres_entries(tres, require_canonical=True)
            self.assertIn("missing canonical Noroi clips", str(ctx.exception))


class TestNoroiMotionRegressions(unittest.TestCase):
    """Bounds from the V3 critic sign-off: planted boots, steady volume, centred run head."""

    def test_idle_boots_never_move(self):
        for clip in ("idle", "carry_idle"):
            soles = [np.where(a[90:92, :, 3:] > 0, a[90:92], 0) for a in clip_frames(clip)]
            self.assertEqual(len(soles), 8)
            for i, sole in enumerate(soles):
                self.assertTrue(np.array_equal(sole, soles[0]), f"{clip}/{i:02}")

    def test_neighbouring_frames_keep_their_volume(self):
        for clip in ("idle", "carry_idle", "walk", "run", "carry_run"):
            v = volumes(clip)
            step = np.abs(np.roll(v, -1) / v - 1)  # wraps f7 -> f0
            self.assertLessEqual(step.max(), 0.08, f"{clip}: {np.round(step, 3)}")

    def test_walk_and_run_match_idle_volume(self):
        idle = volumes("idle").mean()
        for clip in ("walk", "run"):
            self.assertLessEqual(abs(volumes(clip).mean() / idle - 1), 0.08, clip)

    def test_run_head_stays_over_the_cell_centre(self):
        for clip in ("run", "carry_run"):
            for i, a in enumerate(clip_frames(clip)):
                self.assertLessEqual(abs(head_x(a) - 48), 5, f"{clip}/{i:02}")


if __name__ == "__main__":
    unittest.main()
