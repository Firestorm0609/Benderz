-- BENDERZ base fighter: original character rig drawn only with pixel primitives.
-- One shared body, 96x128 cell, side view facing RIGHT. No elements yet.
-- Cell anchor: pivot x=48, ground line y=121. Local coords: +x right, +y down, feet at y=0.
-- Shapes are signed-distance blobs so limbs, torso and head keep soft round edges.
local Draw = require("draw")

local M = {}

local function hex(h) return tonumber(h, 16) * 256 + 255 end

-- Base palette. Elements will swap TUNIC / SASH colours later.
local C = {
  ink       = hex("0B0B16"),
  skin      = hex("F0B583"),
  skin_sh   = hex("C17A54"),
  skin_hi   = hex("FFD7AE"),
  hair      = hex("2C3854"),
  hair_sh   = hex("192238"),
  hair_hi   = hex("5874A0"),
  tunic     = hex("F3E6C8"),
  tunic_sh  = hex("C5B18B"),
  tunic_hi  = hex("FFF8E8"),
  trim      = hex("2FB8A8"),
  trim_sh   = hex("1B756F"),
  trim_hi   = hex("8FF2DF"),
  pants     = hex("323D60"),
  pants_sh  = hex("1E2742"),
  pants_hi  = hex("4E608E"),
  boot      = hex("6B452F"),
  boot_sh   = hex("3E281E"),
  boot_dk   = hex("4E3123"),
  boot_hi   = hex("A4734B"),
  wrap      = hex("EADBC1"),
  wrap_sh   = hex("B49F7C"),
  eye       = hex("2A6FE0"),
  eye_dk    = hex("17408A"),
  white     = hex("FFF9EE"),
  mouth     = hex("7A2B2B"),
}
M.C = C

M.CELL_W, M.CELL_H = 96, 128
M.PIVOT_X, M.BASELINE = 48, 121

M.POSES = {
  { id = "idle",   name = "IDLE",   note = "RELAXED GUARD" },
  { id = "walk",   name = "WALK",   note = "STRIDE FORWARD" },
  { id = "attack", name = "ATTACK", note = "PALM THRUST" },
  { id = "block",  name = "BLOCK",  note = "ARMS RAISED" },
  { id = "hit",    name = "HIT",    note = "KNOCKED BACK" },
  { id = "win",    name = "WIN",    note = "FIST RAISED" },
}

M.palette = {
  { name = "bz_ink", color = C.ink },
  { name = "bz_skin", color = C.skin },
  { name = "bz_skin_sh", color = C.skin_sh },
  { name = "bz_skin_hi", color = C.skin_hi },
  { name = "bz_hair", color = C.hair },
  { name = "bz_hair_sh", color = C.hair_sh },
  { name = "bz_hair_hi", color = C.hair_hi },
  { name = "bz_tunic", color = C.tunic },
  { name = "bz_tunic_sh", color = C.tunic_sh },
  { name = "bz_tunic_hi", color = C.tunic_hi },
  { name = "bz_trim", color = C.trim },
  { name = "bz_trim_sh", color = C.trim_sh },
  { name = "bz_trim_hi", color = C.trim_hi },
  { name = "bz_pants", color = C.pants },
  { name = "bz_pants_sh", color = C.pants_sh },
  { name = "bz_pants_hi", color = C.pants_hi },
  { name = "bz_boot", color = C.boot },
  { name = "bz_boot_sh", color = C.boot_sh },
  { name = "bz_boot_dk", color = C.boot_dk },
  { name = "bz_boot_hi", color = C.boot_hi },
  { name = "bz_wrap", color = C.wrap },
  { name = "bz_wrap_sh", color = C.wrap_sh },
  { name = "bz_eye", color = C.eye },
  { name = "bz_eye_dk", color = C.eye_dk },
  { name = "bz_white", color = C.white },
  { name = "bz_mouth", color = C.mouth },
}

-- ---------------------------------------------------------------------
-- Signed-distance helpers. Each fn(x, y) is negative inside the shape,
-- measured in pixels, so outlines stay an even width on every curve.
-- ---------------------------------------------------------------------

