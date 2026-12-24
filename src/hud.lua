-- HUD, title lockup, speech bubbles, cut-in banners and end plate.
local P = require("palette").P
local Font = require("font")
local Fx = require("fx")
local M = {}

local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local function ease_out(t) t = clamp(t, 0, 1); return 1 - (1 - t) ^ 3 end

-- Opening fade: a black curtain that breaks into a checker.
function M.fadeIn(c, W, H, f)
  if f == 0 then c:rect(0, 0, W - 1, H - 1, P.void)
  elseif f == 1 then
    c:rect(0, 0, W - 1, H - 1, P.void)
    for y = 0, H - 1, 4 do for x = (y // 4 % 2) * 2, W - 1, 4 do c:pset(x, y, 0) end end
  elseif f == 2 then
    c:dither(0, 0, W - 1, H - 1, P.void, 1, 0)
    c:dither(0, 0, W - 1, H - 1, P.void, 3, 1)
  elseif f == 3 then
    c:dither(0, 0, W - 1, H - 1, P.void, 3, 0)
  elseif f == 4 then
    c:dither(0, 0, W - 1, H - 1, P.void, 7, 2)
  end
end

-- Full title lockup (frames 0..154). f drives the slam-in.
function M.titleHud(c, W, H, f)
  local t = clamp(f, 0, 200)
  -- top panel
  local py0, py1 = 8, 84
  c:rect(4, py0 + 3, W - 1, py1 + 3, P.ui_shadow)
  c:rect(3, py0, W - 4, py1, P.ink)
  c:rect(5, py0 + 2, W - 6, py1 - 2, P.night0)
  c:rect(5, py0 + 2, 9, py1 - 2, P.gold4)
  c:rect(W - 10, py0 + 2, W - 6, py1 - 2, P.mag3)
  c:dither(11, py0 + 3, 86, py0 + 8, P.night1, 1, 0); c:dither(94, py0 + 3, W - 11, py0 + 8, P.night1, 1, 1)
  c:dither(11, py1 - 8, 86, py1 - 3, P.night1, 1, 1); c:dither(94, py1 - 8, W - 11, py1 - 3, P.night1, 1, 0)
  c:rect(89, py0 + 2, 90, py1 - 2, P.ink); c:vline(89, py0 + 6, py1 - 6, P.gold4); c:vline(90, py0 + 6, py1 - 6, P.mag3)
  -- corner rivets
  for _, q in ipairs({ { 12, 12 }, { 168, 12 }, { 12, 80 }, { 168, 80 } }) do c:rect(q[1], q[2], q[1] + 1, q[2] + 1, P.stone5) end
  if f >= 3 then
    local dropN = math.floor((1 - ease_out((f - 3) / 7)) * -24)
    local dropY = math.floor((1 - ease_out((f - 6) / 7)) * -24)
    -- soft drop shadow, then names
    if f >= 5 then
      Font.draw(c, "NARUTO", 12, 18 + dropN + 2, 2, P.gold6, { gap = 0 })
      Font.draw(c, "NARUTO", 12, 18 + dropN, 2, P.gold1, { gap = 0, outline = P.ink })
      -- gold sheen on the lower row of letters
      c:hline(13, 70, 31 + dropN, P.gold3)
    end
    if f >= 7 then
      Font.draw(c, "YUGI MUTO", 83, 18 + dropY + 2, 2, P.mag5, { gap = 0 })
      Font.draw(c, "YUGI MUTO", 83, 18 + dropY, 2, P.mag1, { gap = 0, outline = P.ink })
      c:hline(84, 167, 31 + dropY, P.mag3)
    end
    if f >= 8 then
      Font.draw(c, "NINJA", 13, 36, 1, P.gold2, { outline = P.ink })
      Font.draw(c, "DUELIST", 167, 36, 1, P.mag1, { outline = P.ink, align = "right" })
    end
  end
  -- VS badge
  if f >= 9 then
    local pulse = (f >= 9 and f <= 13) and (1 + (13 - f) * 0.45) or 1
    local bx, by = 90, 51
    local rw, rh = math.floor(15 * pulse), math.floor(11 * pulse)
    c:poly({{ bx, by - rh - 2 }, { bx + rw + 2, by }, { bx, by + rh + 2 }, { bx - rw - 2, by }}, P.ink)
    c:poly({{ bx, by - rh }, { bx + rw, by }, { bx, by + rh }, { bx - rw, by }}, P.gold4)
    c:poly({{ bx, by - rh }, { bx + rw, by }, { bx, by + rh }}, P.mag4)
    c:poly({{ bx, by - rh + 4 }, { bx + rw - 4, by }, { bx, by + rh - 4 }, { bx - rw + 4, by }}, P.ink)
    Font.draw(c, "VS", bx, by - 7, 2, P.white, { gap = 0, align = "center", outline = P.ink })
    c:hline(bx - 7, bx + 6, by - 7, P.gold1); c:pset(bx, by + 7, P.mag1)
  end
  if f >= 16 then
    Font.draw(c, "TWO WORLDS. ONE ARENA.", 90, 70, 1, P.cream, { align = "center", outline = P.ink })
  end
  -- bottom chapter plate
  c:rect(0, 283, W - 1, H - 1, P.ink)
  c:rect(0, 285, W - 1, H - 1, P.night0)
  c:rect(0, 285, 89, 286, P.gold4); c:rect(90, 285, W - 1, 286, P.mag3)
  c:dither(0, 287, W - 1, 291, P.night1, 1, 0)
  -- gradient tint: gold first term, lavender last digit
  Font.draw(c, "CHAPTER 1 / 3", 19, 292, 2, P.cream, { outline = P.ink })
  Font.draw(c, "CHAPTER 1", 19, 292, 2, P.gold1, { outline = P.ink })
  Font.draw(c, "3", 147, 292, 2, P.mag1, { outline = P.ink })
  Font.draw(c, "THE TWO WORLDS", 90, 311, 1, P.stone7, { align = "center" })
  c:rect(12, 297, 13, 310, P.gold4); c:rect(166, 297, 167, 310, P.mag3)
end

-- Arena VS stamp.
function M.vsStamp(c, cx, cy, age)
  if age < 0 or age > 26 then return end
  local pop = (age < 4) and (1.5 - age * 0.12) or 1
  local rw, rh = math.floor(23 * pop), math.floor(15 * pop)
  c:poly({{ cx, cy - rh - 3 }, { cx + rw + 3, cy }, { cx, cy + rh + 3 }, { cx - rw - 3, cy }}, P.ink)
  c:poly({{ cx, cy - rh }, { cx + rw, cy }, { cx, cy + rh }, { cx - rw, cy }}, P.gold4)
  c:poly({{ cx, cy - rh }, { cx + rw, cy }, { cx, cy + rh }}, P.mag4)
  c:poly({{ cx, cy - rh + 5 }, { cx + rw - 5, cy }, { cx, cy + rh - 5 }, { cx - rw + 5, cy }}, P.ink)
  Font.draw(c, "VS", cx, cy - 7, 2, P.white, { gap = 0, align = "center", outline = P.ink })
  -- slashes
  if age < 8 then
    for i = 0, 3 do
      c:line(cx - 34 - i * 5, cy - 12 + i * 6, cx - 24 - i * 5, cy - 14 + i * 6, (i % 2 == 0) and P.gold2 or P.mag2, 2)
      c:line(cx + 34 + i * 5, cy + 12 - i * 6, cx + 24 + i * 5, cy + 14 - i * 6, (i % 2 == 0) and P.mag2 or P.gold2, 2)
    end
  end
  Font.draw(c, "ROUND 1", cx, cy + 22, 1, P.cream, { align = "center", outline = P.ink })
end

-- Speech bubble. lines are upper-case strings, drawn at scale 2.
function M.bubble(c, cx, top, lines, tag, accent, accent_dark, tail_x, tail_y, age)
  age = age or 10
  local gap = 1
  local maxw = 0
  for _, l in ipairs(lines) do local w = Font.width(l, 2, gap); if w > maxw then maxw = w end end
  local w = maxw + 20
  local hasTag = tag and tag ~= ""
  local tagH = hasTag and 12 or 0
  local h = tagH + #lines * 14 + (#lines - 1) * 5 + 14
  local bounce = (age < 2) and -2 or 0
  top = top + bounce
  local x0, x1 = math.floor(cx - w / 2 + 0.5), math.floor(cx + w / 2 + 0.5)
  local y0, y1 = top, top + h
  -- tail (drawn first so the bubble body sits on top)
  c:poly({{ tail_x - 8, y1 - 2 }, { tail_x + 8, y1 - 2 }, { tail_x, tail_y }}, P.ink)
  c:poly({{ tail_x - 5, y1 }, { tail_x + 5, y1 }, { tail_x, tail_y - 4 }}, P.white)
  -- shadow, outline, fill
  c:rect(x0 + 3, y0 + 3, x1 + 3, y1 + 3, P.ui_shadow)
  c:rect(x0 - 2, y0 - 2, x1 + 2, y1 + 2, P.ink)
  c:rect(x0, y0, x1, y1, P.white)
  c:rect(x0 + 2, y0 + 2, x1 - 2, y0 + 4, accent)
  c:hline(x0 + 2, x1 - 2, y0 + 5, accent_dark)
  -- little folded corner
  c:poly({{ x1 - 9, y0 }, { x1, y0 }, { x1, y0 + 9 }}, accent_dark)
  c:poly({{ x1 - 6, y0 + 1 }, { x1 - 1, y0 + 1 }, { x1 - 1, y0 + 6 }}, accent)
  if hasTag then
    Font.draw(c, tag, x0 + 7, y0 + 5, 1, P.ink)
    c:hline(x0 + 6 + Font.width(tag, 1) + 4, x1 - 8, y0 + 8, accent_dark)
  end
  local ty = y0 + (hasTag and 13 or 9)
  for _, l in ipairs(lines) do
    Font.draw(c, l, cx, ty, 2, P.ink, { gap = gap, align = "center" })
    ty = ty + 19
  end
end

-- Cut-in ribbon banner. xoff slides the whole ribbon; style = "gold" or "purple".
function M.banner(c, W, y, lines, style, xoff)
  xoff = xoff or 0
  local gold = style == "gold"
  local edge = gold and P.gold4 or P.mag3
  local edge2 = gold and P.gold2 or P.mag2
  local fill = gold and P.night0 or P.mag6
  local text = gold and P.gold1 or P.mag1
  local shadow = gold and P.gold5 or P.mag4
  local n = #lines
  local h = n == 1 and 38 or 50
  local xa, xb = 4 + xoff, W - 5 + xoff
  local function ribbon(pts, col) c:poly(pts, col) end
  local skew = 7
  -- shadow
  ribbon({{ xa + 4 + skew, y + 4 }, { xb + skew, y + 4 }, { xb - skew, y + h + 4 }, { xa - skew + 4, y + h + 4 }}, P.ui_shadow)
  -- body and slanted ends
  ribbon({{ xa + skew, y }, { xb + skew, y }, { xb - skew, y + h }, { xa - skew, y + h }}, P.ink)
  ribbon({{ xa + skew + 2, y + 2 }, { xb + skew - 2, y + 2 }, { xb - skew - 2, y + h - 2 }, { xa - skew + 2, y + h - 2 }}, edge)
  ribbon({{ xa + skew + 4, y + 4 }, { xb + skew - 4, y + 4 }, { xb - skew - 4, y + h - 4 }, { xa - skew + 4, y + h - 4 }}, fill)
  -- border strips and speed stripes
  c:line(xa + skew + 5, y + 5, xb + skew - 6, y + 5, edge2, 2)
  c:line(xa - skew + 5, y + h - 5, xb - skew - 6, y + h - 5, edge, 2)
  for i = 0, 3 do
    local sx = xa + 14 + i * 5
    c:line(sx + 6, y + 9, sx - 2, y + 13, (i % 2 == 0) and edge2 or edge, 1)
    local sx2 = xb - 14 - i * 5
    c:line(sx2 - 6, y + h - 13, sx2 + 2, y + h - 9, (i % 2 == 0) and edge2 or edge, 1)
  end
  -- dither glints on the fill
  c:dither(xa + 10, y + 8, xb - 10, y + 10, gold and P.night1 or P.mag5, 2, 1)
  c:dither(xa + 10, y + h - 10, xb - 10, y + h - 8, gold and P.night1 or P.mag5, 2, 0)
  local ty = y + math.floor((h - (n * 14 + (n - 1) * 5)) / 2) - 1
  for _, l in ipairs(lines) do
    -- long names tighten to gap 0 so the ribbon keeps a clear margin
    local gap = (Font.width(l, 2, 1) > 144) and 0 or 1
    -- shadow copy, ink outline, face
    Font.draw(c, l, 90 + 2 + xoff, ty + 2, 2, shadow, { align = "center", gap = gap, outline = P.ink })
    Font.draw(c, l, 90 + xoff, ty, 2, text, { align = "center", gap = gap, outline = P.ink })
    ty = ty + 19
  end
end

-- "×200 CLONES" stamp.
function M.cloneBadge(c, f)
  local age = f - 446
  if age < 0 then return end
  local drop = (age < 7) and math.floor((1 - ease_out(age / 7)) * -30) or 0
  if age < 10 and age % 2 == 0 then drop = drop - 1 end
  local x0, x1 = 122, 176
  local y0, y1 = 60 + drop, 94 + drop
  c:rect(x0 - 2, y0 - 2, x1 + 2, y1 + 2, P.ink)
  c:rect(x0, y0, x1, y1, P.night0)
  c:frame(x0, y0, x1, y1, P.gold4)
  c:hline(x0 + 2, x1 - 2, y0 + 2, P.gold2)
  c:poly({{ x0 - 2, y0 + 10 }, { x0 + 8, y0 - 2 }, { x0 + 14, y0 - 2 }, { x0 + 2, y0 + 12 }}, P.gold3)
  c:poly({{ x1 + 2, y1 - 10 }, { x1 - 8, y1 + 2 }, { x1 - 14, y1 + 2 }, { x1 - 2, y1 - 12 }}, P.mag3)
  Font.draw(c, "×200", 149, y0 + 6, 2, P.gold1, { gap = 0, align = "center", outline = P.ink })
  Font.draw(c, "CLONES", 149, y0 + 23, 1, P.cream, { align = "center" })
  c:hline(x0 + 6, x1 - 6, y0 + 20, P.gold6)
end

-- Final "TO BE CONTINUED" plate. Slides up from the bottom.
function M.endPlate(c, W, H, age)
  if age < 0 then return end
  local off = math.floor((1 - ease_out(age / 9)) * 40)
  local y0 = 284 + off
  c:rect(0, y0 - 2, W - 1, H - 1, P.ink)
  c:rect(0, y0, W - 1, H - 1, P.night0)
  c:rect(0, y0, 89, y0 + 1, P.gold4); c:rect(90, y0, W - 1, y0 + 1, P.mag3)
  c:dither(0, y0 + 2, W - 1, y0 + 6, P.night1, 1, 0)
  -- gold / lavender name split
  Font.draw(c, "TO BE", 14, y0 + 8, 2, P.gold1, { gap = 0, outline = P.ink })
  Font.draw(c, "CONTINUED", 66, y0 + 8, 2, P.mag1, { gap = 0, outline = P.ink })
  -- sheen on the lower pixel row of the letters
  c:hline(15, 54, y0 + 21, P.gold4); c:hline(67, 154, y0 + 21, P.mag3)
  Font.draw(c, "CHAPTER 1 OF 3", 90, y0 + 25, 1, P.cream, { align = "center" })
  c:rect(8, y0 + 12, 9, y0 + 28, P.gold4); c:rect(W - 10, y0 + 12, W - 9, y0 + 28, P.mag3)
  if age < 16 then
    local sx = 20 + ((age * 14) % 150)
    c:poly({{ sx, y0 + 8 }, { sx + 5, y0 + 8 }, { sx - 3, y0 + 26 }, { sx - 8, y0 + 26 }}, P.white)
  end
end

return M
