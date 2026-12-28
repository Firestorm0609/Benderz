#!/usr/bin/env python3
"""Cut the Martial Hero 3 CC0 sheets into Benderz cells, with the sword removed.

The pack hero holds a sword, so the base fighter is unarmed. Every frame loses the
blade, edge, white swing arcs, the dark handle and pommel outline (D.ERASE_RGB)
and the fallen-sword shadow on the ground (D.ERASE_BOXES). Then each frame is
cropped, scaled 2x and checked: the figure must stay one connected piece.
BLOCK and WIN have no pack frames; tools/benderz_extra.py draws them here. Each
element variant (earth, fire, water, air) also recolours every frame to its element
tones and adds four element moves.

Usage: tools/benderz_frames.py [base|earth|fire|water|air|all]   (default: base)
Writes build/benderz_cells*/*.raw (RGBA, 252x200, 2x nearest) and the variant
manifest (build/benderz_frames.lua or build/benderz_frames_earth.lua) for
tools/benderz_sheet.lua. Run this first.
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import benderz_defs as D  # noqa: E402
import benderz_extra as X  # noqa: E402


def erase_weapon(fr: np.ndarray, sheet: str, frame: int) -> np.ndarray:
    """Erase the sword, its handle, its swing arcs and the fallen-sword shadow."""
    fr = fr.copy()
    opaque = fr[:, :, 3] > 0
    gone = np.zeros(opaque.shape, bool)
    for r, g, b in D.ERASE_RGB:
        gone |= (fr[:, :, 0] == r) & (fr[:, :, 1] == g) & (fr[:, :, 2] == b) & opaque
    fr[gone] = 0
    # A few hilt outline pixels touch only removed sword pixels. They stay behind as
    # 1-6 px dark specks, separate from the figure, so drop them.
    speck_dark = {(0x0B, 0x0A, 0x10), (0x12, 0x10, 0x1A), (0x18, 0x16, 0x24), (0x20, 0x1D, 0x2F)}
    for piece in figure_pieces(fr):
        if len(piece) <= 6 and all(tuple(int(v) for v in fr[y, x, :3]) in speck_dark for y, x in piece):
            for y, x in piece:
                fr[y, x] = 0
    for box_sheet, idx, x0, y0, x1, y1 in D.ERASE_BOXES:
        if box_sheet == sheet and idx == frame:
            fr[y0:y1 + 1, x0:x1 + 1] = 0
    # Close the gap where the handle outline used to separate the hand from the arm.
    for fill_sheet, idx, pixels in D.ERASE_FILL:
        if fill_sheet == sheet and idx == frame:
            for x, y, r, g, b in pixels:
                fr[y, x] = (r, g, b, 255)
    return fr


def figure_pieces(fr: np.ndarray) -> list[list[tuple[int, int]]]:
    """8-connected opaque pieces in a 126x100 crop, as lists of (y, x) pixels."""
    solid = fr[:, :, 3] > 0
    seen = np.zeros_like(solid, bool)
    pieces = []
    h, w = solid.shape
    for y0, x0 in zip(*np.nonzero(solid)):
        if seen[y0, x0]:
            continue
        piece = []
        seen[y0, x0] = True
        stack = [(int(y0), int(x0))]
        while stack:
            y, x = stack.pop()
            piece.append((y, x))
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < h and 0 <= nx < w and solid[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        stack.append((ny, nx))
        pieces.append(piece)
    return pieces


def figure_parts(fr: np.ndarray) -> int:
    """Count 8-connected opaque pieces in a 126x100 crop."""
    return len(figure_pieces(fr))


def clean_pack_frames() -> dict[tuple[str, int], np.ndarray]:
    """Unarmed pack-scale (126x100) frames for every pack animation, keyed (anim id, frame)."""
    clean: dict[tuple[str, int], np.ndarray] = {}
    for a in D.ANIMS:
        if not a.get("file"):
            continue
        im = Image.open(D.SRC_DIR / a["file"]).convert("RGBA")
        if im.height != D.SRC_FRAME or im.width % D.SRC_FRAME != 0:
            raise SystemExit(f"unexpected sheet size for {a['file']}: {im.size}")
        for i in range(im.width // D.SRC_FRAME):
            src = im.crop((D.SRC_FRAME * i, 0, D.SRC_FRAME * (i + 1), D.SRC_CROP_H))
            fr = erase_weapon(np.asarray(src), a["file"], i)
            parts = figure_parts(fr)
            if parts != 1:
                raise SystemExit(f"{a['file']} frame {i}: figure breaks into {parts} pieces after sword removal")
            clean[(a["id"], i)] = fr
    return clean


def build_variant(name: str) -> None:
    V = D.VARIANTS[name]
    cells_dir = V["cells_dir"]
    cells_dir.mkdir(parents=True, exist_ok=True)
    for old in cells_dir.glob("*.raw"):
        old.unlink()

    clean = clean_pack_frames()

    palette: set[tuple[int, int, int]] = set()
    records = []
    g = 0
    for a, n_expected in zip(V["anims"], D.anim_counts(name)):
        if a.get("file"):
            frames_px = [clean[(a["id"], i)] for i in range(n_expected)]
            if a["id"] == "run":
                # The pack run keeps the sword arm raised behind the head. Redraw it as a
                # back arm that swings with the run cycle.
                frames_px = [X.fix_run(fr, i) for i, fr in enumerate(frames_px)]
        else:
            frames_px = X.BUILDERS[a["builder"]](clean)
            if len(frames_px) != a["frames"]:
                raise SystemExit(f"{a['tag']}: builder made {len(frames_px)} frames, expected {a['frames']}")
            # Element moves draw on top of a clean pack frame, so the figure cannot break
            # apart; their chips, dust and sparks may float free as separate pieces.
            if a["builder"] in ("win", "block") or a["builder"].startswith("kick_"):
                for i, fr in enumerate(frames_px):
                    parts = figure_parts(fr)
                    if parts != 1:
                        raise SystemExit(f"{a['id']} frame {i}: figure breaks into {parts} pieces")
        if V["recolour"]:
            recolour = getattr(X, V["recolour"] + "_recolour")
            frames_px = [recolour(fr) for fr in frames_px]
        n = len(frames_px)
        if not 0 <= a["key"] < n:
            raise SystemExit(f"key frame {a['key']} out of range for {a['tag']} ({n} frames)")
        first = g
        files = []
        for i in range(n):
            fr = Image.fromarray(frames_px[i], "RGBA").resize((D.CELL_W, D.CELL_H), Image.Resampling.NEAREST)
            for _count, (r, gg, b, al) in fr.getcolors(maxcolors=1 << 20) or []:
                if al > 0:
                    palette.add((r, gg, b))
            path = D.raw_cell_path(name, g, a["id"], i)
            path.write_bytes(fr.tobytes())
            files.append(str(path.relative_to(ROOT)))
            g += 1
        records.append((a, first, g - 1, files))
        print(f"{a['tag']:11s} frames {first:2d}-{g - 1:2d} ({n} frames), sheet key {a['key']}")

    # Dark to light, so the palette row on the sheet reads as a ramp.
    pal = sorted(palette, key=lambda c: (0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2], c))
    geo = D.sheet_geometry(len(records), len(pal), len(V["notes"]))

    def rel(p: Path) -> str:
        return str(p.relative_to(D.ROOT))

    def lua_str(s: str) -> str:
        return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

    out = [
        "-- Generated by tools/benderz_frames.py. Do not edit by hand.",
        "return {",
        f'  variant = "{name}",',
        f"  cell_w = {D.CELL_W}, cell_h = {D.CELL_H}, frame_ms = {D.FRAME_MS}, pivot_x = {D.PIVOT_X}, baseline = {D.BASELINE},",
        f"  header = {lua_str(V['header'])},",
        f"  sub = {lua_str(V['sub'])},",
        f"  palette_title = {lua_str(V['palette_title'])},",
        f"  palette_note = {lua_str(V['palette_note'])},",
        "  notes = { " + ", ".join(lua_str(s) for s in V["notes"]) + " },",
        f"  out = {{ fighter = {lua_str(rel(V['fighter']))}, sheet_src = {lua_str(rel(V['sheet_src']))}, "
        f"sheet_png = {lua_str(rel(V['sheet_png']))}, gif = {lua_str(rel(V['gif']))}, panels = {lua_str(rel(V['panels_png']))} }},",
        f"  layout = {{ sheet_w = {geo['sheet_w']}, sheet_h = {geo['sheet_h']}, rows = {geo['rows']}, "
        f"panel_y0 = {D.PANEL_Y0}, panel_step = {D.PANEL_STEP}, panel_w = {D.PANEL_W}, panel_h = {D.PANEL_H}, "
        f"footer_y = {geo['footer_y']}, pal_top = {geo['pal_top']}, credit_y = {geo['credit_y']}, "
        f"notes_y = {geo['notes_y']}, pal_cols = {D.PAL_COLS} }},",
        "  palette = { " + ", ".join(f"0x{r:02X}{gr:02X}{b:02X}FF" for r, gr, b in pal) + " },",
        "  anims = {",
    ]
    for a, first, last, files in records:
        cr, cg, cb = a["color"]
        files_lua = ", ".join('"' + f + '"' for f in files)
        out.append(
            f'    {{ id = "{a["id"]}", tag = "{a["tag"]}", note = "{a["note"]}", first = {first}, last = {last}, '
            f"key = {a['key']}, color = {{ {cr}, {cg}, {cb} }}, frames = {{ {files_lua} }} }},"
        )
    out += ["  },", "}", ""]
    V["manifest"].write_text("\n".join(out), encoding="utf-8")

    print(f"[{name}] {g} frames, {len(pal)} colours -> {rel(cells_dir)}/, {rel(V['manifest'])}")


def main(argv: list[str] | None = None) -> int:
    names = list(sys.argv[1:] if argv is None else argv) or ["base"]
    if names == ["all"]:
        names = list(D.VARIANTS)
    for name in names:
        if name not in D.VARIANTS:
            raise SystemExit(f"unknown variant {name!r}; pick from {', '.join(D.VARIANTS)}")
        build_variant(name)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
