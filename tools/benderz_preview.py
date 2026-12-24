"""Decode a Benderz animation sheet and GIF, and check the fighter .aseprite.

Usage: tools/benderz_preview.py [base|earth|fire|water|air|all]   (default: base)
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from aselib import AseDoc  # noqa: E402
import benderz_defs as D  # noqa: E402
import benderz_extra as X  # noqa: E402

BG = (0x0B, 0x0E, 0x19)


def check_variant(name: str) -> bool:
    V = D.VARIANTS[name]
    checks: list[tuple[str, bool, str]] = []
    counts = D.anim_counts(name)
    total = sum(counts)

    # Raid the generator cells once: exact frame bytes and the colour set.
    cells: list[np.ndarray] = []
    palette: set[tuple[int, int, int]] = set()
    g = 0
    for a, n in zip(V["anims"], counts):
        for i in range(n):
            raw = np.fromfile(D.raw_cell_path(name, g, a["id"], i), dtype=np.uint8).reshape(D.CELL_H, D.CELL_W, 4)
            cells.append(raw)
            opaque = raw[raw[:, :, 3] > 0][:, :3]
            palette |= {tuple(int(v) for v in rgb) for rgb in np.unique(opaque, axis=0)}
            g += 1
    geo = D.sheet_geometry(len(V["anims"]), len(palette), len(V["notes"]))

    # 1. Decode the sheet source and save the presentation PNG.
    sheet_doc = AseDoc(V["sheet_src"])
    sheet = sheet_doc.composite_rgb(0)
    Image.fromarray(sheet).save(V["sheet_png"])
    checks.append((
        "sheet PNG written",
        V["sheet_png"].exists() and sheet.shape[:2] == (geo["sheet_h"], geo["sheet_w"]),
        f"{V['sheet_png'].relative_to(D.ROOT)} {sheet.shape[1]}x{sheet.shape[0]} (layout says {geo['sheet_w']}x{geo['sheet_h']})",
    ))
    # Native-resolution crop of the animation panels, for close visual review.
    r0, r1, c0, c1 = geo["panel_crop"]
    Image.fromarray(sheet[r0:r1, c0:c1]).save(V["panels_png"])

    # 2. Check the fighter .aseprite structure.
    doc = AseDoc(V["fighter"])
    checks.append(("size 252x200", (doc.width, doc.height) == (D.CELL_W, D.CELL_H), f"{doc.width}x{doc.height}"))
    checks.append((f"{total} frames", doc.n_frames == total, str(doc.n_frames)))
    checks.append(("one layer 'fighter'", doc.layers == ["fighter"], str(doc.layers)))

    expected_tags = []
    g = 0
    for a, n in zip(V["anims"], counts):
        expected_tags.append({"name": a["tag"], "from": g, "to": g + n - 1, "direction": 0, "repeat": 0})
        g += n
    got_tags = [{k: t[k] for k in ("name", "from", "to", "direction", "repeat")} for t in doc.tag_info()]
    checks.append((f"{len(V['anims'])} forward tags in order", got_tags == expected_tags, f"{len(got_tags)} tags"))
    dur = doc.durations()
    checks.append((f"all durations {D.FRAME_MS} ms", dur == [D.FRAME_MS] * total, f"values {sorted(set(dur))}"))

    # 3. Compare decoded frames against raw generator cells (RGBA, exact).
    bad = [i for i in range(total) if not np.array_equal(cells[i], doc.layer_rgba(i, 0))]
    checks.append((f"all {total} frames match generator cells", not bad, f"bad frames {bad[:6]}" if bad else "exact RGBA match"))

    # 3b. Palette: pack colours for base; element tones plus effect colours for an element.
    if V["recolour"]:
        tone_map, fx_map = X.PALETTES[V["recolour"]]
        want = set(tone_map.values()) | set(fx_map.values())
        tone_ok = len(set(tone_map.values())) == len(tone_map)
        checks.append((
            f"palette: {len(tone_map)} {V['recolour']} tones + {len(fx_map)} effect colours",
            palette == want and tone_ok and len(want) == len(tone_map) + len(fx_map),
            f"{len(palette)} colours used, {len(want)} expected",
        ))
    else:
        checks.append((f"palette: {len(palette)} pack colours", len(palette) == 37, f"{len(palette)} colours used"))

    # 4. Independent structure read with aseprite-reader.
    try:
        from aseprite_reader import AsepriteFile  # type: ignore

        af = AsepriteFile(str(V["fighter"]))
        p2_tags = [
            {"name": tt.name, "from": tt.from_frame, "to": tt.to_frame,
             "direction": int(tt.loop_animation_direction), "repeat": tt.repeat}
            for tt in af.tags
        ]
        ok = (
            af.header.width == D.CELL_W and af.header.height == D.CELL_H
            and af.header.frame_count == total and af.header.speed == D.FRAME_MS
            and [l.layer_name for l in af.layers] == ["fighter"]
            and p2_tags == expected_tags
        )
        checks.append(("parser2 (aseprite-reader) opens file", ok,
                       f"{af.header.frame_count} frames, {len(af.layers)} layer, {len(p2_tags)} tags, speed {af.header.speed}"))
    except Exception as exc:  # pragma: no cover
        checks.append(("parser2 (aseprite-reader) opens file", False, repr(exc)))

    # 5. GIF preview, built from the decoded frames over the sheet background.
    bg = np.array(BG, dtype=np.float32)
    wanted = []
    for i in range(total):
        rgba = doc.composite(i)
        base = np.empty((D.CELL_H, D.CELL_W, 3), dtype=np.float32)
        base[:] = bg
        a = rgba[..., 3:4].astype(np.float32) / 255.0
        rgb = np.clip(np.rint(rgba[..., :3] * a + base * (1.0 - a)), 0, 255).astype(np.uint8)
        wanted.append(rgb)
    imgs = [Image.fromarray(rgb) for rgb in wanted]
    imgs[0].save(V["gif"], save_all=True, append_images=imgs[1:], duration=D.FRAME_MS, loop=0,
                 optimize=False, disposal=1)

    # GIF has no duplicate consecutive frames: Pillow merges an identical follow-up frame into a longer hold.
    # Here idle frame 6 repeats frame 5, so the GIF has one frame fewer but still lasts the same time.
    collapsed: list[tuple[np.ndarray, int]] = []
    for rgb in wanted:
        if collapsed and np.array_equal(collapsed[-1][0], rgb):
            collapsed[-1] = (rgb, collapsed[-1][1] + D.FRAME_MS)
        else:
            collapsed.append((rgb, D.FRAME_MS))

    gif = Image.open(V["gif"])
    gd, same = [], True
    for i in range(gif.n_frames):
        gif.seek(i)
        gd.append(int(gif.info.get("duration", 0)))
        if i < len(collapsed):
            same = same and bool(np.array_equal(np.asarray(gif.convert("RGB")), collapsed[i][0]))
    ok_gif = (
        gif.n_frames == len(collapsed) and gif.size == (D.CELL_W, D.CELL_H)
        and gd == [ms for _rgb, ms in collapsed]
        and sum(gd) == total * D.FRAME_MS and gif.info.get("loop") == 0 and same
    )
    checks.append((f"GIF {len(collapsed)} frames, 252x200, {total * D.FRAME_MS / 1000:.2f} s, loops, matches .aseprite", ok_gif,
                   f"{gif.n_frames} frames ({total - len(collapsed)} repeated frame merged), {sum(gd)} ms, "
                   f"{V['gif'].stat().st_size / 1024:.0f} KiB, pixels match={same}"))

    print(f"== {name} ==")
    ok_all = True
    for title, ok, detail in checks:
        ok_all = ok_all and ok
        print(("PASS" if ok else "FAIL"), title, "-", detail)
    return ok_all


def main(argv: list[str] | None = None) -> int:
    names = list(sys.argv[1:] if argv is None else argv) or ["base"]
    if names == ["all"]:
        names = list(D.VARIANTS)
    ok_all = True
    for name in names:
        if name not in D.VARIANTS:
            raise SystemExit(f"unknown variant {name!r}; pick from {', '.join(D.VARIANTS)}")
        ok_all = check_variant(name) and ok_all
    print("\nALL PASSED:", ok_all)
    return 0 if ok_all else 1


if __name__ == "__main__":
    raise SystemExit(main())
