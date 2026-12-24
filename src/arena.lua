-- Static dark stone arena background (180 x 320).
local Draw = require("draw")
local P = require("palette").P
local Canvas = Draw.Canvas
local M = {}

local function hash(n)
  n = (n * 1103515245 + 12345) % 2147483648
  return n / 2147483648
end
M.hash = hash

function M.build(W, H)
  local c = Canvas.new(W, H)
  -- night sky
  c:rect(0, 0, W - 1, 58, P.night0)
  c:rect(0, 18, W - 1, 42, P.night1)
  c:rect(0, 40, W - 1, 58, P.night2)
  c:dither(0, 17, W - 1, 20, P.night1, 1, 0)
  c:dither(0, 39, W - 1, 42, P.night2, 1, 1)
  -- stars
  for i = 1, 46 do
    local x = math.floor(hash(i * 7 + 1) * W)
    local y = 2 + math.floor(hash(i * 13 + 5) * 44)
    local col = P.stone6
    if i % 5 == 0 then col = P.mist end
    if i % 11 == 0 then col = P.gold1 end
    c:pset(x, y, col)
    if i % 9 == 0 then c:pset(x + 1, y, P.stone5); c:pset(x, y + 1, P.stone5) end
  end
  -- crescent moon with a dim halo
  c:ellipse(143, 24, 16, 16, P.night2)
  c:ring(143, 24, 17, 17, P.slate1, 0.13)
  c:ellipse(143, 24, 10, 10, P.cream)
  c:ellipse(145, 26, 9, 9, P.night1)
  c:pset(137, 20, P.gold1); c:pset(138, 21, P.gold1); c:pset(139, 19, P.white)
  -- far ridge
  c:shape({{ 0, 66 }, { 20, 55 }, { 38, 62 }, { 58, 52 }, { 76, 63 }, { 92, 56 }, { 112, 65 }, { 132, 53 }, { 152, 62 }, { 170, 55 }, { 180, 60 }, { 180, 76 }, { 0, 76 } }, P.stone0, nil)
  c:shape({{ 30, 62 }, { 58, 50 }, { 64, 58 }, { 48, 57 } }, P.night2, nil)
  c:shape({{ 126, 60 }, { 148, 50 }, { 150, 57 }, { 138, 58 } }, P.night2, nil)

  -- back wall block masonry
  c:rect(0, 56, W - 1, 194, P.stone1)
  c:rect(0, 56, W - 1, 58, P.stone3)
  c:rect(0, 59, W - 1, 60, P.stone2)
  for row = 0, 9 do
    local y0 = 62 + row * 13
    if y0 > 188 then break end
    for col = 0, 8 do
      local x0 = col * 28 - ((row % 2 == 0) and 14 or 0)
      local x1 = x0 + 27
      local h = hash(row * 31 + col * 17 + 3)
      local base = P.stone1
      if h > 0.72 then base = P.stone2 elseif h < 0.22 then base = P.stone0 end
      c:rect(math.max(0, x0), y0, math.min(W - 1, x1), y0 + 12, base)
      if x1 >= 0 and x0 < W then
        c:vline(x0, y0, y0 + 12, P.stone0)
        c:hline(math.max(0, x0), math.min(W - 1, x1 - 1), y0, P.stone2)
        if h > 0.55 then c:hline(math.max(0, x0 + 2), math.min(W - 1, x0 + 8), y0 + 1, P.stone3) end
        if h > 0.82 and x0 >= 0 and x1 < W then
          -- small crack
          c:line(x0 + 8, y0 + 3, x0 + 11, y0 + 7, P.stone0, 1); c:line(x0 + 11, y0 + 7, x0 + 10, y0 + 11, P.stone0, 1)
        end
      end
    end
  end
  -- damp dark stains near the base of the wall
  c:ellipse(36, 184, 15, 8, P.stone0); c:ellipse(148, 180, 13, 9, P.stone0); c:ellipse(8, 168, 7, 12, P.stone0)

  -- side pillars
  for _, px in ipairs({ 0, 158 }) do
    c:rect(px, 28, px + 21, 196, P.stone2)
    c:rect(px + 2, 30, px + 6, 194, P.stone3)
    c:rect(px + 15, 30, px + 20, 194, P.stone1)
    for yy = 44, 190, 18 do
      c:vline(px + 9, yy, yy + 9, P.stone1); c:vline(px + 12, yy + 4, yy + 13, P.stone1)
      c:hline(px + 1, px + 20, yy + 13, P.stone1)
      c:hline(px + 2, px + 14, yy + 12, P.stone3)
    end
    -- capital and base
    c:rect(px - 3, 28, px + 24, 40, P.stone3)
    c:rect(px - 3, 28, px + 24, 30, P.stone5); c:hline(px - 2, px + 23, 32, P.stone4); c:hline(px, px + 21, 40, P.stone0)
    c:rect(px - 3, 176, px + 24, 196, P.stone3)
    c:rect(px - 3, 176, px + 24, 179, P.stone4); c:hline(px - 2, px + 23, 190, P.stone2); c:hline(px, px + 21, 196, P.stone0)
    -- carved nick
    c:line(px + 8, 62, px + 12, 68, P.stone0, 1); c:line(px + 12, 68, px + 10, 72, P.stone0, 1)
  end

  -- central alcove with the sealed twin rune
  c:ellipse(90, 94, 39, 24, P.stone4)
  c:rect(51, 94, 129, 194, P.stone4)
  c:ellipse(90, 94, 37, 22, P.stone0)
  c:rect(53, 94, 127, 194, P.stone0)
  c:vline(52, 94, 194, P.stone5); c:vline(128, 94, 194, P.stone5)
  c:rect(56, 96, 124, 193, P.stone1)
  -- arch voussoirs
  for i = 0, 10 do
    local a = math.pi + i * math.pi / 10
    local x0, y0 = 90 + math.cos(a) * 31, 94 + math.sin(a) * 17
    local x1, y1 = 90 + math.cos(a) * 38, 94 + math.sin(a) * 22
    c:line(x0, y0, x1, y1, P.stone0, 1)
  end
  c:shape({{ 84, 64 }, { 96, 64 }, { 99, 72 }, { 90, 78 }, { 81, 72 } }, P.stone4, P.ink, 2)
  c:line(86, 67, 86, 70, P.stone6, 1); c:line(94, 67, 94, 70, P.stone5, 1)
  -- alcove inner masonry
  for y = 110, 186, 16 do
    c:hline(58, 122, y, P.stone0)
    for x = 62 + ((y // 16) % 2) * 12, 122, 24 do c:vline(x, y - 15, y - 1, P.stone0) end
  end
  -- twin rune: gold half and purple half around a sealed stone eye
  c:ellipse_ol(90, 134, 28, 28, P.stone2, P.stone4)
  c:ellipse_ol(90, 134, 23, 23, P.stone1, P.stone3)
  for i = 0, 44 do
    local u = i / 44
    local a = u * math.pi * 2
    local gap = ((u * 12) % 1) < 0.3
    if not gap then
      local x = 90 + math.cos(a) * 25
      local y = 134 + math.sin(a) * 25
      c:pset(math.floor(x + 0.5), math.floor(y + 0.5), (math.cos(a) < 0) and P.gold5 or P.mag4)
    end
  end
  -- yin-yang arcs
  for i = 0, 70 do
    local a = -math.pi * 0.5 + (i / 70) * math.pi
    local x = 84 + math.cos(a) * 12
    local y = 134 + math.sin(a) * 12
    c:pset(math.floor(x + 0.5), math.floor(y + 0.5), (i % 3 == 0) and P.gold3 or P.gold5)
    local xb = 96 + math.cos(a + math.pi) * 12
    local yb = 134 + math.sin(a + math.pi) * 12
    c:pset(math.floor(xb + 0.5), math.floor(yb + 0.5), (i % 3 == 0) and P.mag2 or P.mag4)
  end
  for i = 0, 70 do
    local a = math.pi * 0.5 + (i / 70) * math.pi
    local x = 84 + math.cos(a) * 12
    local y = 134 + math.sin(a) * 12
    c:pset(math.floor(x + 0.5), math.floor(y + 0.5), P.gold5)
    local xb = 96 + math.cos(a + math.pi) * 12
    local yb = 134 + math.sin(a + math.pi) * 12
    c:pset(math.floor(xb + 0.5), math.floor(yb + 0.5), P.mag4)
  end
  c:vline(90, 108, 160, P.stone0)
  c:line(90, 108, 90, 160, P.stone4, 1)
  c:ellipse_ol(84, 134, 3, 3, P.gold4, P.stone0); c:ellipse_ol(96, 134, 3, 3, P.mag3, P.stone0)
  c:shape({{ 90, 128 }, { 95, 134 }, { 90, 140 }, { 85, 134 } }, P.stone3, P.stone0, 2)
  -- alcove pillars
  for _, ax in ipairs({ 45, 131 }) do
    c:rect(ax, 94, ax + 5, 194, P.stone3); c:vline(ax, 94, 194, P.stone5); c:vline(ax + 5, 94, 194, P.stone0)
    c:rect(ax - 2, 94, ax + 7, 99, P.stone4); c:hline(ax - 2, ax + 7, 99, P.stone0)
    c:rect(ax - 2, 188, ax + 7, 194, P.stone4)
  end

  -- hanging banners
  -- left: leaf village banner
  c:hline(23, 49, 58, P.stone5); c:rect(22, 57, 24, 59, P.stone6); c:rect(48, 57, 50, 59, P.stone6)
  c:shape({{ 28, 60 }, { 44, 60 }, { 44, 103 }, { 36, 112 }, { 28, 103 } }, P.leaf_sh, P.ink, 2)
  c:shape({{ 30, 62 }, { 42, 62 }, { 42, 102 }, { 36, 109 }, { 30, 102 } }, P.leaf, nil)
  c:vline(30, 62, 102, P.leaf_hi); c:vline(42, 62, 104, P.gold5)
  c:line(36, 102, 36, 110, P.leaf_sh, 2)
  -- spiral leaf mark
  c:ellipse(36, 82, 5, 5, P.leaf_sh); c:ellipse(36, 82, 3, 3, P.leaf_hi)
  c:pset(35, 81, P.leaf_sh); c:pset(36, 81, P.leaf_sh); c:pset(37, 82, P.leaf_sh); c:pset(36, 83, P.leaf_sh); c:pset(35, 83, P.leaf_sh)
  c:line(36, 88, 36, 96, P.leaf_sh, 1); c:line(33, 90, 36, 88, P.leaf_sh, 1); c:line(39, 90, 36, 88, P.leaf_sh, 1)
  -- right: purple eye banner
  c:hline(135, 161, 58, P.stone5); c:rect(134, 57, 136, 59, P.stone6); c:rect(160, 57, 162, 59, P.stone6)
  c:shape({{ 136, 60 }, { 152, 60 }, { 152, 103 }, { 144, 112 }, { 136, 103 } }, P.mag5, P.ink, 2)
  c:shape({{ 138, 62 }, { 150, 62 }, { 150, 102 }, { 144, 109 }, { 138, 102 } }, P.mag4, nil)
  c:vline(138, 62, 102, P.mag2); c:vline(150, 62, 104, P.mag6)
  c:line(144, 102, 144, 110, P.mag6, 2)
  -- eye / triangle mark
  c:shape({{ 144, 76 }, { 151, 86 }, { 144, 94 }, { 137, 86 } }, P.mag6, P.mag2, 1)
  c:ellipse(144, 86, 3, 3, P.mag1); c:rect(143, 85, 145, 87, P.mag5); c:pset(144, 86, P.mag1)
  c:line(144, 94, 144, 99, P.mag2, 1)

  -- torch brackets
  for _, tx in ipairs({ 18, 162 }) do
    c:rect(tx - 6, 110, tx + 6, 114, P.ink); c:rect(tx - 5, 110, tx + 5, 112, P.stone5); c:hline(tx - 4, tx + 4, 113, P.gold5)
    c:rect(tx - 1, 115, tx + 1, 122, P.stone4); c:rect(tx - 3, 115, tx + 3, 116, P.stone5)
    c:pset(tx, 124, P.stone4)
  end

  -- floor
  c:rect(0, 194, W - 1, H - 1, P.floor1)
  c:rect(0, 194, W - 1, 216, P.floor2)
  c:rect(0, 250, W - 1, 288, P.floor1)
  c:rect(0, 289, W - 1, H - 1, P.floor0)
  c:dither(0, 214, W - 1, 219, P.floor2, 1, 0)
  c:dither(0, 250, W - 1, 254, P.floor1, 1, 1)
  c:dither(0, 286, W - 1, 291, P.floor0, 1, 0)
  c:hline(0, W - 1, 194, P.stone0); c:hline(0, W - 1, 195, P.floor4); c:hline(0, W - 1, 196, P.floor3)
  -- perspective joints
  local bottomXs = { -230, -165, -105, -48, 8, 62, 112, 162, 215, 270, 330, 395 }
  for _, xb in ipairs(bottomXs) do
    local xt = 90 + (xb - 90) * (196 - 150) / (320 - 150)
    c:line(xt, 196, xb, 319, P.floor3, 1)
  end
  -- horizontal flagstone joints with staggered breaks
  local joints = { 204, 214, 226, 240, 257, 277, 300 }
  for j, y in ipairs(joints) do
    c:hline(0, W - 1, y, P.floor3)
    for x = 4 + (j % 2) * 14, W - 1, 31 do c:hline(x, math.min(W - 1, x + 5), y, P.floor1) end
    if j % 2 == 0 then for x = 12, W - 1, 46 do c:hline(x, math.min(W - 1, x + 7), y + 1, P.floor4) end end
  end
  -- worn stone patches and cracks
  c:ellipse(38, 232, 16, 4, P.floor3); c:ellipse(143, 238, 12, 3, P.floor3)
  c:ellipse(112, 288, 20, 5, P.floor1); c:ellipse(26, 296, 12, 4, P.floor1)
  c:line(24, 238, 31, 233, P.floor0, 1); c:line(31, 233, 39, 236, P.floor0, 1); c:line(39, 236, 46, 231, P.floor4, 1)
  c:line(131, 272, 137, 266, P.floor0, 1); c:line(137, 266, 143, 269, P.floor0, 1); c:line(143, 269, 146, 264, P.floor4, 1)
  c:line(68, 306, 76, 300, P.floor0, 1); c:line(76, 300, 84, 305, P.floor0, 1)
  -- duelling inlay ring
  c:ring(90, 266, 78, 26, P.floor4, 0.02)
  c:ring(90, 266, 68, 21, P.floor3, 0.07)
  for i = 0, 11 do
    local a = i * math.pi / 6 + 0.13
    local x = 90 + math.cos(a) * 73
    local y = 266 + math.sin(a) * 23.5
    c:rect(math.floor(x) - 1, math.floor(y) - 1, math.floor(x) + 1, math.floor(y) + 1, P.floor5)
    if i % 2 == 0 then c:pset(math.floor(x), math.floor(y), P.gold5) else c:pset(math.floor(x), math.floor(y), P.mag4) end
  end
  c:hline(24, 156, 266, P.floor2); c:line(90, 242, 90, 290, P.floor2, 1)
  -- scattered pebbles
  for i = 1, 16 do
    local x = math.floor(hash(i * 23 + 8) * W)
    local y = 210 + math.floor(hash(i * 41 + 2) * 100)
    c:rect(x, y, x + 1, y + 1, P.floor4); c:pset(x, y + 2, P.floor0)
  end
  -- foreground rubble corners
  c:shape({{ 0, 303 }, { 10, 300 }, { 19, 307 }, { 24, 319 }, { 0, 319 } }, P.stone1, P.ink, 2)
  c:shape({{ 0, 303 }, { 10, 300 }, { 15, 304 }, { 6, 307 } }, P.stone4, nil)
  c:shape({{ 180, 305 }, { 169, 301 }, { 161, 308 }, { 156, 319 }, { 180, 319 } }, P.stone1, P.ink, 2)
  c:shape({{ 180, 305 }, { 171, 302 }, { 166, 305 }, { 174, 308 } }, P.stone4, nil)

  return c
end

-- Return a shifted copy of an opaque background canvas.
function M.shift(base, W, H, ox, oy)
  local c = Canvas.new(W, H)
  c:rect(0, 0, W - 1, H - 1, P.stone0)
  c:blit(base, 0, 0, W, H, ox, oy)
  return c
end

return M
