"""Read .aseprite files with the `aseprite` (mattt/aseprite-py) parser and composite RGBA frames."""
from __future__ import annotations

import io
from pathlib import Path

import aseprite
import aseprite._reader as _ase_reader
import numpy as np
from PIL import Image

# aseprite-py caps cumulative decompressed cel data at 256 MiB by default.
# This 1310-frame production file legitimately decodes to more than that, so
# raise the read-side budget for our own generated file. This does not alter
# the parser's validation logic or the .aseprite bytes on disk.
_ase_reader.MAX_UNCOMPRESSED_BYTES = 2 * 1024 * 1024 * 1024


class AseDoc:
    def __init__(self, path: str | Path, link_alias: dict[int, int] | None = None):
        self.path = str(path)
        self.sprite = aseprite.Sprite.open(self.path)
        self.link_alias = link_alias or {}
        self.width = self.sprite.width
        self.height = self.sprite.height
        self.layers = [layer.name for layer in self.sprite.layers]
        self.frames = self.sprite.frames
        self._celmaps = [{c.layer_index: c for c in fr.cels} for fr in self.frames]
        self._cel_cache = {}

    @property
    def n_frames(self) -> int:
        return len(self.frames)

    def durations(self) -> list[int]:
        return [int(fr.duration_ms) for fr in self.frames]

    def tag_info(self) -> list[dict]:
        return [
            {
                "name": t.name,
                "from": int(t.from_frame),
                "to": int(t.to_frame),
                "direction": int(t.direction),
                "repeat": int(t.repeat),
                "color": tuple(t.color) if t.color is not None else None,
            }
            for t in self.sprite.tags
        ]

    def resolve_cel(self, fi: int, li: int):
        """Return the concrete cel for layer li at frame fi, following links."""
        key = (fi, li)
        if key in self._cel_cache:
            return self._cel_cache[key]
        c = self._celmaps[fi].get(li)
        seen = set()
        while c is not None and c.pixels is None and c.link is not None:
            if fi in seen:
                raise RuntimeError(f"linked cel loop at frame {fi}, layer {li}")
            seen.add(fi)
            target = int(c.link)
            if target >= len(self.frames):
                if target not in self.link_alias:
                    raise IndexError(f"linked cel points to frame {target}, file has {len(self.frames)} frames")
                target = self.link_alias[target]
            fi = target
            c = self._celmaps[fi].get(li)
        self._cel_cache[key] = c
        return c

    def cel_array(self, c):
        key = id(c)
        arr = self._cel_cache.get(("arr", key))
        if arr is not None:
            return arr
        p = c.pixels
        raw = p.data
        if not isinstance(raw, (bytes, bytearray, memoryview)):
            raw = bytes(raw)
        arr = np.frombuffer(raw, dtype=np.uint8)
        if arr.size != p.width * p.height * 4:
            raise ValueError(f"bad cel size: {arr.size} != {p.width}x{p.height}x4")
        arr = arr.reshape(p.height, p.width, 4)
        self._cel_cache[("arr", key)] = arr
        return arr

    def cel_alpha_bounds(self, fi: int, li: int):
        c = self.resolve_cel(fi, li)
        if c is None or c.pixels is None:
            return None
        arr = self.cel_array(c)
        ys, xs = np.nonzero(arr[..., 3])
        if ys.size == 0:
            return None
        return int(c.x + xs.min()), int(c.y + ys.min()), int(c.x + xs.max()), int(c.y + ys.max())

    def layer_rgba(self, fi: int, li: int):
        """Layer pixels placed on a full transparent canvas (RGBA uint8)."""
        c = self.resolve_cel(fi, li)
        out = np.zeros((self.height, self.width, 4), dtype=np.uint8)
        if c is None or c.pixels is None:
            return out
        arr = self.cel_array(c)
        h, w = arr.shape[:2]
        x, y = int(c.x), int(c.y)
        x0, y0 = max(0, x), max(0, y)
        x1, y1 = min(self.width, x + w), min(self.height, y + h)
        if x1 > x0 and y1 > y0:
            out[y0:y1, x0:x1] = arr[y0 - y:y1 - y, x0 - x:x1 - x]
        return out

    def composite(self, fi: int) -> np.ndarray:
        """Composite visible normal layers using straight-alpha 'over' blending."""
        frame = self.frames[fi]
        out = np.zeros((self.height, self.width, 3), dtype=np.float32)
        alpha = np.zeros((self.height, self.width, 1), dtype=np.float32)
        for layer in self.sprite.layers:
            if not layer.visible:
                continue
            li = int(layer.index)
            c = self.resolve_cel(fi, li)
            if c is None or c.pixels is None:
                continue
            arr = self.cel_array(c)
            h, w = arr.shape[:2]
            x, y = int(c.x), int(c.y)
            x0, y0 = max(0, x), max(0, y)
            x1, y1 = min(self.width, x + w), min(self.height, y + h)
            if x1 <= x0 or y1 <= y0:
                continue
            src = arr[y0 - y:y1 - y, x0 - x:x1 - x].astype(np.float32)
            a = src[..., 3:4] / 255.0
            op = float(layer.opacity) / 255.0
            a = a * op
            dst = out[y0:y1, x0:x1]
            da = alpha[y0:y1, x0:x1]
            dst[:] = src[..., :3] * a + dst * (1.0 - a)
            da[:] = a + da * (1.0 - a)
        rgb = np.where(alpha > 0, out / np.maximum(alpha, 1e-6), 0.0)
        rgba = np.zeros((self.height, self.width, 4), dtype=np.uint8)
        rgba[..., :3] = np.clip(np.rint(rgb), 0, 255).astype(np.uint8)
        rgba[..., 3] = np.clip(np.rint(alpha[..., 0] * 255.0), 0, 255).astype(np.uint8)
        return rgba

    def composite_rgb(self, fi: int) -> np.ndarray:
        rgba = self.composite(fi)
        # Frames are opaque in this project; black backing is only a guard.
        rgb = rgba[..., :3].astype(np.float32)
        a = rgba[..., 3:4].astype(np.float32) / 255.0
        return np.clip(np.rint(rgb * a), 0, 255).astype(np.uint8)

    def palette_colors(self):
        pal = self.sprite.palette
        return [tuple(int(v) for v in c[:3]) for c in pal]


def upscale(arr: np.ndarray, scale: int) -> Image.Image:
    return Image.fromarray(arr).resize((arr.shape[1] * scale, arr.shape[0] * scale), Image.Resampling.NEAREST)


def png_bytes(img: Image.Image) -> bytes:
    buf = io.BytesIO()
    img.save(buf, format="PNG")
    return buf.getvalue()
