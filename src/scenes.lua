-- Frame-by-frame scene builder for NARUTO VS YUGI MUTO, Chapter 1.
local Draw = require("draw")
local P = require("palette").P
local Sprites = require("sprites")
local Fx = require("fx")
local Hud = require("hud")
local Arena = require("arena")
local Title = require("title")

local Canvas = Draw.Canvas
local W, H = 180, 320
local NF = 1310
local DUR = 42

local BG, WORLD, BACK, GROUND, CLONES, YUGI, DM, NARUTO, MAGIC, SMOKE, HIT, HUD = 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12

local M = {}
local h, clamp, lerp, ease_out, ease_in, smooth = Fx.h, Fx.clamp, Fx.lerp, Fx.ease_out, Fx.ease_in, Fx.smooth

-- ---------------------------------------------------------------------
-- Static artwork
-- ---------------------------------------------------------------------
local splitBg = Title.buildSplit(W, H)
local arenaBase = Arena.build(W, H)
local shiftCache = {}
local titleArt

local function getTitleArt()
  if titleArt then return titleArt end
  titleArt = Canvas.new(W, H)
  titleArt:blit(splitBg, 0, 0, W, H, 0, 0)
  -- seam
  for y = 0, H - 1 do
    local x = 90 + math.floor(math.sin(y * 0.19) * 2.5 + math.sin(y * 0.07) * 2)
    titleArt:rect(x - 1, y, x + 1, y, P.ink)
    local col = ((y // 12) % 2 == 0) and P.gold2 or P.mag2
    titleArt:pset(x, y, col)
  end
  Sprites.naruto(titleArt, 36, 277, { pose = "idle", face = 1, mood = "smug", bob = 0, t = 100 })
  Sprites.yugi(titleArt, 145, 277, { pose = "idle", face = -1, mood = "smug", bob = 0, t = 100 })
  return titleArt
end

local function getShiftedArena(ox, oy)
  local key = ox .. "," .. oy
  if not shiftCache[key] then shiftCache[key] = Arena.shift(arenaBase, W, H, ox, oy) end
  return shiftCache[key]
end

-- ---------------------------------------------------------------------
-- Hits and clone rosters
-- ---------------------------------------------------------------------
local hits = {}
local hitByFrame = {}
local function addHit(t)
  t.id = #hits + 1
  hits[#hits + 1] = t
  hitByFrame[t.f] = t
  return t
end

-- Beat 2: seal snap
addHit({ f = 396, x = 48, y = 258, r = 32, kind = "big_gold", label = "seal snap" })

-- Beat 3: sixteen clone strikes on Yugi's shield
local SHX, SHY, SHRX, SHRY = 124, 250, 25, 32
local swarmFrames = { 520, 532, 544, 556, 568, 580, 592, 604, 616, 628, 640, 652, 664, 676, 688, 700 }
local swarmAngles = { math.pi, 0, -3 * math.pi / 4, math.pi / 4, -math.pi / 4, 3 * math.pi / 4, -1.9, 1.1,
  math.pi, -2.35, -0.8, 0.7, -1.75, 0, -2.4, 0.8 }
local swarmHits = {}
for i, hf in ipairs(swarmFrames) do
  local a = swarmAngles[i]
  local dx, dy = math.cos(a), math.sin(a)
  local ix, iy = SHX + dx * SHRX, SHY + dy * SHRY
  local ax, ay = SHX + dx * 42, SHY + dy * 48
  local hit = addHit({ f = hf, x = ix, y = iy, r = 20, kind = (i % 2 == 1) and "gold" or "purple", label = "clone strike " .. i,
    angle = a, dx = dx, dy = dy, ax = ax, ay = ay, start = hf - 26, index = i })
  swarmHits[i] = hit
end

-- Beat 4: shield push, card slam
addHit({ f = 714, x = 126, y = 248, r = 26, kind = "big", label = "shield push" })
addHit({ f = 800, x = 90, y = 258, r = 30, kind = "big", label = "card slam" })

-- Beat 5: pillar burst
addHit({ f = 882, x = 84, y = 240, r = 36, kind = "big", label = "pillar burst" })

-- Beat 6: release + thirty vaporisations
addHit({ f = 1050, x = 58, y = 128, r = 40, kind = "big", label = "blast release" })
local vaporPos = {
  { 22, 118 }, { 43, 96 }, { 65, 84 }, { 103, 84 }, { 124, 94 }, { 147, 110 }, { 168, 130 }, { 20, 164 },
  { 40, 146 }, { 15, 206 }, { 162, 166 }, { 168, 206 }, { 33, 236 }, { 160, 236 }, { 14, 268 }, { 37, 270 },
  { 160, 272 }, { 168, 300 }, { 142, 302 }, { 108, 306 }, { 82, 308 }, { 54, 306 }, { 28, 302 }, { 44, 212 },
  { 122, 212 }, { 8, 240 }, { 170, 150 }, { 76, 78 }, { 10, 132 }, { 134, 124 },
}
local vaporClones = {}
for i, p in ipairs(vaporPos) do
  vaporClones[i] = { x = p[1], y = p[2], dir = (p[1] < 84) and 1 or -1, dist = math.sqrt((p[1] - 84) ^ 2 + (p[2] - 174) ^ 2), index = i, spawn = 842 + i - 1, seed = i * 7.7 }
end
table.sort(vaporClones, function(a, b) return a.dist < b.dist end)
local vaporDist = {}
for i, vc in ipairs(vaporClones) do
  vc.hit = 1056 + (i - 1) * 3
  vc.hitIndex = i
  vaporDist[i] = vc.dist
  addHit({ f = vc.hit, x = vc.x, y = vc.y - 26, r = 19, kind = "purple", label = "vaporise clone " .. i, clone = vc })
end

-- Beat 7: landing
addHit({ f = 1228, x = 64, y = 268, r = 32, kind = "big_gold", label = "Naruto landing" })

table.sort(hits, function(a, b) return a.f < b.f end)

-- Burst clones for the Shadow Clone Jutsu chain
local burstTargets = {
  { 26, 302 }, { 64, 304 }, { 96, 302 }, { 116, 306 }, { 158, 304 }, { 166, 282 }, { 162, 254 }, { 152, 228 },
  { 140, 210 }, { 112, 204 }, { 88, 204 }, { 62, 210 }, { 34, 215 }, { 16, 242 }, { 14, 268 }, { 28, 284 },
  { 44, 248 }, { 74, 236 }, { 98, 250 }, { 40, 286 }, { 138, 304 }, { 160, 266 }, { 18, 252 }, { 84, 282 },
}
local burstClones = {}
for i, t in ipairs(burstTargets) do
  burstClones[i] = { x = t[1], y = t[2], s = 404 + math.floor((i - 1) * 90 / 23), endF = 512 + (i % 3) * 2, seed = i * 9.3,
    face = (t[1] < 90) and 1 or -1 }
end

-- Orbiters that circle Yugi during the swarm
local orbiters = {}
for i = 1, 12 do
  orbiters[i] = { start = 506 + math.floor((i - 1) * 200 / 12), dur = 48 + (i % 3) * 8, rx = 46 + (i % 3) * 9, ry = 36 + (i % 4) * 7,
    dir = (i % 2 == 0) and 1 or -1, speed = 0.16 + 0.02 * (i % 4), a0 = i * 2.3, dy = ((i % 3) - 1) * 3, index = i }
end
for _, ob in ipairs(orbiters) do ob["end"] = math.min(711, ob.start + ob.dur) end

-- Clone crowd rows
local CROWD_ROWS = 4
local CROWD_PER_ROW = 20
local CROWD_MAX = 0.85

-- ---------------------------------------------------------------------
-- Camera shake
-- ---------------------------------------------------------------------
local function shakeAmp(f)
  local amp = 0
  local function bump(a, b, A)
    if f >= a and f <= b then
      local v = A * (1 - (f - a) / (b - a + 1))
      if v > amp then amp = v end
    end
  end
  bump(168, 176, 3); bump(384, 400, 1.2); bump(396, 400, 2); bump(401, 416, 3); bump(448, 453, 1)
  bump(714, 724, 3); bump(800, 812, 2.5); bump(882, 900, 3)
  bump(1040, 1050, 1.8); bump(1050, 1086, 4); bump(1228, 1238, 3)
  for _, hit in ipairs(swarmHits) do
    if f >= hit.f and f <= hit.f + 2 then
      local v = 1.8 * (1 - (f - hit.f) / 4)
      if v > amp then amp = v end
    end
  end
  for _, vc in ipairs(vaporClones) do
    if f >= vc.hit and f <= vc.hit + 2 then
      local v = 1.3 * (1 - (f - vc.hit) / 4)
      if v > amp then amp = v end
    end
  end
  return amp
end

local function shakeOffset(f)
  local a = shakeAmp(f)
  if a <= 0 then return 0, 0 end
  local ox = math.floor((h(f * 4.13 + 1.7) - 0.5) * 2 * a + 0.5)
  local oy = math.floor((h(f * 3.37 + 5.3) - 0.5) * 2 * a + 0.5)
  return ox, oy
end

-- Background cel layout. Every linked cel points at the most recent full cel
-- of the same layer, so the layer is one continuous inheritance chain (the
-- form Resprite keeps when it flattens linked cels on import).
local function bgShake(g)
  if g >= 168 then return shakeOffset(g) end
  return 0, 0
end

local function bgCelPlan(f)
  local bx, by = bgShake(f)
  if bx ~= 0 or by ~= 0 then return "cel", bx, by end
  if f == 155 then return "cel", 0, 0 end
  local px, py = bgShake(f - 1)
  if px ~= 0 or py ~= 0 then return "cel", 0, 0 end -- resync after shake
  local g = f - 1
  while g > 155 do
    local ax, ay = bgShake(g - 1)
    if ax ~= 0 or ay ~= 0 then break end
    g = g - 1
  end
  return "link", g
end

-- ---------------------------------------------------------------------
-- Timed helpers
-- ---------------------------------------------------------------------
local function bannerX(f, t0, holdEnd, outEnd)
  if f < t0 or f > outEnd then return nil end
  local x = 0
  if f < t0 + 8 then x = math.floor((1 - ease_out((f - t0) / 8)) * 230 + 0.5) end
  if f > holdEnd then x = x - math.floor(ease_in((f - holdEnd) / (outEnd - holdEnd)) * 230 + 0.5) end
  return x
end

local function crowdDensity(f)
  if f < 400 then return 0 end
  if f <= 470 then return 0.52 * (f - 400) / 70 end
  if f < 714 then return 0.52 + (CROWD_MAX - 0.52) * clamp((f - 470) / 30, 0, 1) end
  if f <= 742 then return CROWD_MAX * (1 - clamp((f - 714) / 28, 0, 1)) end
  return 0
end

local function pillarPower(f)
  if f < 800 then return 0 end
  if f <= 836 then return 0.14 + 0.24 * (f - 800) / 36 end
  if f <= 875 then return 0.38 + 0.62 * ease_out((f - 836) / 39) end
  if f <= 1112 then return 1 end
  if f <= 1175 then return 1 - 0.86 * smooth((f - 1112) / 63) end
  if f <= 1210 then return 0.14 * (1 - (f - 1175) / 35) end
  return 0
end

local function pillarWidth(f)
  if f < 882 then return 13 end
  if f < 900 then return 34 - 9 * (f - 882) / 18 end
  if f < 1040 then return 22 end
  if f < 1060 then return 30 end
  if f < 1120 then return 30 - 9 * (f - 1060) / 60 end
  return 17
end

local function chargeAmount(f)
  if f < 1015 then return 0 end
  if f > 1050 then return 0 end
  return (f - 1015) / 35
end

local function blastRadius(f)
  if f < 1051 then return 0 end
  if f <= 1056 then return lerp(7, vaporDist[1], clamp((f - 1050) / 6, 0, 1)) end
  for i = 1, #vaporDist - 1 do
    local h0 = 1056 + (i - 1) * 3
    local h1 = h0 + 3
    if f >= h0 and f <= h1 then return lerp(vaporDist[i], vaporDist[i + 1], (f - h0) / 3) end
  end
  if f > 1143 then return lerp(vaporDist[#vaporDist], 174, clamp((f - 1143) / 22, 0, 1)) end
  return 0
end

local function drawPopSmoke(back, front, x, y, age, seed, baseR, toneA, toneB)
  if age < 0 or age > 26 then return end
  local grow = ease_out(age / 9)
  local fade = 1 - clamp((age - 9) / 17, 0, 1) * 0.88
  local r = (baseR or 12) * (0.52 + 0.68 * grow) * fade
  if r < 2 then return end
  for i = 1, 5 do
    local a = h(seed + i * 2.3) * math.pi * 2
    local d = h(seed * 2 + i * 4.1) * 15
    Fx.puff(back, x + math.cos(a) * d, y - 8 + math.sin(a) * d * 0.5 - age * 0.5, r * (0.72 + h(i + seed) * 0.42), seed + i * 7,
      ((i % 2 == 0) and toneA or toneB) or Fx.TONE.smoke)
  end
  if front then Fx.puff(front, x - 6 + h(seed) * 10, y - 1, r * 0.6, seed + 50, Fx.TONE.light) end
end

-- Attack position for a swarm hit at frame f (before or on the hit frame).
local function attackerPos(hit, f)
  local s = clamp((f - hit.start) / (hit.f - hit.start), 0, 1.12)
  if s <= 1 then
    local sx, sy = hit.ax + hit.dx * 150, hit.ay + hit.dy * 150
    local e = s ^ 1.6
    local px = sx + (hit.ax - sx) * e
    local py = sy + (hit.ay - sy) * e
    local perp = math.sin(s * math.pi) * 11
    return px - hit.dy * perp, py + hit.dx * perp
  end
  local t = s - 1
  return hit.ax + hit.dx * 150 * t, hit.ay + hit.dy * 150 * t + 60 * t * t
end

-- ---------------------------------------------------------------------
-- Frame builder
-- ---------------------------------------------------------------------
function M.frame(f, wantCanvases)
  local cs = {}
  local ox, oy = 0, 0
  if f >= 168 then ox, oy = shakeOffset(f) end
  local function L(i)
    local c = cs[i]
    if not c then
      c = Canvas.new(W, H)
      if i >= BACK and i <= HIT then c:setOffset(ox, oy) end
      cs[i] = c
    end
    return c
  end

  -- ==================================================================
  -- TITLE CARD (0..167)
  -- ==================================================================
  if f <= 167 then
    if f <= 154 then
      local wc = L(WORLD)
      wc:blit(splitBg, 0, 0, W, H, 0, 0)
      wc:setOffset(0, 0)
      -- living seam
      for y = 0, H - 1 do
        local x = 90 + math.floor(math.sin(y * 0.19) * 2.5 + math.sin(y * 0.07) * 2 + math.sin(y * 0.31 + f * 0.35) * 1.1)
        wc:rect(x - 1, y, x + 1, y, P.ink)
        local seg = (y // 11 + f // 4) % 2
        wc:pset(x, y, seg == 0 and P.gold2 or P.mag2)
        if (y // 11 + f // 4) % 5 == 0 then wc:pset(x + 1, y, P.white); wc:pset(x - 1, y, seg == 0 and P.gold4 or P.mag3) end
      end
      -- seam sparks
      for i = 1, 5 do
        local yy = (f * (1.2 + h(i) * 1.6) + i * 67) % 320
        local k = (f // 2 + i * 5) % 6
        if k < 3 then
          local a = math.sin(yy * 0.31 + f * 0.35)
          local sx = 90 + a * 4
          Fx.sparkle(wc, math.floor(sx), math.floor(yy), 2 + k % 2, (i % 2 == 0) and P.gold1 or P.mag1, P.white)
        end
      end
      -- two worlds, two heroes
      local bobA = math.floor(math.sin(f * 0.16) * 1.4)
      local bobB = math.floor(math.sin(f * 0.16 + 1.8) * 1.4)
      Sprites.naruto(wc, 36, 277, { pose = "idle", face = 1, mood = "smug", bob = bobA, t = f })
      Sprites.yugi(wc, 145, 277, { pose = "idle", face = -1, mood = "smug", bob = bobB, t = f + 20 })
      -- gold and purple dust drifting in each world
      for i = 1, 6 do
        local yy = (f * 0.5 + i * 41) % 190 + 18
        local xx = 8 + h(i * 3.1) * 70
        wc:pset(math.floor(xx + math.sin(f * 0.05 + i) * 3), math.floor(yy), (i % 2 == 0) and P.gold2 or P.gold3)
        local xx2 = 100 + h(i * 5.7) * 70
        wc:pset(math.floor(xx2 + math.sin(f * 0.05 + i + 2) * 3), math.floor(yy), (i % 2 == 0) and P.mag2 or P.mag1)
      end
      local hud = L(HUD)
      Hud.titleHud(hud, W, H, f)
      if f <= 4 then Hud.fadeIn(hud, W, H, f) end
    else
      -- band wipe from the title card into the arena
      local src = getTitleArt()
      local wc = L(WORLD)
      local bands = 40
      for b = 0, bands - 1 do
        local y0 = b * 8
        local p = clamp((f - 155 + 1 + (b % 3) * 0.9) / 13, 0, 1)
        local dir = (b % 2 == 0) and 1 or -1
        local shift = math.floor(dir * ease_in(p) * 260)
        if math.abs(shift) < W then wc:blit(src, 0, y0, W, 8, shift, y0) end
      end
      -- First VS stamp frame lands on the last wipe frame, so no two arena frames repeat.
      if f == 167 then Hud.vsStamp(L(HUD), 90, 48, 0) end
    end
  else
    -- ================================================================
    -- ARENA BEATS (168..1309)
    -- ================================================================
    local back, ground, clones, yugi, dm, naruto, magic, smoke, hitc, hud = nil, nil, nil, nil, nil, nil, nil, nil, nil, nil

    -- Actor defaults
    local nx, ny = 46, 278
    local narPose, narMood, narFace, narBob, narT, narVisible = "idle", "smug", 1, 0, f, true
    local yx, yy = 128, 278
    local yugPose, yugMood, yugFace, yugBob, yugT, yugVisible = "idle", "smug", -1, 0, f, true
    local dmVisible, dmPose, dmBase, dmBob, dmOrb = false, "idle", 224, 0, 5
    local dmClip = nil

    -- ----------------------------------------------------------------
    -- Beat logic: actors
    -- ----------------------------------------------------------------
    if f <= 335 then
      -- face-off and trash talk
      if f >= 204 and f <= 262 then
        narPose, narMood, narBob = "talk", "talk", 0
      elseif f >= 263 then
        narPose, narMood = "idle", "angry"
        narBob = ((f // 5) % 2 == 0) and 0 or -1
      else
        narBob = math.floor(math.sin(f * 0.2) * 1.3)
      end
      if f >= 264 and f <= 272 then yugPose, yugMood = "draw", "smug"
      elseif f >= 273 and f <= 322 then yugPose, yugMood = "talk", "talk"
      elseif f > 322 then yugPose, yugMood = "smug", "smug"
      else yugPose, yugMood = "idle", "smug"; yugBob = math.floor(math.sin(f * 0.2 + 1.5) * 1.3) end
    elseif f <= 503 then
      -- Shadow Clone Jutsu
      if f <= 400 then
        narPose, narMood = "seal", "effort"
        narBob = 0
        if f >= 384 then nx = nx + (((f // 2) % 2 == 0) and -1 or 1) end
        yugPose, yugMood = (f >= 404 and "brace" or "idle"), "neutral"
        if f >= 385 and f <= 400 then yugBob = (((f // 2) % 2) == 0) and 0 or -1 end
      else
        narPose, narMood = "summon", "shout"
        narBob = math.floor(math.sin(f * 0.26) * 1.2)
        if f >= 408 then yugPose, yugMood = "brace", (f < 452 and "shock" or "smug") else yugPose, yugMood = "idle", "shock" end
      end
    elseif f <= 713 then
      -- swarm
      narPose, narMood = "point", "shout"
      narBob = math.floor(math.sin(f * 0.24) * 1.2)
      yugPose, yugMood = "brace", (f < 574 and "shock" or "smug")
    elseif f <= 881 then
      -- card play
      narPose, narMood = "idle", "shock"
      narBob = math.floor(math.sin(f * 0.16) * 1.2)
      if f <= 721 then yugPose, yugMood = "push", "shout"
      elseif f <= 748 then yugPose, yugMood = "talk", "talk"
      elseif f <= 768 then yugPose, yugMood = "draw", "smug"
      elseif f <= 815 then yugPose, yugMood = "play", "smug"
      else yugPose, yugMood = "smug", "smug"; yugBob = math.floor(math.sin(f * 0.18) * 1.2) end
    elseif f <= 1049 then
      -- Dark Magician rises and charges
      narPose, narMood, nx = "idle", "shock", 44
      narBob = math.floor(math.sin(f * 0.18) * 1.2)
      if f <= 900 then yugPose, yugMood = "brace", "shock"
      elseif f <= 1014 then yugPose, yugMood = "smug", "smug"; yugBob = math.floor(math.sin(f * 0.18) * 1.2)
      else yugPose, yugMood = "point", "smug" end
      dmVisible = true
      if f <= 960 then
        local e = ease_out((f - 882) / 78)
        dmBase = 300 - 76 * e
        dmPose, dmBob, dmOrb = "idle", 0, 6 + math.sin(f * 0.5)
        dmClip = 272
      elseif f <= 1014 then
        dmPose, dmBob, dmOrb = "idle", math.floor(math.sin(f * 0.13) * 2), 5 + math.sin(f * 0.3)
      else
        local q = chargeAmount(f)
        dmPose, dmBob, dmOrb = "charge", 0, 6 + 4 * q
      end
    elseif f <= 1175 then
      -- the blast
      yugBob = 0
      if f <= 1105 then yugPose, yugMood = "brace", "shock" else yugPose, yugMood = "smug", "smug"; yugBob = math.floor(math.sin(f * 0.18) * 1.2) end
      dmVisible = true
      if f <= 1108 then dmPose, dmBob, dmOrb = "cast", math.floor(math.sin(f * 0.55) * 2), 10
      else dmPose, dmBob, dmOrb = "idle", math.floor(math.sin(f * 0.14) * 2), 5 + math.sin(f * 0.3) end
      if f <= 1090 then
        -- Naruto is flung up and out of frame
        local p = (f - 1050) / 40
        nx = 46 + 16 * p
        ny = 278 - 390 * (p ^ 1.35)
        narPose, narMood, narBob, narFace = "fall", "shock", 0, -1
      else
        narVisible = false
      end
    else
      -- smoke clears and Naruto drops in
      dmVisible, dmPose, dmBob, dmOrb = true, "idle", math.floor(math.sin(f * 0.13) * 2), 4 + math.sin(f * 0.3)
      yugPose, yugMood, yugBob = "smug", "smug", math.floor(math.sin(f * 0.18) * 1.2)
      nx = 64
      if f <= 1227 then
        if f < 1188 then
          narVisible = false
        else
          local p = (f - 1188) / 40
          ny = 278 - 345 * (1 - p ^ 2.2)
          narPose, narMood, narBob, narFace = "fall", "shock", 0, -1
        end
      elseif f <= 1235 then
        local bounce = ({ [1228] = 0, [1229] = -3, [1230] = -4, [1231] = -3, [1232] = -1, [1233] = 0, [1234] = -1, [1235] = 0 })[f] or 0
        ny = 278 + bounce
        narPose, narMood, narBob = "land", "shock", 0
      else
        narPose, narMood = "stunned", "daze"
        narBob = (f >= 1238) and math.floor(math.sin((f - 1238) * 0.22) * 1.2) or 0
      end
    end

    -- ----------------------------------------------------------------
    -- back_fx: pillar, smoke behind actors
    -- ----------------------------------------------------------------
    local pp = pillarPower(f)
    if pp > 0.02 then
      back = L(BACK)
      Fx.pillar(back, 84, 0, 276, pillarWidth(f), f, pp)
    end

    -- clone-jutsu pop smoke
    if f >= 402 and f <= 522 then
      back = back or L(BACK); smoke = smoke or L(SMOKE)
      for i, bc in ipairs(burstClones) do
        drawPopSmoke(back, (i % 2 == 0) and smoke or nil, bc.x, bc.y, f - bc.s, bc.seed, 12,
          (i % 2 == 0) and Fx.TONE.gold_smoke or Fx.TONE.smoke, (i % 2 == 0) and Fx.TONE.smoke or Fx.TONE.gold_smoke)
      end
    end
    -- dust where recoiling attackers land after a shield hit
    if f >= 520 and f <= 724 then
      for j, hit in ipairs(swarmHits) do
        local age = f - (hit.f + 9)
        if age >= 0 and age <= 14 then
          local ex, ey = attackerPos(hit, hit.f + 9)
          ex = clamp(ex, 8, 172); ey = clamp(ey, 210, 308)
          local r = (6 + 3 * ease_out(age / 6)) * (1 - age / 14 * 0.85)
          if r > 1.5 then
            back = back or L(BACK)
            Fx.puff(back, ex, ey - 3, r, j * 3.3 + 1, (j % 2 == 0) and Fx.TONE.smoke or Fx.TONE.gold_smoke)
          end
        end
      end
    end
    -- fresh clones appear as the pillar charges
    if f >= 842 and f <= 886 then
      back = back or L(BACK)
      for _, vc in ipairs(vaporClones) do
        local age = f - vc.spawn
        if age >= 0 and age <= 13 then
          local grow = ease_out(age / 5)
          local r = 8.5 * (0.5 + 0.6 * grow) * (1 - clamp((age - 5) / 8, 0, 1) * 0.85)
          if r > 1.5 then
            Fx.puff(back, vc.x + math.sin(vc.seed + age) * 6, vc.y - 12, r, vc.seed + 3, (vc.index % 2 == 0) and Fx.TONE.purple_light or Fx.TONE.smoke)
            Fx.puff(back, vc.x - 8, vc.y - 6, r * 0.7, vc.seed + 9, Fx.TONE.smoke)
          end
        end
      end
    end
    -- vaporisation puffs
    if f >= 1056 and f <= 1168 then
      back = back or L(BACK); smoke = smoke or L(SMOKE)
      for _, vc in ipairs(vaporClones) do
        local age = f - vc.hit
        if age >= 0 and age <= 20 then
          local grow = ease_out(age / 6)
          local fade = 1 - clamp((age - 7) / 13, 0, 1) * 0.86
          local r = (8.5 + 8 * grow) * fade
          if r > 1.8 then
            Fx.puff(back, vc.x - 5, vc.y - 14 - age * 1.6, r, vc.seed + 21, (vc.index % 3 == 0) and Fx.TONE.smoke or Fx.TONE.purple_light)
            Fx.puff(back, vc.x + 9, vc.y - 8 - age * 1.2, r * 0.8, vc.seed + 37, (vc.index % 2 == 0) and Fx.TONE.purple_light or Fx.TONE.smoke)
            if vc.index % 2 == 0 then Fx.puff(smoke, vc.x + 2, vc.y - 4 - age * 0.8, r * 0.6, vc.seed + 51, Fx.TONE.smoke) end
          end
        end
      end
    end
    -- thick smoke after the blast, thinning as the dust settles
    if f >= 1138 and f <= 1204 then
      back = back or L(BACK); smoke = smoke or L(SMOKE)
      local prog = clamp((f - 1139) / 66, 0, 1)
      Fx.smoke_cloud(back, 90, 192, 80, 76, 18, 3.7, 19, prog, Fx.TONE.purple_light)
      Fx.smoke_cloud(back, 92, 244, 74, 34, 13, 8.1, 15, prog, Fx.TONE.smoke)
      Fx.smoke_cloud(smoke, 90, 279, 78, 20, 10, 5.2, 12, prog, Fx.TONE.light)
    end
    -- landing dust
    if f >= 1228 and f <= 1254 then
      back = back or L(BACK); smoke = smoke or L(SMOKE)
      local prog = (f - 1228) / 26
      Fx.dust_ring(back, 64, 274, 36, 9, 8, 7.3, 12, prog, Fx.TONE.smoke)
      Fx.dust_ring(smoke, 64, 278, 38, 9, 7, 11.7, 9, prog, Fx.TONE.light)
    end

    -- ----------------------------------------------------------------
    -- ground_fx: circles, crowd, floor glow
    -- ----------------------------------------------------------------
    -- chakra circle under Naruto
    if f >= 356 and f <= 505 then
      ground = ground or L(GROUND)
      local grow = ease_out((f - 356) / 36)
      local rx = 10 + 24 * grow
      if f > 492 then rx = rx * clamp((506 - f) / 14, 0, 1) end
      if rx > 4 then Fx.magic_circle(ground, 46, 281, rx, rx * 0.32, f, (f < 455) and "gold_hot" or "gold", (f < 430) and 0.8 or 0.45) end
    end
    -- small circle under Yugi before the card lands
    if f >= 768 and f <= 805 then
      ground = ground or L(GROUND)
      local rx = 16 + 12 * ease_out((f - 768) / 30)
      Fx.magic_circle(ground, 128, 281, rx, rx * 0.32, f, "purple", 0.4)
    end
    -- summoning circle under Dark Magician, growing after the slam and staying lit
    if f >= 800 then
      ground = ground or L(GROUND)
      local grow = ease_out((f - 800) / 72)
      local rx = 14 + 66 * grow
      local strength = (rx > 44) and 1 or 0.45
      Fx.magic_circle(ground, 86, 281, rx, rx * 0.32, f, "purple", strength)
      if f >= 1050 and f <= 1135 then
        local pulse = 1 + 0.12 * math.sin(f * 0.6)
        Fx.magic_circle(ground, 86, 281, rx * pulse, rx * 0.32 * pulse, f + 9, "purple", 0.45)
      end
    end
    -- tiny clone crowd (the "hundreds")
    local dens = crowdDensity(f)
    if dens > 0.01 then
      ground = ground or L(GROUND)
      for row = 0, CROWD_ROWS - 1 do
        local by = 200 + row * 11
        for col = 0, CROWD_PER_ROW - 1 do
          if h(row * 31.7 + col * 7.3 + 2.1) < dens then
            local x = -2 + (row % 2) * 4 + col * 9.2 + (h(row * 7.1 + col * 13.7) - 0.5) * 3
            local face = ((col + row) % 2 == 0) and 1 or -1
            Sprites.tiny_clone(ground, math.floor(x), by, face, 1, f + col * 3 + row * 5, false, true)
          end
        end
      end
    end

    -- ----------------------------------------------------------------
    -- clones_main
    -- ----------------------------------------------------------------
    -- Burst clones (beat 2)
    if f >= 404 and f <= 520 then
      clones = clones or L(CLONES)
      for i, bc in ipairs(burstClones) do
        if f >= bc.s and f <= bc.endF then
          local age = f - bc.s
          if age < 14 then
            local jump = math.sin(age / 14 * math.pi) * (14 + (i % 3) * 2)
            Sprites.clone(clones, bc.x, bc.y - jump, bc.face, "leap", f + i * 3)
          else
            local pose = (i % 3 == 0) and "run" or "brace"
            Sprites.clone(clones, bc.x, bc.y, bc.face, pose, f + i * 3)
          end
        end
      end
    end
    -- Orbiters and attackers (beat 3)
    if f >= 506 and f <= 720 then
      clones = clones or L(CLONES)
      for _, ob in ipairs(orbiters) do
        if f >= ob.start and f <= ob["end"] then
          local a = ob.a0 + ob.dir * (f - ob.start) * ob.speed
          local function pos(ang) return 124 + math.cos(ang) * ob.rx, 236 + math.sin(ang) * ob.ry + ob.dy end
          local vx = -math.sin(a) * ob.rx * ob.dir
          local vy = math.cos(a) * ob.ry * ob.dir
          local face = (vx >= 0) and 1 or -1
          local pose = "run"
          if vy > 0.55 * math.abs(vx) and math.abs(vy) > 4 then pose = "dive"
          elseif vy < -5 then pose = "leap" end
          if pose ~= "dive" and math.abs(vx) < 2 then face = ob.dir end
          for k = 2, 1, -1 do
            local gx, gy = pos(a - ob.dir * k * 0.2)
            if gx > -12 and gx < W + 12 and gy > -10 and gy < H + 10 then Sprites.clone_ghost(clones, gx, gy, face, P.gold5, P.gold4) end
          end
          local x, y = pos(a)
          if x > -20 and x < W + 20 and y > -20 and y < H + 20 then Sprites.clone(clones, x, y, face, pose, f + ob.index * 3) end
        end
      end
      for j, hit in ipairs(swarmHits) do
        if f >= hit.start and f <= hit.f + 10 then
          local face = ((hit.ax - (hit.ax + hit.dx * 150)) >= 0) and 1 or -1
          local diving = hit.dy < -0.5
          if f <= hit.f then
            local x, y = attackerPos(hit, f)
            -- speed afterimages
            if f > hit.start + 5 then
              for k = 2, 1, -1 do
                local gx, gy = attackerPos(hit, f - k * 3)
                if gx > -14 and gx < W + 14 and gy > -20 and gy < H + 20 then Sprites.clone_ghost(clones, gx, gy, face, P.gold5, P.gold4) end
              end
            end
            local pose = ((f >= hit.f - 3) and (diving and "dive" or "strike")) or (diving and "dive" or "run")
            Sprites.clone(clones, x, y, face, pose, f + j * 5)
          else
            local t = f - hit.f
            local rx2 = hit.ax + hit.dx * (t * 3.7)
            local ry2 = hit.ay + hit.dy * (t * 3.7) + 0.42 * t * t
            if rx2 > -20 and rx2 < W + 20 and ry2 < H + 24 then
              Sprites.clone(clones, rx2, math.min(ry2, 318), face, "recoil", f + j * 5)
            end
          end
        end
      end
    end
    -- Fresh clones around the pillar (beat 4-6)
    if f >= 842 and f <= 1160 then
      clones = clones or L(CLONES)
      for _, vc in ipairs(vaporClones) do
        if f >= vc.spawn and f < vc.hit then
          Sprites.clone(clones, vc.x, vc.y, vc.dir, "brace", f + vc.index * 5)
        end
      end
    end

    -- ----------------------------------------------------------------
    -- Actors
    -- ----------------------------------------------------------------
    if narVisible then
      naruto = L(NARUTO)
      Sprites.naruto(naruto, nx, ny, { pose = narPose, face = narFace, mood = narMood, bob = narBob, t = narT })
    end
    if yugVisible then
      yugi = L(YUGI)
      Sprites.yugi(yugi, yx, yy, { pose = yugPose, face = yugFace, mood = yugMood, bob = yugBob, t = yugT })
    end
    if dmVisible then
      dm = L(DM)
      if dmClip then dm:setClip(0, dmClip) end
      Sprites.dark_magician(dm, 84, dmBase, { pose = dmPose, bob = dmBob, t = f, orbR = dmOrb })
      if dmClip then dm:clearClip() end
    end

    -- ----------------------------------------------------------------
    -- magic_fx (over actors)
    -- ----------------------------------------------------------------
    magic = L(MAGIC)
    -- torches
    Fx.torch(magic, 18, 108, f)
    Fx.torch(magic, 162, 108, f + 7)

    -- ambient motes behind the main light show
    if f <= 503 then Fx.motes(magic, f, 8, (f >= 380) and "gold" or "mixed")
    elseif f <= 840 then Fx.motes(magic, f, 8, "mixed")
    else Fx.motes(magic, f, 10, "purple") end

    -- chakra aura around Naruto
    if f >= 338 and f <= 506 then
      local power = clamp((f - 338) / 44, 0, 1)
      if f > 468 then power = power * clamp((506 - f) / 38, 0, 1) end
      Fx.chakra_aura(magic, nx, ny - 1, f, power)
    end

    -- shield around Yugi
    if f >= 510 and f <= 730 then
      local pulse = 0
      for _, hit in ipairs(swarmHits) do
        local age = f - hit.f
        if age >= 0 and age <= 2 then pulse = 2 - age * 0.5 end
      end
      local fade = (f > 714) and clamp(1 - (f - 714) / 16, 0, 1) or clamp((f - 508) / 10, 0, 1)
      if fade > 0.05 then
        Fx.shield(magic, SHX, SHY, (SHRX + pulse) * (0.88 + 0.12 * fade), (SHRY + pulse) * (0.88 + 0.12 * fade), f, (pulse > 0) and 1.0 or 0.72)
      end
    end
    -- push shockwave at 714
    if f >= 714 and f <= 730 then
      local age = f - 714
      local rr = 28 + age * 5.2
      local th = math.max(1, 5 * (1 - age / 18))
      Fx.ring_band(magic, SHX, SHY, rr, th, P.shield, 0.1 + age * 0.03, 0)
      Fx.ring_band(magic, SHX, SHY, rr, math.max(1, th - 2), P.mag2, 0.3 + age * 0.03, 18)
      for i = 1, 12 do
        local a = i * math.pi / 6 + age * 0.08
        local x, y = SHX + math.cos(a) * (rr + 4), SHY + math.sin(a) * (rr + 4) * 0.9
        if x > 2 and x < W - 3 and y > 2 and y < H - 3 then Fx.diamond(magic, math.floor(x), math.floor(y), (i % 2 == 0) and 3 or 2, (i % 2 == 0) and P.mag1 or P.shield) end
      end
    end

    -- the card
    if f >= 752 and f <= 799 then
      local cx, cy, phase = 94, 150, 0
      if f <= 777 then
        local q = ease_out((f - 752) / 10)
        cx = lerp(124, 94, q); cy = lerp(204, 150, q) + math.sin((f - 752) * 0.35) * 2
        phase = math.pi + (f - 752) * 0.3625
      elseif f <= 786 then
        cx, cy, phase = 94, 150 + math.sin((f - 752) * 0.35) * 2, 0
      else
        local q = ease_in((f - 786) / 13)
        cx = lerp(94, 90, q); cy = lerp(150, 256, q); phase = 0
      end
      local glow = 23 + math.sin(f * 0.5) * 3
      Fx.burst(magic, cx, cy, glow, 8, P.mag3, f * 0.07, glow * 0.55, P.mag2)
      Fx.orbit_sparks(magic, cx, cy, 24, 28, f, 10, P.mag1, P.gold2)
      Fx.card(magic, cx, cy, true, phase, 1.0)
      Fx.sparkle(magic, math.floor(cx) - 19, math.floor(cy) - 20, 3, P.mag1, P.white)
      Fx.sparkle(magic, math.floor(cx) + 20, math.floor(cy) + 16, 2, P.gold1, P.white)
      -- reveal ring when the face locks in
      if f >= 778 and f <= 792 then
        local age = f - 778
        Fx.ring_band(magic, 94, 150, 18 + age * 2.6, math.max(1, 3 - age / 6), (age % 2 == 0) and P.mag1 or P.mag2, age * 0.04, 14)
      end
    end
    -- card slam aftermath
    if f >= 801 and f <= 816 then
      local age = f - 800
      Fx.ring_band(magic, 90, 262, 14 + age * 4.6, math.max(1, 3 - age / 9), P.mag2, age * 0.04, 20)
      Fx.ring_band(magic, 90, 262, 10 + age * 3.2, 1, P.mag1, -age * 0.04, 0)
      for i = 1, 8 do
        local a = i * math.pi / 4 + 0.2
        local rr = 16 + age * 4.2
        local x, y = 90 + math.cos(a) * rr, 262 + math.sin(a) * rr * 0.45 - age * 1.2
        if y > 4 then magic:pset(math.floor(x + 0.5), math.floor(y + 0.5), (i % 2 == 0) and P.gold1 or P.mag1) end
      end
    end

    -- Dark Magician orbit sparkles and staff charging
    if f >= 884 then
      Fx.orbit_sparks(magic, 84, 158, 46, 58, f, 12, P.mag2, P.mag1)
    end
    if f >= 1004 and f <= 1049 then
      local orbx, orby = 48, 116
      local q = clamp((f - 1004) / 46, 0, 1)
      -- inward streams
      for i = 1, 12 do
        local u = ((f - 1004) * (0.055 + h(i) * 0.035) + h(i * 3.1)) % 1
        local a = h(i * 5.3) * math.pi * 2 + f * 0.02
        local rr = (52 + h(i * 7.1) * 20) * (1 - u)
        local px, py = orbx + math.cos(a) * rr, orby + math.sin(a) * rr * 0.8
        local ex, ey = orbx + math.cos(a) * (rr - 7), orby + math.sin(a) * (rr - 7) * 0.8
        magic:line(px, py, ex, ey, (i % 3 == 0) and P.mag1 or P.mag2, (i % 4 == 0) and 2 or 1)
        if i % 2 == 0 then magic:pset(math.floor(px + 0.5), math.floor(py + 0.5), P.mag0) end
      end
      -- compressed rings around the orb
      for k = 0, 2 do
        local rr = 13 + ((f * 1.6 + k * 6) % 16)
        local fade = 1 - ((rr - 13) / 16)
        if fade > 0.25 then
          Fx.ring_band(magic, orbx, orby, rr, math.max(1, 2 * fade), (k % 2 == 0) and P.mag2 or P.mag1, f * 0.02 + k * 0.1, 12)
        end
      end
      if q > 0.6 then Fx.burst(magic, orbx, orby, 10 + 10 * q + math.sin(f * 0.9) * 1.5, 8, P.mag2, f * 0.08, 6 + 4 * q, P.mag0) end
      Fx.sparkle(magic, orbx, orby, 5, P.white, P.mag0)
    end

    -- blast visuals
    if f >= 1051 and f <= 1168 then
      local r = blastRadius(f)
      local strength = 1
      if f < 1060 then strength = 0.65 + 0.35 * (f - 1050) / 10 end
      if f > 1140 then strength = clamp(1 - (f - 1140) / 28 * 0.92, 0.08, 1) end
      Fx.blast_ring(magic, 84, 174, r, f, strength)
      -- tether from staff orb to the expanding ring
      if f <= 1102 then
        local bw = 9 + 4 * math.sin(f * 0.7)
        Fx.beam(magic, 44, 125, 84, 174, bw, f, "purple")
        local glow = 24 + math.sin(f * 0.8) * 4
        Fx.burst(magic, 44, 125, glow * 0.75, 8, P.mag3, f * 0.1, glow * 0.42, P.mag2)
        Fx.sparkle(magic, 44, 125, 8, P.white, P.mag0)
      end
    end
    -- vapor plumes over the heroes
    if f >= 1056 and f <= 1160 then
      for _, vc in ipairs(vaporClones) do
        local age = f - vc.hit
        if age >= 0 and age <= 14 then Fx.vapor_plume(magic, vc.x, vc.y - 3, age, vc.seed) end
      end
    end
    -- cast glow around the orb
    if f >= 1050 and f <= 1108 then
      local glow = 21 + math.sin(f * 0.7) * 4
      Fx.burst(magic, 44, 125, glow * 0.8, 10, P.mag3, f * 0.09, glow * 0.45, P.mag2)
      Fx.sparkle(magic, 44, 125, 7, P.mag1, P.white)
    end
    if f >= 1109 and f <= 1220 then
      for k = 0, 1 do
        local rr = 12 + ((f * 1.2 + k * 8) % 14)
        local fade = 1 - (rr - 12) / 14
        if fade > 0.3 then Fx.ring_band(magic, 44, 125, rr, 1, (k == 0) and P.mag2 or P.mag1, f * 0.02 + k * 0.1, 10) end
      end
    end

    -- Naruto falling back in: falling streaks
    if f >= 1198 and f <= 1227 and narVisible then
      local topY = math.floor(ny - 78)
      for i = 1, 5 do
        local sx = nx - 14 + i * 6 + math.sin(f * 0.4 + i) * 1.5
        local len = 16 + (i % 3) * 6
        local y0 = math.max(0, topY - len - ((f * 5 + i * 7) % 16))
        local y1 = math.min(H - 1, y0 + len)
        if y0 < y1 and ny < H then magic:vline(math.floor(sx), y0, y1, (i % 2 == 0) and P.gold3 or P.cream) end
      end
    end
    -- stunned stars circling Naruto's head
    if f >= 1238 then
      local ccx, ccy = 65, 228
      local baseA = (f - 1238) * 0.13
      for k = 0, 11 do
        local a = baseA - k * 0.11
        local x, y = ccx + math.cos(a) * 19, ccy + math.sin(a) * 6
        if k > 0 and k % 2 == 0 then magic:pset(math.floor(x + 0.5), math.floor(y + 0.5), (k % 4 == 0) and P.gold2 or P.mag2) end
      end
      local order = { 1, 3, 0, 2 }
      for _, k in ipairs(order) do
        local a = baseA + k * math.pi / 2
        local x, y = ccx + math.cos(a) * 19, ccy + math.sin(a) * 6
        local front = math.sin(a) >= 0
        Fx.orbit_star(magic, math.floor(x + 0.5), math.floor(y + 0.5), front and 4 or 3, (k % 2 == 0) and P.gold1 or P.mag1, (front and (k % 2 == 0)) and P.gold2 or P.mag2)
      end
    end

    -- anger mark for Naruto during Yugi's trash talk
    if f >= 288 and f <= 332 then
      local ax, ay = 63, 209
      local s = (f <= 291) and (((f % 2) == 0) and 1 or 0) or 0
      local col = P.red
      magic:line(ax - 3, ay + s, ax - 7, ay - 3 + s, P.ink, 3); magic:line(ax - 3, ay + s, ax - 7, ay - 3 + s, col, 1)
      magic:line(ax + 3, ay + s, ax + 7, ay - 3 + s, P.ink, 3); magic:line(ax + 3, ay + s, ax + 7, ay - 3 + s, col, 1)
      magic:line(ax, ay - 3 + s, ax, ay - 8 + s, P.ink, 3); magic:line(ax, ay - 3 + s, ax, ay - 8 + s, col, 1)
    end

    -- ----------------------------------------------------------------
    -- Impact frames (every hit in the list)
    -- ----------------------------------------------------------------
    for _, hit in ipairs(hits) do
      if f >= hit.f and f <= hit.f + 2 then
        Fx.impact(L(HIT), hit, f - hit.f, W, H)
      end
    end

    -- ----------------------------------------------------------------
    -- HUD layer
    -- ----------------------------------------------------------------
    hud = L(HUD)
    -- VS stamp (starts on the last wipe frame so the arena reveal never repeats a frame)
    if f >= 167 and f <= 194 then Hud.vsStamp(hud, 90, 48, f - 167) end
    -- Naruto bubble
    if f >= 204 and f <= 262 then
      Hud.bubble(hud, 88, 138, { "BELIEVE IT!", "YOU'RE NEXT!" }, "NARUTO", P.gold2, P.gold4, 47, 213, f - 204)
    end
    -- Yugi bubble
    if f >= 264 and f <= 322 then
      Hud.bubble(hud, 88, 140, { "IT'S TIME", "TO DUEL!" }, "YUGI", P.mag2, P.mag4, 127, 213, f - 264)
    end
    -- Yugi plays his card (clears before the flying card reaches its hover point)
    if f >= 724 and f <= 748 then
      Hud.bubble(hud, 90, 138, { "MY TURN!", "I PLAY A CARD!" }, "YUGI", P.mag2, P.mag4, 127, 213, f - 724)
    end
    -- cut-in banners
    local bx = bannerX(f, 338, 426, 434)
    if bx then Hud.banner(hud, W, 18, { "SHADOW CLONE", "JUTSU" }, "gold", bx) end
    bx = bannerX(f, 844, 946, 956)
    if bx then Hud.banner(hud, W, 18, { "DARK MAGICIAN" }, "purple", bx) end
    bx = bannerX(f, 1052, 1080, 1088)
    if bx then Hud.banner(hud, W, 18, { "OBLITERATE!" }, "purple", bx) end
    -- ×200 clones stamp
    if f >= 446 and f <= 506 then Hud.cloneBadge(hud, f) end
    -- ending plate
    if f >= 1256 then Hud.endPlate(hud, W, H, f - 1256) end
  end

  -- ------------------------------------------------------------------
  -- Pack cels. Background uses a continuous chain of full cel -> linked cels.
  -- ------------------------------------------------------------------
  local cels = {}
  if f >= 155 then
    local mode, a, b = bgCelPlan(f)
    if mode == "cel" then
      if a ~= 0 or b ~= 0 then cels[BG] = getShiftedArena(a, b):toCel() else cels[BG] = arenaBase:toCel() end
    else
      cels[BG] = { link = a }
    end
  end
  for i, c in pairs(cs) do
    cels[i] = c:toCel()
  end
  if cels[WORLD] == nil then cels[WORLD] = false end
  if cels[BG] == nil then cels[BG] = false end
  if wantCanvases then return cels, cs end
  return cels
end

M.W, M.H, M.NF, M.DUR = W, H, NF, DUR
M.hits, M.swarmHits, M.vaporClones, M.burstClones, M.orbiters = hits, swarmHits, vaporClones, burstClones, orbiters
M.BG, M.WORLD, M.BACK, M.GROUND, M.CLONES, M.YUGI, M.DM, M.NARUTO, M.MAGIC, M.SMOKE, M.HIT, M.HUD = BG, WORLD, BACK, GROUND, CLONES, YUGI, DM, NARUTO, MAGIC, SMOKE, HIT, HUD
M.splitBg, M.arenaBase = splitBg, arenaBase
return M
