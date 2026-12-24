-- Builds a BENDERZ fighter file from the Martial Hero 3 CC0 pack (2x cells):
--   base:  out/benderz_base_fighter.aseprite   252x200, 73 frames, 12 tags, 1 layer "fighter"
--   earth: out/benderz_earth_fighter.aseprite  252x200, 92 frames, 16 tags, 1 layer "fighter"
--   fire:  out/benderz_fire_fighter.aseprite   252x200, 92 frames, 16 tags, 1 layer "fighter"
--   water: out/benderz_water_fighter.aseprite  252x200, 92 frames, 16 tags, 1 layer "fighter"
--   air:   out/benderz_air_fighter.aseprite    252x200, 92 frames, 16 tags, 1 layer "fighter"
-- and the animation sheet source for each (decoded to PNG by benderz_preview.py).
-- Run tools/benderz_frames.py first: it cuts the frames and writes the manifest
-- (build/benderz_frames.lua for base, build/benderz_frames_<variant>.lua for the rest).
-- Usage: ./lua tools/benderz_sheet.lua [base|earth|fire|water|air]   (default: base)
local variant = arg[1] or "base"
package.path = "src/?.lua;tools/?.lua;" .. package.path
package.cpath = "tools/?.so;" .. package.cpath

local Draw = require("draw")
local Font = require("font")
local Ase = require("aseprite")

local Cl = Draw.Canvas
local manifestPath = variant == "base" and "build/benderz_frames.lua" or ("build/benderz_frames_" .. variant .. ".lua")
local M = dofile(manifestPath)
local W, H = M.cell_w, M.cell_h
local PIVOT_X, BASELINE = M.pivot_x, M.baseline
local L = M.layout
local SHEET_W, SHEET_H = L.sheet_w, L.sheet_h

local function hex(h) return tonumber(h, 16) * 256 + 255 end

-- Sheet-only colours.
local S = {
  bg = hex("0B0E19"), panel = hex("14192C"), cell = hex("0E1222"), line = hex("2A3150"),
  line_hi = hex("3A4569"), shadow = hex("070912"), title = hex("FFF4DC"), cream = hex("F5E6C8"),
  muted = hex("9AA3C7"), dim = hex("6B7599"), accent = hex("2FB8A8"), accent_hi = hex("57E0CC"),
  accent_dk = hex("1D6E68"), gold = hex("FFD24A"),
}

os.execute("mkdir -p out build")

-- ---------------------------------------------------------------------
-- Cells (raw RGBA 252x200 from tools/benderz_frames.py)
-- ---------------------------------------------------------------------