local function dist_seg(x, y, ax, ay, bx, by)
  local vx, vy = bx - ax, by - ay
  local wx, wy = x - ax, y - ay
  local l2 = vx * vx + vy * vy
  local t = 0
  if l2 > 0 then t = (wx * vx + wy * vy) / l2; t = math.max(0, math.min(1, t)) end
  local dx, dy = wx - vx * t, wy - vy * t
  return math.sqrt(dx * dx + dy * dy), t
end

-- Tapered capsule from a (radius r0) to b (radius r1).
local function cap(ax, ay, bx, by, r0, r1)
  r1 = r1 or r0
  return function(x, y)
    local d, t = dist_seg(x, y, ax, ay, bx, by)
    return d - (r0 + (r1 - r0) * t)
  end
end

local function ell(cx, cy, rx, ry)
  return function(x, y)
    local dx, dy = (x - cx) / rx, (y - cy) / ry
    return (math.sqrt(dx * dx + dy * dy) - 1) * math.min(rx, ry)
  end
end

local function circ(cx, cy, r) return ell(cx, cy, r, r) end

local function uni(...)
  local fs = { ... }
  return function(x, y)
    local m = 1e9
    for i = 1, #fs do
      local v = fs[i](x, y)
      if v < m then m = v end
    end
    return m
  end
end

local function smin(a, b, k)
  local h = math.max(k - math.abs(a - b), 0) / k
  return math.min(a, b) - h * h * k * 0.25
end

local function smooth(fs, k)
  return function(x, y)
    local m = fs[1](x, y)
    for i = 2, #fs do m = smin(m, fs[i](x, y), k) end
    return m
  end
end

local function inter(a, b) return function(x, y) return math.max(a(x, y), b(x, y)) end end
local function sub(a, b) return function(x, y) return math.max(a(x, y), -b(x, y)) end end

-- Horizontal slab between y0 and y1.
local function slab(y0, y1) return function(x, y) return math.max(y0 - y, y - y1) end end

local BB = { -44, -102, 50, 8 }

-- Draw a blob: fill inside fn, ink ring outside fn.
-- paint may be a colour or a function(x, y) -> colour (return nil to skip).
local function blob(c, fn, paint, outline, t, bb)
  t = t or 1
  local o = outline or C.ink
  bb = bb or BB
  local x0, y0, x1, y1 = bb[1], bb[2], bb[3], bb[4]
  local r2 = t * t + 0.6
  for y = y0, y1 do
    for x = x0, x1 do
      if fn(x, y) <= 0 then
        local col = paint
        if type(paint) == "function" then col = paint(x, y) end
        if col then c:pset(x, y, col) end
      elseif o then
        local hit = false
        for oy = -t, t do
          for ox = -t, t do
            if (ox * ox + oy * oy) <= r2 and fn(x + ox, y + oy) <= 0 then hit = true; break end
          end
          if hit then break end
        end
        if hit then c:pset(x, y, o) end
      end
    end
  end
end

-- Ribbon with round ends: ink pass, then colour pass with a highlight core.
local function tail(c, pts, col, col_hi, w)
  for i = 1, #pts - 1 do
    local a, b = pts[i], pts[i + 1]
    blob(c, cap(a[1], a[2], b[1], b[2], w, w - 0.4), col_hi or col, C.ink, 1)
  end
  -- inner colour core slightly thinner so the ink edge stays visible
  for i = 1, #pts - 1 do
    local a, b = pts[i], pts[i + 1]
    blob(c, cap(a[1], a[2], b[1], b[2], w - 1.6, w - 2.0), col, nil, 1)
  end
end

-- ---------------------------------------------------------------------
-- Body parts (all local coords, +x right, feet at y=0)
-- ---------------------------------------------------------------------

-- Sash tails streaming behind the waist knot. kx,ky = knot position.
local function tails(c, kx, ky, a, b)
  tail(c, { { kx, ky }, a[1], a[2] }, C.trim_sh, nil, 3.4)
  tail(c, { { kx, ky }, b[1], b[2] }, C.trim, C.trim_hi, 3.2)
  local e = b[2]
  c:pset(e[1] - 1, e[2], C.trim_hi)
end

