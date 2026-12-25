#!/usr/bin/env python3
"""Phase 8 tests: DS-01 icon identity + binary mirror integrity.

Covers ICON-01 (identity, small-size and circular-crop legibility,
adaptive safe zone, determinism, no default Flutter mark) and
BIN-01 (mirrors cover every binary, restore is byte-identical,
tampering and unmirrored binaries are detected).

    python3 tool/test_icons_binaries.py
"""

from __future__ import annotations

import contextlib
import hashlib
import io
import json
import math
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import generate_icons as gi  # noqa: E402
import restore_binaries as rb  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
FLUTTER_BLUES = {(0x54, 0xC5, 0xF8), (0x29, 0xB6, 0xF6), (0x01, 0x57, 0x9B)}


def pixels(path: Path):
    w, h, rgba = gi.read_png_rgba(path)
    return w, h, [tuple(rgba[i:i + 4]) for i in range(0, len(rgba), 4)]


def near(px, color, tol=24):
    return all(abs(px[c] - color[c]) <= tol for c in range(3))


def has_color(pxs, color, tol=24):
    return any(near(px, color, tol) and px[3] > 200 for px in pxs)


class IconIdentityTest(unittest.TestCase):
    def test_all_generated_files_exist_with_right_dimensions(self):
        self.assertEqual(len(gi.ICONS), 40)
        for rel, size, _variant in gi.ICONS:
            self.assertEqual(gi.png_dimensions(ROOT / rel), (size, size), rel)

    def test_full_icon_is_ds01_identity_not_flutter_mark(self):
        _w, _h, pxs = pixels(
            ROOT / "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png")
        self.assertTrue(has_color(pxs, gi.GREEN), "deep-green field")
        self.assertTrue(has_color(pxs, gi.PAPER), "warm-paper pages")
        self.assertTrue(has_color(pxs, gi.GILT_LIGHT), "gilt star")
        self.assertTrue(has_color(pxs, gi.GILT), "gilt cover/frame")
        for px in pxs:
            self.assertNotIn(px[:3], FLUTTER_BLUES)

    def test_small_sizes_stay_legible(self):
        # 48px launcher size and 20px iOS notification size: the
        # green field, paper book and gilt star must all survive.
        for rel in ("android/app/src/main/res/mipmap-mdpi/ic_launcher.png",
                    "ios/Runner/Assets.xcassets/AppIcon.appiconset/"
                    "Icon-App-20x20@1x.png"):
            _w, _h, pxs = pixels(ROOT / rel)
            self.assertTrue(has_color(pxs, gi.GREEN, tol=32), rel)
            self.assertTrue(has_color(pxs, gi.PAPER, tol=40), rel)
            self.assertTrue(has_color(pxs, gi.GILT_LIGHT, tol=48), rel)

    def test_circular_crop_keeps_the_mark(self):
        # Mockup check (DS-01 v4): 72px icon under a circular mask.
        w, _h, pxs = pixels(
            ROOT / "android/app/src/main/res/mipmap-hdpi/ic_launcher.png")
        inside = [px for i, px in enumerate(pxs)
                  if (i % w - w / 2) ** 2 + (i // w - w / 2) ** 2
                  <= (w / 2) ** 2]
        self.assertTrue(has_color(inside, gi.PAPER, tol=40))
        self.assertTrue(has_color(inside, gi.GILT_LIGHT, tol=48))

    def test_adaptive_foreground_inside_safe_zone(self):
        # Every opaque foreground pixel must sit inside the adaptive
        # safe-zone circle (diameter 66/108 of the layer), so no mask
        # shape (circle/squircle/rounded square) can crop the mark.
        w, _h, pxs = pixels(
            ROOT / "android/app/src/main/res/mipmap-xhdpi/"
                   "ic_launcher_foreground.png")
        self.assertEqual(pxs[0][3], 0, "transparent corner")
        limit = 0.34 * w  # safe radius 33/108 ~= 0.306, plus AA slack
        for i, px in enumerate(pxs):
            if px[3] > 16:
                dist = math.hypot(i % w - w / 2, i // w - w / 2)
                self.assertLessEqual(dist, limit, f"pixel {i} outside safe zone")

    def test_monochrome_is_white_silhouette(self):
        _w, _h, pxs = pixels(
            ROOT / "android/app/src/main/res/mipmap-xhdpi/"
                   "ic_launcher_monochrome.png")
        opaque = [px for px in pxs if px[3] > 200]
        self.assertTrue(opaque)
        self.assertTrue(all(px[:3] == (255, 255, 255) for px in opaque))

    def test_store_assets_opaque(self):
        for rel, size in (("store-assets/icon-512.png", 512),
                          ("store-assets/icon-1024.png", 1024)):
            w, h, pxs = pixels(ROOT / rel)
            self.assertEqual((w, h), (size, size))
            self.assertTrue(all(px[3] == 255 for px in pxs), rel)

    def test_generation_is_deterministic(self):
        self.assertEqual(gi.png_bytes(96, "full"), gi.png_bytes(96, "full"))
        self.assertEqual(gi.png_bytes(108, "foreground"),
                         gi.png_bytes(108, "foreground"))


class BinaryMirrorTest(unittest.TestCase):
    def test_manifest_covers_every_binary_in_repo(self):
        manifest = rb.load_manifest(ROOT)
        self.assertEqual({e["path"] for e in manifest["files"]},
                         set(rb.find_binary_files(ROOT)))
        # 40 generated DS-01 icons + the King Fahd Complex Hafs font
        # (assets/fonts/uthmanic_hafs_v20.ttf, D-02, added with the
        # Phase 2 content seed).
        self.assertEqual(len(manifest["files"]), 41)

    def test_check_passes_on_repo(self):
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rb.check(ROOT, require_present=True), 0)

    def _temp_mirror_copy(self) -> Path:
        tmp = Path(tempfile.mkdtemp(prefix="qc-mirrors-"))
        self.addCleanup(shutil.rmtree, tmp, True)
        shutil.copytree(ROOT / rb.MIRROR_DIR, tmp / rb.MIRROR_DIR)
        return tmp

    def test_restore_round_trip_byte_identical(self):
        tmp = self._temp_mirror_copy()
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rb.restore(tmp), 0)
        manifest = json.loads(
            (tmp / rb.MIRROR_DIR / rb.MANIFEST_NAME).read_text())
        for entry in manifest["files"]:
            restored = (tmp / entry["path"]).read_bytes()
            self.assertEqual(hashlib.sha256(restored).hexdigest(),
                             entry["sha256"], entry["path"])
            self.assertEqual(restored, (ROOT / entry["path"]).read_bytes(),
                             entry["path"])

    def test_tampered_mirror_detected(self):
        tmp = self._temp_mirror_copy()
        mirror = next((tmp / rb.MIRROR_DIR).rglob("*.b64"))
        text = mirror.read_text()
        mirror.write_text(("A" if text[0] != "A" else "B") + text[1:])
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rb.check(tmp), 1)
            self.assertEqual(rb.restore(tmp), 1)

    def test_tampered_binary_detected(self):
        tmp = self._temp_mirror_copy()
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rb.restore(tmp), 0)
        manifest = rb.load_manifest(tmp)
        victim = tmp / manifest["files"][0]["path"]
        data = bytearray(victim.read_bytes())
        data[-1] ^= 0xFF
        victim.write_bytes(bytes(data))
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rb.check(tmp, require_present=True), 1)

    def test_unmirrored_binary_detected(self):
        tmp = self._temp_mirror_copy()
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rb.restore(tmp), 0)
        (tmp / "surprise.png").write_bytes(b"\x89PNG\r\n\x1a\n\x00\x01")
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(rb.check(tmp), 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