local function load_raw(path)
  local f = assert(io.open(path, "rb"), "missing cell: " .. path)
  local data = f:read("a")
  f:close()
  assert(#data == W * H * 4, "bad cell size: " .. path)
  local cv = Cl.new(W, H)
  for i = 0, W * H - 1 do
    local o = i * 4 + 1
    local r, g, b, a = data:byte(o, o + 3)
    if a ~= 0 then
      cv:pset(i % W, i // W, r * 0x1000000 + g * 0x10000 + b * 0x100 + a)
    end
  end
  return cv
end

local frames, tags, keyCanvas = {}, {}, {}
local palette = {}
for i, c in ipairs(M.palette) do
  palette[#palette + 1] = { name = string.format("pack_%02d", i), color = c }
end

for ai, a in ipairs(M.anims) do
  assert(a.first == #frames, "tag order mismatch: " .. a.tag)
  assert(#a.frames == a.last - a.first + 1, "frame count mismatch: " .. a.tag)
  for fi, path in ipairs(a.frames) do
    local cv = load_raw(path)
    frames[#frames + 1] = { duration = M.frame_ms, cels = { [1] = cv:toCel() } }
    if fi - 1 == a.key then keyCanvas[ai] = cv end
  end
  local col = a.color
  tags[#tags + 1] = {
    name = a.tag, from = a.first, ["to"] = a.last, direction = 0, ["repeat"] = 0,
    r = col[1], g = col[2], b = col[3],
  }
end

local size = Ase.write(M.out.fighter, {
  width = W, height = H, speed = M.frame_ms,
  layers = { "fighter" }, palette = palette, tags = tags, frames = frames,
})
print(string.format("wrote %s (%.2f KiB, %d frames, %dx%d, %d tags)",
  M.out.fighter, size / 1024, #frames, W, H, #tags))

-- ---------------------------------------------------------------------
-- Animation sheet
-- ---------------------------------------------------------------------

local c = Cl.new(SHEET_W, SHEET_H)
c:rect(0, 0, SHEET_W - 1, SHEET_H - 1, S.bg)
-- soft top and bottom accent bars
c:rect(0, 0, SHEET_W - 1, 2, S.accent)
c:rect(0, 3, SHEET_W - 1, 3, S.accent_dk)
c:rect(0, SHEET_H - 3, SHEET_W - 1, SHEET_H - 1, S.panel)
c:rect(0, SHEET_H - 3, 300, SHEET_H - 3, S.accent_dk)
-- diagonal corner dither, kept faint
c:dither(SHEET_W - 80, 6, SHEET_W - 1, 34, hex("111627"), 1, 0)
c:dither(SHEET_W - 80, 6, SHEET_W - 1, 34, hex("080B14"), 3, 1)

-- Header: wordmark, subtitle, info lines
Font.draw(c, "BENDERZ", 27, 19, 4, S.shadow, { gap = 0 })
Font.draw(c, "BENDERZ", 24, 16, 4, S.title, { gap = 0 })
c:rect(24, 49, 163, 50, S.accent_dk)
c:rect(24, 49, 135, 49, S.accent)
c:rect(24, 49, 46, 49, S.accent_hi)
c:rect(166, 47, 170, 50, S.gold)
Font.draw(c, M.header, 24, 60, 2, S.cream)
Font.draw(c, M.sub, 24, 84, 1, S.muted)
Font.draw(c, string.format("CELL 252 X 200 / %d FRAMES / %d MS EACH / %d TAGS", #frames, M.frame_ms, #tags), 24, 98, 1, S.dim)
Font.draw(c, "FLIP IN GAME FOR THE OTHER SIDE", 24, 112, 1, S.dim)

-- Tag map (right side of the header). One column up to 12 tags, two columns above.
Font.draw(c, "TAGS", 640, 54, 1, S.accent_hi)
c:hline(640, 876, 64, S.line)
local twoCols = #M.anims > 12
local perCol = math.ceil(#M.anims / 2)
for i, a in ipairs(M.anims) do
  local colI, rowI = 0, i - 1
  if twoCols and i > perCol then colI, rowI = 1, i - 1 - perCol end
  local x0 = (twoCols and colI == 1) and 778 or 640
  local xr = (twoCols and colI == 0) and 752 or 876
  local y = 68 + rowI * 8
  local col = a.color
  c:rect(x0 - 14, y + 1, x0 - 8, y + 5, (col[1] * 0x10000 + col[2] * 0x100 + col[3]) * 0x100 + 255)
  Font.draw(c, a.tag, x0, y, 1, S.cream)
  Font.draw(c, string.format("%d-%d", a.first, a.last), xr, y, 1, S.muted, { align = "right" })
end

-- Header divider
c:hline(24, 876, 158, S.line)
c:rect(24, 157, 48, 158, S.accent)

-- Animation panels: 3 columns, one key frame per animation at 1:1 (cells are already 2x).
local PW, PH = L.panel_w, L.panel_h
local PX = { 24, 314, 604 }
local function panel_y(i) return L.panel_y0 + ((i - 1) // 3) * L.panel_step end

local function blit_canvas(dst, src, dx, dy)
  for y = 0, src.h - 1 do
    local row = y * src.w
    for x = 0, src.w - 1 do
      local col = src.pix[row + x + 1]
      if col and (col & 255) ~= 0 then dst:pset(dx + x, dy + y, col) end
    end
  end
end

for i, a in ipairs(M.anims) do
  local x, y = PX[((i - 1) % 3) + 1], panel_y(i)
  -- panel shadow and body
  c:rect(x + 3, y + 3, x + PW - 1 + 3, y + PH - 1 + 3, S.shadow)
  c:rect(x, y, x + PW - 1, y + PH - 1, S.panel)
  c:frame(x, y, x + PW - 1, y + PH - 1, S.line)
  -- top accent
  c:rect(x + 1, y + 1, x + PW - 2, y + 2, S.line_hi)
  c:rect(x + 1, y + 1, x + 40, y + 2, S.accent)
  c:rect(x + 1, y + 1, x + 10, y + 1, S.accent_hi)
  -- cell well 252x200
  local cx, cy = x + 10, y + 9
  c:rect(cx, cy, cx + W - 1, cy + H - 1, S.cell)
  c:frame(cx, cy, cx + W - 1, cy + H - 1, S.line)
  -- ground guide and contact shadow
  local gy = cy + BASELINE
  c:hline(cx + 14, cx + W - 15, gy, S.line_hi)
  c:ellipse(cx + PIVOT_X, gy + 2, 40, 5, S.shadow)
  blit_canvas(c, keyCanvas[i], cx, cy)
  -- thin tick marks at the cell corners
  c:pset(cx, cy, S.accent_hi); c:pset(cx + W - 1, cy, S.accent_hi)
  c:pset(cx, cy + H - 1, S.accent_hi); c:pset(cx + W - 1, cy + H - 1, S.accent_hi)
  -- caption
  Font.draw(c, a.tag, x + PW // 2, y + 216, 2, S.title, { align = "center" })
  c:hline(x + 70, x + PW - 71, y + 234, S.line_hi)
  Font.draw(c, string.format("%d FRAMES / TAG %d-%d / %s", #a.frames, a.first, a.last, a.note),
    x + PW // 2, y + 240, 1, S.muted, { align = "center" })
end

-- Footer: palette + notes
c:hline(24, 876, L.footer_y, S.line)
c:rect(24, L.footer_y - 1, 48, L.footer_y, S.accent)
Font.draw(c, string.format("%s - %d COLOURS", M.palette_title, #M.palette), 24, L.footer_y + 10, 1, S.accent_hi)
Font.draw(c, M.palette_note, 876, L.footer_y + 10, 1, S.dim, { align = "right" })

for i, colp in ipairs(M.palette) do
  local col = (i - 1) % L.pal_cols
  local row = (i - 1) // L.pal_cols
  local x = 24 + col * 20
  local y = L.pal_top + row * 20
  c:rect(x, y, x + 15, y + 15, colp)
  c:frame(x - 1, y - 1, x + 16, y + 16, S.line)
end

Font.draw(c, "MARTIAL HERO 3", 520, L.credit_y, 2, S.cream)
Font.draw(c, "BY LUIZMELO / CC0 PUBLIC DOMAIN", 520, L.credit_y + 22, 1, S.muted)
Font.draw(c, "FREE FOR COMMERCIAL USE / NO CREDIT NEEDED", 520, L.credit_y + 34, 1, S.dim)

for i, note in ipairs(M.notes) do
  Font.draw(c, note, 24, L.notes_y + (i - 1) * 12, 1, i == 1 and S.muted or S.dim)
end

-- Combined palette for the sheet source
local sheetPalette = {}
for _, e in ipairs(palette) do sheetPalette[#sheetPalette + 1] = e end
local function pal(name, color) sheetPalette[#sheetPalette + 1] = { name = name, color = color } end
pal("sh_bg", S.bg); pal("sh_panel", S.panel); pal("sh_cell", S.cell); pal("sh_line", S.line)
pal("sh_line_hi", S.line_hi); pal("sh_shadow", S.shadow); pal("sh_title", S.title)
pal("sh_cream", S.cream); pal("sh_muted", S.muted); pal("sh_dim", S.dim)
pal("sh_dither1", hex("111627")); pal("sh_dither2", hex("080B14")); pal("sh_gold", S.gold)

local ssize = Ase.write(M.out.sheet_src, {
  width = SHEET_W, height = SHEET_H, speed = 1000,
  layers = { "pose_sheet" }, palette = sheetPalette, tags = {},
  frames = { { duration = 1000, cels = { [1] = c:toCel() } } },
})
print(string.format("wrote %s (%.2f KiB, %dx%d) [%s]", M.out.sheet_src, ssize / 1024, SHEET_W, SHEET_H, variant))
