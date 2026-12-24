-- Title card artwork: two worlds on a split screen (no characters, no HUD).
local Draw = require("draw")
local P = require("palette").P
local Font = require("font")
local Canvas = Draw.Canvas
local M = {}

local function pill(c, x, y, text, col, border)
  local w = Font.width(text, 1) + 8
  c:rect(x, y, x + w + 1, y + 12, P.ink)
  c:rect(x + 1, y + 1, x + w, y + 11, P.night0)
  c:frame(x + 1, y + 1, x + w, y + 11, border)
  Font.draw(c, text, x + 4, y + 3, 1, col)
  return w + 2
end

local function buildLeft()
  local W, H = 90, 320
  local c = Canvas.new(W, H)
  -- sunset gradient
  c:rect(0, 0, W - 1, H - 1, P.sky1)
  c:rect(0, 0, W - 1, 46, P.sky0)
  c:rect(0, 46, W - 1, 98, P.sky1)
  c:rect(0, 98, W - 1, 128, P.sky2)
  c:rect(0, 128, W - 1, 154, P.sky3)
  c:rect(0, 154, W - 1, 178, P.sky4)
  c:rect(0, 178, W - 1, 198, P.sky5)
  c:dither(0, 44, W - 1, 48, P.sky1, 1, 0)
  c:dither(0, 96, W - 1, 100, P.sky2, 1, 1)
  c:dither(0, 126, W - 1, 130, P.sky3, 1, 0)
  c:dither(0, 152, W - 1, 156, P.sky4, 1, 1)
  c:dither(0, 175, W - 1, 180, P.sky5, 1, 0)
  -- dither halo behind the sun
  c:dither(0, 110, W - 1, 156, P.sky3, 2, 1)
  -- sun
  c:ellipse(27, 131, 32, 32, P.sky4)
  c:ellipse(27, 131, 26, 26, P.sky5)
  c:ellipse(27, 131, 19, 19, P.sky6)
  c:hline(4, 50, 133, P.sky5); c:hline(0, 56, 139, P.sky5); c:hline(9, 45, 145, P.sky4)
  -- clouds
  c:ellipse(18, 104, 26, 4, P.sky2); c:ellipse(28, 102, 13, 3, P.sky3); c:hline(4, 38, 101, P.sky3)
  c:ellipse(62, 113, 22, 4, P.sky3); c:ellipse(70, 111, 11, 3, P.sky4)
  c:ellipse(14, 158, 24, 4, P.sky4); c:ellipse(24, 160, 14, 3, P.sky5)
  c:ellipse(66, 180, 30, 5, P.sky4); c:ellipse(58, 178, 16, 4, P.sky5)
  c:ellipse(30, 188, 34, 5, P.sky5)
  -- distant roofs behind the village
  c:shape({{ 0, 196 }, { 10, 184 }, { 18, 184 }, { 20, 196 }}, P.roof1, nil)
  c:shape({{ 40, 196 }, { 50, 178 }, { 58, 178 }, { 62, 196 }}, P.roof1, nil)
  c:rect(10, 194, 60, 208, P.roof0)
  for x = 14, 56, 8 do c:rect(x, 198, x + 1, 200, P.lantern) end
  -- Hokage cliff with four carved faces
  c:shape({{ 44, 204 }, { 44, 176 }, { 49, 162 }, { 54, 128 }, { 61, 118 }, { 68, 122 }, { 75, 112 }, { 82, 117 }, { 90, 114 }, { 90, 208 } }, P.roof1, P.ink, 2)
  c:line(55, 128, 62, 120, P.roof2, 2); c:line(62, 120, 68, 124, P.roof2, 2)
  c:line(68, 124, 75, 114, P.roof3, 2); c:line(75, 114, 82, 119, P.roof3, 2); c:line(82, 119, 90, 116, P.roof3, 2)
  c:shape({{ 52, 154 }, { 57, 137 }, { 62, 136 }, { 62, 158 }}, P.roof0, nil)
  -- four stylised stone faces
  local faces = { { 54, 140 }, { 64, 137 }, { 74, 132 }, { 84, 133 } }
  for i, f in ipairs(faces) do
    local fx, fy = f[1], f[2]
    c:rect(fx - 3, fy - 4, fx + 3, fy - 2, P.roof0); c:rect(fx - 3, fy - 1, fx + 3, fy + 2, P.roof2)
    c:rect(fx - 4, fy + 3, fx + 4, fy + 4, P.roof0); c:rect(fx - 2, fy + 5, fx + 2, fy + 10, P.roof2)
    c:rect(fx - 5, fy + 11, fx + 5, fy + 12, P.roof0); c:rect(fx - 3, fy + 13, fx + 3, fy + 20, P.roof1)
    c:hline(fx - 2, fx + 1, fy + 1, P.roof3); c:line(fx - 3, fy - 2, fx - 1, fy - 3, P.roof0, 1); c:line(fx + 3, fy - 2, fx + 1, fy - 3, P.roof0, 1)
  end
  c:line(50, 170, 53, 181, P.roof0, 1); c:line(53, 181, 50, 190, P.roof0, 1); c:line(80, 166, 84, 175, P.roof0, 1)
  -- water tower
  c:rect(31, 176, 36, 204, P.roof0); c:rect(43, 176, 48, 204, P.roof0)
  c:line(34, 182, 45, 198, P.roof0, 1); c:line(45, 182, 34, 198, P.roof0, 1)
  c:rect(30, 154, 49, 176, P.roof2); c:rect(30, 176, 49, 180, P.roof1)
  c:shape({{ 27, 155 }, { 39, 142 }, { 52, 155 }}, P.roof1, P.ink, 2)
  c:hline(31, 48, 158, P.roof3); c:vline(33, 160, 174, P.roof3); c:vline(45, 160, 174, P.roof0)
  c:hline(30, 49, 168, P.roof0)
  -- power pole and wires
  c:rect(58, 160, 60, 224, P.roof0); c:rect(52, 166, 66, 168, P.roof0); c:rect(54, 172, 64, 173, P.roof0)
  c:line(52, 166, 0, 180, P.roof0, 1); c:line(66, 166, 90, 174, P.roof0, 1)
  c:line(54, 172, 20, 190, P.roof0, 1); c:line(64, 172, 90, 182, P.roof0, 1)
  c:rect(57, 178, 61, 184, P.roof1)
  -- main village houses
  -- left round building with leaf mark
  c:rect(0, 218, 32, 260, P.roof1)
  c:rect(0, 218, 32, 223, P.roof2); c:rect(0, 223, 32, 225, P.roof0)
  for i = 0, 4 do c:rect(2 + i * 7, 230, 5 + i * 7, 235, P.lantern); c:rect(2 + i * 7, 230, 5 + i * 7, 231, P.sky5) end
  c:hline(0, 32, 240, P.roof0)
  c:ellipse_ol(16, 209, 13, 9, P.roof2, P.ink)
  c:ellipse(16, 209, 10, 6, P.leaf)
  c:ellipse(16, 209, 7, 4, P.leaf_hi)
  c:line(16, 204, 16, 214, P.leaf_sh, 2); c:pset(14, 208, P.leaf_sh); c:pset(15, 208, P.leaf_sh); c:pset(18, 210, P.leaf_sh); c:pset(17, 211, P.leaf_sh)
  c:shape({{ 0, 197 }, { 16, 188 }, { 34, 197 }, { 30, 201 }, { 16, 194 }, { 2, 201 }}, P.roof0, nil)
  -- center house
  c:rect(42, 216, 82, 252, P.roof1); c:rect(44, 218, 80, 223, P.roof2)
  c:shape({{ 38, 218 }, { 62, 198 }, { 86, 218 }, { 82, 223 }, { 62, 206 }, { 42, 223 }}, P.roof2, P.ink, 2)
  c:line(48, 212, 62, 202, P.roof3, 2); c:line(62, 202, 77, 213, P.roof3, 1)
  for i = 0, 4 do
    c:rect(46 + i * 7, 226, 50 + i * 7, 233, P.roof0); c:rect(47 + i * 7, 227, 49 + i * 7, 231, P.lantern); c:pset(48 + i * 7, 228, P.white)
  end
  c:rect(60, 238, 66, 252, P.roof0); c:rect(61, 239, 65, 252, P.roof2)
  c:hline(42, 82, 236, P.roof0); c:hline(42, 82, 252, P.roof0)
  -- right lower house / wall
  c:rect(76, 230, 90, 262, P.roof1); c:rect(78, 224, 90, 232, P.roof2); c:rect(80, 238, 85, 244, P.lantern)
  c:hline(76, 89, 246, P.roof0); c:rect(80, 250, 87, 258, P.roof0)
  -- warm rim glow from the sun on left roofs
  c:line(1, 218, 32, 218, P.sky4, 1); c:line(0, 230, 14, 230, P.sky5, 1); c:line(42, 216, 58, 204, P.sky4, 1)
  -- foreground roof ledge
  c:shape({{ 0, 268 }, { 90, 262 }, { 90, 320 }, { 0, 320 } }, P.roof0, nil)
  c:line(0, 268, 89, 262, P.roof2, 2); c:line(0, 269, 89, 263, P.roof1, 1)
  for row = 0, 4 do
    local yy = 278 + row * 10
    for x = -6 + (row % 2) * 8, 90, 16 do
      c:ellipse(x + 8, yy, 8, 4, P.roof0); c:line(x + 1, yy - 3, x + 15, yy - 3, P.roof1, 1)
    end
  end
  c:rect(0, 286, 89, 319, P.roof0); c:hline(0, 89, 286, P.roof1)
  -- drifting leaves
  local leaves = { { 12, 178 }, { 64, 148 }, { 74, 196 }, { 22, 218 }, { 8, 246 }, { 55, 172 }, { 83, 236 }, { 40, 202 } }
  for i, l in ipairs(leaves) do
    local x, y = l[1], l[2]
    local col = (i % 2 == 0) and P.leaf_hi or P.leaf
    c:pset(x, y, col); c:pset(x + 1, y, col); c:pset(x + 1, y - 1, col); c:pset(x + 2, y - 1, P.leaf_sh); c:pset(x - 1, y + 1, P.leaf_sh)
  end
  -- label pill
  pill(c, 4, 84, "NINJA VILLAGE", P.gold1, P.gold4)
  return c
