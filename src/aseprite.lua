-- Minimal Aseprite (.aseprite) writer for RGBA sprites.
-- Supports layers, compressed cels, linked cels, palette, sRGB profile and tags.
local zlua = require("zlua")

local M = {}

local function u8(n) n = math.floor(n + 0.5); return string.char(n & 255) end
local function u16(n) n = math.floor(n + 0.5); return string.char(n & 255, (n >> 8) & 255) end
local function i16(n) n = math.floor(n + 0.5); if n < 0 then n = n + 65536 end; return u16(n) end
local function u32(n)
  n = math.floor(n + 0.5)
  return string.char(n & 255, (n >> 8) & 255, (n >> 16) & 255, (n >> 24) & 255)
end
local function str(s) return u16(#s) .. s end
local function chunk(ctype, payload) return u32(#payload + 6) .. u16(ctype) .. payload end

local function palette_chunk(palette)
  local out = { u32(#palette), u32(0), u32(#palette - 1), string.rep("\0", 8) }
  for _, e in ipairs(palette) do
    local c = e.color
    out[#out + 1] = u16(1) -- has name
    out[#out + 1] = u8((c >> 24) & 255) .. u8((c >> 16) & 255) .. u8((c >> 8) & 255) .. u8(c & 255)
    out[#out + 1] = str(e.name or "")
  end
  return chunk(0x2019, table.concat(out))
end

local function color_profile_chunk()
  return chunk(0x2007, u16(1) .. u16(0) .. u32(0) .. string.rep("\0", 8))
end

local function tags_chunk(tags)
  local out = { u16(#tags), string.rep("\0", 8) }
  for _, t in ipairs(tags) do
    out[#out + 1] = u16(t.from) .. u16(t["to"]) .. u8(t.direction or 0) .. u16(t["repeat"] or 0) .. string.rep("\0", 6)
    out[#out + 1] = u8(t.r or 255) .. u8(t.g or 180) .. u8(t.b or 40) .. u8(0) .. str(t.name)
  end
  return chunk(0x2018, table.concat(out))
end

local function layer_chunk(name)
  -- visible + editable, normal image layer, normal blend, opaque
  local payload = u16(3) .. u16(0) .. u16(0) .. u16(0) .. u16(0) .. u16(0) .. u8(255) .. string.rep("\0", 3) .. str(name)
  return chunk(0x2004, payload)
end

local function cel_chunk(layerIndex, cel)
  local head = u16(layerIndex)
  if cel.link then
    return chunk(0x2005, head .. i16(0) .. i16(0) .. u8(255) .. u16(1) .. i16(0) .. string.rep("\0", 5) .. u16(cel.link))
  end
  local z = zlua.compress(cel.raw, 9)
  local payload = head .. i16(cel.x) .. i16(cel.y) .. u8(255) .. u16(2) .. i16(0) .. string.rep("\0", 5) .. u16(cel.w) .. u16(cel.h) .. z
  return chunk(0x2005, payload)
end

-- spec = { width, height, layers = {names}, palette = list, tags = list, frames = { {duration=42, cels={[layerIndex]=cel}} } }
function M.write(path, spec)
  local W, H = spec.width, spec.height
  local N = #spec.frames
  local f = assert(io.open(path, "wb"))
  f:write(string.rep("\0", 128)) -- patched at the end
  local function header(fileSize)
    return u32(fileSize) .. u16(0xA5E0) .. u16(N) .. u16(W) .. u16(H) .. u16(32) .. u32(1) ..
      u16(spec.speed or 42) .. u32(0) .. u32(0) .. u8(0) .. string.rep("\0", 3) .. u16(0) ..
      u8(1) .. u8(1) .. i16(0) .. i16(0) .. u16(0) .. u16(0) .. string.rep("\0", 84)
  end
  for fi, frame in ipairs(spec.frames) do
    local chunks = {}
    if fi == 1 then
      chunks[#chunks + 1] = color_profile_chunk()
      chunks[#chunks + 1] = palette_chunk(spec.palette)
      chunks[#chunks + 1] = tags_chunk(spec.tags or {})
      for li = 1, #spec.layers do chunks[#chunks + 1] = layer_chunk(spec.layers[li]) end
    end
    for li = 1, #spec.layers do
      local cel = frame.cels[li]
      if cel then chunks[#chunks + 1] = cel_chunk(li - 1, cel) end
    end
    local body = table.concat(chunks)
    local count = #chunks
    local fh = u32(16 + #body) .. u16(0xF1FA) .. u16(count > 65535 and 65535 or count) .. u16(frame.duration or 42) .. u16(0) .. u32(count)
    f:write(fh, body)
  end
  local size = f:seek("end")
  f:seek("set", 0)
  f:write(header(size))
  f:close()
  return size
end

return M
