# NARUTO VS YUGI MUTO — Chapter 1 of 3

A 55-second pixel-art fight short, drawn entirely by Lua and saved as a real layered `.aseprite` file for Resprite mobile.

## Deliverables

| File | What it is |
|---|---|
| [out/naruto_vs_yugi_ch1.aseprite](out/naruto_vs_yugi_ch1.aseprite) | Layered Aseprite file, 1310 frames at 42 ms, 12 layers, one forward tag |
| [out/naruto_vs_yugi_ch1_preview.gif](out/naruto_vs_yugi_ch1_preview.gif) | Animated preview decoded from the `.aseprite` |
| [out/naruto_vs_yugi_ch1_contact_sheet.png](out/naruto_vs_yugi_ch1_contact_sheet.png) | 36-tile contact sheet with frame numbers, times and beat captions |
| [BEATS.md](BEATS.md) | Beat sheet and hit list used to build the animation |
| [out/verification_report.json](out/verification_report.json) | Machine-readable check results and file details |

## Specs

- Canvas: **180 × 320**, portrait, 32-bit RGBA.
- Frames: **1310**, every frame duration **42 ms** in the `.aseprite` file (55.02 s total).
- Layers: **12** normal image layers.
- Tags: **one**, `Chapter 1 - Naruto vs Yugi`, frames 0–1309, loop direction **forward** (0), repeat 0.
- Palette: 122 curated entries; the animation uses 112 distinct RGB colours.
- Audio: none.
- Art: all pixels are drawn by Lua code in `src/`. No AI images, no imported sprites, no fonts outside the pixel font defined in `src/font.lua`.

### Layers (bottom to top)

`arena_bg`, `world_split`, `back_fx`, `ground_fx`, `clones_main`, `yugi`, `dark_magician`, `naruto`, `magic_fx`, `smoke_front`, `hit_fx`, `titles_hud`.

`arena_bg` uses a continuous linked-cel chain (full cel → linked cels), with fresh full cels during camera shake and one resync cel after each shake. No link jumps over a full cel.

## Beat sheet

| Frames | Time | Beat |
|---|---|---|
| 0–167 | 0.0–7.1 s | Title card: split screen, ninja village vs card table; title lockup, VS badge, band wipe into the arena |
| 168–335 | 7.1–14.1 s | Arena face-off; Naruto: "BELIEVE IT! YOU'RE NEXT!"; Yugi: "IT'S TIME TO DUEL!" |
| 336–503 | 14.1–21.1 s | Shadow Clone Jutsu: seal, gold chakra, two-line cut-in, seal-snap impact, 24 burst-clone smoke pops, ×200 stamp |
| 504–713 | 21.1–30.0 s | Clone swarm: orbiters, attackers from all sides, 16 shield hits with impact frames, tiny clone crowd behind |
| 714–881 | 30.0–37.0 s | Shield push; Yugi: "MY TURN! I PLAY A CARD!"; card spins and flips, slams at 800, purple pillar and circle grow |
| 882–1049 | 37.0–44.1 s | Dark Magician rises from the pillar, staff and hat silhouette clear; banner; staff charges |
| 1050–1175 | 44.1–49.4 s | Blast release; purple nova expands; 30 clones vaporise one every 3 frames; smoke builds |
| 1176–1309 | 49.4–55.0 s | Smoke clears, real Naruto drops, lands at 1228, sits stunned with orbiting stars; "TO BE CONTINUED" |

**Hits:** 52 in total, all with a three-frame impact treatment (full-frame flash + burst, radial burst, shock ring): seal snap, shield push, card slam, pillar burst, blast release, 30 clone vaporisations, landing, and 16 swarm strikes. A verification check confirms full-frame flashes occur on exactly those 52 frames.

## Previews

- The GIF and contact sheet are decoded from the saved `.aseprite`, not from generator memory.
- GIF stores time in centiseconds, so the preview uses the five-frame cycle 40/40/40/40/50 ms. That is exactly 42 ms on average and totals 55.02 s over 1310 frames. Frame count stays 1310.
- The contact sheet is 1136 × 2218 with 36 tiles at native 180 × 320 (no scaling).

## Resprite notes

- Written as a standard 32-bit RGBA `.aseprite`: no layer groups, no tilesets, no slices, no user data, no indexed colour. These are the parts Resprite handles most simply.
- Resprite R17+ imports `.ase` / `.aseprite` as a `.resprite` project. Its documentation says overlapping tags merge, loop counts are ignored, named colours are discarded, linked cels are flattened, and frame durations are rounded to the sprite's base interval on import.
- The file itself stores **42 ms per frame** and one non-overlapping forward tag, and the background link chain is continuous to avoid the discontinuous-link caveat.
- **Not tested inside Resprite or Aseprite itself.** This runner has no mobile app or Aseprite binary. Open the file in Resprite and confirm the timeline, tag and 42 ms timing on your device.

## Checks run

See `out/verification_report.json` for the full result set. Summary:

- Two independent readers: `aseprite` (mattt/aseprite-py) and `aseprite-reader`.
- Both parse the full document: 1310 frames, 180 × 320, 12 layers, one forward tag.
- `aseprite-reader` rendered the non-linked-cel frames (0, 800, 806, 1050, 1085) and they match the first reader's composites pixel for pixel. It skipped frame 1309 only because it cannot render linked-cel frames (its own limitation); those frames are still parsed structurally by it and fully checked with the first reader.
- Every frame composites opaque and non-empty; 112 unique colours.
- 911 linked cels, all valid, continuous chain, 0 discontinuous links.
- 31 generator-side layer canvases (frames 20, 396, 800, 1085, 1309) match the parsed cels exactly.
- GIF: 1310 frames, 180 × 320, loops forever, 55.02 s total, first and last frames match the `.aseprite` composites.
- Contact sheet: 1136 × 2218, 36 tiles.