end

local function buildRight()
  local W, H = 90, 320
  local c = Canvas.new(W, H)
  -- dim card-shop interior
  c:rect(0, 0, W - 1, H - 1, P.room1)
  c:rect(0, 0, W - 1, 54, P.room0)
  c:rect(0, 54, W - 1, 104, P.room1)
  c:rect(0, 104, W - 1, 164, P.room2)
  c:rect(0, 164, W - 1, 204, P.room3)
  c:dither(0, 52, W - 1, 56, P.room1, 1, 1); c:dither(0, 102, W - 1, 106, P.room2, 1, 0)
  c:dither(0, 162, W - 1, 166, P.room3, 1, 1); c:dither(0, 202, W - 1, H - 1, P.room2, 2, 1)
  -- wall panels
  for x = 16, 86, 18 do c:vline(x, 100, 224, P.room1); c:vline(x + 1, 100, 224, P.room3) end
  c:rect(0, 96, W - 1, 98, P.room3); c:rect(0, 98, W - 1, 99, P.room1)
  -- arched window with crescent
  c:rect(6, 112, 24, 162, P.ink); c:rect(7, 113, 23, 161, P.room0)
  c:ellipse(15, 113, 8, 7, P.room0); c:ellipse(15, 113, 10, 8, P.room3); c:ellipse(15, 113, 8, 7, P.room0)
  c:ellipse(13, 112, 5, 5, P.mag1); c:ellipse(15, 110, 5, 5, P.room0)
  c:pset(9, 122, P.mag1); c:pset(20, 132, P.mag2); c:pset(12, 144, P.mist); c:pset(18, 118, P.mag1)
  c:vline(15, 120, 160, P.room2); c:hline(7, 23, 140, P.room2); c:vline(6, 113, 162, P.room3); c:vline(24, 113, 162, P.room3)
  c:rect(4, 162, 26, 164, P.room3)
  -- neon violet light spill from window
  c:dither(26, 118, 44, 150, P.room3, 3, 2)
  -- hanging lamp
  c:vline(42, 96, 110, P.room1); c:shape({{ 36, 118 }, { 42, 108 }, { 48, 118 }}, P.mag4, P.ink, 2)
  c:ellipse(42, 119, 4, 4, P.mag2); c:ellipse(42, 118, 2, 2, P.mag0)
  c:line(39, 123, 34, 140, P.mag5, 1); c:line(45, 123, 50, 138, P.mag5, 1)
  -- shelves
  c:rect(52, 102, 89, 234, P.room0)
  c:rect(53, 103, 89, 233, P.room1)
  for _, sy in ipairs({ 124, 146, 168, 190, 212, 232 }) do
    c:rect(52, sy, 89, sy + 2, P.wood1); c:hline(52, 89, sy, P.wood2); c:hline(52, 89, sy + 3, P.room0)
  end
  -- shelf contents: card boxes, books, little deck stacks
  local rows = { 103, 125, 147, 169, 191, 213 }
  for r, y in ipairs(rows) do
    local x = 55
    local k = 0
    while x < 86 do
      local kind = (r * 7 + k * 3) % 5
      local h = 8 + ((r + k) % 3) * 3
      local cols = { P.mag4, P.mag5, P.mag3, P.card_back, P.room3, P.leaf_sh, P.wood2, P.dm_purple_sh }
      local col = cols[(r * 3 + k * 5) % #cols + 1]
      if kind == 0 then
        c:rect(x, y + 21 - h, x + 2, y + 21, col); c:vline(x, y + 21 - h, y + 21, P.mag2)
        x = x + 4
      elseif kind == 1 then
        c:rect(x - 1, y + 19, x + 3, y + 21, P.card_edge); c:rect(x, y + 17, x + 2, y + 20, P.card_back); c:pset(x + 1, y + 18, P.card_edge)
        x = x + 6
      elseif kind == 2 then
        c:rect(x, y + 11, x + 5, y + 21, P.card_back); c:frame(x, y + 11, x + 5, y + 21, P.card_edge)
        c:pset(x + 2, y + 15, P.mag2); c:pset(x + 3, y + 16, P.mag2); c:pset(x + 2, y + 17, P.mag2)
        x = x + 8
      elseif kind == 3 then
        c:rect(x, y + 21 - h, x + 2, y + 21, col); c:rect(x + 3, y + 17, x + 5, y + 21, P.card_back); c:pset(x + 4, y + 18, P.card_edge)
        x = x + 8
      else
        c:rect(x, y + 16, x + 6, y + 21, P.room0); c:frame(x, y + 16, x + 6, y + 21, P.room3); c:pset(x + 2, y + 18, P.mag1); c:pset(x + 4, y + 19, P.mag2)
        x = x + 9
      end
      k = k + 1
    end
  end
  -- big card back poster on the wall
  c:rect(60, 72, 84, 108, P.ink)
  c:rect(61, 73, 83, 107, P.card_edge); c:rect(62, 74, 82, 106, P.card_back)
  c:frame(64, 76, 80, 104, P.card_back_hi)
  c:shape({{ 72, 78 }, { 79, 90 }, { 72, 102 }, { 65, 90 }}, P.card_back, P.card_edge, 1)
  c:ellipse(72, 90, 3, 3, P.card_edge); c:pset(72, 90, P.card_back_hi)
  c:line(62, 74, 82, 74, P.gold1, 1); c:pset(63, 75, P.mag1)
  -- purple poster glow
  c:dither(56, 70, 59, 110, P.room3, 2, 1); c:dither(85, 70, 89, 110, P.room3, 2, 0)

  -- duel disk on a small stand
  c:rect(8, 236, 28, 260, P.room0); c:rect(10, 238, 26, 258, P.room3); c:rect(10, 238, 26, 239, P.mag3)
  c:ellipse_ol(18, 234, 16, 5, P.stone3, P.ink)
  c:ellipse(18, 234, 13, 3, P.mag4); c:ring(18, 234, 12, 3, P.card_edge, 0.12)
  for i = 0, 4 do c:rect(8 + i * 5, 233, 10 + i * 5, 234, P.stone6) end
  c:shape({{ 25, 234 }, { 31, 218 }, { 36, 204 }, { 41, 204 }, { 37, 222 }, { 31, 236 } }, P.stone4, P.ink, 2)
  c:line(28, 230, 34, 212, P.stone6, 1)
  c:rect(37, 200, 43, 214, P.card_back); c:frame(37, 200, 43, 214, P.card_edge); c:rect(39, 203, 41, 209, P.mag2)
  c:rect(30, 210, 35, 222, P.card_back); c:frame(30, 210, 35, 222, P.card_edge); c:pset(32, 215, P.mag2); c:pset(33, 216, P.mag2)
  c:rect(23, 224, 28, 234, P.card_back); c:frame(23, 224, 28, 234, P.card_edge); c:pset(25, 229, P.card_edge)
  c:ellipse(20, 232, 4, 4, P.mag2); c:ellipse(19, 231, 2, 2, P.mag0)

  -- card table (foreground)
  c:shape({{ 6, 242 }, { 90, 234 }, { 90, 286 }, { 6, 286 } }, P.felt0, P.ink, 2)
  c:shape({{ 10, 244 }, { 89, 237 }, { 89, 282 }, { 10, 282 } }, P.felt1, nil)
  c:line(11, 245, 88, 238, P.felt2, 1)
  c:dither(12, 246, 88, 280, P.felt0, 4, 1)
  c:rect(6, 282, 90, 288, P.wood1); c:hline(6, 89, 282, P.wood2); c:hline(6, 89, 287, P.wood0)
  c:rect(6, 288, 90, 319, P.wood0)
  for x = 12, 86, 14 do c:vline(x, 289, 319, P.wood1) end
  c:hline(6, 89, 292, P.wood1)
  -- play mat ring
  c:ring(52, 260, 27, 9, P.felt2, 0.06)
  c:ring(52, 260, 20, 6, P.felt2, 0.16)
  -- fanned hand of cards on the felt
  local fan = { { 18, 262, -0.5 }, { 24, 260, -0.25 }, { 30, 259, 0 }, { 36, 259, 0.25 }, { 42, 260, 0.5 } }
  for _, fc in ipairs(fan) do
    local x, y, ang = fc[1], fc[2], fc[3]
    -- draw a small tilted card as a 3-step parallelogram
    for r = 0, 11 do
      local offx = math.floor((r - 6) * ang)
      c:hline(x + offx, x + offx + 5, y - 6 + r, P.ink)
    end
    for r = 1, 10 do
      local offx = math.floor((r - 6) * ang)
      c:hline(x + offx + 1, x + offx + 4, y - 6 + r, P.card_back)
      if r == 1 or r == 10 then c:hline(x + offx + 1, x + offx + 4, y - 6 + r, P.card_edge) end
    end
  end
  -- draw pile
  c:rect(58, 254, 68, 262, P.ink); c:rect(59, 253, 68, 260, P.card_back); c:frame(59, 253, 68, 260, P.card_edge)
  c:rect(60, 250, 69, 257, P.card_back); c:frame(60, 250, 69, 257, P.card_edge); c:pset(64, 253, P.mag2); c:pset(65, 254, P.mag2)
  -- loose card face-up
  c:rect(31, 266, 39, 276, P.ink); c:rect(32, 267, 38, 275, P.cream); c:frame(32, 267, 38, 275, P.mag2)
  c:rect(34, 269, 36, 272, P.mag4); c:pset(35, 271, P.dm_green); c:pset(34, 273, P.mag3)
  -- floating card glints in the air
  c:rect(70, 166, 75, 176, P.ink); c:rect(71, 167, 74, 175, P.card_back); c:frame(71, 167, 74, 175, P.card_edge); c:pset(72, 170, P.mag1)
  c:rect(80, 150, 85, 160, P.ink); c:rect(81, 151, 84, 159, P.card_back); c:frame(81, 151, 84, 159, P.card_edge); c:pset(82, 154, P.mag1)
  c:pset(66, 146, P.mag2); c:pset(67, 145, P.mag1); c:pset(66, 148, P.mag2)
  c:pset(52, 142, P.cyan); c:pset(78, 190, P.mag1); c:pset(84, 206, P.mag2)
  -- ornate chair silhouette behind table
  c:rect(38, 222, 58, 244, P.wood0); c:rect(40, 218, 56, 224, P.wood1); c:pset(48, 228, P.card_edge); c:pset(47, 229, P.card_edge); c:pset(49, 229, P.card_edge)
  -- label pill
  pill(c, 18, 84, "CARD SHOP", P.mag1, P.mag3)
  return c
end

function M.buildSplit(W, H)
  local left = buildLeft()
  local right = buildRight()
  local c = Canvas.new(W, H)
  c:blit(left, 0, 0, 90, H, 0, 0)
  c:blit(right, 0, 0, 90, H, 90, 0)
  -- dark seam bed
  for y = 0, H - 1 do
    local x = 90 + math.floor(math.sin(y * 0.19) * 2.5 + math.sin(y * 0.07) * 2)
    c:rect(x - 1, y, x + 1, y, P.ink)
  end
  -- tiny bridge artefacts at the seam
  c:rect(88, 0, 91, 7, P.night0); c:rect(88, 300, 91, 319, P.roof0)
  return c
end

return M
