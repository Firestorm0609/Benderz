-- Effects: smoke, impact frames, bursts, magic circles, shield, cards, energy.
local P = require("palette").P
local M = {}

local function h(n) local v = math.sin(n * 12.9898 + 78.233) * 43758.5453; return v - math.floor(v) end
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local function lerp(a, b, t) return a + (b - a) * t end
local function ease_out(t) t = clamp(t, 0, 1); return 1 - (1 - t) ^ 3 end
local function ease_in(t) t = clamp(t, 0, 1); return t ^ 3 end
local function smooth(t) t = clamp(t, 0, 1); return t * t * (3 - 2 * t) end
M.h, M.clamp, M.lerp, M.ease_out, M.ease_in, M.smooth = h, clamp, lerp, ease_out, ease_in, smooth

M.TONE = {
  smoke = { P.ink, P.smoke1, P.smoke3, P.smoke0 },
  light = { P.ink, P.smoke2, P.smoke4, P.smoke1 },
  gold = { P.ink, P.gold3, P.gold1, P.gold5 },
  gold_smoke = { P.ink, P.smoke1, P.cream, P.stone4 },
  purple = { P.ink, P.mag4, P.mag2, P.mag6 },
  purple_light = { P.ink, P.mag3, P.mag1, P.mag5 },
  ash = { P.ink, P.mag4, P.mag2, P.mag6 },
}