## Rebuild

The project includes a Lua 5.4 binary and a small zlib binding for cel compression.

```bash
# 1. Build the .aseprite (about 3–4 minutes)
./lua src/main.lua --out=out/naruto_vs_yugi_ch1.aseprite

# 2. Dump generator canvases for the raw-cel spot check
rm -rf build/gen_check && ./lua tools/dump_frames.lua --frames=20,396,800,1085,1309

# 3. Decode the file and make the GIF + contact sheet
.venv/bin/python tools/make_previews.py \
  --ase out/naruto_vs_yugi_ch1.aseprite \
  --gif out/naruto_vs_yugi_ch1_preview.gif \
  --sheet out/naruto_vs_yugi_ch1_contact_sheet.png

# 4. Verify
.venv/bin/python tools/verify.py \
  --ase out/naruto_vs_yugi_ch1.aseprite \
  --gif out/naruto_vs_yugi_ch1_preview.gif \
  --sheet out/naruto_vs_yugi_ch1_contact_sheet.png \
  --gen-dir build/gen_check --report out/verification_report.json
```

`tools/build_all.sh` runs the same four steps.

## Source layout

- `src/draw.lua` — canvas, pixels, shapes, text primitives
- `src/palette.lua` — curated 122-colour palette
- `src/font.lua` — 5×7 pixel font
- `src/sprites.lua` — Naruto, shadow clone, Yugi and Dark Magician rigs
- `src/arena.lua` — dark stone arena background
- `src/title.lua` — split-screen ninja village / card shop art
- `src/fx.lua` — smoke, impacts, magic circles, shield, cards, beams, blast
- `src/hud.lua` — title lockup, speech bubbles, banners, ending plate
- `src/scenes.lua` — beat logic, hit schedule, clone rosters, 12-layer frame builder
- `src/aseprite.lua` — `.aseprite` binary writer
- `src/main.lua` — batch entry point
- `tools/zlua.c` — minimal zlib `compress2` binding (compression only)
- `tools/aselib.py`, `tools/make_previews.py`, `tools/verify.py`, `tools/render_test.py`, `tools/dump_frames.lua` — decode, preview and verification helpers

## Benderz base fighter (Martial Hero 3 pack, CC0)

Fighter art for **Benderz**, a 1v1 element fighter. The fighter is the **Martial Hero 3** pack by LuizMelo (CC0, free for commercial use, no credit needed). The pack hero holds a sword; the base fighter is unarmed. The build removes the sword; weapons can come later as a weapon choice. Five fighters are built from it: the **base fighter** (unarmed, no element), the **earth fighter**, the **fire fighter**, the **water fighter** and the **air fighter** (the base frames recoloured to element tones, plus four element moves each).

| File | What it is |
|---|---|
| [out/benderz_animation_sheet.png](out/benderz_animation_sheet.png) | Base sheet, 900 × 1636: all 12 animations (one key frame each), tag map and the 37-colour palette |
| [out/benderz_base_fighter.aseprite](out/benderz_base_fighter.aseprite) | 252 × 200, 73 frames, 1 layer `fighter`, 12 forward tags, 100 ms per frame |
| [out/benderz_base_fighter_preview.gif](out/benderz_base_fighter_preview.gif) | Animated preview decoded from the `.aseprite`, 7.3 s loop |
| [out/benderz_earth_animation_sheet.png](out/benderz_earth_animation_sheet.png) | Earth sheet, 900 × 1940: 16 animations (the 12 base moves + 4 earth moves), tag map and the 49-colour palette |
| [out/benderz_earth_fighter.aseprite](out/benderz_earth_fighter.aseprite) | 252 × 200, 92 frames, 1 layer `fighter`, 16 forward tags, 100 ms per frame |
| [out/benderz_earth_fighter_preview.gif](out/benderz_earth_fighter_preview.gif) | Earth preview decoded from the `.aseprite`, 9.2 s loop |
| [out/benderz_fire_animation_sheet.png](out/benderz_fire_animation_sheet.png) | Fire sheet, 900 × 1940: 16 animations (the 12 base moves + 4 fire moves), tag map and the 49-colour palette |
| [out/benderz_fire_fighter.aseprite](out/benderz_fire_fighter.aseprite) | 252 × 200, 92 frames, 1 layer `fighter`, 16 forward tags, 100 ms per frame |
| [out/benderz_fire_fighter_preview.gif](out/benderz_fire_fighter_preview.gif) | Fire preview decoded from the `.aseprite`, 9.2 s loop |
| [out/benderz_water_animation_sheet.png](out/benderz_water_animation_sheet.png) | Water sheet, 900 × 1940: 16 animations (the 12 base moves + 4 water moves), tag map and the 49-colour palette |
| [out/benderz_water_fighter.aseprite](out/benderz_water_fighter.aseprite) | 252 × 200, 92 frames, 1 layer `fighter`, 16 forward tags, 100 ms per frame |
| [out/benderz_water_fighter_preview.gif](out/benderz_water_fighter_preview.gif) | Water preview decoded from the `.aseprite`, 9.2 s loop |
| [out/benderz_air_animation_sheet.png](out/benderz_air_animation_sheet.png) | Air sheet, 900 × 1940: 16 animations (the 12 base moves + 4 air moves), tag map and the 49-colour palette |
| [out/benderz_air_fighter.aseprite](out/benderz_air_fighter.aseprite) | 252 × 200, 92 frames, 1 layer `fighter`, 16 forward tags, 100 ms per frame |
| [out/benderz_air_fighter_preview.gif](out/benderz_air_fighter_preview.gif) | Air preview decoded from the `.aseprite`, 9.2 s loop |

