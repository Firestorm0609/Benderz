-- Canvas and pixel primitives. All coordinates are integer pixels, origin top-left.
-- Pixels are stored as 0xRRGGBBAA. A pixel with alpha 0 is transparent.
local P = require("palette")
local rgb = P.rgb

local Canvas = {}
Canvas.__index = Canvas

function Canvas.new(w, h)
  return setmetatable({ w = w, h = h, pix = {}, minx = w + 1, miny = h + 1, maxx = 0, maxy = 0, ox = 0, oy = 0, clipy0 = nil, clipy1 = nil }, Canvas)
end

function Canvas:setOffset(ox, oy) self.ox = ox or 0; self.oy = oy or 0 end
function Canvas:setClip(y0, y1) self.clipy0 = y0; self.clipy1 = y1 end
function Canvas:clearClip() self.clipy0 = nil; self.clipy1 = nil end

function Canvas:pset(x, y, c)
  x = math.floor(x + self.ox + 0.5); y = math.floor(y + self.oy + 0.5)
  if x < 0 or y < 0 or x >= self.w or y >= self.h then return end
  if self.clipy0 and y < self.clipy0 then return end
  if self.clipy1 and y > self.clipy1 then return end
  self.pix[y * self.w + x + 1] = c
  if x < self.minx then self.minx = x end
  if x > self.maxx then self.maxx = x end
  if y < self.miny then self.miny = y end
  if y > self.maxy then self.maxy = y end
end

function Canvas:get(x, y)
  if x < 0 or y < 0 or x >= self.w or y >= self.h then return 0 end
  return self.pix[y * self.w + x + 1] or 0
end

function Canvas:hline(x0, x1, y, c)
  if x1 < x0 then x0, x1 = x1, x0 end
  for x = x0, x1 do self:pset(x, y, c) end
end

function Canvas:vline(x, y0, y1, c)
  if y1 < y0 then y0, y1 = y1, y0 end
  for y = y0, y1 do self:pset(x, y, c) end
end

function Canvas:rect(x0, y0, x1, y1, c)
  if x1 < x0 then x0, x1 = x1, x0 end
  if y1 < y0 then y0, y1 = y1, y0 end
  for y = y0, y1 do
    for x = x0, x1 do self:pset(x, y, c) end
  end
end

function Canvas:frame(x0, y0, x1, y1, c)
  self:hline(x0, x1, y0, c); self:hline(x0, x1, y1, c)
  self:vline(x0, y0, y1, c); self:vline(x1, y0, y1, c)
end

function Canvas:line(x0, y0, x1, y1, c, thick)
  x0 = math.floor(x0 + 0.5); y0 = math.floor(y0 + 0.5)
  x1 = math.floor(x1 + 0.5); y1 = math.floor(y1 + 0.5)
  thick = thick or 1
  local dx, dy = math.abs(x1 - x0), math.abs(y1 - y0)
  local sx = x0 < x1 and 1 or -1
  local sy = y0 < y1 and 1 or -1
  local err = dx - dy
  while true do
    if thick <= 1 then
      self:pset(x0, y0, c)
    else
      local r = thick // 2
      for oy = -r, r do for ox = -r, r do
        if math.abs(ox) + math.abs(oy) <= r + (thick % 2 == 0 and 0 or 1) then self:pset(x0 + ox, y0 + oy, c) end
      end end
    end
    if x0 == x1 and y0 == y1 then break end
    local e2 = 2 * err
    if e2 > -dy then err = err - dy; x0 = x0 + sx end
    if e2 < dx then err = err + dx; y0 = y0 + sy end
  end
end

function Canvas:polyline(pts, c, thick)
  local n = #pts
  for i = 1, n do
    local a = pts[i]; local b = pts[i % n + 1]
    self:line(a[1], a[2], b[1], b[2], c, thick)
  end
end

function Canvas:ellipse(cx, cy, rx, ry, c)
  if rx <= 0 or ry <= 0 then return end
  ry = ry
  for dy = -math.floor(ry), math.floor(ry) do
    local t = dy / ry
    local hw = math.floor(rx * math.sqrt(math.max(0, 1 - t * t)) + 0.35)
    if hw > 0 or rx < 1 then self:hline(math.floor(cx - hw + 0.5), math.floor(cx + hw + 0.5), math.floor(cy + dy + 0.5), c) end
  end
end

