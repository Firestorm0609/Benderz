"""Decode the finished .aseprite and write the animated GIF preview and contact sheet.

The decoded layers are the source of truth: the GIF and sheet show what the saved file contains.
GIF timing: GIF stores centiseconds, so frames use 40/40/40/40/50 ms in a five-frame cycle.
That averages exactly 42 ms and totals 55.02 s over 1310 frames.
"""
from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from aselib import AseDoc

SHEET_FRAMES = [
    (20, "TITLE - TWO WORLDS"),
    (110, "SEAM / HEROES"),
    (162, "BAND WIPE"),
    (178, "ARENA FACE-OFF"),
    (232, "NARUTO TRASH TALK"),
    (300, "YUGI TRASH TALK"),
    (382, "HAND SEAL / CHAKRA"),
    (396, "IMPACT - SEAL SNAP"),
    (412, "CLONES BURST OUT"),
    (462, "SMOKE CHAIN"),
    (494, "x200 CLONES"),
    (530, "SWARM HIT"),
    (575, "SWARM ORBITERS"),
    (620, "SWARM FROM ABOVE"),
    (660, "SWARM PRESSURE"),
    (700, "FINAL STRIKE"),
    (716, "SHIELD PUSH"),
    (738, "I PLAY A CARD"),
    (760, "CARD HOVERS"),
    (772, "CARD SPINS"),
    (790, "CARD DESCENDS"),
    (800, "IMPACT - CARD SLAM"),
    (822, "PILLAR GROWS"),
    (858, "DARK MAGICIAN BANNER"),
    (900, "MAGICIAN RISES"),
    (966, "DARK MAGICIAN"),
    (1034, "STAFF CHARGES"),
    (1050, "IMPACT - BLAST RELEASE"),
    (1074, "NOVA EXPANDS"),
    (1112, "CLONES VAPORISE"),
    (1150, "BLAST FADES"),
    (1196, "SMOKE CLEARS / DROP"),
    (1214, "NARUTO FALLS"),
    (1228, "IMPACT - LANDING"),
    (1245, "STUNNED, DUST SETTLES"),
    (1309, "TO BE CONTINUED"),
]


def font(size: int, bold: bool = False):
    paths = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
    ]
    for p in paths:
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ase", required=True)
    ap.add_argument("--gif", required=True)
    ap.add_argument("--sheet", required=True)
    ap.add_argument("--skip-gif", action="store_true")
    args = ap.parse_args()

    t0 = time.time()
    doc = AseDoc(args.ase)
    n = doc.n_frames
    W, H = doc.width, doc.height
    print(f"decoded source: {n} frames, {W}x{H}, {len(doc.layers)} layers, tags={doc.tag_info()}")

    frames_rgb = []
    union = np.empty(0, dtype=np.uint32)
    for fi in range(n):
        rgb = doc.composite_rgb(fi)
        frames_rgb.append(rgb)
        packed = (rgb[..., 0].astype(np.uint32) << 16) | (rgb[..., 1].astype(np.uint32) << 8) | rgb[..., 2].astype(np.uint32)
        union = np.union1d(union, np.unique(packed))
        if (fi + 1) % 200 == 0:
            print(f"  composited {fi + 1}/{n} frames, {len(union)} unique colours, {time.time() - t0:.1f}s")
    print(f"composited all {n} frames in {time.time() - t0:.1f}s; unique RGB colours = {len(union)}")
    if len(union) > 256:
        raise SystemExit(f"too many colours for a lossless GIF palette: {len(union)}")

    # ---- animated GIF with a single global palette ----
    if not args.skip_gif:
        gif_path = Path(args.gif)
        gif_path.parent.mkdir(parents=True, exist_ok=True)
        cols = union
        pal_flat = []
        for c in cols:
            pal_flat.extend(((int(c) >> 16) & 255, (int(c) >> 8) & 255, int(c) & 255))
        pal_flat.extend([0] * (768 - len(pal_flat)))
        pil_frames = []
        durations = []
        for fi, rgb in enumerate(frames_rgb):
            packed = (rgb[..., 0].astype(np.uint32) << 16) | (rgb[..., 1].astype(np.uint32) << 8) | rgb[..., 2].astype(np.uint32)
            idx = np.searchsorted(cols, packed)
            # verify exact mapping
            if not np.array_equal(cols[idx], packed):
                raise SystemExit(f"palette mapping mismatch at frame {fi}")
            im = Image.fromarray(idx.astype(np.uint8), mode="P")
            im.putpalette(pal_flat)
            pil_frames.append(im)
            durations.append(40 if (fi % 5) < 4 else 50)
        pil_frames[0].save(
            gif_path,
            format="GIF",
            save_all=True,
            append_images=pil_frames[1:],
            duration=durations,
            loop=0,
            disposal=1,
            optimize=False,
        )
        print(f"wrote GIF {gif_path} ({gif_path.stat().st_size / 1048576:.2f} MiB), timing cycle 40/40/40/40/50 ms, total {sum(durations)} ms")

    # ---- contact sheet ----
    sheet_path = Path(args.sheet)
    sheet_path.parent.mkdir(parents=True, exist_ok=True)
    cols_n, rows_n = 6, 6
    pad, label_h, header_h = 8, 30, 62
    tw, th = W, H
    sheet_w = cols_n * tw + (cols_n + 1) * pad
    sheet_h = header_h + rows_n * (th + label_h + pad) + pad
    sheet = Image.new("RGB", (sheet_w, sheet_h), (10, 9, 18))
    draw = ImageDraw.Draw(sheet)
    f_head = font(21, bold=True)
    f_sub = font(12)
    f_lab = font(12, bold=True)
    f_small = font(11)
    draw.text((pad + 2, 10), "NARUTO VS YUGI MUTO  -  CHAPTER 1 OF 3", fill=(255, 213, 110), font=f_head)
    draw.text((pad + 2, 38), "180 x 320  |  1310 frames  |  42 ms/frame (55.02 s)  |  12 layers  |  gold chakra vs purple magic  |  Lua-drawn pixel art",
              fill=(200, 190, 220), font=f_sub)
    draw.rectangle([pad, header_h - 6, sheet_w - pad, header_h - 5], fill=(120, 90, 160))
    for i, (srcf, caption) in enumerate(SHEET_FRAMES):
        cx = pad + (i % cols_n) * (tw + pad)
        cy = header_h + (i // cols_n) * (th + label_h + pad)
        sheet.paste(Image.fromarray(frames_rgb[srcf]), (cx, cy))
        draw.rectangle([cx - 1, cy - 1, cx + tw, cy + th], outline=(62, 56, 92))
        draw.text((cx + 1, cy + th + 3), f"f{srcf:04d}  {srcf * 0.042:5.2f}s", fill=(255, 213, 110), font=f_lab)
        draw.text((cx + 1, cy + th + 16), caption, fill=(214, 205, 232), font=f_small)
    sheet.save(sheet_path)
    print(f"wrote contact sheet {sheet_path} {sheet.size} ({sheet_path.stat().st_size / 1048576:.2f} MiB), {len(SHEET_FRAMES)} tiles")
    print(f"done in {time.time() - t0:.1f}s")


if __name__ == "__main__":
    main()