- Cell: 252 × 200. Each pack frame is 126 × 126; Benderz keeps rows 0–99 and scales 2×. The figure is about 82 pixels tall when standing. Side view facing right; flip it in game for the other side.
- Unarmed: `tools/benderz_frames.py` erases the whole sword from every frame before the crop and scale: the blade, its edge shades and hilt trim, the dark handle and pommel colours, the white swing arcs, and the shadow of the fallen sword on the ground in the last 8 death frames. A few skin pixels fill the gap where the handle outline used to sit between the sword hand and the arm. The pack files in `assets/martial_hero_3/` stay as published. The build stops if a frame breaks into more than one piece after the erase.
- Block and win: the pack has no block or victory poses. `tools/benderz_extra.py` draws them at pack scale in the pack style, using only the 37 pack colours. BLOCK starts from Idle frame 0, removes the extended forearm and places a raised guard forearm with a closed fist. The guard forearm is 5 px wide (the pack arm width) and the fist is a compact 8 px at chin height, with the elbow tucked at the ribs. WIN starts from Attack 1 frame 3 (upright stance), replaces the raised sword arm with a straight raised arm and fist, and closes the low hand. The new arm and fist pixels are hand-placed stamps in that file.
- Run: the pack Run frames are a sword run: the far arm is held up behind the head with the sword and the near arm only reaches between the chin and the belt, the same way on both strides, so after sword removal the raised hand hangs there with nothing in it. The pack legs swap strides every 4 frames (far leg leads on frames 0-1, near leg leads on frames 4-5). `fix_run` in `tools/benderz_extra.py` erases the raised arm and the hilt outline bits above the shoulder (rows 42-48) and rebuilds both arms as a run cycle that opposes the leading leg, with bent elbows and fists: frames 0-1 near arm forward with the fist at the chin (pack arm, open hand replaced by a fist) and far arm back with the fist behind the hip (own layer behind the body, so the pack shoulder outline stays whole and round); frames 2-3 and 6-7 passing, the pack near arm at the belt and the far arm passing the hip with its elbow behind the back; frames 4-5 far arm forward with the fist at the chin (drawn over the torso after the pack reaching arm is erased) and near arm back with the fist behind the hip. This follows the common run-cycle references (the arm opposite the lead leg is forward, elbows bent about 90 degrees, fists swing between chin and hip). The element Wall frames (m2) are drawn on the BLOCK poses, so they change with it.
- Low kick: the pack has no kick frames either. `kick_frames` in `tools/benderz_extra.py` starts from Idle frame 0, erases the front leg, leans the upper body back 2 px and draws a new kicking leg and boot in the pack trouser and boot colours (the `_kick_limb` helper draws each leg segment with a dark outline, a light top edge and a dark lower edge). The 5 frames are: chamber, shoot, full extension, follow through, retract. The leg reaches low and in front, at the height of the foe's shin.
- Cell anchor: pivot x = 126, ground line y = 164 (pack: x = 63, y = 82, doubled).
- Header of the base sheet: one tag column. The earth, fire, water and air sheets have 16 tags, so their tag maps use two columns, and their 16 panels fill a 3 × 6 grid. The sheet size and every footer line come from `D.sheet_geometry()` in `tools/benderz_defs.py`.
- Tags, in file order (the earth, fire, water and air fighters each add the last four):

| Tag | Frames | Frames in tag | Use |
|---|---|---|---|
| `IDLE` | 0–9 | 10 | ready stance |
| `RUN` | 10–17 | 8 | forward dash |
| `ATTACK 1` | 18–24 | 7 | high strike (fist up, then down) |
| `ATTACK 2` | 25–30 | 6 | rising strike from a crouch |
| `ATTACK 3` | 31–39 | 9 | dash strike (lunge forward) |
| `BLOCK` | 40–43 | 4 | guard up (drawn new, two poses held twice) |
| `TAKE HIT` | 44–46 | 3 | knockback |
| `GOING UP` | 47–49 | 3 | jump rise |
| `GOING DOWN` | 50–52 | 3 | jump fall |
| `DEATH` | 53–63 | 11 | knock out |
| `WIN` | 64–67 | 4 | victory: raised fist, small pump (drawn new) |
| `KICK` | 68–72 | 5 | low kick: front leg snaps out low in front (drawn new) |
| `EARTH 1` | 73–77 | 5 | Stone Fist: dash lunge, a rock gauntlet grows on the front fist and lands |
| `EARTH 2` | 78–81 | 4 | Rock Wall: guard behind a stone slab that pushes up from the ground |
| `EARTH 3` | 82–86 | 5 | Quake Stomp: crouch slam, cracks and dust run along the ground |
| `EARTH 4` | 87–91 | 5 | Earth Spikes: three stone shards burst from the ground in front |
| `FIRE 1` | 73–77 | 5 | Fireball: dash lunge, a flame grows on the front fist and shoots forward |
| `FIRE 2` | 78–81 | 4 | Flame Wall: guard behind a wall of fire that rises from the ground in front |
| `FIRE 3` | 82–86 | 5 | Fire Pillar: low crouch, a pillar of fire erupts from the ground in front |
| `FIRE 4` | 87–91 | 5 | Blaze Fist: the raised fist ignites and the high strike sweeps a crescent of fire |
| `WATER 1` | 73–77 | 5 | Water Jet: dash lunge, a ball of water grows on the front fist and a jet shoots forward |
| `WATER 2` | 78–81 | 4 | Tide Wave: guard behind a wave that rises from the ground in front and curls right |
| `WATER 3` | 82–86 | 5 | Water Spout: low crouch, a swirling spout of water pushes up from the ground in front |
| `WATER 4` | 87–91 | 5 | Tide Slash: the raised fist fills with water and the high strike sweeps a crescent of water |
| `AIR 1` | 73–77 | 5 | Wind Blast: dash lunge, a gust gathers on the front fist and a spinning blast shoots forward |
| `AIR 2` | 78–81 | 4 | Gale Shield: guard behind a barrier of curved wind streaks that rises in front |
| `AIR 3` | 82–86 | 5 | Whirl Wind: low crouch, a spinning funnel of wind pushes up from the ground in front |
| `AIR 4` | 87–91 | 5 | Air Slash: the raised fist fills with wind and the high strike sweeps a crescent slash |

