-- Entry point: builds all 1310 frames and writes the .aseprite file.
package.path = "src/?.lua;tools/?.lua;" .. package.path
package.cpath = "tools/?.so;" .. package.cpath

local Ase = require("aseprite")
local Pal = require("palette")
local Scenes = require("scenes")

local LAYERS = {
  "arena_bg", "world_split", "back_fx", "ground_fx", "clones_main", "yugi",
  "dark_magician", "naruto", "magic_fx", "smoke_front", "hit_fx", "titles_hud",
}

local outPath = "out/naruto_vs_yugi_ch1.aseprite"
local onlyFrames = nil
for _, a in ipairs(arg) do
  local v = a:match("^%-%-out=(.+)$")
  if v then outPath = v end
  local fl = a:match("^%-%-frames=(.+)$")
  if fl then
    onlyFrames = {}
    for n in fl:gmatch("%d+") do onlyFrames[#onlyFrames + 1] = tonumber(n) end
    table.sort(onlyFrames)
  end
end

local frameList = {}
if onlyFrames then
  for _, f in ipairs(onlyFrames) do frameList[#frameList + 1] = f end
else
  for f = 0, Scenes.NF - 1 do frameList[#frameList + 1] = f end
end

io.stdout:setvbuf("line")
print(string.format("Building %d frame(s) at %dx%d", #frameList, Scenes.W, Scenes.H))
print(string.format("Hits: %d, swarm hits: %d, vaporised clones: %d, burst clones: %d, orbiters: %d",
  #Scenes.hits, #Scenes.swarmHits, #Scenes.vaporClones, #Scenes.burstClones, #Scenes.orbiters))

local frames = {}
local t0 = os.clock()
local lastPrint = t0
for idx, f in ipairs(frameList) do
  local cels = Scenes.frame(f)
  local fc = {}
  for li = 1, #LAYERS do
    local c = cels[li]
    if type(c) == "table" then fc[li] = c end
  end
  frames[#frames + 1] = { duration = Scenes.DUR, cels = fc }
  local now = os.clock()
  if now - lastPrint > 2.0 or idx == #frameList then
    lastPrint = now
    print(string.format("  frame %d/%d (source %d) elapsed %.1fs", idx, #frameList, f, now - t0))
  end
end

local spec = {
  width = Scenes.W,
  height = Scenes.H,
  speed = Scenes.DUR,
  layers = LAYERS,
  palette = Pal.list,
  tags = { { name = "Chapter 1 - Naruto vs Yugi", from = 0, ["to"] = #frameList - 1, direction = 0, ["repeat"] = 0, r = 255, g = 180, b = 40 } },
  frames = frames,
}
local size = Ase.write(outPath, spec)
print(string.format("Wrote %s (%.2f MiB, %d frames, %d ms/frame)", outPath, size / 1048576, #frames, Scenes.DUR))