-- Baggy trouser leg: hip -> knee -> ankle, with a soft crease highlight.
local function leg(c, hx, hy, kx, ky, ax, ay, back)
  local fn = smooth({ cap(hx, hy, kx, ky, 7.8, 7.2), cap(kx, ky, ax, ay, 7.0, 4.8) }, 2.5)
  local base = back and C.pants_sh or C.pants
  blob(c, fn, function(x, y) return base end, C.ink, 1)
  if not back then
    -- thigh highlight and knee fold on the lit (front) side
    blob(c, inter(fn, cap(hx + 3, hy - 5, kx + 3.4, ky + 2, 1.5, 1.1)), C.pants_hi, nil, 1)
    blob(c, inter(fn, cap(kx + 5, ky + 1, kx + 1.5, ky + 5, 1.0, 0.8)), C.pants_hi, nil, 1)
    blob(c, inter(fn, cap(hx - 3, hy + 3, kx - 4, ky - 1, 1.2, 0.9)), C.pants_sh, nil, 1)
  else
    blob(c, inter(fn, cap(hx - 3, hy - 5, kx - 3.2, ky + 1, 1.3, 1.0)), C.pants, nil, 1)
  end
end

-- Rounded boot facing right. gy is the bottom of the sole (0 on the ground).
local function boot(c, ax, gy, back)
  local heel = cap(ax - 1.5, gy - 8.4, ax + 1.2, gy - 4.6, 4.3, 4.2)
  local toe = cap(ax + 1.2, gy - 4.5, ax + 6.8, gy - 3.9, 4.2, 3.8)
  local fn = smooth({ heel, toe }, 2.4)
  -- cuff wraps the ankle and hides the trouser hem
  local cuff = inter(smooth({ cap(ax - 1.5, gy - 8.4, ax + 0.6, gy - 4.6, 4.3, 4.2), toe }, 2.4), slab(gy - 12, gy - 7.4))
  blob(c, fn, function(x, y)
    if y > gy - 1.8 then return C.boot_sh end
    if x > ax + 1.5 and y < gy - 4.2 then return back and C.boot or C.boot_hi end
    if x < ax - 1 then return back and C.boot_dk or C.boot_sh end
    return back and C.boot_dk or C.boot
  end, C.ink, 1)
  blob(c, cuff, function(x, y)
    if y < gy - 10.2 then return back and C.pants or C.pants_hi end
    return back and C.pants_sh or C.pants
  end, nil, 1)
  -- sole seam
  blob(c, inter(fn, slab(gy - 1.8, gy - 1.1)), C.ink, nil, 1)
end

-- Closed fist.
local function fist(c, x, y)
  local fn = smooth({ ell(x + 0.3, y, 3.5, 3.3), cap(x - 2.1, y - 1.8, x + 1.2, y - 2.2, 1.5, 1.3) }, 1.5)
  blob(c, fn, function(px, py)
    if py > y + 1.2 or px < x - 2.2 then return C.skin_sh end
    if py < y - 2.0 and px > x - 1.4 and px < x + 2 then return C.skin_hi end
    return C.skin
  end, C.ink, 1)
  -- knuckle creases
  c:line(x - 0.5, y + 0.6, x + 1.8, y + 0.4, C.skin_sh, 1)
  c:pset(x + 3, y - 0.6, C.skin_hi)
end

-- Open palm mitten, fingers up. (px,py) = palm centre.
local function palm(c, px, py, tilt)
  tilt = tilt or 0
  local fn = smooth({
    ell(px, py, 3.8, 5.5),
    cap(px - 2.9, py + 1.4, px - 5.0 + tilt, py - 2.2, 1.9, 1.3),
  }, 1.8)
  blob(c, fn, function(x, y)
    if y > py + 3.6 or (x < px - 2.6 and y > py - 0.6) then return C.skin_sh end
    if y < py - 3.2 or (x > px + 1.4 and y < py - 1.0) then return C.skin_hi end
    return C.skin
  end, C.ink, 1)
  -- finger creases
  c:line(px + 1.5, py - 4.4, px + 1.7, py - 0.8, C.skin_sh, 1)
  c:line(px - 1.1, py - 4.8, px - 0.9, py - 1.4, C.skin_sh, 1)
  c:pset(px + 2.8, py - 4, C.skin_hi)
end

