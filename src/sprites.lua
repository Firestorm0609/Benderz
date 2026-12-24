-- Character rigs: Naruto, shadow clones, Yugi Muto, Dark Magician.
-- Every part is drawn with pixel primitives. Bold ink outlines keep the
-- silhouettes readable at 180 px wide.
local Draw = require("draw")
local P = require("palette").P
local Cl = Draw.Canvas

local M = {}

local function T(x, y) return { x, y } end
local function off(pts, dx, dy) local r = {}; for i = 1, #pts do r[i] = { pts[i][1] + dx, pts[i][2] + dy } end; return r end

local function limb(c, x1, y1, x2, y2, col, thick, handcol, hr, outline)
  outline = outline or P.ink
  c:line(x1, y1, x2, y2, outline, (thick or 4) + 2)
  c:line(x1, y1, x2, y2, col, thick or 4)
  if handcol then c:ellipse_ol(x2, y2, hr or 2, hr or 2, handcol, outline) end
end
M.limb = limb

local function hand(c, x, y, col, r) c:ellipse_ol(x, y, r or 2, r or 2, col, P.ink) end

-- =====================================================================
-- NARUTO
-- =====================================================================

local function naruto_head(c, hx, hy, f, mood, t)
  -- headband ties flutter behind the head
  local wob = math.sin((t or 0) * 0.33) * 1.5
  c:shape({{ hx - f * 9, hy - 4 }, { hx - f * 19, hy - 2 + wob }, { hx - f * 18, hy + 2 + wob }, { hx - f * 9, hy - 1 }}, P.nar_navy, P.ink, 2)
  c:shape({{ hx - f * 9, hy - 2 }, { hx - f * 17, hy + 4 - wob }, { hx - f * 15, hy + 7 - wob }, { hx - f * 8, hy + 1 }}, P.nar_navy, P.ink, 2)
  -- spiky hair: six triangular spikes, then the round cap
  local spikes = {
    { { -9, -6 }, { -15, -10 }, { -9, -11 } },
    { { -9, -10 }, { -11, -17 }, { -4, -12 } },
    { { -5, -12 }, { -5, -20 }, { 0, -13 } },
    { { 0, -13 }, { 4, -21 }, { 5, -12 } },
    { { 5, -12 }, { 11, -17 }, { 9, -10 } },
    { { 9, -11 }, { 15, -10 }, { 9, -6 } },
  }
  for _, s in ipairs(spikes) do c:shape(off(s, hx, hy), P.nar_hair, P.ink, 2) end
  c:ellipse_ol(hx, hy - 5, 11, 7, P.nar_hair, P.ink)
  c:ellipse(hx - 3, hy - 8, 4, 2, P.nar_hair_sh)
  -- face
  local fx = hx + f * 1
  c:ellipse_ol(hx, hy + 1, 10, 8, P.nar_skin, P.ink)
  c:ellipse(hx - 3, hy + 1, 4, 2, P.nar_skin_hi)
  -- whisker marks
  for i = 0, 2 do
    c:pset(hx - 8, hy + 4 + i, P.nar_skin_sh); c:pset(hx - 7, hy + 4 + i, P.nar_skin_sh)
    c:pset(hx + 8, hy + 4 + i, P.nar_skin_sh); c:pset(hx + 7, hy + 4 + i, P.nar_skin_sh)
  end
  -- headband
  c:rect(hx - 11, hy - 6, hx + 11, hy - 1, P.ink)
  c:rect(hx - 10, hy - 5, hx + 10, hy - 2, P.nar_navy)
  c:hline(hx - 9, hx + 9, hy - 5, P.nar_navy_hi)
  local px = hx + f * 2
  c:rect(px - 6, hy - 7, px + 6, hy - 1, P.ink)
  c:rect(px - 5, hy - 6, px + 5, hy - 2, P.stone7)
  c:hline(px - 4, px + 4, hy - 6, P.mist)
  c:hline(px - 4, px + 4, hy - 2, P.stone5)
  c:pset(px - 2, hy - 4, P.stone1); c:pset(px - 1, hy - 5, P.stone1); c:pset(px, hy - 5, P.stone1)
  c:pset(px + 1, hy - 4, P.stone1); c:pset(px + 2, hy - 3, P.stone1); c:pset(px + 1, hy - 3, P.stone1); c:pset(px, hy - 4, P.stone1); c:pset(px - 1, hy - 3, P.stone1)
  -- eyes and brows
  local exl, exr = hx - 4 + f, hx + 4 + f
  local ey = hy + 1
  if mood == "shock" then
    for _, ex in ipairs({ exl, exr }) do
      c:rect(ex - 2, ey, ex + 2, ey + 4, P.ink); c:rect(ex - 1, ey + 1, ex + 1, ey + 3, P.white); c:pset(ex, ey + 2, P.ink); c:pset(ex, ey + 3, P.ink)
    end
    c:line(exl - 3, ey - 2, exl + 2, ey - 3, P.ink, 1); c:line(exr + 3, ey - 2, exr - 2, ey - 3, P.ink, 1)
  elseif mood == "daze" then
    for _, ex in ipairs({ exl, exr }) do
      c:line(ex - 2, ey, ex + 2, ey + 3, P.ink, 1); c:line(ex + 2, ey, ex - 2, ey + 3, P.ink, 1)
    end
  elseif mood == "effort" then
    c:line(exl - 2, ey + 1, exl + 2, ey + 2, P.ink, 2); c:line(exr + 2, ey + 1, exr - 2, ey + 2, P.ink, 2)
    c:line(exl - 3, ey - 2, exl + 2, ey - 1, P.ink, 1); c:line(exr + 3, ey - 2, exr - 2, ey - 1, P.ink, 1)
  else
    for _, ex in ipairs({ exl, exr }) do
      c:rect(ex - 1, ey + (mood == "smug" and 1 or 0), ex + 1, ey + 3, P.ink)
      c:pset(ex, ey + 2, P.nar_eye); c:pset(ex, ey + 3, P.nar_eye); c:pset(ex - 1, ey + 1, P.white)
    end
    if mood == "smug" or mood == "angry" then
      c:line(exl - 2, ey - 1, exl + 2, ey, P.ink, 1); c:line(exr + 2, ey - 1, exr - 2, ey, P.ink, 1)
    else
      c:line(exl - 2, ey - 2, exl + 1, ey - 2, P.ink, 1); c:line(exr + 2, ey - 2, exr - 1, ey - 2, P.ink, 1)
    end
  end
  -- mouth
  local mx, my = hx + f, hy + 6
  if mood == "shout" then
    c:rect(mx - 2, my - 1, mx + 3, my + 2, P.ink); c:rect(mx - 1, my + 1, mx + 2, my + 2, P.red)
  elseif mood == "shock" then
    c:ellipse_ol(mx, my + 1, 2, 2, P.ink, P.ink); c:pset(mx, my + 1, P.red)
  elseif mood == "smug" then
    c:line(mx - 2, my + 1, mx + 2, my, P.ink, 1); c:pset(mx + 3, my - 1, P.ink)
  elseif mood == "daze" then
    c:pset(mx - 2, my, P.ink); c:pset(mx - 1, my + 1, P.ink); c:pset(mx, my, P.ink); c:pset(mx + 1, my + 1, P.ink); c:pset(mx + 2, my, P.ink)
  elseif mood == "effort" then
    c:rect(mx - 2, my, mx + 2, my + 1, P.ink); c:hline(mx - 1, mx + 1, my, P.white)
  elseif mood == "talk" then
    local open = ((t or 0) // 3) % 2 == 0
    if open then c:rect(mx - 2, my, mx + 2, my + 2, P.ink); c:hline(mx - 1, mx + 1, my + 2, P.red)
    else c:hline(mx - 2, mx + 2, my + 1, P.ink) end
  else
    c:hline(mx - 1, mx + 2, my + 1, P.ink)
  end
end

-- o = {pose, face, mood, bob, t}
function M.naruto(c, x, y, o)
  o = o or {}
  local pose = o.pose or "idle"
  local f = o.face or 1
  local t = o.t or 0
  local b = o.bob or 0
  local mood = o.mood or (pose == "seal" and "effort" or pose == "talk" and "talk" or pose == "summon" and "shout" or pose == "land" and "shock" or pose == "stunned" and "daze" or pose == "fall" and "shock" or "neutral")
  local O, SH, HI, NV = P.nar_orange, P.nar_orange_sh, P.nar_orange_hi, P.nar_navy
  local SK = P.nar_skin

  local function shoe(fx, fy) c:ellipse_ol(fx, fy, 4, 2, NV, P.ink) end
  local function leg(xt, xb, ytop, colr) c:shape({{ xt - 3, ytop }, { xt + 3, ytop }, { xb + 3, y - 4 }, { xb - 3, y - 4 }}, colr or O, P.ink, 2) end

  if pose == "stunned" then
    -- sitting on the flagstones, legs splayed, arms limp
    local top = y - 25
    leg(x + f * 1, x + f * 11, y - 5, O); shoe(x + f * 12, y - 2)
    leg(x - f * 1, x - f * 9, y - 5, O); shoe(x - f * 10, y - 2)
    c:line(x - f * 6, y - 21, x - f * 11, y - 9, P.ink, 6); c:line(x - f * 6, y - 21, x - f * 11, y - 9, O, 4); hand(c, x - f * 11, y - 8, SK, 2)
    c:line(x + f * 6, y - 21, x + f * 10, y - 10, P.ink, 6); c:line(x + f * 6, y - 21, x + f * 10, y - 10, O, 4); hand(c, x + f * 10, y - 9, SK, 2)
    c:shape({{ x - 6, top }, { x + 6, top }, { x + 8, y - 5 }, { x - 8, y - 5 }}, O, P.ink, 2)
    c:rect(x + 3, top + 2, x + 5, y - 6, SH)
    c:rect(x - 7, y - 8, x + 7, y - 5, NV)
    c:rect(x - 8, top + 4, x - 6, top + 8, NV); c:rect(x + 6, top + 4, x + 8, top + 8, NV)
    c:rect(x - 3, top + 8, x + 3, top + 12, P.nar_skin_hi); c:rect(x, top + 10, x + 2, top + 12, SK)
    naruto_head(c, x + f * 1, y - 35 + b, f, mood, t)
    return
  end

  if pose == "land" then
    -- deep landing crouch, hands planted on the floor
    local top = y - 23 + b
    c:shape({{ x - 6, y - 13 }, { x - 1, y - 13 }, { x - 8, y - 4 }, { x - 14, y - 4 }}, O, P.ink, 2)
    c:shape({{ x + 1, y - 13 }, { x + 6, y - 13 }, { x + 13, y - 4 }, { x + 8, y - 4 }}, O, P.ink, 2)
    shoe(x - 12, y - 1); shoe(x + 12, y - 1)
    limb(c, x - f * 6, y - 20, x - f * 13, y - 3, O, 4, SK, 2)
    limb(c, x + f * 6, y - 20, x + f * 13, y - 3, O, 4, SK, 2)
    c:shape({{ x - 7, top }, { x + 7, top }, { x + 9, y - 12 }, { x - 9, y - 12 }}, O, P.ink, 2)
    c:rect(x + 4, top + 2, x + 7, y - 13, SH); c:rect(x - 8, top + 1, x - 5, top + 5, NV); c:rect(x + 5, top + 1, x + 8, top + 5, NV)
    c:rect(x - 9, y - 15, x + 9, y - 12, NV)
    naruto_head(c, x, y - 33 + b, f, mood, t)
    return
  end

  -- shared standing / jumping construction
  local hip = y - 12 + b
  local top = y - 28 + b
  local legSpread = (pose == "summon" or pose == "seal" or pose == "fall") and 3 or 1
  local lean = 0
  if pose == "seal" then lean = f * 2 elseif pose == "talk" or pose == "point" then lean = f * 1 end
  local lx, rx = x + lean, x + lean

  -- back leg, front leg
  leg(lx - 4 - legSpread, x - 5 - legSpread, hip, SH)
  shoe(x - 5 - legSpread, y - 1)
  leg(lx + 4 + legSpread, x + 5 + legSpread, hip, O)
  shoe(x + 5 + legSpread, y - 1)

  -- back arm (screen-left)
  if pose == "summon" or pose == "fall" then
    limb(c, lx - f * 6, top + 3, lx - f * 15, top - 2, O, 4, SK, 2)
  elseif pose == "seal" then
    limb(c, lx - f * 6, top + 3, lx - f * 10, top + 6, O, 4, SK, 2)
    limb(c, lx - f * 10, top + 6, lx + f * 2, top + 4, O, 4, SK, 2)
  else
    limb(c, lx - f * 7, top + 3, lx - f * 10, top + 11 + b, O, 4, SK, 2)
  end

  -- torso
  c:shape({{ lx - 6, top }, { lx + 6, top }, { lx + 8, y - 12 + b }, { lx - 8, y - 12 + b }}, O, P.ink, 2)
  c:rect(lx + 4, top + 2, lx + 6, y - 14 + b, SH)
  c:rect(lx - 6, top + 1, lx - 4, top + 5, HI)
  -- navy shoulder panels and collar
  c:shape({{ lx - 7, top + 1 }, { lx - 2, top + 1 }, { lx - 3, top + 6 }, { lx - 8, top + 6 }}, NV, P.ink, 2)
  c:shape({{ lx + 2, top + 1 }, { lx + 7, top + 1 }, { lx + 8, top + 6 }, { lx + 3, top + 6 }}, NV, P.ink, 2)
  c:hline(lx - 2, lx + 2, top, P.white)
  c:rect(lx - 1, top + 2, lx, y - 14 + b, NV)
  c:rect(lx - 8, y - 15 + b, lx + 8, y - 12 + b, NV)
  c:rect(lx - 1, y - 15 + b, lx + 1, y - 13 + b, P.stone7)

  -- front arm and pose-specific silhouette
  if pose == "seal" then
    limb(c, lx + f * 6, top + 3, lx + f * 10, top + 6, O, 4, SK, 2)
    limb(c, lx + f * 10, top + 6, lx + f * 2, top + 4, O, 4, SK, 2)
    -- two fingers raised in the clone seal
    hand(c, lx + f * 3, top + 3, SK, 3)
    c:line(lx + f * 2, top, lx + f * 2, top - 4, P.ink, 3); c:line(lx + f * 2, top, lx + f * 2, top - 4, SK, 1)
    c:line(lx + f * 4, top, lx + f * 4, top - 4, P.ink, 3); c:line(lx + f * 4, top, lx + f * 4, top - 4, SK, 1)
  elseif pose == "summon" then
    limb(c, lx + f * 6, top + 3, lx + f * 15, top - 2, O, 4, SK, 2)
    c:line(lx + f * 17, top - 2, lx + f * 19, top - 4, P.ink, 3); c:line(lx + f * 17, top - 2, lx + f * 19, top - 4, SK, 1)
  elseif pose == "talk" then
    limb(c, lx + f * 6, top + 3, lx + f * 11, top + 5, O, 4)
    limb(c, lx + f * 11, top + 5, lx + f * 17, top - 1, O, 4, SK, 2)
    c:line(lx + f * 18, top - 1, lx + f * 20, top - 3, P.ink, 3); c:line(lx + f * 18, top - 1, lx + f * 20, top - 3, SK, 1)
  elseif pose == "point" then
    limb(c, lx + f * 6, top + 3, lx + f * 18, top + 1, O, 4, SK, 2)
    c:line(lx + f * 19, top + 1, lx + f * 22, top, P.ink, 3); c:line(lx + f * 19, top + 1, lx + f * 22, top, SK, 1)
  elseif pose == "fall" then
    limb(c, lx + f * 6, top + 3, lx + f * 13, top - 8, O, 4, SK, 2)
  else
    limb(c, lx + f * 7, top + 3, lx + f * 10, top + 11 + b, O, 4, SK, 2)
  end

  local hdx, hdy = lean, 0
  if pose == "seal" then hdy = 2 elseif pose == "summon" then hdy = -1 elseif pose == "fall" then hdy = 0 end
  naruto_head(c, x + hdx, y - 40 + b + hdy, f, mood, t)
end

-- =====================================================================
-- SHADOW CLONES
-- =====================================================================

local function clone_head(c, hx, hy, f, mood, t)
  local spikes = {
    { { -8, -5 }, { -13, -9 }, { -8, -10 } }, { { -8, -9 }, { -9, -15 }, { -4, -11 } },
    { { -4, -11 }, { -4, -18 }, { 0, -12 } }, { { 0, -12 }, { 3, -19 }, { 4, -11 } },
    { { 4, -11 }, { 9, -15 }, { 8, -9 } }, { { 8, -10 }, { 13, -9 }, { 8, -5 } },
  }
  for _, s in ipairs(spikes) do c:shape(off(s, hx, hy), P.nar_hair, P.ink, 2) end
  c:ellipse_ol(hx, hy - 4, 9, 6, P.nar_hair, P.ink)
  c:ellipse(hx - 2, hy - 7, 3, 2, P.nar_hair_sh)
  c:ellipse_ol(hx, hy + 1, 8, 7, P.nar_skin, P.ink)
  c:rect(hx - 9, hy - 5, hx + 9, hy - 1, P.ink)
  c:rect(hx - 8, hy - 4, hx + 8, hy - 2, P.nar_navy)
  c:rect(hx - 3 + f, hy - 5, hx + 4 + f, hy - 2, P.stone6)
  c:hline(hx - 2 + f, hx + 3 + f, hy - 5, P.mist)
  -- determined eyes
  local exl, exr = hx - 3 + f, hx + 4 + f
  if mood == "x" then
    c:line(exl - 1, hy + 1, exl + 1, hy + 3, P.ink, 1); c:line(exl + 1, hy + 1, exl - 1, hy + 3, P.ink, 1)
    c:line(exr - 1, hy + 1, exr + 1, hy + 3, P.ink, 1); c:line(exr + 1, hy + 1, exr - 1, hy + 3, P.ink, 1)
    c:rect(hx - 1 + f, hy + 5, hx + 2 + f, hy + 6, P.ink)
  else
    c:line(exl - 2, hy, exl + 1, hy + 1, P.ink, 1); c:line(exr + 2, hy, exr - 1, hy + 1, P.ink, 1)
    c:rect(exl - 1, hy + 1, exl + 1, hy + 3, P.ink); c:pset(exl, hy + 2, P.nar_eye)
    c:rect(exr - 1, hy + 1, exr + 1, hy + 2, P.ink); c:pset(exr, hy + 2, P.nar_eye)
    if mood == "shout" then c:rect(hx - 1 + f, hy + 5, hx + 2 + f, hy + 6, P.ink); c:pset(hx + f, hy + 6, P.red)
    else c:line(hx - 1 + f, hy + 5, hx + 1 + f, hy + 5, P.ink, 1) end
  end
end

-- Full-size clone, about 48 px tall. Poses: run, strike, recoil, brace, leap.
function M.clone(c, x, y, f, pose, t)
  local O, SH, HI, NV, SK = P.nar_orange, P.nar_orange_sh, P.nar_orange_hi, P.nar_navy, P.nar_skin
  t = t or 0
  local ph = (t % 8) / 8
  local function shoe(fx, fy) c:ellipse_ol(fx, fy, 3, 2, NV, P.ink) end
  local function leg(xt, xb, yt, yb) c:shape({{ xt - 2, yt }, { xt + 2, yt }, { xb + 2, yb }, { xb - 2, yb }}, O, P.ink, 2) end
  local function torso(tx, top, tilt)
    c:shape({{ tx - 5 + tilt, top }, { tx + 5 + tilt, top }, { tx + 7, y - 11 }, { tx - 7, y - 11 }}, O, P.ink, 2)
    c:rect(tx + 3, top + 2, tx + 5 + tilt, y - 13, SH)
    c:rect(tx - 5 + tilt, top + 1, tx - 3 + tilt, top + 5, NV); c:rect(tx + 3 + tilt, top + 1, tx + 5 + tilt, top + 5, NV)
    c:rect(tx - 7, y - 13, tx + 7, y - 11, NV)
  end

  if pose == "dive" then
    -- downward flying kick: head at top, one leg extended toward the target
    c:shape({{ x - 3, y - 28 }, { x + 3, y - 28 }, { x + 2, y - 12 }, { x - 2, y - 12 }}, O, P.ink, 2)
    c:shape({{ x - 7, y - 27 }, { x - 3, y - 24 }, { x - 10, y - 13 }, { x - 13, y - 15 }}, O, P.ink, 2); shoe(x - 12, y - 13)
    c:shape({{ x + 2, y - 20 }, { x + 6, y - 18 }, { x + 12, y - 9 }, { x + 9, y - 8 }}, O, P.ink, 2); shoe(x + 11, y - 8)
    limb(c, x - 4, y - 26, x - 11, y - 22, O, 3, SK, 2); limb(c, x + 4, y - 26, x + 10, y - 21, O, 3, SK, 2)
    c:rect(x - 2, y - 30, x + 2, y - 27, NV)
    clone_head(c, x, y - 37, f, "shout", t)
    return
  end

  if pose == "run" then
    local bob = (t // 2) % 2
    local s = (t // 3) % 2 == 0
    leg(x - 2, x - (s and 11 or 6), y - 12 - bob, y - 4); shoe(x - (s and 12 or 7), y - 2)
    leg(x + 2, x + (s and 6 or 11), y - 12 - bob, y - 4); shoe(x + (s and 7 or 12), y - 2)
    limb(c, x - f * 4, y - 22 - bob, x - f * (s and 10 or 4), y - 16 - bob, O, 3, SK, 2)
    torso(x, y - 25 - bob, f * 3)
    limb(c, x + f * 4, y - 22 - bob, x + f * (s and 6 or 12), y - 20 - bob, O, 3, SK, 2)
    clone_head(c, x + f * 3, y - 37 - bob, f, "normal", t)
  elseif pose == "strike" then
    -- lunging punch/kick aimed at the shield
    local lunge = (t % 6 < 2) and 2 or 0
    leg(x - f * 2, x - f * 12, y - 12, y - 4); shoe(x - f * 13, y - 2)
    leg(x + f * 2, x + f * 12 + f * lunge, y - 13, y - 8); shoe(x + f * 13 + f * lunge, y - 7)
    torso(x + f * 2, y - 25, f * 5)
    limb(c, x - f * 3, y - 22, x - f * 11, y - 18, O, 3, SK, 2)
    limb(c, x + f * 6, y - 22, x + f * 17 + f * lunge, y - 25, O, 4, SK, 2)
    c:line(x + f * 18 + f * lunge, y - 25, x + f * 20 + f * lunge, y - 25, P.ink, 2)
    clone_head(c, x + f * 5, y - 37, f, "shout", t)
  elseif pose == "recoil" then
    local spin = ((t // 2) % 2) * 2
    leg(x - 2, x - 9 - spin, y - 12, y - 5); shoe(x - 10 - spin, y - 4)
    leg(x + 2, x + 9 + spin, y - 11, y - 3); shoe(x + 10 + spin, y - 2)
    torso(x - f * 2, y - 24, -f * 3)
    limb(c, x - f * 3, y - 21, x - f * 12, y - 30, O, 3, SK, 2)
    limb(c, x + f * 4, y - 21, x + f * 13, y - 31, O, 3, SK, 2)
    clone_head(c, x - f * 2, y - 36, f, "x", t)
  elseif pose == "leap" then
    leg(x - 2, x - 10, y - 13, y - 8); shoe(x - 11, y - 8)
    leg(x + 2, x + 8, y - 13, y - 3); shoe(x + 9, y - 2)
    torso(x + f * 2, y - 27, f * 4)
    limb(c, x - f * 2, y - 24, x - f * 12, y - 28, O, 3, SK, 2)
    limb(c, x + f * 6, y - 24, x + f * 15, y - 32, O, 3, SK, 2); hand(c, x + f * 16, y - 33, SK, 2)
    clone_head(c, x + f * 4, y - 39, f, "shout", t)
  else -- brace
    local bob = (t // 4) % 2
    leg(x - 4, x - 6, y - 11, y - 4); shoe(x - 7, y - 2)
    leg(x + 4, x + 6, y - 11, y - 4); shoe(x + 7, y - 2)
    torso(x, y - 25 - bob, 0)
    limb(c, x - 5, y - 22 - bob, x + f * 3, y - 20 - bob, O, 3, SK, 2)
    limb(c, x + 5, y - 22 - bob, x - f * 2, y - 24 - bob, O, 3, SK, 2)
    clone_head(c, x, y - 37 - bob, f, "normal", t)
  end
end

-- One-tone jump-suit silhouette for move trails.
function M.clone_ghost(c, x, y, f, col, col2)
  c:ellipse(x, y - 30, 6, 6, col)
  c:shape({{ x - 4, y - 24 }, { x + 4, y - 24 }, { x + 5, y - 12 }, { x - 5, y - 12 }}, col)
  c:line(x - 2, y - 12, x - (f < 0 and -7 or 7), y - 3, col, 3)
  c:line(x + 2, y - 12, x + (f < 0 and -5 or 5), y - 3, col, 3)
  c:shape(off({ { -5, -33 }, { -8, -38 }, { -2, -36 } }, x, y), col2, nil)
  c:shape(off({ { 0, -35 }, { 1, -40 }, { 4, -35 } }, x, y), col2, nil)
  c:shape(off({ { 5, -33 }, { 8, -38 }, { 4, -35 } }, x, y), col2, nil)
end

-- Tiny crowd clones. s = 1 (~13 px) or 2 (~21 px). dim paints them as muted shadow copies.
function M.tiny_clone(c, x, y, f, s, t, flat, dim)
  local O, SH, HI, NV, SK, HR = P.nar_orange, P.nar_orange_sh, P.nar_orange_hi, P.nar_navy, P.nar_skin, P.nar_hair
  if dim then O, SH, HI, SK, HR = P.nar_orange_sh, P.gold6, P.gold4, P.nar_skin_sh, P.gold5 end
  s = s or 1
  local bob = ((t or 0) // 3 + x) % 2
  if s == 1 then
    c:rect(x - 1, y - 4, x, y - 1, NV); c:rect(x + 1, y - 4, x + 2, y - 1, NV)
    c:rect(x - 2, y - 9, x + 2, y - 5, O); c:rect(x + 1, y - 9, x + 2, y - 5, SH)
    c:rect(x - 3, y - 14, x + 3, y - 11, HR); c:pset(x - 3, y - 15, HR); c:pset(x, y - 16, HR); c:pset(x + 3, y - 15, HR)
    c:rect(x - 2, y - 12, x + 2, y - 10, P.ink); c:rect(x - 1, y - 10, x + 1, y - 9, SK)
    if not flat then c:pset(x + f * 2, y - 7, HR) end
  else
    c:rect(x - 2, y - 5, x, y - 1, NV); c:rect(x + 1, y - 5, x + 3, y - 1, NV)
    c:rect(x - 4, y - 13, x + 4, y - 6, O); c:rect(x + 1, y - 13, x + 4, y - 6, SH); c:rect(x - 3, y - 12, x - 1, y - 10, HI)
    c:rect(x - 5, y - 15, x + 5, y - 13, NV)
    c:ellipse(x, y - 17, 4, 4, HR); c:pset(x - 5, y - 18, HR); c:pset(x, y - 21, HR); c:pset(x + 5, y - 18, HR)
    c:rect(x - 4, y - 16, x + 4, y - 15, P.ink); c:rect(x - 3, y - 15, x + 3, y - 13, SK)
    if not flat then c:pset(x - 2 + f, y - 14, P.ink); c:pset(x + 2 + f, y - 14, P.ink) end
  end
  if flat then return end
  -- little running arms and kick
  if bob == 0 then c:line(x - f * 4, y - 11, x - f * 7, y - 8, O, 2); c:line(x + f * 4, y - 11, x + f * 7, y - 13, O, 2)
  else c:line(x - f * 4, y - 11, x - f * 7, y - 13, O, 2); c:line(x + f * 4, y - 11, x + f * 7, y - 8, O, 2) end
end

-- =====================================================================
-- YUGI MUTO
-- =====================================================================

local function yugi_head(c, hx, hy, f, mood, t)
  local HA, HA2, PK = P.yugi_hair, P.yugi_hair2, P.yugi_pink
  -- star-shaped hair spikes behind the face
  local spikes = {
    { { -5, -5 }, { 0, -22 }, { 5, -5 } },
    { { -6, -9 }, { -17, -16 }, { -9, -3 } },
    { { 6, -9 }, { 17, -16 }, { 9, -3 } },
    { { -10, -5 }, { -20, -3 }, { -10, 2 } },
    { { 10, -5 }, { 20, -3 }, { 10, 2 } },
    { { -9, 0 }, { -14, 7 }, { -5, 3 } },
    { { 9, 0 }, { 14, 7 }, { 5, 3 } },
  }
  for _, s in ipairs(spikes) do c:shape(off(s, hx, hy), HA, P.ink, 2) end
  -- thread highlights and pink edge hints
  c:line(hx - 1, hy - 17, hx - 1, hy - 7, HA2, 2)
  c:line(hx - 12, hy - 12, hx - 7, hy - 8, HA2, 2)
  c:line(hx + 12, hy - 12, hx + 7, hy - 8, HA2, 2)
  c:line(hx - 15, hy - 4, hx - 11, hy - 3, PK, 1)
  c:line(hx + 15, hy - 4, hx + 11, hy - 3, PK, 1)
  c:ellipse_ol(hx, hy - 5, 11, 7, HA, P.ink)
  c:ellipse(hx - 2, hy - 8, 4, 2, HA2)
  c:pset(hx - 7, hy - 6, PK); c:pset(hx + 7, hy - 6, PK)
  -- face
  local fx = hx + f
  c:ellipse_ol(hx, hy + 1, 9, 8, P.yugi_skin, P.ink)
  c:ellipse(hx - 2, hy + 2, 3, 2, P.nar_skin_hi)
  -- eyes: big violet chibi eyes
  local exl, exr = hx - 4 + f, hx + 4 + f
  local ey = hy + 1
  if mood == "smug" then
    for _, ex in ipairs({ exl, exr }) do
      c:rect(ex - 1, ey, ex + 1, ey, P.ink); c:rect(ex - 1, ey + 1, ex + 1, ey + 3, P.yugi_eye)
      c:pset(ex, ey + 2, P.ink); c:pset(ex - 1, ey + 1, P.white)
    end
    c:line(exl - 3, ey - 2, exl + 1, ey - 2, HA, 1); c:line(exr + 3, ey - 2, exr - 1, ey - 2, HA, 1)
  elseif mood == "shock" then
    for _, ex in ipairs({ exl, exr }) do
      c:rect(ex - 2, ey, ex + 2, ey + 4, P.ink); c:rect(ex - 1, ey + 1, ex + 1, ey + 3, P.white); c:pset(ex, ey + 2, P.ink)
    end
    c:ellipse_ol(fx, hy + 6, 2, 2, P.ink, P.ink)
  else
    for _, ex in ipairs({ exl, exr }) do
      c:rect(ex - 1, ey + 1, ex + 1, ey + 4, P.yugi_eye)
      c:hline(ex - 1, ex + 1, ey, P.ink); c:hline(ex - 1, ex + 1, ey + 4, P.ink)
      c:pset(ex, ey + 2, P.ink); c:pset(ex, ey + 3, P.ink); c:pset(ex - 1, ey + 1, P.white)
    end
    c:line(exl - 3, ey - 2, exl + 1, ey - 3, HA, 1); c:line(exr + 3, ey - 2, exr - 1, ey - 3, HA, 1)
  end
  -- mouth
  local my = hy + 6
  if mood == "shout" then
    c:rect(fx - 2, my - 1, fx + 2, my + 2, P.ink); c:rect(fx - 1, my + 1, fx + 1, my + 2, P.red)
  elseif mood == "talk" then
    if ((t or 0) // 3) % 2 == 0 then c:rect(fx - 1, my, fx + 2, my + 1, P.ink); c:pset(fx, my + 1, P.red)
    else c:hline(fx - 1, fx + 1, my + 1, P.ink) end
  elseif mood == "smug" then
    c:line(fx - 2, my + 1, fx + 2, my, P.ink, 1); c:pset(fx + 3, my - 1, P.ink)
  else
    c:hline(fx - 1, fx + 1, my + 1, P.ink)
  end
  -- blond bangs: three long locks over the forehead
  for _, b in ipairs({ { { -9, -5 }, { -7, 4 }, { -3, -4 } }, { { -3, -4 }, { 0, 5 }, { 3, -4 } }, { { 3, -4 }, { 7, 4 }, { 9, -5 } } }) do
    c:shape(off(b, hx, hy), P.yugi_bang, P.ink, 2)
  end
  c:line(hx - 7, hy - 2, hx - 6, hy + 1, P.yugi_bang_sh, 1)
  c:line(hx, hy - 2, hx, hy + 2, P.yugi_bang_sh, 1)
  c:line(hx + 7, hy - 2, hx + 6, hy + 1, P.yugi_bang_sh, 1)
end

local function puzzle(c, x, y)
  -- Millennium Puzzle: gold inverted pyramid with an eye mark
  c:line(x, y - 10, x, y - 4, P.card_edge, 2)
  c:shape({{ x - 5, y - 5 }, { x + 5, y - 5 }, { x + 4, y }, { x, y + 4 }, { x - 4, y }}, P.yugi_gold, P.ink, 2)
  c:hline(x - 3, x + 3, y - 4, P.gold1)
  c:rect(x - 1, y - 2, x + 1, y + 1, P.ink); c:pset(x, y, P.yugi_gold)
  c:hline(x - 2, x + 2, y + 2, P.gold4)
end

local function mini_card(c, x, y, face, f)
  c:rect(x - 3, y - 5, x + 3, y + 5, P.ink)
  if face then
    c:rect(x - 2, y - 4, x + 2, y + 4, P.cream)
    c:rect(x - 1, y - 3, x + 1, y + 2, P.mag4); c:pset(x, y - 2, P.dm_green); c:pset(x, y + 1, P.mag2)
    c:hline(x - 2, x + 2, y - 4, P.mag2); c:hline(x - 2, x + 2, y + 4, P.mag2)
  else
    c:rect(x - 2, y - 4, x + 2, y + 4, P.card_back)
    c:frame(x - 2, y - 4, x + 2, y + 4, P.card_edge)
    c:pset(x, y - 2, P.card_edge); c:pset(x - 1, y - 1, P.card_edge); c:pset(x, y, P.card_edge); c:pset(x + 1, y + 1, P.card_edge); c:pset(x, y + 2, P.card_edge)
  end
end

-- o = {pose, face, mood, bob, t}
function M.yugi(c, x, y, o)
  o = o or {}
  local pose = o.pose or "idle"
  local f = o.face or -1
  local t = o.t or 0
  local b = o.bob or 0
  local mood = o.mood or (pose == "talk" and "talk" or pose == "play" and "smug" or pose == "smug" and "smug" or pose == "brace" and "shock" or pose == "push" and "shout" or "neutral")
  local BL, BS, BH, NV, SK = P.yugi_blue, P.yugi_blue_sh, P.yugi_blue_hi, P.yugi_navy or P.nar_navy, P.yugi_skin
  local top = y - 28 + b
  local hip = y - 12 + b
  local lean = 0
  if pose == "play" or pose == "push" then lean = f * 2 elseif pose == "draw" then lean = -f * 1 elseif pose == "brace" then lean = f * 1 end
  local lx = x + lean

  local function shoe(fx, fy) c:ellipse_ol(fx, fy, 4, 2, P.ink, P.ink); c:hline(fx - 2, fx + 2, fy - 1, P.wood2) end
  local function leg(xt, xb, yt) c:shape({{ xt - 3, yt }, { xt + 3, yt }, { xb + 3, y - 4 }, { xb - 3, y - 4 }}, NV, P.ink, 2) end
  local spread = (pose == "brace" or pose == "push" or pose == "play") and 3 or 1

  -- back arm
  if pose == "smug" then
    limb(c, lx - f * 6, top + 4, lx - f * 2, top + 8, BL, 4, SK, 2)
  elseif pose == "push" then
    limb(c, lx - f * 6, top + 4, lx - f * 12, top + 7, BL, 4, SK, 2)
  elseif pose == "brace" then
    limb(c, lx - f * 6, top + 4, lx - f * 11, top + 10, BL, 4, SK, 2)
  else
    limb(c, lx - f * 7, top + 4, lx - f * 10, top + 12 + b, BL, 4, SK, 2)
  end

  -- legs
  leg(lx - 4 - spread, x - 5 - spread, hip); shoe(x - 5 - spread, y - 1)
  leg(lx + 4 + spread, x + 5 + spread, hip); shoe(x + 5 + spread, y - 1)

  -- torso: blue school jacket
  c:shape({{ lx - 6, top }, { lx + 6, top }, { lx + 8, y - 12 + b }, { lx - 8, y - 12 + b }}, BL, P.ink, 2)
  c:rect(lx + 4, top + 2, lx + 6, y - 14 + b, BS)
  c:rect(lx - 6, top + 1, lx - 4, top + 5, BH)
  c:rect(lx - 1, top + 1, lx, y - 13 + b, BS)
  c:rect(lx - 8, top + 9, lx + 8, top + 10, BS)
  c:hline(lx - 4, lx + 4, top - 1, BS); c:rect(lx - 3, top, lx + 3, top + 1, NV)
  c:rect(lx - 8, y - 15 + b, lx + 8, y - 12 + b, NV); c:rect(lx - 2, y - 15 + b, lx + 2, y - 13 + b, P.yugi_gold)
  puzzle(c, lx, y - 21 + b)

  -- front arm / card poses
  if pose == "talk" then
    limb(c, lx + f * 6, top + 4, lx + f * 11, top + 7, BL, 4, nil, nil)
    limb(c, lx + f * 11, top + 7, lx + f * 15, top + 1, BL, 4, SK, 2)
  elseif pose == "smug" then
    limb(c, lx + f * 6, top + 4, lx + f * 2, top + 9, BL, 4, SK, 2)
  elseif pose == "draw" then
    limb(c, lx + f * 6, top + 4, lx + f * 11, top + 2, BL, 4, nil, nil)
    limb(c, lx + f * 11, top + 2, lx + f * 10, top - 10, BL, 4, SK, 2)
    mini_card(c, lx + f * 14, top - 14, false, f)
    c:rect(lx + f * 12, top - 13, lx + f * 12, top - 11, SK)
  elseif pose == "play" then
    limb(c, lx + f * 6, top + 4, lx + f * 12, top + 4, BL, 4, nil, nil)
    limb(c, lx + f * 12, top + 4, lx + f * 19, top + 1, BL, 4, SK, 2)
    mini_card(c, lx + f * 24, top - 2, true, f)
  elseif pose == "push" then
    limb(c, lx + f * 6, top + 4, lx + f * 13, top + 3, BL, 4, SK, 3)
  elseif pose == "brace" then
    limb(c, lx + f * 6, top + 4, lx + f * 9, top + 3, BL, 4, nil, nil)
    limb(c, lx + f * 9, top + 3, lx + f * 7, top - 4, BL, 4, SK, 2)
  elseif pose == "point" then
    limb(c, lx + f * 6, top + 4, lx + f * 18, top + 2, BL, 4, SK, 2)
  else
    limb(c, lx + f * 7, top + 4, lx + f * 10, top + 12 + b, BL, 4, SK, 2)
  end

  -- head
  local hdy = (pose == "brace" and 1 or 0) + (pose == "draw" and -1 or 0)
  yugi_head(c, x + lean, y - 40 + b + hdy, f, mood, t)
end

-- =====================================================================
-- DARK MAGICIAN
-- =====================================================================

-- o = {pose = "idle"|"charge"|"cast"|"smug", bob, t, orbR}
function M.dark_magician(c, cx, y, o)
  o = o or {}
  local pose = o.pose or "idle"
  local t = o.t or 0
  local b = o.bob or 0
  y = y + b
  local PU, PS, PD, PH = P.dm_purple, P.dm_purple_sh, P.dm_purple_dk, P.dm_purple_hi
  local TR, HT, HS, HH, SK = P.dm_trim, P.dm_hat, P.dm_hat_sh, P.dm_hat_hi, P.dm_skin
  local orbR = o.orbR or (pose == "cast" and 9 or pose == "charge" and 7 or 5)
  local ox, oy, hx, hy, ex, ey
  if pose == "cast" then ox, oy, hx, hy, ex, ey = cx - 40, y - 99, cx - 32, y - 78, cx + 29, y - 74
  elseif pose == "charge" then ox, oy, hx, hy, ex, ey = cx - 36, y - 108, cx - 31, y - 75, cx + 28, y - 86
  else ox, oy, hx, hy, ex, ey = cx - 31, y - 101, cx - 29, y - 57, cx + 27, y - 54 end

  -- horns behind the cowl
  c:shape({{ cx - 9, y - 101 }, { cx - 17, y - 115 }, { cx - 5, y - 105 }}, PH, P.ink, 2)
  c:shape({{ cx + 9, y - 101 }, { cx + 17, y - 115 }, { cx + 5, y - 105 }}, PH, P.ink, 2)

  -- long jagged under-robe
  c:shape({ { cx - 16, y - 88 }, { cx + 16, y - 88 }, { cx + 25, y - 68 }, { cx + 35, y - 8 }, { cx + 27, y - 11 }, { cx + 23, y - 2 },
    { cx + 14, y - 8 }, { cx + 8, y + 3 }, { cx, y - 4 }, { cx - 8, y + 4 }, { cx - 14, y - 7 }, { cx - 24, y - 3 }, { cx - 31, y - 13 }, { cx - 25, y - 66 } }, PD, P.ink, 2)
  -- front robe
  c:shape({ { cx - 14, y - 87 }, { cx + 14, y - 87 }, { cx + 20, y - 66 }, { cx + 26, y - 13 }, { cx + 13, y - 8 }, { cx, y - 12 },
    { cx - 13, y - 8 }, { cx - 23, y - 15 }, { cx - 20, y - 64 } }, PS, P.ink, 2)
  c:shape({ { cx - 8, y - 86 }, { cx + 8, y - 86 }, { cx + 12, y - 64 }, { cx + 14, y - 16 }, { cx, y - 12 }, { cx - 14, y - 17 }, { cx - 12, y - 63 } }, PU, P.ink, 2)
  c:shape({ { cx - 3, y - 84 }, { cx + 4, y - 84 }, { cx + 6, y - 22 }, { cx, y - 17 }, { cx - 6, y - 22 } }, PH)
  -- magenta trim on robe edges and center sigil
  c:line(cx - 18, y - 60, cx - 23, y - 17, TR, 1); c:line(cx + 18, y - 60, cx + 24, y - 15, TR, 1)
  c:line(cx - 8, y - 9, cx, y - 13, TR, 1); c:line(cx + 8, y - 9, cx, y - 13, TR, 1)
  c:shape({{ cx, y - 56 }, { cx + 5, y - 50 }, { cx, y - 44 }, { cx - 5, y - 50 }}, TR, P.ink, 2)
  c:pset(cx, y - 50, P.mag0)

  -- chest armor
  c:shape({{ cx - 16, y - 88 }, { cx + 16, y - 88 }, { cx + 18, y - 71 }, { cx, y - 62 }, { cx - 18, y - 71 }}, PU, P.ink, 2)
  c:shape({{ cx - 8, y - 84 }, { cx, y - 88 }, { cx + 8, y - 84 }, { cx, y - 69 }}, PH, P.ink, 2)
  c:shape({{ cx, y - 83 }, { cx + 3, y - 79 }, { cx, y - 74 }, { cx - 3, y - 79 }}, P.dm_green_hi, P.ink, 2)
  c:line(cx - 14, y - 84, cx - 16, y - 73, TR, 2); c:line(cx + 14, y - 84, cx + 16, y - 73, TR, 2)
  c:hline(cx - 16, cx + 16, y - 66, P.dm_gold)

  -- shoulder pads sit behind the arms and staff
  c:ellipse_ol(cx - 23, y - 82, 12, 8, PU, P.ink)
  c:ellipse_ol(cx + 23, y - 82, 12, 8, PU, P.ink)
  c:ellipse(cx - 25, y - 85, 7, 3, PH); c:ellipse(cx + 21, y - 85, 7, 3, PH)
  c:line(cx - 33, y - 79, cx - 15, y - 79, TR, 1); c:line(cx + 15, y - 79, cx + 33, y - 79, TR, 1)
  c:shape({{ cx - 33, y - 86 }, { cx - 43, y - 95 }, { cx - 30, y - 77 }}, PH, P.ink, 2)
  c:shape({{ cx + 33, y - 86 }, { cx + 43, y - 95 }, { cx + 30, y - 77 }}, PH, P.ink, 2)
  c:hline(cx - 36, cx - 32, y - 89, TR); c:hline(cx + 32, cx + 36, y - 89, TR)

  -- staff arm (screen-left) and staff
  limb(c, cx - 21, y - 81, hx, hy, PS, 7, nil, nil)
  limb(c, cx - 21, y - 81, hx, hy, PH, 2, nil, nil)
  -- right arm
  limb(c, cx + 21, y - 81, ex, ey, PS, 7, nil, nil)
  limb(c, cx + 21, y - 81, ex, ey, PH, 2, nil, nil)
  hand(c, ex, ey, SK, 3)

  -- staff shaft and orb (drawn in front of the arm)
  c:line(hx, hy, ox, oy, P.ink, 6); c:line(hx, hy, ox, oy, HT, 3)
  for k = 0.25, 0.75, 0.25 do
    local sx, sy = hx + (ox - hx) * k, hy + (oy - hy) * k
    c:line(sx - 2, sy + 2, sx + 2, sy - 2, P.dm_gold, 2)
  end
  hand(c, hx, hy, SK, 3)
  -- crescent guard under the orb
  c:line(ox - 5, oy + orbR + 2, ox, oy + orbR, P.ink, 3); c:line(ox + 5, oy + orbR + 2, ox, oy + orbR, P.ink, 3)
  c:line(ox - 4, oy + orbR + 2, ox, oy + orbR + 1, P.dm_gold, 1); c:line(ox + 4, oy + orbR + 2, ox, oy + orbR + 1, P.dm_gold, 1)
  c:ellipse_ol(ox, oy, orbR, orbR, P.dm_green, P.ink)
  c:ellipse(ox - 2, oy - 2, math.max(1, orbR - 3), math.max(1, orbR - 3), P.dm_green_hi)
  c:line(ox + 2, oy + 2, ox + orbR - 2, oy + orbR - 2, P.dm_green_sh, 1)
  c:pset(ox - math.floor(orbR * 0.4), oy - math.floor(orbR * 0.45), P.white)
  -- charge sparks on the raised right hand
  if pose == "charge" then
    c:pset(ex - 2, ey - 5, P.mag1); c:pset(ex + 2, ey - 6, P.mag2); c:pset(ex + 4, ey - 2, P.mag1); c:pset(ex, ey - 8, P.mag0)
  elseif pose == "cast" then
    c:pset(ex - 3, ey - 6, P.mag1); c:pset(ex + 3, ey - 7, P.mag2); c:pset(ex + 5, ey - 1, P.mag0); c:pset(ex, ey - 9, P.mag1)
  end

  -- cowl and face
  c:ellipse_ol(cx, y - 96, 11, 10, HT, P.ink)
  c:line(cx - 9, y - 99, cx - 6, y - 92, TR, 2); c:line(cx + 9, y - 99, cx + 6, y - 92, TR, 2)
  c:ellipse_ol(cx, y - 94, 6, 7, SK, P.ink)
  c:ellipse(cx - 2, y - 96, 2, 3, P.nar_skin_hi)
  c:line(cx + 2, y - 91, cx + 3, y - 88, P.dm_skin_sh, 1)
  -- glowing eyes and hard brows
  c:rect(cx - 4, y - 95, cx - 2, y - 94, P.ink); c:rect(cx + 1, y - 95, cx + 3, y - 94, P.ink)
  c:pset(cx - 3, y - 94, P.dm_green_hi); c:pset(cx + 2, y - 94, P.dm_green_hi)
  c:line(cx - 6, y - 98, cx - 1, y - 96, P.ink, 1); c:line(cx + 6, y - 98, cx + 1, y - 96, P.ink, 1)
  c:line(cx - 1, y - 89, cx + 1, y - 89, P.ink, 1)

  -- pointed hat with curved tip
  c:shape({{ cx - 15, y - 104 }, { cx + 15, y - 104 }, { cx + 11, y - 114 }, { cx + 16, y - 128 }, { cx + 8, y - 132 }, { cx - 3, y - 121 }, { cx - 8, y - 111 }}, HT, P.ink, 2)
  c:line(cx - 7, y - 108, cx - 2, y - 119, HH, 2); c:line(cx + 10, y - 110, cx + 12, y - 122, HS, 2)
  c:ellipse_ol(cx, y - 104, 23, 5, HT, P.ink)
  c:hline(cx - 18, cx + 18, y - 106, P.ink); c:hline(cx - 15, cx + 15, y - 108, TR, 1)
  c:line(cx, y - 108, cx, y - 101, P.ink, 3); c:line(cx, y - 108, cx, y - 101, P.dm_gold, 1)
  c:rect(cx - 2, y - 104, cx + 2, y - 103, P.dm_gold); c:pset(cx, y - 102, P.dm_gold)
end

return M