- Earth fighter: frames 0–72 are the base frames and the new KICK frames with every pack colour swapped for an earth tone (`EARTH_COL` in `tools/benderz_extra.py`): hair and outline to deep moss green, sash and trim to moss green, cloth wraps to stone grey, skin to clay and ochre. The palette stays 37 colours. The four earth moves add 12 effect colours (`ECOL`: stone, dust, moss), so the earth palette has 49 colours. Each earth move draws on a cleaned base frame: STONE FIST on Attack 3, ROCK WALL on the BLOCK poses, QUAKE STOMP on Attack 2 frames 0–1, EARTH SPIKES on Attack 2 frames 0–2. The stones, dust puffs, cracks, wall and shards come from small helpers in `tools/benderz_extra.py` (`rock`, `puff`, `wall`, `crack`, `spike`) that use a fixed hash, so every build gives the same pixels.
- Fire fighter: frames 0–72 are the base frames and the new KICK frames with every pack colour swapped for a fire tone (`FIRE_COL` in `tools/benderz_extra.py`): hair and outline to charred brown, sash and trim to ember red, cloth wraps to warm charcoal, skin to warm sunlit tones. The palette stays 37 colours. The four fire moves add 12 effect colours (`FCOL`: flame, fireball, ember, smoke), so the fire palette has 49 colours. Each fire move draws on a cleaned base frame: FIREBALL on Attack 3 frames 0–3, FLAME WALL on the BLOCK poses, FIRE PILLAR on Attack 2 frames 0–2, BLAZE FIST on Attack 1 frames 0–4. Flames come from `flame` (one tongue), `flame_wall` (a row of tongues), `fireball` (hot head with a tail), `spark` (ember fleck), `smoke` (grey puff) and `fire_arc` (crescent sweep), all in `tools/benderz_extra.py` with a fixed hash, so every build gives the same pixels.
- Water fighter: frames 0–72 are the base frames and the new KICK frames with every pack colour swapped for a water tone (`WATER_COL` in `tools/benderz_extra.py`): hair and outline to deep navy, sash and trim to sea blue, cloth wraps to cool slate, skin to cool pale blue-grey tones. The palette stays 37 colours. The four water moves add 12 effect colours (`WCOL`: water, foam, droplet, mist), so the water palette has 49 colours. Each water move draws on a cleaned base frame: WATER JET on Attack 3 frames 0–3, TIDE WAVE on the BLOCK poses, WATER SPOUT on Attack 2 frames 0–2, TIDE SLASH on Attack 1 frames 0–4. Water comes from `water_jet` (jet and round head), `crest` and `wave_wall` (curling wave crests), `spout` (fountain column with spray fingers), `water_arc` (crescent sweep), `water_blob`, `droplet` and `mist`, all in `tools/benderz_extra.py` with a fixed hash, so every build gives the same pixels.
- Air fighter: frames 0–72 are the base frames and the new KICK frames with every pack colour swapped for an air tone (`AIR_COL` in `tools/benderz_extra.py`): hair and outline to storm grey, sash and trim to teal green, cloth wraps to light slate, skin to pale ivory. The palette stays 37 colours. The four air moves add 12 effect colours (`ACOL`: wind, dust, fleck), so the air palette has 49 colours. Each air move draws on a cleaned base frame: WIND BLAST on Attack 3 frames 0–3, GALE SHIELD on the BLOCK poses, WHIRL WIND on Attack 2 frames 0–2, AIR SLASH on Attack 1 frames 0–4. Wind comes from `wind_jet` (gust and round head), `wind_wall` (curved streaks), `tornado` (funnel with spiral bands), `wind_crescent` and `arc_line` (curved streaks), `wind_blob`, `dust` and `fleck`, all in `tools/benderz_extra.py` with a fixed hash, so every build gives the same pixels.
- The earlier drawn rig (design v2) is archived in `archive/design_v2/benderz.lua` and is not part of the build.
- Each GIF has one frame fewer than its `.aseprite`: idle frame 6 repeats frame 5, so Pillow holds that frame for 200 ms. Total time is unchanged (base 7.3 s, the four elements 9.2 s).
- Source art: `assets/martial_hero_3/` ([SOURCE.md](assets/martial_hero_3/SOURCE.md)). Tools: `tools/benderz_defs.py` (shared facts, variant list, sheet geometry), `tools/benderz_frames.py` (remove the sword, cut cells, recolour the element frames, write the Lua manifest), `tools/benderz_extra.py` (draw BLOCK, WIN, KICK and the earth, fire, water and air moves; element palettes), `tools/benderz_sheet.lua` (`.aseprite` and sheet source for one variant), `tools/benderz_preview.py` (PNG and GIF, checks with two readers and exact cell match; also writes `build/benderz_panels*.png`, crops of the panels).

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python tools/benderz_frames.py all      # or: base, earth, fire, water, air
./lua tools/benderz_sheet.lua base
./lua tools/benderz_sheet.lua earth
./lua tools/benderz_sheet.lua fire
./lua tools/benderz_sheet.lua water
./lua tools/benderz_sheet.lua air
.venv/bin/python tools/benderz_preview.py all     # or: base, earth, fire, water, air
```

## Benderz fight screen

A playable browser fight screen for Benderz: local 1v1, by keyboard or by touch gestures, with the four element fighters. Earth, fire, water and air are selectable; the base fighter is not, because it has no element moves. The arena, HUD, text and hit effects are drawn in code on a 640 × 360 canvas; the fighters are drawn from sprite sheets packed from the finished `.aseprite` files.

| File | What it is |
|---|---|
| [fight/index.html](fight/index.html) | Page shell, canvas and control legend |
| [fight/style.css](fight/style.css) | Page layout and pixel-crisp canvas scaling |
| [fight/fight.js](fight/fight.js) | Pick screen, arena, HUD, input, moves, training dummy, round flow and result screen |
| [fight/assets/earth.png](fight/assets/earth.png), [fire.png](fight/assets/fire.png), [water.png](fight/assets/water.png), [air.png](fight/assets/air.png) | Sprite sheets, 3024 × 1600 each: all 92 frames of each element fighter in a 12 × 8 grid |
| [fight/assets/atlas.js](fight/assets/atlas.js) | Sheet paths and animation frame ranges read by the page |

The page also opens directly from disk, but a local server is easiest:

```bash
python3 -m http.server 3000 --directory fight
# open http://localhost:3000/
```

Live public site (no sign-in): **https://benderz-fight-64p1cy.freebuff.site/** — open it on a phone. It is hosted on Cloudflare Workers (Sites) from `fight/` only, through the small pass-through worker in [site/worker.js](site/worker.js) and the manifest [deploy.json](deploy.json). Preview copy: https://benderz-fight-64p1cy-preview.freebuff.site/

- Pick screen: choose the mode, click a card for P1 and a card for P2, then click **START FIGHT** or press Enter. On the pick screen, A/D changes P1's card and ←/→ changes P2's card. Defaults are P1 fire, P2 water. Both players can pick the same element.
- Modes: **2 PLAYERS** (default on a computer; both fighters on one keyboard), **VS CPU** (P1 on the keyboard, the computer controls P2) and **TRAINING** (practice on a straw dummy). Switch with the mode buttons at the top of the pick screen, or with Tab or M (it cycles through the three modes). In VS CPU mode the P2 card row is labelled CPU; pick the CPU's element with ←/→ or by clicking its card. On touch devices the pick screen starts in VS CPU mode.
- Training: pick the TRAINING button on the pick screen and pick P1's element. The P2 row is replaced by a dummy panel. In training a straw dummy stands on the right, a short walk from P1. It stays still, does not fight back and cannot be knocked out. Every move, combo and element move works on it. Each hit rocks and flashes the dummy, shows the damage number and counts in the HUD: current combo hits and damage, total damage, and the best combo (hits and damage) of the session. The combo counter clears after 1.35 s without a hit. There is no timer and P1 takes no damage. Leave with pause then QUIT, or Esc. The dummy is drawn in `fight/fight.js` (`drawStrawDummy`), not in the sprite sheets.
- Touch play (phones and tablets): there are no move buttons. Cards, mode buttons, START, RESUME, QUIT, REMATCH and CHANGE FIGHTERS are taps on the fight screen, and the **? MOVES** button opens the gesture guide on every screen. In a fight, finger gestures on the fight area do every move, and each gesture makes the body move it looks like. **One finger (body moves):** **tap** = Jab (tap 3 times fast = 3-hit combo: jab, rising punch, dash punch); **swipe up** = Jump; **swipe down** = Low kick; **swipe forward** (flat, toward the opponent) = Dash punch; **swipe up-diagonal** (up and toward the opponent at once) = Rising punch; **swipe down-diagonal** (down and toward the opponent at once) = Overhead punch; **swipe back** (away from the opponent, at any angle) = Leap back, a jump out of range; **hold still, then slide left or right** = Walk. **Two fingers together (element moves):** **hold** = Block; **tap** = Burst; **swipe up** = Wall (the element rises in front); **swipe down** = Smash; **swipe toward the opponent** = Blast. Forward means toward the opponent. A swipe must travel at least 48 canvas pixels in about 0.22 s. A swipe must start at once: a slide that starts after the finger rests in place for about 0.13 s, or moves too slowly for a swipe, is walk and never fires a swipe move. Low kick uses the pack's kick frames with the extended leg shortened to a normal length. A swipe counts as straight up or straight down only when its sideways part is at most half its up/down part; any other swipe goes by its sideways direction: toward the foe it is the dash, rising or overhead punch, and away from the foe it is the leap back at any angle. Gestures do the same moves as the keyboard, so cooldowns, damage and the combo rules are the same. The **? MOVES** button opens a HOW TO PLAY card with the full gesture list and the picked element's move names; tap anywhere on the fight to close it. In 2 PLAYERS mode the left half of the fight is P1's area and the right half is P2's area (a dashed line marks the split); both players can act at the same time with their own fingers. The II PAUSE button sits under the fight. On touch devices the pick screen starts in VS CPU mode. Add `?touch=1` to the page address to try the gestures on a computer.
- Touch full screen: on a phone or tablet the first tap goes full screen and asks the browser to turn to landscape, so the game fills the screen even when the device has screen rotation locked. The page shows the select screen sideways from the start. In landscape the fight fills the whole screen with no black bars; the canvas is widened to the screen shape and the arena edges are mirrored. A ? MOVES button (the gesture guide) and a FULL SCREEN button sit next to II PAUSE; FULL SCREEN shows only when the game is not full screen. On browsers that cannot turn the screen (some iPhones), the page turns itself 90 degrees in portrait, so the game is still sideways and fills the screen when the phone is held sideways. Screens narrower than 16:9 in landscape (for example iPad 4:3) keep thin bars at the sides of the fight.
- VS CPU: the computer walks, jumps, blocks, chains the 3-hit combo, and uses the low kick, the overhead punch, Blast, Wall, Burst and Smash. It reacts to your attacks: it blocks most hits, jumps over Burst, raises a Wall against some Blasts, and waits out your Wall. Reaction rolls are random, so the same fight does not repeat.
- Round: one 60-second round. A knock out, or more health when time runs out, wins. After the result screen, Enter/R or **REMATCH** starts a new round and Esc or **CHANGE FIGHTERS** returns to the pick screen. Training has no round end.
- Keyboard controls (in VS CPU mode the P2 keys are not used and the computer controls P2; on phones and tablets use the gestures above):

| Action | P1 | P2 |
|---|---|---|
| Move | A / D | ← / → |
| Jump | W | ↑ |
| Block (hold) | S | ↓ |
| Jab (tap up to 3 times for a combo: jab, rising punch, dash punch) | F | K |
| Blast (element move 1) | G | L |
| Smash (element move 4) | H | ; |
| Wall (hold Block + Blast; element move 2) | S + G | ↓ + L |
| Burst (hold Block + Smash; element move 3) | S + H | ↓ + ; |
| Pause / resume | P or Esc (Esc again quits) | P or Esc (Esc again quits) |

- Element moves: earth STONE FIST, ROCK WALL, QUAKE STOMP, EARTH SPIKES; fire FIREBALL, FLAME WALL, FIRE PILLAR, BLAZE FIST; water WATER JET, TIDE WAVE, WATER SPOUT, TIDE SLASH; air WIND BLAST, GALE SHIELD, WHIRL WIND, AIR SLASH. The legend under the canvas shows the picked element's names.
- Rules: the tap combo does 6 / 9 / 13 damage (jab 6, rising punch 9, dash punch 13); low kick 8, overhead punch 10, Blast 15, Smash 17, Burst 14. The low kick hits only a fighter on the ground (hit height 8), so a jump or a leap back clears it. The overhead punch lands on frames 3–4 of ATTACK 1 (the fist comes down). On touch, a rising-punch swipe starts the combo at hit 2, a dash-punch swipe starts it at hit 3, and a tap after either chains to the next hit. Holding Block takes a quarter damage (at least 1) and stops hit stun. A Wall (element move 2) absorbs one whole hit and lasts 1.25 s. A jump dodges Burst (ground only), and a high jump can dodge the other hits. Earth's Blast is a short dash punch. The Fire, Water and Air Blasts shoot a projectile from the fist that crosses the whole arena: it hits the first foe in its path, a Wall absorbs it, holding Block cuts its damage, and a high jump clears it. Blast, Wall, Burst and Smash have a cooldown; the four key chips under each health bar show the cooldown fill.
- Sprite sheets are rebuilt from the finished `.aseprite` files with `.venv/bin/python tools/benderz_fight_atlas.py`. The tool packs the frames, reads each PNG back and checks every frame byte for byte against the `.aseprite`.
- Checked in Chromium through the browser preview: page load with no console errors; card picks, keyboard picks, start; movement, jump; 3-hit combo; block chip; all four element moves (Blast, Smash, Burst, Wall) for both players and all four elements, including Wall absorption; K.O. and result screen; time-up win and draw; pause, resume, rematch, change fighters. Move frames were viewed on screenshots for earth, fire and water moves and for air Wall; the other air move frames were not viewed in the page. VS CPU mode was checked the same way: mode buttons and Tab/M switch, CPU card pick with ←/→, CPU walking, jumping, combo, Blast, Smash, Burst, block and Wall in a round; CPU win and P1 win result screens; arrows and the P2 legend keys still work in 2 PLAYERS mode and the computer does not act there. Touch gestures were checked in an 844 × 390 phone viewport with touch events in Chromium against the deployed preview: touch auto-detect and full screen on the first tap, tap START; tap = jab (attack3 frames 32–35, 6 damage); swipe up = rising punch (attack2, 9 damage, combo hit 2); swipe down = low kick (KICK frames 68–72, 8 damage; no hit on a foe 30 px in the air); diagonal down-forward = overhead punch (attack1, 10 damage); diagonal up-forward = dash punch (attack3, 13 damage, combo hit 3); diagonal back = leap back (jump state, horizontal speed 190 away from the foe); fast horizontal swipe and hold + slide = walk, no attack; 3 taps = jab → rising punch → dash punch (28 damage); two-finger hold = Block; two-finger tap = Burst; two-finger swipe up = Wall; down = Smash; toward the foe = Blast; away = no move. 2 PLAYERS mode: P2 swipe down = low kick, P2 two-finger swipe left (toward P1) = Blast, two-finger swipe away = no move, P2 tap = jab. The ? MOVES card opened, a tap closed it, the fight was frozen while it was open; II PAUSE still paused and resumed. Portrait 390 × 844 (sideways page): first tap goes full screen, tap = jab, swipe up = rising punch. VS CPU: the computer walked, comboed, smashed and won by K.O. while P1 stood still. Desktop keyboard (1280 × 720, no touch UI): D move, W jump, F-F-F combo (28 damage), S+G Wall, H Smash, P pause and resume. The live production site was checked in a 390 × 844 touch context: full screen on the first tap, swipe down = low kick (8 damage), ? MOVES opens and closes. Training mode was checked on the deployed preview in an 844 × 390 phone viewport: TRAINING button and Tab cycling (2 PLAYERS → VS CPU → TRAINING), the pick-screen dummy panel and dummy panel text, the P2 legend note, the DUMMY tab label, walking up with hold + slide, tap = jab (6), swipe up = rising punch (9), swipe down = low kick (8), swipe up-forward = dash punch (13), swipe down-forward = overhead punch (10), 3 taps = combo (28); the dummy wobbled and flashed on hits; the combo counter, damage total and best run rose (8 hits, 74 damage after the session), the dummy stayed at full dummy health, the round did not end and the timer stayed at 60. Desktop keyboard (1280 × 720): Tab to TRAINING, Enter start, D walk, F jab (6), H Smash (17), combo cleared after 1.35 s, P pause, Esc quit to select; the P2 arrows did not change the pick in training and did after switching back to 2 PLAYERS. The pick-screen dummy panel and a training hit (dash punch, −13, HUD stats) were viewed on screenshots. Not checked: training on a real phone or tablet, the dummy panel in portrait rot90, and every element's move names in the training HUD. The kick frames for all four elements, the full gesture sheet and the ? MOVES card were viewed on screenshots. Not checked after this change: the other touch gestures with every element (only fire was fought with the new swipes; the four elements' KICK art was viewed on the sheet), and the kick or overhead punch against the CPU on a real device; not checked at all: a real phone or tablet, real finger speeds on a real touch screen, iOS Safari, real players. After the jump and projectile change (touch 844 × 390, deployed preview): swipe up = jump (jump state, height about 52), swipe up-forward = rising punch (combo hit 2), flat forward swipe = dash punch (combo hit 3), then walk, swipe down, swipe down-forward and swipe back still gave kick, overhead and leap; hold + slide still walked. The Fire, Water and Air Blast projectiles flew from the fist to the dummy 226 px away and scored 15 damage each; the Fire shot was viewed on a screenshot in front of the dummy, and the Water and Air shots were checked by state and hit only. Burst hit the dummy at 123 px and drew its ground eruption at the dummy. VS CPU: the computer used kick, overhead, combo, Smash, Burst, Blast and jump; its Water Blast flew across the arena and knocked P1 out. Desktop keyboard 2 PLAYERS: W jump, P2 Water Blast flew 171 px and hit P1 (85 health left). No page errors. Not checked: the Water and Air shot art on a screenshot, a real phone or tablet, iOS Safari, real finger speeds. After the swipe-direction fix (touch 844 × 390, deployed preview): swipe up = jump; swipe down = low kick; flat swipe toward the foe = dash punch (combo hit 3); up-diagonal toward the foe = rising punch (combo hit 2); down-diagonal toward the foe = overhead punch; swipe back flat, up-diagonal or down-diagonal = leap back away from the foe (the swipe uses the facing from the moment the finger lands, so the short walk it starts cannot turn the fighter and flip it to a dash punch); a nearly straight up swipe with a small back drift = jump; P2: swipe right = leap back, swipe left = dash punch, up-left diagonal = rising punch. The HOW TO PLAY card was viewed on a screenshot: the UP-DIAGONAL and DOWN-DIAGONAL rows and the two note lines fit. These swipe directions were sent as pointer events straight to the fight canvas on the deployed preview (the remote touch injection in the test browser was slower than the 0.22 s swipe window); the mode button, START and the ? MOVES button used real touch events. 

After the run and block art fix (touch 844 × 390, deployed preview): P1 walked with hold + slide; the walk frames were captured from the running page and viewed, and the back arm now swings down behind the hip (pose A back, pose B tucked) with no raised hand behind the head and no loose dark pixels. Two-finger hold = Block; the block frames were captured and viewed, and the guard forearm and fist are now the same width as the pack arms, joined to the shoulder and raised in front of the face. The new run and block frames for all four elements, and the four Wall (m2) frames that draw on the block poses, were viewed on the rebuilt sheets. A frame diff against the old sheets shows only run (10-17), block (40-43) and wall (78-81) frames changed. The rebuild ran `tools/benderz_frames.py all`, `tools/benderz_sheet.lua` for all five variants and `tools/benderz_preview.py all`; the preview checks passed (all frames match the generator cells, GIF checks, palette). No page errors. Not checked: a real phone or tablet, iOS Safari, the other three elements' run and block frames in the page (viewed on the sheets only).

After the run cycle fix from references (touch 844 × 390, deployed preview and production): I checked run-cycle references first (Preston Blair's run-cycle notes, the OpenGameArt CC0 runner sprite sheet, animation run-cycle guides): the arm opposite the lead leg goes forward, elbows stay bent, both fists swing between chin height in front of the chest and the hip, and the arms swap with the strides. The pack legs swap strides at frames 4-5, but the pack arms repeated every 4 frames, so the arms moved with the legs on the second stride. `fix_run` now rebuilds both arms as an 8-frame cycle: frames 0-1 near fist at the chin and far fist behind the hip, frames 2-3 arms passing at the body, frames 4-5 far fist at the chin and near fist behind the hip, frames 6-7 passing. All 8 run frames were captured from the running page and viewed in a grid and a zoom of frames 0-3. The fire run strip was viewed in the rebuilt atlas PNG; earth, water and air use the same run edit with their own recolour. A frame diff against the old sheets shows only run frames 10-17 changed in all four elements; atlas.js is unchanged. The rebuild ran `tools/benderz_frames.py all`, `tools/benderz_sheet.lua` for all five variants, `tools/benderz_preview.py all` and `tools/benderz_fight_atlas.py`; the preview checks passed (all frames match the generator cells, GIF checks, palette). No page errors. Not checked: how the loop looks in motion on a real screen (only still frames were viewed), a real phone or tablet, iOS Safari, real finger speeds, the earth, water and air run frames in the page (viewed in the atlas PNG only).

After the run far arm swing fix (touch 844 × 390, deployed preview and production): P1 walked with hold + slide; all 8 run frames were captured from the running page and viewed in a grid and a zoom of frames 0-3. The far arm now swings opposite the pack front arm: on frames 0-1 and 4-5 the front hand is forward at the chin and the far fist is behind the hip; on frames 2-3 and 6-7 the front hand is back at the belt and the far fist is out in front at chest height. Both hands move through the cycle and no hand stays at one spot. The fire run strip was viewed in the rebuilt atlas PNG; earth, water and air use the same run edit with their own recolour. A frame diff against the old sheets shows only run frames 12, 13, 16, 17 (run 2, 3, 6, 7) changed in all four elements; atlas.js is unchanged. The rebuild ran `tools/benderz_frames.py all`, `tools/benderz_sheet.lua` for all five variants, `tools/benderz_preview.py all` and `tools/benderz_fight_atlas.py`; the preview checks passed (all frames match the generator cells, GIF checks, palette). No page errors. Not checked: a real phone or tablet, iOS Safari, real finger speeds, the earth, water and air run frames in the page (viewed in the atlas PNG only).

After the run back arm bend fix (touch 844 × 390, deployed preview and production): P1 walked with hold + slide; all 8 run frames were captured from the running page and viewed in a grid and a zoom of frames 0-3. The back arm no longer hangs straight down behind the body: on frames 0-1 and 4-5 the elbow is bent with the fist behind the hip at belt height, and on frames 2-3 and 6-7 the elbow is behind the hip with the forearm running forward into the torso, while the front arm pumps forward. The fire run strip was viewed in the rebuilt atlas PNG; earth, water and air use the same run edit with their own recolour. A frame diff against the old sheets shows only run frames 10-17 changed in all four elements; atlas.js is unchanged. The rebuild ran `tools/benderz_frames.py all`, `tools/benderz_sheet.lua` for all five variants, `tools/benderz_preview.py all` and `tools/benderz_fight_atlas.py`; the preview checks passed (all frames match the generator cells, GIF checks, palette). No page errors. Not checked: a real phone or tablet, iOS Safari, real finger speeds, the earth, water and air run frames in the page (viewed in the atlas PNGs only).

After the run front arm fix (touch 844 × 390, deployed preview): P1 walked with hold + slide; all 8 run frames were captured from the running page and viewed in a grid and a zoom of frames 0-3. On frames 2-3 and 6-7 the front arm now comes out of the shoulder and swings forward with the fist in front of the waist, and the back arm is pulled in closer behind the hip, so the front hand is joined to the body and the pose no longer looks hunched; on frames 0-1 and 4-5 the pack front arm stays as drawn and the back arm is swung far back. The new run frames for all four elements were viewed in the rebuilt atlas PNGs. A frame diff against the old sheets shows only run frames 12, 13, 16, 17 (run 2, 3, 6, 7) changed in all four elements. The rebuild ran `tools/benderz_frames.py all`, `tools/benderz_sheet.lua` for all five variants and `tools/benderz_preview.py all`; the preview checks passed (all frames match the generator cells, GIF checks, palette). No page errors. Not checked: a real phone or tablet, iOS Safari, real finger speeds, the other three elements' run frames in the page (viewed in the atlas PNGs only).

After the run arm sway fix (touch 844 × 390, deployed preview): P1 walked with hold + slide; all 8 run frames were captured from the running page and viewed in a grid. The back arm now goes from swung back with the fist behind the hip (frames 0-1, 4-5) to swung forward with the fist in front of the hip (frames 2-3, 6-7), opposite to the front arm that the pack draws, so both hands pump. The new run frames for all four elements were viewed in the rebuilt atlas PNGs. A frame diff against the old sheets shows only run frames 12, 13, 16, 17 (run 2, 3, 6, 7) changed in all four elements. The rebuild ran `tools/benderz_frames.py all`, `tools/benderz_sheet.lua` for all five variants and `tools/benderz_preview.py all`; the preview checks passed (all frames match the generator cells, GIF checks, palette). No page errors. Not checked: a real phone or tablet, iOS Safari, real finger speeds, the other three elements' run frames in the page (viewed in the atlas PNGs only).

After the run shoulder and block size fix (touch 844 × 390, deployed preview): P1 walked with hold + slide; the walk frames were captured from the running page and viewed, and the pack shoulder outline is now whole and round, with the back arm coming out from behind the body and swinging (pose A back, pose B tucked). Two-finger hold = Block; the block frames were captured and viewed, and the guard now has a compact fist at chin height and the elbow tucked at the ribs, with the forearm at the pack arm width. The new run and block frames for all four elements, and the four Wall (m2) frames that draw on the block poses, were viewed in the rebuilt atlas PNGs (run at 2×, block at 3×). A frame diff against the old sheets shows only run (10-17), block (40-43) and wall (78-81) frames changed. The rebuild ran `tools/benderz_frames.py all`, `tools/benderz_sheet.lua` for all five variants and `tools/benderz_preview.py all`; the preview checks passed (all frames match the generator cells, GIF checks, palette). No page errors. Not checked: a real phone or tablet, iOS Safari, real finger speeds, the other three elements' run and block frames in the page (viewed in the atlas PNGs only).

Not checked: the swipe fix on a real phone or tablet, real finger speeds, iOS Safari.

After the walk and low-kick fix (touch 844 × 390, deployed preview): a quick forward swipe = dash punch (combo hit 3); a finger that rests 220 ms and then slides forward quickly = walk only, no attack (walked 86 px while the finger stayed down); a quick back slide of that same finger = still walk, no leap; a slow forward slide with no rest = walk only, no attack; a fresh quick back swipe = leap back (jump state, speed 190 away); quick swipe up = jump; quick swipe down = low kick; up-diagonal toward the foe = rising punch (combo hit 2); down-diagonal toward the foe = overhead punch. The ? MOVES card was viewed on the canvas in a fight and on the pick screen: the HOLD STILL + SLIDE row and the line SWIPES START AT ONCE. TO WALK, HOLD STILL, THEN SLIDE. fit. The ? MOVES card now also draws on the pick screen (it was set to open there but the pick screen returned before the card was drawn). The low-kick frames were captured from the running preview and viewed: the three long kick frames now draw the leg at a normal length (the boot is moved back along the leg), and frame 3 reaches about 3 px past the idle outline. No page errors. Not checked: a real phone or tablet, real finger speeds, iOS Safari, the low kick frames of earth, water and air in the page (their sheets have the same alpha outline as fire in those frames).