-- Arm: shoulder -> elbow (bare skin) -> wrist (wrapped forearm) -> hand.
-- hand: "fist" (default), "open" (palm drawn by the caller), or false.
local function arm(c, sx, sy, ex, ey, wx, wy, hand, palmTilt)
  -- upper arm, bare skin
  local upper = smooth({ cap(sx, sy, ex, ey, 4.2, 3.7), circ(sx, sy, 4.3) }, 2.0)
  blob(c, upper, function(x, y)
    if y > (sy + ey) / 2 + 1.5 then return C.skin_sh end
    if x > sx + 1 and y < sy + 2 then return C.skin_hi end
    return C.skin
  end, C.ink, 1)
  -- forearm, cloth wrap
  local dx, dy = wx - ex, wy - ey
  local len = math.sqrt(dx * dx + dy * dy)
  local fore = smooth({ cap(ex, ey, wx, wy, 3.8, 3.1), circ(ex, ey, 3.7) }, 1.8)
  blob(c, fore, function(x, y)
    local d, t = dist_seg(x, y, ex, ey, wx, wy)
    if len > 1 and (t * len) % 4.2 < 1.0 and d > 1.2 then return C.wrap_sh end
    if len > 1 then
      local vx, vy = (wx - ex) / len, (wy - ey) / len
      if ((x - ex) * vy - (y - ey) * vx) < -2.0 then return C.wrap_sh end
    end
    return C.wrap
  end, C.ink, 1)
  if hand == nil then hand = "fist" end
  if hand == "fist" then
    local ux, uy = 0, 1
    if len > 1 then ux, uy = dx / len, dy / len end
    fist(c, wx + ux * 2.4, wy + uy * 2.4)
  elseif hand == "open" then
    palm(c, wx + 2.5, wy - 3.5, palmTilt)
  end
end

-- Torso: sleeveless cream tunic, curved chest, teal collar and hem.
-- cx = chest centre x, ys = shoulder line y, wx = waist x, yw = waist band y.
local function torso(c, cx, ys, wx, yw)
  -- neck, drawn first so the collar and chin sit over it
  blob(c, cap(cx + 1.5, ys - 8, cx, ys + 1, 3.9, 4.1), function(x, y)
    if x < cx - 1 then return C.skin_sh end
    return C.skin
  end, C.ink, 1)
  local body = smooth({
    ell(cx + 1, ys + 9.5, 11.4, 11.0),
    ell(wx, yw - 1, 10.4, 7.4),
    ell(wx - 0.5, yw + 0.5, 11.2, 5.5),
    cap(cx - 8, ys + 4.5, cx + 9, ys + 4.5, 4.2, 4.2),
  }, 4.5)
  local fn = sub(body, slab(yw + 2.2, yw + 30))
  blob(c, fn, function(x, y)
    -- teal hem stripe just above the sash
    if y > yw - 5.0 and y <= yw - 3.2 then return C.trim end
    if y > yw - 3.2 then return C.trim_sh end
    -- back-side shade
    if (x - cx) < -4.6 + (y - ys) * 0.12 then return C.tunic_sh end
    return C.tunic
  end, C.ink, 1)
  -- chest highlight arc
  blob(c, inter(fn, cap(cx + 6.0, ys + 7, cx + 7.0, ys + 17, 1.6, 1.2)), C.tunic_hi, nil, 1)
  -- teal collar wrapping the neck
  local collar = inter(fn, smooth({ cap(cx - 3, ys - 1.5, cx + 7, ys + 1, 3.4, 3.0) }, 1))
  blob(c, collar, function(x, y)
    if y < ys - 0.8 then return C.trim_hi end
    if y > ys + 2.0 then return C.trim_sh end
    return C.trim
  end, C.ink, 1)
  return fn
end

-- Teal waist sash and back knot.
local function belt(c, wx, yw)
  local fn = smooth({ cap(wx - 9.2, yw - 0.3, wx + 9.2, yw + 0.3, 3.0, 2.7) }, 1)
  blob(c, fn, function(x, y)
    if y < yw - 1.0 then return C.trim_hi end
    if y > yw + 1.2 then return C.trim_sh end
    return C.trim
  end, C.ink, 1)
  -- knot at the back of the waist
  local kx, ky = wx - 9.4, yw + 0.4
  blob(c, circ(kx, ky, 3.2), function(x, y)
    if y < ky - 1.0 then return C.trim_hi end
    if y > ky + 1.2 then return C.trim_sh end
    return C.trim
  end, C.ink, 1)
  return kx, ky
