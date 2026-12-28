"""Shadow pass for the element fighter sprites used by the fight screen.

The element sheets (out/benderz_<element>_fighter.aseprite) stay as pixel art.
tools/benderz_fight_atlas.py runs every frame through hd_cell() before packing:

* the body is drawn as a shadow, like the fighters in Shadow Fight: the silhouette
  comes from the body pixels, scaled 2x with crisp pixel blocks and a soft edge, and
  the core is near black. A thin light in the element colour traces the lit edge
  (top left), a cool tone touches the far edge, and a soft aura in the element
  colour lifts the shadow off the dark arena. Face, skin and clothes are not drawn,
  so any pose reads as a clean shadow;
* effect pixels (the element's own effect palette, never used on the body) keep
  their smooth 2x upscale, a mild sharpen and a bloom glow that spills softly into
  the background.

Used by tools/benderz_fight_atlas.py. Tools/benderz_preview.py still checks the
pixel-art source, so the shadow pass never changes the animation sheets or GIFs.
"""
from __future__ import annotations

import numpy as np
from PIL import Image

# Content window inside the 252x200 cell: covers every frame of all four elements
# (x 42..251, y 32..191) plus a margin for the bloom glow.
X0, Y0, CROP_W, CROP_H = 34, 24, 226, 176
HD_SCALE = 2                      # HD pixels per logical pixel (canvas is drawn at 2x too)
CELL_W, CELL_H = CROP_W * HD_SCALE, CROP_H * HD_SCALE      # 452 x 352
PIVOT_X, BASELINE = 126 - X0, 164 - Y0                     # 92, 140 in logical pixels

# Effect pixels keep the smooth pass (bloom glow, slight boost and sharpen).
PARAMS = dict(glow=0.42, glow_sigma=4.0, fx_boost=1.03)

# Shadow body: near-black core, thin element-colour rim on the lit edge (top left),
# a cool tone on the far edge, and a soft element-colour aura around the silhouette.
SHADOW = dict(aa=1.0, core=(0.024, 0.028, 0.048), top=(0.012, 0.016, 0.028),
              rim=1.00, form_k=0.10, rim_pow=1.6, cool=(0.10, 0.13, 0.24), shade_k=0.45,
              aura_k=2.2, aura_a=0.60, aura_sig=2.4)
# Element rim colour (same accents the fight screen uses for each element).
ACCENT = {"earth": (155, 203, 90), "fire": (255, 122, 42),
          "water": (63, 168, 240), "air": (185, 228, 220)}
LIGHT = (-0.55, -0.83)            # light from the top left


def _blur(a: np.ndarray, sigma: float) -> np.ndarray:
    """Float gaussian blur through the FFT, with edge padding."""
    if a.ndim == 3:
        return np.stack([_blur(a[..., c], sigma) for c in range(a.shape[2])], -1)
    pad = int(sigma * 3) + 1
    ap = np.pad(a.astype(np.float32), pad, mode="edge")
    h, w = ap.shape
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.rfftfreq(w)[None, :]
    g = np.exp(-2 * (np.pi ** 2) * (sigma ** 2) * (fx ** 2 + fy ** 2))
    out = np.fft.irfft2(np.fft.rfft2(ap) * g, s=(h, w))
    return out[pad:-pad, pad:-pad].astype(np.float32)


def _resize(a: np.ndarray, size: tuple[int, int], resample) -> np.ndarray:
    if a.ndim == 2:
        return np.asarray(Image.fromarray(a.astype(np.float32), mode="F").resize(size, resample))
    return np.stack([_resize(a[..., c], size, resample) for c in range(a.shape[2])], -1)


def _repeat(a: np.ndarray, s: int) -> np.ndarray:
    """Nearest 2x upscale of a source-pixel map: every pixel becomes an s x s block."""
    return np.repeat(np.repeat(a, s, 0), s, 1)


def _upscale_rgba(rgba: np.ndarray, s: int) -> tuple[np.ndarray, np.ndarray]:
    """Bicubic upscale in premultiplied float. Returns (rgb 0..1, alpha 0..1)."""
    h, w = rgba.shape[:2]
    a = rgba[..., 3:4].astype(np.float32) / 255.0
    rgb = rgba[..., :3].astype(np.float32) / 255.0
    up = _resize(np.concatenate([rgb * a, a], -1), (w * s, h * s), Image.Resampling.BICUBIC)
    ua = np.clip(up[..., 3:4], 0, 1)
    urgb = np.where(ua > 1e-4, up[..., :3] / np.maximum(ua, 1e-4), 0)
    return np.clip(urgb, 0, 1), ua[..., 0]


def crop_cell(frame: np.ndarray) -> np.ndarray:
    """Cut the content window out of one 252x200 frame (the rest stays transparent)."""
    out = np.zeros((CROP_H, CROP_W, 4), np.uint8)
    out[:200 - Y0, :252 - X0] = frame[Y0:200, X0:252]
    return out


