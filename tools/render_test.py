"""Render selected frames of an .aseprite (mattt parser) to zoomed PNG stills and a quick sheet."""
from __future__ import annotations

import argparse
import re
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from aselib import AseDoc, upscale


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ase", required=True)
    ap.add_argument("--frames", required=True)
    ap.add_argument("--out-dir", required=True)
    ap.add_argument("--zoom", type=int, default=3)
    ap.add_argument("--sheet", default=None)
    ap.add_argument("--cols", type=int, default=6)
    ap.add_argument("--alias", default="", help="test-subset link fix, e.g. 155:4")
    args = ap.parse_args()

    alias = {}
    for part in args.alias.split(","):
        if ":" in part:
            a, b = part.split(":")
            alias[int(a)] = int(b)
    doc = AseDoc(args.ase, link_alias=alias)
    outdir = Path(args.out_dir)
    outdir.mkdir(parents=True, exist_ok=True)
    label = Path(args.ase).stem
    m = re.match(r"test_(\d+)", label)
    base_frame = int(m.group(1)) if m else 0
    nums = [int(x) for x in args.frames.split(",")]
    tiles = []
    for fi in nums:
        if fi < 0 or fi >= doc.n_frames:
            print(f"skip {fi}: file has {doc.n_frames} frames")
            continue
        rgb = doc.composite_rgb(fi)
        img = upscale(rgb, args.zoom)
        name = f"{label}_f{base_frame + fi:04d}.png"
        img.save(outdir / name)
        tiles.append((base_frame + fi, Image.fromarray(rgb)))
    print(f"wrote {len(tiles)} stills to {outdir}")
    if args.sheet and tiles:
        cols = args.cols
        rows = (len(tiles) + cols - 1) // cols
        tw, th = doc.width, doc.height
        pad, lab = 6, 18
        sheet = Image.new("RGB", (cols * (tw + pad) + pad, rows * (th + lab + pad) + pad), (10, 9, 18))
        draw = ImageDraw.Draw(sheet)
        try:
            font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
        except Exception:
            font = ImageFont.load_default()
        for i, (srcf, img) in enumerate(tiles):
            x = pad + (i % cols) * (tw + pad)
            y = pad + (i // cols) * (th + lab + pad)
            sheet.paste(img, (x, y))
            draw.text((x + 2, y + th + 2), f"f{srcf:04d}  {srcf * 0.042:5.2f}s  {doc.durations()[min(i, doc.n_frames - 1)]}ms", fill=(235, 220, 180), font=font)
        sheet.save(args.sheet)
        print(f"wrote quick sheet {args.sheet} {sheet.size}")


if __name__ == "__main__":
    main()