end

-- ---------------------------------------------------------------------
-- Head: swept-back navy hair with three tufts, short jagged fringe,
-- big eyes and a small mouth. hx,hy = face centre.
-- mood = calm | angry | focus | hurt | happy
-- ---------------------------------------------------------------------

local function eye_open(c, ex, ey, rx, ry, browL, browR)
  blob(c, ell(ex, ey, rx, ry), C.white, C.ink, 1, { ex - 7, ey - 7, ex + 7, ey + 7 })
  -- iris and pupil
  blob(c, inter(ell(ex, ey, rx, ry), ell(ex + 0.3, ey + 0.4, rx * 0.62, ry * 0.68)), function(x, y)
    if y > ey + ry * 0.35 then return C.eye_dk end
    return C.eye
  end, nil, 1, { ex - 5, ey - 6, ex + 5, ey + 6 })
  c:pset(ex + 0.4, ey - 0.2, C.ink)
  c:pset(ex - rx * 0.45, ey - ry * 0.42, C.white)
  c:pset(ex - rx * 0.45, ey - ry * 0.42 + 1, C.white)
  -- upper lid
  blob(c, cap(ex - rx - 0.2, ey - ry + 0.9, ex + rx + 0.2, ey - ry + 0.5, 1.15, 1.05), C.ink, nil, 1, { ex - 8, ey - 8, ex + 8, ey - 1 })
  -- brow
  blob(c, cap(ex + browL[1], ey + browL[2], ex + browR[1], ey + browR[2], 1.05, 0.9), C.ink, nil, 1, { ex - 8, ey - 10, ex + 8, ey - 1 })
end