function Canvas:ring(cx, cy, rx, ry, c, phase)
  -- dashed elliptical ring; phase 0..1 moves the gaps
  local steps = math.max(24, math.floor((rx + ry) * 1.3))
  phase = phase or 0
  for i = 0, steps - 1 do
    local u = i / steps
    local a = u * math.pi * 2
    local gap = ((u * 8 + phase) % 1) < 0.16
    if not gap then
      local x = cx + math.cos(a) * rx
      local y = cy + math.sin(a) * ry
      self:pset(math.floor(x + 0.5), math.floor(y + 0.5), c)
      if rx > 20 or ry > 12 then self:pset(math.floor(x + 0.5), math.floor(y + 0.5) + 1, c) end
    end
  end
end

function Canvas:poly(pts, c)
  local miny, maxy = 1e9, -1e9
  for i = 1, #pts do
    local y = pts[i][2]
    if y < miny then miny = y end
    if y > maxy then maxy = y end
  end
  miny = math.floor(miny + 0.5); maxy = math.floor(maxy + 0.5)
  local xs = {}
  for y = miny, maxy do
    local n = 0
    local yy = y + 0.5
    for i = 1, #pts do
      local a = pts[i]; local b = pts[i % #pts + 1]
      local y1, y2 = a[2], b[2]
      if (y1 <= yy and y2 > yy) or (y2 <= yy and y1 > yy) then
        local x = a[1] + (yy - y1) * (b[1] - a[1]) / (y2 - y1)
        n = n + 1; xs[n] = x
      end
    end
    if n >= 2 then
      table.sort(xs, function(p, q) return p < q end)
      for j = 1, n - 1, 2 do
        local x0 = math.floor(xs[j] + 0.5); local x1 = math.floor(xs[j + 1] + 0.5)
        if x0 <= x1 then self:hline(x0, x1, y, c) else self:hline(x1, x0, y, c) end
      end
    end
  end
end

function Canvas:shape(pts, fill, outline, thick)
  if outline then
    self:poly(pts, outline)
    thick = thick or 2
    for i = 1, #pts do
      local a = pts[i]; local b = pts[i % #pts + 1]
      self:line(a[1], a[2], b[1], b[2], outline, thick)
    end
  end
  self:poly(pts, fill)
end

function Canvas:ellipse_ol(cx, cy, rx, ry, fill, outline)
  if outline then self:ellipse(cx, cy, rx + 1, ry + 1, outline) end
  self:ellipse(cx, cy, rx, ry, fill)
end

function Canvas:dither(x0, y0, x1, y1, c, parity, phase)
  parity = parity or 0; phase = phase or 0
  for y = y0, y1 do
    for x = x0, x1 do
      if ((x + y + phase) % (parity + 1)) == 0 then self:pset(x, y, c) end
    end
  end
end

function Canvas:stamp(rows, x, y, map, flip, width)
  width = width or #rows[1]
  for r = 1, #rows do
    local row = rows[r]
    for i = 1, #row do
      local ch = row:sub(i, i)
      local c = map[ch]
      if c then
        if flip then self:pset(x - i + 1, y + r - 1, c) else self:pset(x + i - 1, y + r - 1, c) end
      end
    end
  end
end

-- Copy an opaque rectangle from another canvas (used by title and background shake).
function Canvas:blit(src, sx, sy, w, h, dx, dy)
  for y = 0, h - 1 do
    local ty = sy + y
    if ty >= 0 and ty < src.h then
      for x = 0, w - 1 do
        local tx = sx + x
        if tx >= 0 and tx < src.w then
          local c = src.pix[ty * src.w + tx + 1]
          if c and (c & 255) ~= 0 then self:pset(dx + x, dy + y, c) end
        end
      end
    end
  end
end

function Canvas:isEmpty() return self.maxx < self.minx end

-- Pack only the non-transparent bounding box as 32-bit RGBA (row-major).
function Canvas:toCel(linkFrame)
  if linkFrame then return { link = linkFrame } end
  if self:isEmpty() then return nil end
  local x0, y0, x1, y1 = math.floor(self.minx), math.floor(self.miny), math.floor(self.maxx), math.floor(self.maxy)
  local w, h = x1 - x0 + 1, y1 - y0 + 1
  local rows = {}
  for y = y0, y1 do
    local row = {}
    local ri = 0
    for x = x0, x1 do
      local c = self.pix[y * self.w + x + 1]
      if c == nil then c = 0 end
      row[ri + 1] = (c >> 24) & 255
      row[ri + 2] = (c >> 16) & 255
      row[ri + 3] = (c >> 8) & 255
      row[ri + 4] = c & 255
      ri = ri + 4
    end
    rows[#rows + 1] = string.char(table.unpack(row))
  end
  return { x = x0, y = y0, w = w, h = h, raw = table.concat(rows) }
end

return { Canvas = Canvas, rgb = rgb, P = P.P }
