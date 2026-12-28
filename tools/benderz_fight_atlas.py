#!/usr/bin/env python3
"""Pack the four Benderz element fighters into sprite sheets for the fight screen.

Reads out/benderz_<element>_fighter.aseprite for earth, fire, water and air, runs
every frame through the shadow pass (tools/benderz_hd.py: the body becomes a near-black
silhouette with a thin element-colour rim and a soft aura, and the effect pixels keep
their smooth 2x upscale with a bloom glow), packs every frame into an 8-column sheet, writes
fight/assets/<element>.png and writes fight/assets/atlas.js with the frame ranges
and cell facts (cell size and pivot are in logical pixels, scale = source pixels
per logical pixel).

Usage: tools/benderz_fight_atlas.py
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from aselib import AseDoc  # noqa: E402
import benderz_defs as D  # noqa: E402
import benderz_extra as X  # noqa: E402
import benderz_hd as HD  # noqa: E402

OUT_DIR = ROOT / "fight" / "assets"
COLS = 8
ELEMENTS = ("earth", "fire", "water", "air")

# Aseprite tag -> short animation id used by the game.
TAG_ANIMS = {
    "IDLE": "idle", "RUN": "run", "ATTACK 1": "attack1", "ATTACK 2": "attack2",
    "ATTACK 3": "attack3", "BLOCK": "block", "TAKE HIT": "hit", "GOING UP": "jump_up",
    "GOING DOWN": "jump_down", "DEATH": "death", "WIN": "win",
    "HIGH KICK": "kick_high", "FRONT KICK": "kick_front", "BACK KICK": "kick_back",
    "SWEEP KICK": "kick_sweep", "SPIN JUMP KICK": "kick_spinjump",
    "FRONT JUMP KICK": "kick_frontjump", "LOW KICK": "kick_low",
    "HIGH KNEE KICK": "kick_highknee", "KNEE KICK": "kick_knee",
    "SHORT JUMP KICK": "kick_shortjump",
}
KICK_ANIMS = ("kick_high", "kick_front", "kick_back", "kick_sweep", "kick_spinjump",
              "kick_frontjump", "kick_low", "kick_highknee", "kick_knee", "kick_shortjump")
MOVE_ANIMS = ("m1", "m2", "m3", "m4")


def anim_id(tag: str, element: str) -> str:
    if tag in TAG_ANIMS:
        return TAG_ANIMS[tag]
    if tag == f"{element.upper()} 1":
        return "m1"
    if tag == f"{element.upper()} 2":
        return "m2"
    if tag == f"{element.upper()} 3":
        return "m3"
    if tag == f"{element.upper()} 4":
        return "m4"
    raise SystemExit(f"unexpected tag {tag!r} in {element}")


def build() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    base = {"cellW": HD.CROP_W, "cellH": HD.CROP_H, "pivotX": HD.PIVOT_X,
            "baseline": HD.BASELINE, "cols": COLS, "scale": HD.HD_SCALE}
    meta = dict(base, elements={})
    for element in ELEMENTS:
        ase_path = D.VARIANTS[element]["fighter"]
        doc = AseDoc(ase_path)
        if (doc.width, doc.height) != (D.CELL_W, D.CELL_H):
            raise SystemExit(f"{element}: bad cell size {doc.width}x{doc.height}")
        n = doc.n_frames
        rows = math.ceil(n / COLS)
        sheet = np.zeros((rows * HD.CELL_H, COLS * HD.CELL_W, 4), dtype=np.uint8)
        fx_colours = set(X.PALETTES[element][1].values())
        accent = HD.ACCENT[element]
        hd_frames = []
        for i in range(n):
            frame = HD.crop_cell(doc.layer_rgba(i, 0)).repeat(HD.HD_SCALE, 0).repeat(HD.HD_SCALE, 1)   # full colour, crisp pixels
            if frame.shape != (HD.CELL_H, HD.CELL_W, 4):
                raise SystemExit(f"{element} frame {i}: bad HD cell shape {frame.shape}")
            hd_frames.append(frame)
            cx, cy = (i % COLS) * HD.CELL_W, (i // COLS) * HD.CELL_H
            sheet[cy:cy + HD.CELL_H, cx:cx + HD.CELL_W] = frame
        png = OUT_DIR / f"{element}.png"
        Image.fromarray(sheet, "RGBA").save(png, optimize=True)

        # Read the PNG back and check every frame is byte-exact with the HD frames.
        back = np.asarray(Image.open(png).convert("RGBA"))
        if not np.array_equal(back, sheet):
            raise SystemExit(f"{element}: saved PNG does not match the HD frames")
        if any(not np.array_equal(back[(i // COLS) * HD.CELL_H:(i // COLS + 1) * HD.CELL_H,
                                       (i % COLS) * HD.CELL_W:(i % COLS + 1) * HD.CELL_W], hd_frames[i])
               for i in range(n)):
            raise SystemExit(f"{element}: HD frames are not packed where atlas.js says they are")

        anims = {}
        for t in doc.tag_info():
            aid = anim_id(t["name"], element)
            anims[aid] = [t["from"], t["to"] - t["from"] + 1]
        missing = [a for a in ("idle", "run", "attack1", "attack2", "attack3", "block", "hit",
                               "jump_up", "jump_down", "death", "win") + KICK_ANIMS + MOVE_ANIMS
                   if a not in anims]
        if missing:
            raise SystemExit(f"{element}: missing animations {missing}")
        meta["elements"][element] = dict(base, sheet=f"assets/{element}.png", frames=n, rows=rows, anims=anims)
        print(f"[{element}] {n} frames -> {png.relative_to(ROOT)} "
              f"({sheet.shape[1]}x{sheet.shape[0]}, {png.stat().st_size / 1024:.0f} KiB)")

    js = "// Generated by tools/benderz_fight_atlas.py. Do not edit by hand.\n"
    js += "window.BENDERZ_ATLAS = " + json.dumps(meta, indent=2) + ";\n"
    (OUT_DIR / "atlas.js").write_text(js, encoding="utf-8")
    print(f"wrote {(OUT_DIR / 'atlas.js').relative_to(ROOT)}")


if __name__ == "__main__":
    build()