def hd_cell(cell: np.ndarray, fx_colours, accent) -> np.ndarray:
    """Shadow frame for one cropped cell (226x176 RGBA -> 452x352 RGBA).

    accent is the element rim colour as an (r, g, b) tuple, 0..255.
    """
    s = HD_SCALE
    p = SHADOW
    h, w = cell.shape[:2]
    rgb8, a8 = cell[..., :3], cell[..., 3]
    is_fx = np.zeros((h, w), bool)
    for c in fx_colours:
        is_fx |= (rgb8[..., 0] == c[0]) & (rgb8[..., 1] == c[1]) & (rgb8[..., 2] == c[2])
    is_fx &= a8 > 0
    is_body = (a8 > 0) & ~is_fx

    fx = np.zeros((h, w, 4), np.uint8)
    fx[is_fx, :3] = cell[is_fx, :3]
    fx[is_fx, 3] = 255

    # --- body: shadow silhouette with a thin element-colour rim ---
    a0 = np.zeros((h, w), np.float32)        # the body is drawn live by fight/shadow.js
    # soft edge only: the blurred mask of the crisp upscaled blocks, tightened so the
    # core of every pixel stays solid and only the outer step turns into a smooth slope
    b_a = np.clip(_blur(_repeat(a0, s), p["aa"]) * 1.35 - 0.18, 0, 1)

    lx, ly = LIGHT
    sm = _blur(a0, 0.9)
    gy, gx = np.gradient(sm)
    mag = np.hypot(gx, gy) + 1e-6
    ndl = (-gx / mag) * lx + (-gy / mag) * ly
    edge = np.clip(mag * 8.0, 0, 1) * np.clip((sm - 0.35) * 4, 0, 1)
    lit = np.clip(ndl, 0, 1) * edge                     # rim at the lit edge
    shade = np.clip(-ndl, 0, 1) * edge                  # cool touch at the far edge
    sf = _blur(a0, 3.0)
    gy2, gx2 = np.gradient(sf)
    mag2 = np.hypot(gx2, gy2) + 1e-6
    form = np.clip(mag2 * 30.0, 0, 1) * ((-gx2 / mag2) * lx + (-gy2 / mag2) * ly)  # broad light field
    lit, shade, form = _repeat(lit, s), _repeat(shade, s), _repeat(form, s)

    acc = np.array(accent, np.float32) / 255.0
    core = np.array(p["core"], np.float32)
    hh, ww = b_a.shape
    yy = np.linspace(0, 1, hh)[:, None]
    lit_all = np.clip(lit + p["form_k"] * np.clip(form, 0, 1), 0, 1) ** p["rim_pow"]
    shd_all = np.clip(shade + p["form_k"] * np.clip(-form, 0, 1), 0, 1)
    b_rgb = np.broadcast_to(core, (hh, ww, 3)).copy()
    b_rgb += (0.5 - yy)[..., None] * np.array(p["top"], np.float32)
    b_rgb += lit_all[..., None] * acc * p["rim"]
    b_rgb += shd_all[..., None] * np.array(p["cool"], np.float32) * p["shade_k"]
    b_rgb = np.clip(b_rgb, 0, 1)

    # --- effects: smooth upscale, slight boost, mild sharpen, bloom ---
    f_rgb, f_a = _upscale_rgba(fx, s)
    f_rgb = np.clip(f_rgb * PARAMS["fx_boost"], 0, 1)
    f_rgb = np.clip(f_rgb + 0.35 * (f_rgb - _blur(f_rgb, 0.8 * s)), 0, 1)
    glow = _blur(f_rgb * f_a[..., None], PARAMS["glow_sigma"])
    g_lum = glow @ np.array([0.299, 0.587, 0.114], np.float32)

    # --- thin element-colour aura around the shadow silhouette ---
    halo = np.clip((_blur(b_a, p["aura_sig"]) - b_a) * p["aura_k"], 0, 1)
    halo_a = np.clip(halo * p["aura_a"], 0, 0.6)

    # --- compose shadow and effects, then screen the bloom and aura on top ---
    out_a = np.maximum(b_a + f_a * (1 - b_a), halo_a)
    body_w = b_a
    fx_w = f_a * (1 - b_a)
    halo_w = halo_a * (1 - np.clip(body_w + fx_w, 0, 1))
    tot = np.maximum(body_w + fx_w + halo_w, 1e-4)
    out_rgb = (b_rgb * body_w[..., None] + f_rgb * fx_w[..., None] + acc * halo_w[..., None] * 0.85) / tot[..., None]
    out_rgb = 1.0 - (1.0 - out_rgb) * (1.0 - np.clip(glow * PARAMS["glow"], 0, 1))
    out_rgb = np.where((out_a > 0.01)[..., None], out_rgb, np.where(halo_w[..., None] > 0.004, acc * 0.85, 0))

    out = np.zeros(out_rgb.shape[:2] + (4,), np.float32)
    out[..., :3] = np.clip(out_rgb, 0, 1) * 255
    out[..., 3] = np.clip(out_a, 0, 1) * 255
    return np.clip(np.rint(out), 0, 255).astype(np.uint8)
