-- Dump generator-side layer canvases as raw RGBA for spot-checking the saved cels.
package.path = "src/?.lua;tools/?.lua;" .. package.path
package.cpath = "tools/?.so;" .. package.cpath
local Scenes = require("scenes")
local outDir = "build/gen_check"
local framesArg = arg[1] or "0,800,1085,1309"
for _, a in ipairs(arg) do
  local v = a:match("^%-%-out=(.+)$"); if v then outDir = v end
  local fl = a:match("^%-%-frames=(.+)$"); if fl then framesArg = fl end
end
os.execute('mkdir -p "' .. outDir .. '"')

local function canvasRaw(c, w, h)
  if not c then return nil end
  local rows = {}
  for y = 0, h - 1 do
    local row = {}
    local ri = 0
    for x = 0, w - 1 do
      local v = c.pix[y * w + x + 1] or 0
      row[ri + 1] = (v >> 24) & 255; row[ri + 2] = (v >> 16) & 255; row[ri + 3] = (v >> 8) & 255; row[ri + 4] = v & 255
      ri = ri + 4
    end
    rows[#rows + 1] = string.char(table.unpack(row))
  end
  return table.concat(rows)
end

for f in framesArg:gmatch("%d+") do
  f = tonumber(f)
  local cels, cs = Scenes.frame(f, true)
  local n = 0
  for li = 2, 12 do
    local raw = canvasRaw(cs[li], Scenes.W, Scenes.H)
    if raw then
      local fh = assert(io.open(string.format("%s/f%04d_l%02d.raw", outDir, f, li - 1), "wb"))
      fh:write(raw); fh:close(); n = n + 1
    end
  end
  -- generator composite from cels: cels are already trimmed, so rebuild from canvases + cell bounds.
  print(string.format("dumped frame %d (%d layers)", f, n))
end