local function head(c, hx, hy, mood)
  -- back hair tufts, drawn first so they sit behind the head
  local tufts = smooth({
    cap(hx - 7, hy - 8, hx - 20, hy - 12.5, 5.2, 1.6),
    cap(hx - 8, hy - 3, hx - 23, hy - 3, 5.2, 1.6),
    cap(hx - 7, hy + 3, hx - 18, hy + 8, 4.6, 1.5),
    cap(hx - 14, hy - 5, hx - 20, hy - 15, 2.6, 1.2),
  }, 2.2)
  blob(c, tufts, function(x, y)
    if y > hy + 1 then return C.hair_sh end
    if y < hy - 9 and x > hx - 17 then return C.hair_hi end
    return C.hair
  end, C.ink, 1)

  -- hair cap
  local hairFn = smooth({ ell(hx - 2.5, hy - 6, 13.4, 12.0), ell(hx + 2.5, hy - 9.5, 10.0, 7.0) }, 3.0)
  blob(c, hairFn, function(x, y)
    if (x - hx) < -5 and y > hy - 5 then return C.hair_sh end
    return C.hair
  end, C.ink, 1)
  -- small cowlick at the top for a less helmet-like outline
  blob(c, cap(hx - 1, hy - 16, hx - 6, hy - 21.5, 2.6, 0.9), function(x, y)
    if x < hx - 4 then return C.hair_hi end
    return C.hair
  end, C.ink, 1, { hx - 12, hy - 26, hx + 6, hy - 12 })
  -- hair shine band across the cap
  blob(c, inter(hairFn, cap(hx - 10, hy - 9, hx + 2, hy - 12.5, 1.9, 1.5)), C.hair_hi, nil, 1)
  blob(c, inter(hairFn, cap(hx + 4, hy - 13, hx + 9, hy - 10.5, 1.5, 1.1)), C.hair_hi, nil, 1)

  -- ear, then face
  blob(c, ell(hx - 8.6, hy + 3, 2.8, 3.6), C.skin_sh, C.ink, 1)
  local faceFn = smooth({ ell(hx + 1.5, hy + 1.5, 11.0, 11.3), ell(hx + 3, hy + 7.5, 7.8, 5.8) }, 3.0)
  blob(c, faceFn, function(x, y)
    if y > hy + 9.2 then return C.skin_sh end
    if x < hx - 8.5 and y > hy + 1 then return C.skin_sh end
    if x > hx + 8.5 and y > hy + 4.5 then return C.skin_sh end
    return C.skin
  end, C.ink, 1)

  -- fringe: short jagged hairline across the top of the face plus a sideburn.
  -- No ink outline, so the fringe joins the hair cap and the face stays open.
  local spikes = uni(
    slab(hy - 18, hy - 4.8),
    cap(hx + 9.4, hy - 10, hx + 9.0, hy - 3.6, 2.5, 0.5),
    cap(hx + 4.4, hy - 10, hx + 3.2, hy - 5.2, 2.4, 0.5),
    cap(hx - 1.0, hy - 10, hx - 2.8, hy - 5.4, 2.4, 0.5),
    cap(hx - 7.2, hy - 9, hx - 9.2, hy + 3.0, 2.5, 0.9)
  )
  local fringe = inter(faceFn, spikes)
  blob(c, fringe, function(x, y)
    if y > hy - 3.0 then return C.hair_sh end
    if y < hy - 8.0 and x > hx - 1 and x < hx + 6 then return C.hair_hi end
    return C.hair
  end, nil, 1)

  -- eyes
  local ey = hy + 2.0
  local far, front = hx - 2.4, hx + 5.8
  if mood == "angry" then
    eye_open(c, far, ey, 2.5, 3.1, { -3.0, -5.2 }, { 2.8, -3.4 })
    eye_open(c, front, ey - 0.2, 2.6, 3.4, { -2.8, -3.6 }, { 3.0, -5.4 })
  elseif mood == "focus" then
    -- narrowed eyes
    blob(c, ell(far, ey, 2.6, 2.2), C.white, C.ink, 1, { far - 5, ey - 5, far + 5, ey + 5 })
    blob(c, inter(ell(far, ey, 2.6, 2.2), ell(far + 0.5, ey + 0.2, 1.6, 1.8)), C.eye, nil, 1, { far - 4, ey - 3, far + 4, ey + 3 })
    blob(c, ell(front, ey - 0.2, 2.7, 2.5), C.white, C.ink, 1, { front - 5, ey - 5, front + 5, ey + 5 })
    blob(c, inter(ell(front, ey - 0.2, 2.7, 2.5), ell(front + 0.5, ey, 1.7, 2.0)), C.eye, nil, 1, { front - 4, ey - 4, front + 4, ey + 4 })
    c:pset(far + 0.5, ey, C.ink); c:pset(front + 0.5, ey - 0.2, C.ink)
    c:pset(far - 0.8, ey - 1.2, C.white); c:pset(front - 0.8, ey - 1.4, C.white)
    blob(c, cap(far - 3.1, ey - 3.6, far + 2.9, ey - 2.2, 1.3, 1.2), C.ink, nil, 1, { far - 6, ey - 6, far + 5, ey })
    blob(c, cap(front - 3.0, ey - 2.4, front + 3.1, ey - 3.8, 1.3, 1.2), C.ink, nil, 1, { front - 6, ey - 6, front + 6, ey })
  elseif mood == "hurt" then
    -- squeezed-shut eyes
    blob(c, cap(far - 2.4, ey + 1.4, far, ey - 1.6, 1.1, 1.0), C.ink, nil, 1, { far - 5, ey - 4, far + 5, ey + 4 })
    blob(c, cap(far, ey - 1.6, far + 2.4, ey + 1.4, 1.0, 1.1), C.ink, nil, 1, { far - 5, ey - 4, far + 5, ey + 4 })
    blob(c, cap(front - 2.5, ey + 1.2, front, ey - 1.8, 1.1, 1.0), C.ink, nil, 1, { front - 5, ey - 4, front + 5, ey + 4 })
    blob(c, cap(front, ey - 1.8, front + 2.5, ey + 1.2, 1.0, 1.1), C.ink, nil, 1, { front - 5, ey - 4, front + 5, ey + 4 })
    blob(c, cap(far - 2.9, ey - 4.6, far + 2.5, ey - 5.4, 1.0, 0.9), C.ink, nil, 1, { far - 7, ey - 8, far + 6, ey })
    blob(c, cap(front - 2.5, ey - 5.4, front + 2.9, ey - 4.6, 0.9, 1.0), C.ink, nil, 1, { front - 6, ey - 8, front + 7, ey })
  elseif mood == "happy" then
    -- closed smiling eyes
    for _, ex in ipairs({ far, front }) do
      blob(c, cap(ex - 2.6, ey + 1.2, ex - 0.6, ey - 1.6, 1.15, 1.05), C.ink, nil, 1, { ex - 5, ey - 4, ex + 5, ey + 4 })
      blob(c, cap(ex - 0.6, ey - 1.6, ex + 2.4, ey + 0.8, 1.05, 1.1), C.ink, nil, 1, { ex - 5, ey - 4, ex + 5, ey + 4 })
    end
    blob(c, cap(far - 3.0, ey - 4.4, far + 2.4, ey - 5.2, 1.0, 0.9), C.hair, nil, 1)
    blob(c, cap(front - 2.6, ey - 5.2, front + 3.0, ey - 4.4, 0.9, 1.0), C.hair, nil, 1)
  else -- calm
    eye_open(c, far, ey, 2.4, 3.0, { -2.8, -4.6 }, { 2.6, -4.8 })
    eye_open(c, front, ey - 0.2, 2.6, 3.4, { -2.8, -4.8 }, { 2.8, -4.6 })
  end

  -- nose
  blob(c, cap(hx + 10.0, hy + 4.6, hx + 9.8, hy + 5.8, 0.9, 0.9), C.skin_sh, nil, 1, { hx + 6, hy + 2, hx + 14, hy + 10 })

  -- mouth
  local my = hy + 9.0
  local mb = { hx - 2, my - 5, hx + 14, my + 5 }
  if mood == "angry" then
    blob(c, ell(hx + 5.2, my + 0.6, 3.0, 2.4), function(x, y)
      if y < my - 0.6 then return C.white end
      if y > my + 1.6 then return C.mouth end
      return C.ink
    end, C.ink, 1, mb)
  elseif mood == "focus" then
    blob(c, cap(hx + 3.2, my, hx + 7.2, my + 0.3, 0.95, 0.8), C.mouth, nil, 1, mb)
    blob(c, cap(hx + 7.2, my + 0.3, hx + 8.0, my - 0.6, 0.8, 0.7), C.mouth, nil, 1, mb)
  elseif mood == "hurt" then
    blob(c, ell(hx + 5.4, my + 0.4, 2.3, 1.9), function(x, y)
      if y > my + 1.2 then return C.mouth end
      return C.ink
    end, C.ink, 1, mb)
  elseif mood == "happy" then
    blob(c, ell(hx + 4.8, my + 0.6, 3.4, 2.5), function(x, y)
      if y < my - 0.6 then return C.white end
      if y > my + 1.8 then return C.mouth end
      return C.ink
    end, C.ink, 1, mb)
  else -- calm
    blob(c, cap(hx + 2.6, my, hx + 7.0, my - 0.2, 0.9, 0.8), C.mouth, nil, 1, mb)
    blob(c, cap(hx + 7.0, my - 0.2, hx + 7.8, my - 1.2, 0.8, 0.7), C.mouth, nil, 1, mb)
  end
