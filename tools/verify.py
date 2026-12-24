"""Verify the finished .aseprite with two independent parsers plus output checks."""
from __future__ import annotations

import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from aselib import AseDoc

LAYERS = ["arena_bg", "world_split", "back_fx", "ground_fx", "clones_main", "yugi",
          "dark_magician", "naruto", "magic_fx", "smoke_front", "hit_fx", "titles_hud"]
NF = 1310
W, H = 180, 320
DUR = 42

EXPECTED_HITS = sorted(
    [396, 714, 800, 882, 1050, 1228]
    + [1056 + 3 * i for i in range(30)]
    + [520 + 12 * i for i in range(16)]
)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--ase", required=True)
    ap.add_argument("--gif", required=True)
    ap.add_argument("--sheet", required=True)
    ap.add_argument("--gen-dir", default="build/gen_check")
    ap.add_argument("--report", default="out/verification_report.json")
    args = ap.parse_args()

    t0 = time.time()
    report = {"file": args.ase, "checks": {}, "details": {}}
    checks = report["checks"]

    def ok(name, cond, detail=None):
        checks[name] = {"pass": bool(cond), "detail": detail}
        print(("PASS " if cond else "FAIL ") + name + (f" - {detail}" if detail is not None else ""))
        return bool(cond)

    doc = AseDoc(args.ase)
    sp = doc.sprite
    n = doc.n_frames
    durations = doc.durations()
    tags = doc.tag_info()
    report["details"]["spec"] = {
        "width": doc.width, "height": doc.height, "frames": n,
        "frame_duration_ms_set": sorted(set(durations)), "total_ms": sum(durations),
        "layers": doc.layers, "tags": tags, "palette_entries": len(sp.palette),
        "file_bytes": Path(args.ase).stat().st_size,
        "aseprite_deprecated_speed": sp.deprecated_speed,
        "flags": int(sp.flags) if sp.flags is not None else None,
        "color_mode": str(sp.color_mode),
    }
    ok("parser1 (mattt/aseprite-py) opens file", True, f"{n} frames, {doc.width}x{doc.height}")
    ok("dimensions 180x320", (doc.width, doc.height) == (W, H))
    ok("1310 frames", n == NF, str(n))
    ok("every frame duration is 42 ms", all(d == DUR for d in durations), f"{len(durations)} durations checked, total {sum(durations)} ms (55.02 s)")
    ok("12 layers with expected names and order", doc.layers == LAYERS, str(doc.layers))
    ok("exactly one tag", len(tags) == 1, str(tags))
    t = tags[0] if tags else {}
    ok("tag is forward from 0 to 1309",
       t.get("from") == 0 and t.get("to") == NF - 1 and t.get("direction") == 0,
       f"name={t.get('name')!r}, direction={t.get('direction')}, range={t.get('from')}..{t.get('to')}, repeat={t.get('repeat')}")

    # Linked cels must point to real earlier frames (framing the static background).
    linked = 0
    bad_links = []
    bad_chain = []
    last_concrete = {}
    for fi, fr in enumerate(doc.frames):
        for c in sorted(fr.cels, key=lambda c: int(c.layer_index)):
            li = int(c.layer_index)
            if c.pixels is None and c.link is not None:
                linked += 1
                target = int(c.link)
                if target < 0 or target >= n or target > fi:
                    bad_links.append((fi, li, target))
                # continuous inheritance: the link must point at the latest full cel of this layer
                if last_concrete.get(li) != target:
                    bad_chain.append((fi, li, target, last_concrete.get(li)))
            elif c.pixels is not None:
                last_concrete[li] = fi
    ok("all linked cels point to valid earlier frames", not bad_links, f"{linked} linked cels, {len(bad_links)} bad")
    ok("linked cels form a continuous inheritance chain", not bad_chain, f"{len(bad_chain)} discontinuous links (target, expected latest full cel): {bad_chain[:3]}")

    # All frames composite, opaque, and use at most 256 colours overall.
    union = np.empty(0, dtype=np.uint32)
    nonopaque = []
    empty = []
    frames_rgb = [None] * n
    for fi in range(n):
        rgba = doc.composite(fi)
        if not np.all(rgba[..., 3] == 255):
            nonopaque.append(fi)
        alpha_layers = sum(np.count_nonzero(doc.layer_rgba(fi, li)[..., 3]) for li in range(len(LAYERS)))
        if alpha_layers == 0:
            empty.append(fi)
        rgb = rgba[..., :3].copy()
        frames_rgb[fi] = rgb
        packed = (rgb[..., 0].astype(np.uint32) << 16) | (rgb[..., 1].astype(np.uint32) << 8) | rgb[..., 2].astype(np.uint32)
        union = np.union1d(union, np.unique(packed))
        if (fi + 1) % 250 == 0:
            print(f"  ...composited {fi + 1}/{n}, {time.time() - t0:.1f}s")
    report["details"]["unique_rgb_colors"] = int(len(union))
    ok("every frame composites fully opaque", not nonopaque, f"non-opaque frames: {nonopaque[:5]}")
    ok("no empty frames", not empty, f"empty frames: {empty[:5]}")
    ok("unique colours fit an 8-bit GIF palette", len(union) <= 256, f"{len(union)} unique RGB colours across all frames")

    # Impact frames: every hit must have a full-frame hit_fx cel at H and non-empty H+1, H+2.
    hit_layer = LAYERS.index("hit_fx")
    full_flash_frames = []
    impact_ok = True
    impact_bad = []
    for hf in EXPECTED_HITS:
        a0 = doc.cel_alpha_bounds(hf, hit_layer)
        a1 = doc.cel_alpha_bounds(hf + 1, hit_layer)
        a2 = doc.cel_alpha_bounds(hf + 2, hit_layer)
        full = (a0 == (0, 0, W - 1, H - 1))
        if not (full and a1 is not None and a2 is not None):
            impact_ok = False
            impact_bad.append({"hit": hf, "H": a0, "H+1": a1, "H+2": a2})
    for fi in range(n):
        if doc.cel_alpha_bounds(fi, hit_layer) == (0, 0, W - 1, H - 1):
            full_flash_frames.append(fi)
    ok("52 scheduled hits all have impact frames", impact_ok, f"{len(EXPECTED_HITS)} hits; bad={impact_bad[:5]}")
    ok("full-frame flashes occur only on the 52 hit frames", full_flash_frames == EXPECTED_HITS,
       f"{len(full_flash_frames)} flash frames, {len(EXPECTED_HITS)} scheduled hits")
    report["details"]["hits"] = {"count": len(EXPECTED_HITS), "frames": EXPECTED_HITS}
    report["details"]["hit_fx_nonempty_frames"] = int(sum(1 for fi in range(n) if doc.cel_alpha_bounds(fi, hit_layer) is not None))

    # Spot-check generator canvases against parsed cels.
    gen_dir = Path(args.gen_dir)
    gen_checked, gen_mismatch = 0, []
    if gen_dir.exists():
        for raw_path in sorted(gen_dir.glob("f*_l*.raw")):
            m = raw_path.name
            ff = int(m[1:5]); li = int(m[7:9])
            gen = np.fromfile(raw_path, dtype=np.uint8).reshape(H, W, 4)
            parsed = doc.layer_rgba(ff, li)
            gen_checked += 1
            if not np.array_equal(gen, parsed):
                diff = int(np.count_nonzero(np.any(gen != parsed, axis=-1)))
                gen_mismatch.append({"frame": ff, "layer": li, "diff_pixels": diff})
    ok("generator layer canvases match parsed cels exactly", gen_checked > 0 and not gen_mismatch,
       f"{gen_checked} layer canvases compared, {len(gen_mismatch)} mismatches")

    # ---------------- Independent parser 2: aseprite-reader ----------------
    p2 = {"available": False}
    try:
        from aseprite_reader import AsepriteFile
        af = AsepriteFile(args.ase)
        p2["available"] = True
        p2["header"] = {"width": af.header.width, "height": af.header.height, "frames": af.header.frame_count,
                        "color_depth": af.header.color_depth, "speed": af.header.speed}
        p2["layers"] = [l.layer_name for l in af.layers]
        p2["tags"] = [{"name": tt.name, "from": tt.from_frame, "to": tt.to_frame,
                       "direction": tt.loop_animation_direction, "repeat": tt.repeat} for tt in af.tags]
        p2_open_ok = (af.header.width == W and af.header.height == H and af.header.frame_count == NF
                      and p2["layers"] == LAYERS and len(p2["tags"]) == 1 and p2["tags"][0]["from"] == 0
                      and p2["tags"][0]["to"] == NF - 1 and int(p2["tags"][0]["direction"]) == 0)
        ok("parser2 (aseprite-reader) opens and reports the same structure", p2_open_ok,
           f"{af.header.frame_count} frames, {len(af.layers)} layers, tag={p2['tags']}")
        # aseprite-reader renders a frame only when none of its cels are linked.
        # Frames whose only linked cel is the static background are skipped for rendering
        # (its full document parse above still covers them).
        candidates = [0, 800, 806, 1050, 1085, 1309]
        renderable = [fi for fi in candidates if not any(c.pixels is None and c.link is not None for c in doc.frames[fi].cels)]
        skipped = [fi for fi in candidates if fi not in renderable]
        renders = {}
        for fi in renderable:
            out_png = Path("build") / f"parser2_f{fi:04d}.png"
            out_png.parent.mkdir(parents=True, exist_ok=True)
            out_png.unlink(missing_ok=True)  # aseprite-reader refuses to overwrite
            af.render(af.frame(fi + 1), out_png)
            img = np.array(Image.open(out_png).convert("RGB"))
            same = img.shape[:2] == (H, W) and np.array_equal(img, frames_rgb[fi])
            renders[str(fi)] = {"png": str(out_png), "matches_mattt_composite": bool(same)}
        p2["render_comparison"] = renders
        p2["render_skipped_linked_cel_frames"] = skipped
        p2["render_skip_reason"] = "aseprite_reader: NotImplementedError('Linked cel rendering is not implemented.')"
        ok("parser2 rendered frames match parser1 composites", bool(renders) and all(v["matches_mattt_composite"] for v in renders.values()),
           ", ".join(f"f{k}:{'match' if v['matches_mattt_composite'] else 'DIFF'}" for k, v in renders.items()) + f"; skipped linked-cel frames {skipped}")
    except Exception as e:  # noqa: BLE001
        p2["error"] = repr(e)
        ok("parser2 (aseprite-reader) opens and reports the same structure", False, repr(e))
    report["details"]["parser2"] = p2

    # ---------------- GIF ----------------
    gif_path = Path(args.gif)
    if gif_path.exists():
        with Image.open(gif_path) as g:
            n_gif = g.n_frames
            gif_durations = []
            for i in range(n_gif):
                g.seek(i)
                gif_durations.append(int(g.info.get("duration", 0)))
            g.seek(0)
            size = g.size
            loop = g.info.get("loop")
            rgb0 = np.array(g.convert("RGB"))
            g.seek(n_gif - 1)
            rgb_last = np.array(g.convert("RGB"))
        gif_info = {"frames": n_gif, "size": list(size), "loop": loop, "total_ms": sum(gif_durations),
                    "duration_values_ms": sorted(set(gif_durations)), "bytes": gif_path.stat().st_size,
                    "first_frame_matches": bool(np.array_equal(rgb0, frames_rgb[0])),
                    "last_frame_matches": bool(np.array_equal(rgb_last, frames_rgb[n - 1]))}
        report["details"]["gif"] = gif_info
        ok("preview GIF has 1310 frames at 180x320", n_gif == NF and size == (W, H), str(gif_info["frames"]))
        ok("preview GIF loops and totals 55.02 s", loop == 0 and sum(gif_durations) == 55020,
           f"loop={loop}, total={sum(gif_durations)} ms, frame values={sorted(set(gif_durations))} ms")
        ok("preview GIF endpoints match the aseprite composites", gif_info["first_frame_matches"] and gif_info["last_frame_matches"],
           f"first={gif_info['first_frame_matches']}, last={gif_info['last_frame_matches']}")
    else:
        ok("preview GIF exists", False, str(gif_path))

    # ---------------- Contact sheet ----------------
    sheet_path = Path(args.sheet)
    if sheet_path.exists():
        with Image.open(sheet_path) as sh:
            sheet_size = sh.size
            sheet_mode = sh.mode
        report["details"]["contact_sheet"] = {"size": list(sheet_size), "mode": sheet_mode, "bytes": sheet_path.stat().st_size}
        ok("contact sheet PNG exists and is 1136x2218", sheet_size == (1136, 2218), str(sheet_size))
    else:
        ok("contact sheet PNG exists", False, str(sheet_path))

    report["elapsed_seconds"] = round(time.time() - t0, 2)
    report["all_passed"] = all(c["pass"] for c in checks.values())
    Path(args.report).parent.mkdir(parents=True, exist_ok=True)
    Path(args.report).write_text(json.dumps(report, indent=2))
    print(f"\nALL PASSED: {report['all_passed']}  ({report['elapsed_seconds']}s) -> {args.report}")
    if not report["all_passed"]:
        sys.exit(1)


if __name__ == "__main__":
    main()