-- ---------------------------------------------------------------------
-- Stars, bursts, sparks
-- ---------------------------------------------------------------------
local function star_pts(cx, cy, r_out, r_in, points, rot)
  local pts = {}
  for i = 0, points * 2 - 1 do
    local a = rot + i * math.pi / points
    local r = (i % 2 == 0) and r_out or r_in
    pts[#pts + 1] = { cx + math.cos(a) * r, cy + math.sin(a) * r }
  end
  return pts
end
M.star_pts = star_pts

function M.burst(c, x, y, r, points, col, rot, inner, inner_col)
  c:poly(star_pts(x, y, r, r * 0.42, points, rot), col)
  if inner then c:poly(star_pts(x, y, r * 0.62, r * 0.24, points, rot + 0.22), inner_col) end
end

function M.sparkle(c, x, y, r, col, center)
  c:rect(x - r, y, x + r, y, col); c:rect(x, y - r, x, y + r, col)
  if r > 2 then c:pset(x - 1, y - 1, col); c:pset(x + 1, y - 1, col); c:pset(x - 1, y + 1, col); c:pset(x + 1, y + 1, col) end
  if center then c:pset(x, y, center) end
end

function M.diamond(c, x, y, r, col)
  c:poly({{ x, y - r }, { x + r, y }, { x, y + r }, { x - r, y }}, col)
end

-- ---------------------------------------------------------------------
-- Impact frames: every hit gets frame H (full flash), H+1 (burst), H+2 (ring).
-- ---------------------------------------------------------------------
function M.impact(c, hit, age, W, H)
  local gold = hit.kind == "gold" or hit.kind == "big_gold"
  local big = hit.kind == "big" or hit.kind == "big_gold"
  local flash = gold and P.impact_gold or P.impact_purple
  local accent = gold and P.gold2 or P.mag2
  local hot = gold and P.gold3 or P.mag3
  local ink = gold and P.hit_ink or P.mag7
  local x, y, R = hit.x, hit.y, hit.r or 22
  local rot = (hit.f * 0.37) % 1.2
  if age == 0 then
    -- frame H: full-frame impact flash, ink comic burst, cut wedges
    c:rect(-4, -4, W + 3, H + 3, flash)
    -- broad diagonal focus wedges, kept pale so the burst reads first
    for i = 0, 7 do
      local a = rot + i * math.pi / 4
      local r0, r1 = (i % 2 == 0) and R * 1.05 or R * 1.5, 330
      local w = (i % 2 == 0) and 0.055 or 0.028
      c:poly({ { x + math.cos(a) * r0, y + math.sin(a) * r0 }, { x + math.cos(a - w) * r1, y + math.sin(a - w) * r1 },
        { x + math.cos(a + w) * r1, y + math.sin(a + w) * r1 } }, accent)
    end
    local RR = big and R * 2.1 or R * 1.75
    c:poly(star_pts(x, y, RR, RR * 0.36, big and 12 or 10, rot), ink)
    c:poly(star_pts(x, y, RR * 0.78, RR * 0.28, big and 12 or 10, rot + 0.14), flash)
    c:poly(star_pts(x, y, RR * 0.48, RR * 0.2, 8, rot + 0.32), hot)
    c:ellipse(x, y, math.floor(RR * 0.22), math.floor(RR * 0.22), P.white)
    -- flying ink chunks
    for i = 1, 10 do
      local a = h(hit.f * 3 + i * 7) * math.pi * 2
      local d = RR * (0.9 + h(i + hit.f) * 0.9)
      local px, py = x + math.cos(a) * d, y + math.sin(a) * d
      if px > 2 and px < W - 3 and py > 2 and py < H - 3 then
        local s = 1 + math.floor(h(i * 3 + hit.f) * 3)
        c:poly({{ px, py - s }, { px + s, py }, { px, py + s }, { px - s, py }}, (i % 2 == 0) and ink or accent)
      end
    end
  elseif age == 1 then
    -- frame H+1: radial spike burst, speed lines and ink
    local RR = big and R * 1.55 or R * 1.3
    c:poly(star_pts(x, y, RR * 1.1, RR * 0.34, 12, rot + 0.2), ink)
    c:poly(star_pts(x, y, RR, RR * 0.36, 12, rot + 0.2), accent)
    c:poly(star_pts(x, y, RR * 0.58, RR * 0.22, 8, rot + 0.45), flash)
    c:ellipse(x, y, math.floor(R * 0.26), math.floor(R * 0.26), P.white)
    for i = 0, 15 do
      local a = rot + i * math.pi / 8 + 0.1
      local r0 = R * (1.15 + h(i + hit.f * 2) * 0.4)
      local r1 = r0 + R * (0.7 + h(i * 5 + hit.f) * 0.9)
      c:line(x + math.cos(a) * r0, y + math.sin(a) * r0, x + math.cos(a) * r1, y + math.sin(a) * r1, (i % 2 == 0) and ink or accent, (i % 3 == 0) and 2 or 1)
    end
    for i = 1, 12 do
      local a = h(hit.f + i * 13) * math.pi * 2
      local d = R * (1.25 + h(i * 3 + hit.f) * 0.8)
      local px, py = x + math.cos(a) * d, y + math.sin(a) * d
      local s = 1 + math.floor(h(i + hit.f) * 2)
      c:rect(px - s, py - s, px + s - 1, py + s - 1, (i % 3 == 0) and P.white or accent)
    end
  elseif age == 2 then
    -- frame H+2: shock ring and a last spray
    c:ring(x, y, R * 1.05, R * 0.82, ink, 0.1)
    c:ring(x, y, R * 0.92, R * 0.72, accent, 0.2)
    c:ring(x, y, R * 0.58, R * 0.45, flash, 0.05)
    for i = 0, 7 do
      local a = rot + i * math.pi / 4
      local d = R * 1.12
      local px, py = x + math.cos(a) * d, y + math.sin(a) * d * 0.85
      M.diamond(c, px, py, (i % 2 == 0) and 3 or 2, (i % 2 == 0) and flash or accent)
    end
  end
end

-- ---------------------------------------------------------------------
-- Smoke
-- ---------------------------------------------------------------------
function M.puff(c, x, y, r, seed, tone)
  if r < 2 then return end
  tone = tone or M.TONE.smoke
  local q = h(seed)
  local blobs = {
    { 0, 0, 1.0 }, { -0.75 * r, -0.12 * r, 0.66 }, { 0.72 * r, -0.2 * r, 0.62 }, { -0.34 * r, -0.62 * r, 0.62 },
    { 0.36 * r, -0.6 * r, 0.56 }, { -0.5 * r, 0.42 * r, 0.56 }, { 0.5 * r, 0.44 * r, 0.54 },
  }
  for i, b in ipairs(blobs) do
    local bx, by, br = x + b[1], y + b[2], r * b[3]
    c:ellipse(bx, by, br + 1, br + 1, tone[1])
  end
  for i, b in ipairs(blobs) do
    local bx, by, br = x + b[1], y + b[2], r * b[3]
    c:ellipse(bx, by, br, br, tone[2])
  end
  for i, b in ipairs(blobs) do
    local bx, by, br = x + b[1] - r * 0.22, y + b[2] - r * 0.28, r * b[3] * 0.55
    if br >= 2 then c:ellipse(bx, by, br, br * 0.86, tone[3]) end
  end
  -- small swirled shadow notches on the underside
  c:ellipse(x + r * 0.32, y + r * 0.45, math.max(1, r * 0.28), math.max(1, r * 0.18), tone[4])
end

-- A cloud of puffs. progress 0..1 thins the cloud by shrinking/removing puffs.
function M.smoke_cloud(c, cx, cy, rx, ry, n, seed, baseR, progress, tone)
  progress = progress or 0
  tone = tone or M.TONE.smoke
  local keep = 1 - progress * 0.9
  local size = (progress > 0.55) and (1 - progress * 0.72) or 1
  if size <= 0.08 then return end
  for i = 1, n do
    local hv = h(seed + i * 17.3)
    local hv2 = h(seed * 1.7 + i * 9.1)
    if hv <= keep then
      local a = hv2 * math.pi * 2
      local d = math.sqrt(h(seed * 2.1 + i * 3.7)) * 0.82
      local px = cx + math.cos(a) * rx * d
      local py = cy + math.sin(a) * ry * d
      local rr = baseR * (0.62 + h(seed + i * 5.5) * 0.6) * size
      M.puff(c, px, py, rr, seed + i * 13, tone)
    end
  end
end

function M.dust_ring(c, cx, cy, rx, ry, n, seed, baseR, progress, tone)
  progress = progress or 0
  local size = 1 - progress * 0.7
  if size < 0.1 then return end
  for i = 1, n do
    local a = i * math.pi * 2 / n + h(seed + i) * 0.4
    local d = 0.78 + h(seed * 3 + i * 5) * 0.3
    local px = cx + math.cos(a) * rx * d * (0.55 + progress * 0.55)
    local py = cy + math.sin(a) * ry * d * (0.55 + progress * 0.5)
    M.puff(c, px, py, baseR * (0.65 + h(i * 7 + seed) * 0.55) * size, seed + i * 11, tone or M.TONE.smoke)
  end
end

-- ---------------------------------------------------------------------
-- Torches, embers, motes
-- ---------------------------------------------------------------------
function M.torch(c, x, y, t)
  local f = t // 2
  local sway = math.sin(f * 0.9) * 1.6
  local sway2 = math.sin(f * 0.55 + 1) * 1.2
  local hgt = 11 + ((f * 7) % 3)
  -- outer flame
  c:shape({{ x - 5, y }, { x - 6, y - 4 }, { x - 2 + sway, y - hgt }, { x + 2 + sway2, y - hgt - 4 }, { x + 5, y - 5 }, { x + 5, y }}, P.gold4, P.ink, 2)
  c:shape({{ x - 4, y - 1 }, { x - 4, y - 4 }, { x - 1 + sway, y - hgt + 2 }, { x + 1 + sway2, y - hgt - 1 }, { x + 3, y - 4 }, { x + 4, y - 1 }}, P.gold3, nil)
  c:shape({{ x - 2, y - 1 }, { x - 2, y - 4 }, { x + sway * 0.6, y - hgt + 5 }, { x + 2, y - 4 }, { x + 2, y - 1 }}, P.gold1, nil)
  c:ellipse(x + sway * 0.4, y - 3, 1, 2, P.gold0)
  -- sparks
  for i = 1, 4 do
    local life = ((f + i * 5) % 14) / 14
    local px = x + math.sin(f * 0.6 + i * 2.2) * 7 * (0.4 + life)
    local py = y - 10 - life * 34
    if (f + i * 3) % 3 ~= 0 then c:pset(math.floor(px + 0.5), math.floor(py + 0.5), (i % 2 == 0) and P.gold2 or P.gold3) end
  end
end

-- Floating arena dust / purple motes. Continuous ambient particles.
function M.motes(c, t, count, kind)
  for i = 1, count do
    local sp = 0.4 + h(i * 3.1) * 0.8
    local life = ((t * sp + h(i * 7.7) * 300) % 160) / 160
    local x = 8 + h(i * 17.1) * 164 + math.sin(t * 0.03 + i) * 6
    local y = 300 - life * 240
    local col = P.stone5
    if kind == "gold" then col = (i % 3 == 0) and P.gold2 or P.gold4
    elseif kind == "purple" then col = (i % 3 == 0) and P.mag2 or P.mag4
    elseif kind == "mixed" then col = (i % 2 == 0) and P.gold4 or P.mag3 end
    if life < 0.85 and (i % 4 ~= 0 or life < 0.5) then c:pset(math.floor(x + 0.5), math.floor(y + 0.5), col) end
  end
end

-- ---------------------------------------------------------------------
-- Floor magic circles (drawn under actors)
-- ---------------------------------------------------------------------
function M.magic_circle(c, cx, cy, rx, ry, t, kind, strength)
  strength = strength or 1
  local main, hi, lo, rune
  if kind == "gold" then main, hi, lo, rune = P.gold4, P.gold2, P.gold6, P.gold1
  elseif kind == "gold_hot" then main, hi, lo, rune = P.gold3, P.gold1, P.gold5, P.gold0
  else main, hi, lo, rune = P.mag4, P.mag2, P.mag5, P.mag1 end
  local phase = (t // 4) / 32
  c:ring(cx, cy, rx, ry, lo, phase)
  c:ring(cx, cy, rx - 2, ry - 1, main, -phase * 1.5)
  c:ring(cx, cy, rx * 0.82, ry * 0.82, hi, phase * 2)
  c:ring(cx, cy, rx * 0.55, ry * 0.55, main, -phase * 2)
  if strength > 0.5 then
    -- hexagram lines in perspective
    for k = 0, 1 do
      local pts = {}
      for i = 0, 3 do
        local a = k * math.pi / 3 + i * 2 * math.pi / 3 + phase * 0.5
        pts[#pts + 1] = { cx + math.cos(a) * rx * 0.72, cy + math.sin(a) * ry * 0.72 }
      end
      for i = 1, 3 do c:line(pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2], (k == 0) and main or lo, 1) end
    end
    for i = 0, 11 do
      local a = i * math.pi / 6 - phase
      local x, y = cx + math.cos(a) * rx * 0.91, cy + math.sin(a) * ry * 0.91
      if rx > 35 then c:rect(math.floor(x) - 1, math.floor(y) - 1, math.floor(x) + 1, math.floor(y) + 1, (i % 3 == 0) and rune or hi)
      else c:pset(math.floor(x + 0.5), math.floor(y + 0.5), (i % 3 == 0) and rune or hi) end
    end
  else
    for i = 0, 7 do
      local a = i * math.pi / 4 + phase
      c:pset(math.floor(cx + math.cos(a) * rx * 0.9 + 0.5), math.floor(cy + math.sin(a) * ry * 0.9 + 0.5), hi)
    end
  end
  -- rising glints along the rim
  for i = 1, 6 do
    local a = h(i * 9.1 + t // 6) * math.pi * 2
    local u = ((t + i * 11) % 24) / 24
    local x, y = cx + math.cos(a) * rx * 0.8, cy + math.sin(a) * ry * 0.8 - u * 14
    if i % 2 == 0 or kind ~= "gold" then c:pset(math.floor(x + 0.5), math.floor(y + 0.5), rune) end
  end
end

-- Orbiting rune sparks, e.g. around the card or staff.
function M.orbit_sparks(c, cx, cy, rx, ry, t, n, col, col2)
  for i = 1, n do
    local a = t * 0.11 + i * math.pi * 2 / n
    local x = cx + math.cos(a) * rx
    local y = cy + math.sin(a) * ry
    c:pset(math.floor(x + 0.5), math.floor(y + 0.5), (i % 2 == 0) and col or col2)
    if i % 3 == 0 then c:pset(math.floor(x + 0.5) + 1, math.floor(y + 0.5), col) end
  end
end

-- ---------------------------------------------------------------------
-- Shield around Yugi
-- ---------------------------------------------------------------------
function M.shield(c, cx, cy, rx, ry, t, power)
  power = power or 1
  local dash = 6
  local shift = (t // 2) % dash
  local steps = 96
  for i = 0, steps - 1 do
    if ((i + shift) % dash) < 4 then
      local a = i / steps * math.pi * 2
      local x, y = cx + math.cos(a) * rx, cy + math.sin(a) * ry
      local col = (i % 12 < 6) and P.shield or P.shield_sh
      c:pset(math.floor(x + 0.5), math.floor(y + 0.5), col)
      c:pset(math.floor(x + 0.5), math.floor(y + 0.5) + 1, (i % 12 < 6) and P.shield_sh or P.mag3)
      if power > 0.7 then c:pset(math.floor(x + 0.5) - 1, math.floor(y + 0.5), P.mag2) end
    end
  end
  -- hexagonal nodes
  for i = 0, 5 do
    local a = i * math.pi / 3 + (t // 8) * 0.08
    local x, y = cx + math.cos(a) * rx, cy + math.sin(a) * ry
    local ix, iy = math.floor(x + 0.5), math.floor(y + 0.5)
    c:frame(ix - 2, iy - 2, ix + 2, iy + 2, P.mag4)
    c:pset(ix, iy - 1, P.mag1); c:pset(ix - 1, iy, P.mag1); c:pset(ix, iy, P.white); c:pset(ix + 1, iy, P.mag2); c:pset(ix, iy + 1, P.mag2)
  end
  -- faint vertical energy threads
  for i = 1, 4 do
    local a = i * math.pi / 2 + 0.7
    local x, y = cx + math.cos(a) * rx * 0.98, cy + math.sin(a) * ry * 0.98
    c:line(math.floor(x), math.floor(y), math.floor(x) + math.sin(t * 0.2 + i) * 3, math.floor(y) - 9 - power * 6, P.shield_sh, 1)
  end
end

-- ---------------------------------------------------------------------
-- Chakra aura (drawn over Naruto, but only around his outline)
-- ---------------------------------------------------------------------
function M.chakra_aura(c, x, y, t, power)
  power = clamp(power, 0, 1)
  if power <= 0 then return end
  local fl = (t // 2) % 2
  local top = y - 62 - power * 7
  local reach = 11 + power * 7 + fl * 2
  -- side flame tongues and a crown above the head
  for s = -1, 1, 2 do
    for i = 0, 3 do
      local yy = y - 8 - i * 12 - fl * 2
      local r = reach * (0.55 + 0.25 * ((i + fl) % 2)) * power
      local tipx, tipy = x + s * (18 + power * 6 + i * 1.5), yy - 10
      c:poly({{ x + s * (9 + power * 3), yy + 6 }, { tipx, tipy }, { x + s * 12, yy + 1 }}, (i % 2 == 0) and P.gold4 or P.gold3)
      c:poly({{ x + s * 10, yy + 4 }, { x + s * (r + 12), yy - 3 }, { x + s * 12, yy + 1 }}, P.gold2)
    end
  end
  for i = 0, 4 do
    local bx = x - 12 + i * 6
    local tip = top - 6 - ((i * 5 + fl * 3) % 7)
    c:poly({{ bx - 3, top + 8 }, { bx + (i - 2) * 1.2, tip }, { bx + 3, top + 8 }}, (i % 2 == 0) and P.gold3 or P.gold4)
    c:poly({{ bx - 1, top + 7 }, { bx + (i - 2) * 1.2, tip + 4 }, { bx + 1, top + 7 }}, P.gold1)
  end
  -- rising embers
  for i = 1, 10 do
    local life = ((t * (0.5 + h(i) * 0.6) + i * 9) % 26) / 26
    local px = x + (h(i * 3.3) - 0.5) * 44 + math.sin(t * 0.2 + i) * 4
    local py = y - 4 - life * (64 + power * 14)
    if i % 3 ~= 0 or life < 0.7 then c:pset(math.floor(px + 0.5), math.floor(py + 0.5), (i % 2 == 0) and P.gold1 or P.gold2) end
  end
  -- ground flare pixels
  for i = -2, 2 do
    c:hline(x + i * 8 - 3, x + i * 8 + 3, y + 1, (i % 2 == 0) and P.gold3 or P.gold4)
  end
end

-- ---------------------------------------------------------------------
-- Cards
-- ---------------------------------------------------------------------
function M.card(c, cx, cy, face, phase, scale)
  scale = scale or 1
  local w = math.floor(24 * scale * math.abs(math.cos(phase)))
  local h = math.floor(36 * scale)
  if w < 4 then
    -- edge-on spin frame
    c:rect(cx - 2, cy - h // 2, cx + 2, cy + h // 2, P.ink)
    c:rect(cx - 1, cy - h // 2 + 1, cx + 1, cy + h // 2 - 1, P.card_edge)
    c:rect(cx, cy - h // 2 + 3, cx, cy + h // 2 - 3, P.white)
    M.sparkle(c, cx, cy - h // 2 - 3, 3, P.mag1, P.white)
    return w, h
  end
  local x0, y0, x1, y1 = cx - w // 2, cy - h // 2, cx + w // 2, cy + h // 2
  local show_face = math.cos(phase) > 0 and face
  c:rect(x0 + 2, y0 + 3, x1 + 2, y1 + 3, P.ink)
  c:rect(x0, y0, x1, y1, P.ink)
  c:rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, P.card_edge)
  c:rect(x0 + 2, y0 + 2, x1 - 2, y1 - 2, show_face and P.cream or P.card_back)
  if w >= 14 then
    c:frame(x0 + 4, y0 + 4, x1 - 4, y1 - 4, show_face and P.mag3 or P.card_edge)
  end
  if show_face then
    -- Dark Magician card face: title bar, purple art, tiny mage silhouette
    c:rect(x0 + 3, y0 + 3, x1 - 3, y0 + 8, P.mag4)
    c:hline(x0 + 4, x1 - 4, y0 + 5, P.mag1)
    c:rect(x0 + 5, y0 + 10, x1 - 5, y1 - 9, P.mag5)
    c:frame(x0 + 5, y0 + 10, x1 - 5, y1 - 9, P.mag2)
    if w >= 18 then
      local mx, my = cx, y0 + 24
      c:shape({{ mx - 8, my + 9 }, { mx + 8, my + 9 }, { mx + 2, my - 2 }, { mx - 2, my - 2 }}, P.dm_purple, P.ink, 2)
      c:shape({{ mx - 8, my - 2 }, { mx + 6, my - 10 }, { mx + 2, my - 1 }}, P.dm_hat, nil)
      c:ellipse(mx, my, 4, 4, P.dm_skin); c:rect(mx - 3, my - 1, mx + 3, my, P.ink)
      c:pset(mx - 7, my + 2, P.dm_green_hi); c:line(mx - 7, my + 2, mx - 7, my + 8, P.ink, 2)
      c:pset(mx, my + 4, P.dm_trim)
    end
    c:rect(x0 + 4, y1 - 7, x1 - 4, y1 - 4, P.mag4)
    for sx = x0 + 5, x1 - 5, 3 do c:pset(sx, y1 - 5, P.gold1) end
  else
    -- card back: diamond sigil
    local d = math.min(w // 2 - 5, 9)
    c:poly({{ cx, cy - d }, { cx + d, cy }, { cx, cy + d }, { cx - d, cy }}, P.card_back_hi)
    c:poly({{ cx, cy - d + 2 }, { cx + d - 2, cy }, { cx, cy + d - 2 }, { cx - d + 2, cy }}, P.card_back)
    c:poly({{ cx, cy - d + 4 }, { cx + d - 4, cy }, { cx, cy + d - 4 }, { cx - d + 4, cy }}, P.card_edge)
    c:pset(cx, cy, P.card_back_hi)
  end
  -- edge highlights
  c:hline(x0 + 2, x1 - 2, y0 + 2, P.gold1)
  return w, h
end

-- ---------------------------------------------------------------------
-- Energy beams, pillars, blast rings
-- ---------------------------------------------------------------------
function M.beam(c, x0, y0, x1, y1, width, t, kind)
  local c0, c1, c2, c3
  if kind == "gold" then c0, c1, c2, c3 = P.gold5, P.gold3, P.gold1, P.white
  else c0, c1, c2, c3 = P.mag5, P.mag3, P.mag1, P.white end
  local dx, dy = x1 - x0, y1 - y0
  local len = math.sqrt(dx * dx + dy * dy)
  if len < 1 then return end
  local nx, ny = -dy / len, dx / len
  local fl = math.sin(t * 0.8) * 1.5
  local w0, w1, w2 = width, math.max(1, width - 4), math.max(1, width // 3)
  c:poly({{ x0 + nx * w0, y0 + ny * w0 }, { x1 + nx * w0, y1 + ny * w0 }, { x1 - nx * w0, y1 - ny * w0 }, { x0 - nx * w0, y0 - ny * w0 }}, c0)
  c:poly({{ x0 + nx * w1, y0 + ny * w1 }, { x1 + nx * w1, y1 + ny * w1 }, { x1 - nx * w1, y1 - ny * w1 }, { x0 - nx * w1, y0 - ny * w1 }}, c1)
  c:poly({{ x0 + nx * w2 + fl, y0 + ny * w2 + fl }, { x1 + nx * w2 + fl, y1 + ny * w2 + fl }, { x1 - nx * w2 + fl, y1 - ny * w2 + fl }, { x0 - nx * w2 + fl, y0 - ny * w2 + fl }}, c2)
  c:line(x0, y0, x1, y1, c3, math.max(1, w2 // 2))
  -- crackling arcs alongside
  for k = 0, 2 do
    local off = (k - 1) * width * 0.85 + math.sin(t * 0.5 + k * 2) * 2
    local px0, py0 = x0 + nx * off, y0 + ny * off
    local px1, py1 = x1 + nx * off, y1 + ny * off
    local steps = 4
    for s = 0, steps - 1 do
      local u0, u1 = s / steps, (s + 1) / steps
      local j0 = math.sin(t * 0.9 + s * 3.7 + k) * 3
      local j1 = math.sin(t * 0.9 + (s + 1) * 3.7 + k) * 3
      c:line(px0 + (px1 - px0) * u0 + nx * j0, py0 + (py1 - py0) * u0 + ny * j0, px0 + (px1 - px0) * u1 + nx * j1, py0 + (py1 - py0) * u1 + ny * j1, (s % 2 == 0) and c1 or c2, 1)
    end
  end
end

function M.pillar(c, cx, yTop, yBot, width, t, power)
  power = clamp(power, 0, 1)
  if power <= 0 then return end
  local w = width * power * (0.94 + 0.06 * math.sin(t * 0.7))
  local flick = (t // 2) % 2
  local function edge(y) return math.floor(math.sin(y * 0.11 + t * 0.35) * 2 + math.sin(y * 0.043 - t * 0.2) * 2) end
  -- outer violet haze
  for y = yTop, yBot, 2 do
    local e = edge(y)
    local ww = w + 7 + (math.floor(y / 2) % 3) * 2
    c:hline(math.floor(cx - ww + e), math.floor(cx + ww + e), y, (y // 2) % 2 == 0 and P.mag5 or P.mag6)
  end
  for y = yTop, yBot do
    local e = edge(y)
    c:hline(math.floor(cx - w + e), math.floor(cx + w + e), y, P.mag4)
    c:hline(math.floor(cx - w + 3 + e), math.floor(cx + w - 3 + e), y, P.mag3)
    c:hline(math.floor(cx - w * 0.62 + e), math.floor(cx + w * 0.62 + e), y, P.mag2)
    c:hline(math.floor(cx - w * 0.36 + e), math.floor(cx + w * 0.36 + e), y, P.mag1)
    c:hline(math.floor(cx - w * 0.16 + e), math.floor(cx + w * 0.16 + e), y, (y % 5 < 2) and P.white or P.mag0)
  end
  -- rising bright streaks
  for i = 1, 14 do
    local x = cx + (h(i * 5.1) - 0.5) * w * 1.7
    local y = yBot - ((t * (3 + h(i) * 4) + h(i * 7) * 250) % 260)
    if y > yTop then
      c:vline(math.floor(x), math.max(yTop, math.floor(y)), math.min(yBot, math.floor(y) + 9), (i % 3 == 0) and P.mag0 or (i % 2 == 0 and P.mag1 or P.mag2))
    end
  end
  -- top crown fan
  for i = -3, 3 do
    local length = 16 + (i % 2) * 8 + flick * 4
    c:line(cx + i * w * 0.25, yTop, cx + i * w * 0.42 + math.sin(t * 0.3 + i) * 3, yTop - length, (i % 2 == 0) and P.mag2 or P.mag1, (i % 2 == 0) and 2 or 1)
  end
end

function M.ring_band(c, cx, cy, r, thick, col, gap_phase, dash)
  local r0, r1 = r - thick / 2, r + thick / 2
  for rr = math.max(1, r0), r1 do
    local steps = math.max(36, math.floor(rr * 7))
    for i = 0, steps - 1 do
      local u = i / steps
      if not dash or (((u + (gap_phase or 0)) * dash) % 1) < 0.7 then
        local a = u * math.pi * 2
        c:pset(math.floor(cx + math.cos(a) * rr + 0.5), math.floor(cy + math.sin(a) * rr * 0.94 + 0.5), col)
      end
    end
  end
end

-- Expanding blast ring with a bright leading edge and trailing rings.
function M.blast_ring(c, cx, cy, r, t, strength)
  strength = strength or 1
  M.ring_band(c, cx, cy, r, 6 * strength, P.mag4, t * 0.01, 0)
  M.ring_band(c, cx, cy, r, 4 * strength, P.mag3, -t * 0.012, 20)
  M.ring_band(c, cx, cy, r, 2.2 * strength, P.mag1, t * 0.02, 0)
  M.ring_band(c, cx, cy, r + 1, 1, P.mag0, -t * 0.03, 36)
  if r > 28 then
    M.ring_band(c, cx, cy, r * 0.82, 2, P.mag5, t * 0.015, 0)
    M.ring_band(c, cx, cy, r * 0.64, 1, P.mag3, -t * 0.02, 14)
  end
  -- spokes rotating with the blast
  for i = 0, 11 do
    local a = i * math.pi / 6 + t * 0.045
    local r0 = r - 10 - (i % 3) * 3
    local r1 = r + 12 + (i % 2) * 10
    if r0 > 12 then
      c:line(cx + math.cos(a) * r0, cy + math.sin(a) * r0 * 0.94, cx + math.cos(a) * r1, cy + math.sin(a) * r1 * 0.94, (i % 2 == 0) and P.mag2 or P.mag1, 1)
    end
  end
  -- outward sparks
  for i = 1, 20 do
    local a = h(i * 3.7 + t * 0.01) * math.pi * 2
    local rr = r + 4 + h(i * 9.1) * 18
    local px, py = cx + math.cos(a) * rr, cy + math.sin(a) * rr * 0.94
    if px > 0 and px < 180 and py > 0 and py < 320 then c:rect(math.floor(px), math.floor(py), math.floor(px) + (i % 3 == 0 and 1 or 0), math.floor(py), (i % 2 == 0) and P.mag1 or P.mag0) end
  end
end

-- Purple afterimage / vapor plume left after a clone is vaporised.
function M.vapor_plume(c, x, y, age, seed)
  if age < 0 or age > 14 then return end
  local u = age / 14
  local cols = { P.mag2, P.mag1, P.mag3, P.mag4, P.gold2, P.gold1 }
  -- violet flame silhouette in the first few frames
  if age <= 3 then
    local s = 1 - age * 0.22
    c:ellipse(x, y - 26 * s, 8 * s, 11 * s, P.mag4)
    c:ellipse(x - 1, y - 29 * s, 5 * s, 7 * s, P.mag2)
    c:ellipse(x, y - 32 * s, 2, 3, P.mag0)
    c:rect(x - 5 * s, y - 28 * s, x + 5 * s, y - 12 * s, P.mag4)
  end
  for i = 1, 14 do
    local a = h(seed + i * 3.3) * math.pi * 2
    local sp = 0.6 + h(seed * 2 + i) * 0.9
    local px = x + math.cos(a) * 10 * (0.4 + u) + math.sin(i + age) * 2
    local py = y - 6 - (u * (44 + h(i * 5 + seed) * 30) * sp)
    if py > 4 then
      c:pset(math.floor(px + 0.5), math.floor(py + 0.5), cols[(i + age) % #cols + 1])
      if age < 8 and i % 3 == 0 then c:pset(math.floor(px + 0.5) + 1, math.floor(py + 0.5) + 1, cols[(i + age + 2) % #cols + 1]) end
    end
  end
  -- ground scorch spark
  if age <= 4 then
    c:hline(math.floor(x) - 6 + age, math.floor(x) + 6 - age, math.floor(y), (age % 2 == 0) and P.mag2 or P.gold2)
  end
end

-- Floating stars for the stunned ending.
function M.orbit_star(c, x, y, r, col, hi)
  c:poly(star_pts(x, y, r, r * 0.45, 5, -math.pi / 2), P.ink)
  c:poly(star_pts(x, y, r - 1, (r - 1) * 0.45, 5, -math.pi / 2), col)
  c:pset(x, y, hi)
end

return M