end

-- ---------------------------------------------------------------------
-- Poses
-- ---------------------------------------------------------------------

local function pose_idle(c)
  tails(c, -8, -42, { { -16, -38 }, { -17, -28 } }, { { -13, -34 }, { -13, -25 } })
  arm(c, -8, -60, -13, -51, -13, -43, "fist")
  leg(c, -5, -45, -6, -26, -6, -9, true); boot(c, -6, 0, true)
  leg(c, 5, -45, 6, -26, 6, -9, false); boot(c, 6, 0, false)
  torso(c, 1, -63, 0, -42)
  belt(c, 0, -42)
  head(c, 3, -77, "calm")
  arm(c, 10.5, -60, 15, -51, 14, -43, "fist")
end

local function pose_walk(c)
  tails(c, -8, -43, { { -16, -42 }, { -23, -38 } }, { { -14, -38 }, { -20, -31 } })
  -- back arm swings forward, drawn behind the torso
  arm(c, -6, -60, 3, -55, 11, -58, "fist")
  -- back leg pushes off, heel raised
  leg(c, -5, -45, -8, -28, -13, -10, true); boot(c, -13, -1.5, true)
  leg(c, 5, -45, 10, -28, 14, -10, false); boot(c, 14, 0, false)
  torso(c, 3, -63, 1, -42)
  belt(c, 1, -42)
  head(c, 5, -77, "calm")
  -- front arm swings back, drawn in front of the torso
  arm(c, 11, -60, 3, -55, -6, -51, "fist")
end

local function pose_attack(c)
  tails(c, -10, -41, { { -19, -46 }, { -29, -43 } }, { { -18, -39 }, { -27, -33 } })
  -- back arm chambered at the hip
  arm(c, -5, -60, -13, -52, -9, -43, "fist")
  -- back leg drives, front leg lunges
  leg(c, -5, -44, -9, -26, -15, -9, true); boot(c, -15, 0, true)
  leg(c, 3, -44, 11, -27, 17, -9, false); boot(c, 17, 0, false)
  torso(c, 5, -61, 0, -40)
  belt(c, 0, -40)
  head(c, 8, -75, "angry")
  -- front arm thrust forward, open palm
  arm(c, 12, -60, 22, -57, 31, -55, "open")
end

local function pose_block(c)
  tails(c, -8, -41, { { -15, -36 }, { -15, -27 } }, { { -12, -32 }, { -10, -24 } })
  leg(c, -4, -43, -8, -25, -10, -9, true); boot(c, -10, 0, true)
  leg(c, 3, -43, 8, -25, 10, -9, false); boot(c, 10, 0, false)
  torso(c, -1, -61, 0, -40)
  belt(c, 0, -40)
  head(c, -1, -75, "focus")
  -- low arm across the chest, then high arm guarding the chin
  arm(c, -5, -59, 0, -48, 7, -50, "fist")
  arm(c, 6, -60, 11, -53, 13, -59, "fist")
end

local function pose_hit(c)
  tails(c, -11, -42, { { -21, -47 }, { -29, -45 } }, { { -20, -40 }, { -26, -33 } })
  -- back arm flung behind
  arm(c, -10, -60, -18, -56, -23, -50, "open")
  -- back leg planted, front leg kicked clear of the floor
  leg(c, -7, -45, -12, -27, -16, -9, true); boot(c, -16, 0, true)
  leg(c, 0, -45, 8, -32, 12, -21, false); boot(c, 13, -12, false)
  torso(c, -8, -62, -2, -42)
  belt(c, -2, -42)
  head(c, -11, -77, "hurt")
  -- front arm thrown up
  arm(c, -5, -60, 2, -68, 7, -76, "open")
end

local function pose_win(c)
  tails(c, -8, -42, { { -15, -37 }, { -18, -28 } }, { { -12, -36 }, { -12, -27 } })
  -- back hand rests on the hip
  arm(c, -7, -61, -15, -55, -11, -46, "fist")
  leg(c, -5, -45, -6, -26, -7, -9, true); boot(c, -7, 0, true)
  leg(c, 5, -45, 6, -26, 7, -9, false); boot(c, 7, 0, false)
  torso(c, 1, -63, 0, -42)
  belt(c, 0, -42)
  head(c, 4, -78, "happy")
  -- front fist raised high
  arm(c, 10, -62, 16, -69, 15, -79, "fist")
end

local POSE_FN = {
  idle = pose_idle, walk = pose_walk, attack = pose_attack,
  block = pose_block, hit = pose_hit, win = pose_win,
}

-- Draw one pose on any canvas, using the 96x128 cell anchor (pivot 48, ground 121).
function M.drawPose(c, id)
  local fn = POSE_FN[id]
  if not fn then error("unknown Benderz pose: " .. tostring(id)) end
  c:setOffset(M.PIVOT_X, M.BASELINE)
  fn(c)
  c:setOffset(0, 0)
end

-- Standalone 96x128 transparent canvas for a pose.
function M.poseCanvas(id)
  local c = Draw.Canvas.new(M.CELL_W, M.CELL_H)
  M.drawPose(c, id)
  return c
end

return M
