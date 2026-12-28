"""Shared facts about the Benderz fighters.

The base fighter art is the Martial Hero 3 pack by LuizMelo (CC0). The pack hero
holds a sword. The Benderz base fighter is unarmed, so each pack frame (126x126)
has the sword (blade, tail, guard, handle, pommel) and its swing arcs erased, is
cropped to rows 0-99 and scaled 2x, so every Benderz cell is 252x200. A weapon can
come back later as a weapon choice.

Each element fighter is the same set recoloured (tools/benderz_extra.py <name>_recolour)
plus four new element moves. Earth: STONE FIST, ROCK WALL, QUAKE STOMP, EARTH SPIKES.
Fire: FIREBALL, FLAME WALL, FIRE PILLAR, BLAZE FIST.
Water: WATER JET, TIDE WAVE, WATER SPOUT, TIDE SLASH.
Air: WIND BLAST, GALE SHIELD, WHIRL WIND, AIR SLASH.
Used by tools/benderz_frames.py, tools/benderz_sheet.lua and tools/benderz_preview.py.
"""
from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "assets" / "martial_hero_3" / "Sprite"

SRC_FRAME = 126          # pack frame width and height
SRC_CROP_H = 100         # pack rows 0-99 hold all 60 frames (art rows 2-96)
SCALE = 2
CELL_W, CELL_H = 252, 200
PIVOT_X, BASELINE = 126, 164   # pack anchor: cell centre x = 63, feet line y = 82, doubled
FRAME_MS = 100

# Weapon removal (tools/benderz_frames.py erases these before the crop and scale).
# Pack colours removed from every frame of every sheet. A full scan of the pack
# shows each of these colours is used only on the sword, never on the body.
ERASE_RGB = {
    (0xB8, 0xB1, 0xCF),  # sword blade
    (0xCF, 0xC7, 0xE9),  # sword blade highlight
    (0x9A, 0x9A, 0xB5),  # blade edge, guard and hilt trim
    (0x7D, 0x7D, 0x93),  # blade edge shade and hilt trim
    (0xFA, 0xFA, 0xFF),  # white slash arc (the sword swing trail)
    (0x20, 0x1D, 0x2F),  # sword handle and pommel outline
    (0x12, 0x10, 0x1A),  # sword handle and pommel inner shade
}
# The fallen sword leaves a dark ground shadow in Death frames 3-10.
# Boxes (sheet file, frame index, x0, y0, x1, y1), inclusive, erased after the colour pass.
ERASE_BOXES = [("Death.png", i, 34, 76, 43, 83) for i in range(3, 11)]
# In these frames the handle outline ran between the sword hand and the arm. When it
# is erased the hand is left as a loose piece, so a few skin pixels close the gap.
# Entries: (sheet file, frame index, [(x, y, r, g, b), ...]) in pack pixels.
ERASE_FILL = [
    ("Attack1.png", 0, [(46, 49, 0xA1, 0x77, 0x61), (47, 49, 0xA1, 0x77, 0x61),
                       (46, 50, 0xA1, 0x77, 0x61), (47, 50, 0xA1, 0x77, 0x61)]),
    ("Attack2.png", 3, [(58, 46, 0xF2, 0xB8, 0x98), (58, 47, 0xF2, 0xB8, 0x98),
                       (59, 47, 0xE7, 0xAF, 0x91)]),
    ("Attack2.png", 4, [(59, 46, 0xE7, 0xAF, 0x91), (59, 47, 0xE7, 0xAF, 0x91),
                       (60, 47, 0xE7, 0xAF, 0x91)]),
    ("Attack2.png", 5, [(59, 46, 0xE7, 0xAF, 0x91), (59, 47, 0xE7, 0xAF, 0x91),
                       (60, 47, 0xE7, 0xAF, 0x91)]),
    ("Attack3.png", 0, [(56, 50, 0xE7, 0xAF, 0x91), (56, 51, 0xE7, 0xAF, 0x91),
                       (57, 51, 0xE7, 0xAF, 0x91)]),
]

CELLS_DIR = ROOT / "build" / "benderz_cells"
MANIFEST_LUA = ROOT / "build" / "benderz_frames.lua"
SHEET_ASE = ROOT / "build" / "benderz_sheet_src.aseprite"
SHEET_PNG = ROOT / "out" / "benderz_animation_sheet.png"
FIGHTER_ASE = ROOT / "out" / "benderz_base_fighter.aseprite"
GIF_OUT = ROOT / "out" / "benderz_base_fighter_preview.gif"

# One entry per tag, in file order. key = frame inside the animation shown on the sheet.
ANIMS = [
    {"id": "idle",      "file": "Idle.png",       "tag": "IDLE",       "note": "READY STANCE", "key": 3,  "color": (47, 184, 168)},
    {"id": "run",       "file": "Run.png",        "tag": "RUN",        "note": "FORWARD DASH", "key": 1,  "color": (84, 150, 232)},
    {"id": "attack1",   "file": "Attack1.png",    "tag": "ATTACK 1",   "note": "HIGH STRIKE",   "key": 1,  "color": (255, 210, 74)},
    {"id": "attack2",   "file": "Attack2.png",    "tag": "ATTACK 2",   "note": "RISING STRIKE", "key": 3,  "color": (255, 142, 70)},
    {"id": "attack3",   "file": "Attack3.png",    "tag": "ATTACK 3",   "note": "DASH STRIKE",   "key": 5,  "color": (236, 90, 110)},
    # No pack frames for these two: tools/benderz_extra.py draws them in the pack style.
    {"id": "block",     "builder": "block",        "tag": "BLOCK",      "note": "GUARD UP",      "key": 0,  "frames": 4, "color": (96, 196, 236)},
    {"id": "hit",       "file": "Take Hit.png",   "tag": "TAKE HIT",   "note": "KNOCKBACK",    "key": 0,  "color": (190, 120, 240)},
    {"id": "jump_up",   "file": "Going Up.png",   "tag": "GOING UP",   "note": "JUMP RISE",    "key": 1,  "color": (120, 200, 120)},
    {"id": "jump_down", "file": "Going Down.png", "tag": "GOING DOWN", "note": "JUMP FALL",    "key": 1,  "color": (120, 200, 120)},
    {"id": "death",     "file": "Death.png",      "tag": "DEATH",      "note": "KNOCK OUT",    "key": 10, "color": (150, 160, 190)},
    {"id": "win",       "builder": "win",          "tag": "WIN",        "note": "VICTORY",      "key": 0,  "frames": 4, "color": (255, 224, 130)},
    # Ten kicks, drawn new with one small leg rig (tools/benderz_extra.py).
    {"id": "kick_high",      "builder": "kick_high",      "tag": "HIGH KICK",       "note": "HIGH KICK",       "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_front",     "builder": "kick_front",     "tag": "FRONT KICK",      "note": "FRONT KICK",      "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_back",      "builder": "kick_back",      "tag": "BACK KICK",       "note": "BACK KICK",       "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_sweep",     "builder": "kick_sweep",     "tag": "SWEEP KICK",      "note": "SWEEP KICK",      "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_spinjump",  "builder": "kick_spinjump",  "tag": "SPIN JUMP KICK",  "note": "SPIN JUMP KICK",  "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_frontjump", "builder": "kick_frontjump", "tag": "FRONT JUMP KICK", "note": "FRONT JUMP KICK", "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_low",       "builder": "kick_low",       "tag": "LOW KICK",        "note": "LOW KICK",        "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_highknee",  "builder": "kick_highknee",  "tag": "HIGH KNEE KICK",  "note": "HIGH KNEE KICK",  "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_knee",      "builder": "kick_knee",      "tag": "KNEE KICK",       "note": "KNEE KICK",       "key": 2, "frames": 5, "color": (236, 110, 120)},
    {"id": "kick_shortjump", "builder": "kick_shortjump", "tag": "SHORT JUMP KICK", "note": "SHORT JUMP KICK", "key": 2, "frames": 5, "color": (236, 110, 120)},
]

# Earth element: four new moves drawn on top of the base set (tools/benderz_extra.py).
EARTH_MOVES = [
    {"id": "earth1", "builder": "earth1", "tag": "EARTH 1", "note": "STONE FIST",   "key": 2, "frames": 5, "color": (222, 170, 96)},
    {"id": "earth2", "builder": "earth2", "tag": "EARTH 2", "note": "ROCK WALL",    "key": 1, "frames": 4, "color": (176, 150, 110)},
    {"id": "earth3", "builder": "earth3", "tag": "EARTH 3", "note": "QUAKE STOMP",  "key": 2, "frames": 5, "color": (206, 126, 74)},
    {"id": "earth4", "builder": "earth4", "tag": "EARTH 4", "note": "EARTH SPIKES", "key": 2, "frames": 5, "color": (130, 196, 92)},
]

# Fire element: four new moves drawn on top of the base set (tools/benderz_extra.py).
FIRE_MOVES = [
    {"id": "fire1", "builder": "fire1", "tag": "FIRE 1", "note": "FIREBALL",    "key": 2, "frames": 5, "color": (255, 128, 48)},
    {"id": "fire2", "builder": "fire2", "tag": "FIRE 2", "note": "FLAME WALL",  "key": 1, "frames": 4, "color": (255, 98, 44)},
    {"id": "fire3", "builder": "fire3", "tag": "FIRE 3", "note": "FIRE PILLAR", "key": 2, "frames": 5, "color": (255, 176, 52)},
    {"id": "fire4", "builder": "fire4", "tag": "FIRE 4", "note": "BLAZE FIST",  "key": 2, "frames": 5, "color": (255, 214, 100)},
]

# Water element: four new moves drawn on top of the base set (tools/benderz_extra.py).
WATER_MOVES = [
    {"id": "water1", "builder": "water1", "tag": "WATER 1", "note": "WATER JET",   "key": 2, "frames": 5, "color": (64, 180, 232)},
    {"id": "water2", "builder": "water2", "tag": "WATER 2", "note": "TIDE WAVE",   "key": 1, "frames": 4, "color": (40, 140, 220)},
    {"id": "water3", "builder": "water3", "tag": "WATER 3", "note": "WATER SPOUT", "key": 2, "frames": 5, "color": (112, 216, 244)},
    {"id": "water4", "builder": "water4", "tag": "WATER 4", "note": "TIDE SLASH",  "key": 2, "frames": 5, "color": (176, 236, 252)},
]

# Air element: four new moves drawn on top of the base set (tools/benderz_extra.py).
AIR_MOVES = [
    {"id": "air1", "builder": "air1", "tag": "AIR 1", "note": "WIND BLAST",   "key": 2, "frames": 5, "color": (214, 236, 240)},
    {"id": "air2", "builder": "air2", "tag": "AIR 2", "note": "GALE SHIELD", "key": 1, "frames": 4, "color": (150, 198, 190)},
    {"id": "air3", "builder": "air3", "tag": "AIR 3", "note": "WHIRL WIND",  "key": 2, "frames": 5, "color": (196, 224, 212)},
    {"id": "air4", "builder": "air4", "tag": "AIR 4", "note": "AIR SLASH",   "key": 2, "frames": 5, "color": (240, 252, 248)},
]

# Sheet layout. sheet_geometry() gives every sheet position from the tag, palette
# and note counts; tools/benderz_frames.py writes it into the manifest and
# tools/benderz_preview.py checks the built sheet against it.
PANEL_W, PANEL_H = 272, 254
PANEL_X = (24, 314, 604)
PANEL_Y0, PANEL_STEP = 168, 272
PANELS_PER_ROW = 3
PAL_COLS, PAL_ROW_H = 23, 20

BASE_NOTES = [
    "BASE FIGHTER ONLY - UNARMED, NO ELEMENTS YET.",
    "SWORD, HANDLE AND SWING ARCS REMOVED FROM THE PACK FRAMES. WEAPONS COME LATER AS A CHOICE.",
    "BLOCK, WIN AND TEN KICKS: NEW FRAMES DRAWN IN THE PACK STYLE WITH THE PACK PALETTE.",
]
EARTH_NOTES = [
    "EARTH FIGHTER: THE BASE FRAMES RECOLOURED TO EARTH TONES (CLAY SKIN, MOSS GREEN, STONE GREY).",
    "FOUR NEW EARTH MOVES: STONE FIST, ROCK WALL, QUAKE STOMP, EARTH SPIKES.",
    "STONE, DUST AND MOSS EFFECTS: NEW PIXELS DRAWN IN THE PACK STYLE WITH 12 NEW COLOURS.",
    "ALL OTHER TAGS ARE THE BASE MOVES, RECOLOURED. MORE ELEMENTS FOLLOW.",
]
FIRE_NOTES = [
    "FIRE FIGHTER: THE BASE FRAMES RECOLOURED TO FIRE TONES (CHARRED HAIR, EMBER RED TRIM, WARM SKIN).",
    "FOUR NEW FIRE MOVES: FIREBALL, FLAME WALL, FIRE PILLAR, BLAZE FIST.",
    "FLAME, FIREBALL AND EMBER EFFECTS: NEW PIXELS DRAWN IN THE PACK STYLE WITH 12 NEW COLOURS.",
    "ALL OTHER TAGS ARE THE BASE MOVES, RECOLOURED. EARTH IS ALSO BUILT.",
]
WATER_NOTES = [
    "WATER FIGHTER: THE BASE FRAMES RECOLOURED TO WATER TONES (DEEP NAVY HAIR, SEA BLUE TRIM, COOL SKIN).",
    "FOUR NEW WATER MOVES: WATER JET, TIDE WAVE, WATER SPOUT, TIDE SLASH.",
    "WATER, FOAM, DROPLET AND MIST EFFECTS: NEW PIXELS DRAWN IN THE PACK STYLE WITH 12 NEW COLOURS.",
    "ALL OTHER TAGS ARE THE BASE MOVES, RECOLOURED. EARTH AND FIRE ARE ALSO BUILT.",
]
AIR_NOTES = [
    "AIR FIGHTER: THE BASE FRAMES RECOLOURED TO AIR TONES (STORM GREY HAIR, TEAL TRIM, PALE SKIN).",
    "FOUR NEW AIR MOVES: WIND BLAST, GALE SHIELD, WHIRL WIND, AIR SLASH.",
    "WIND, DUST AND FLECK EFFECTS: NEW PIXELS DRAWN IN THE PACK STYLE WITH 12 NEW COLOURS.",
    "ALL OTHER TAGS ARE THE BASE MOVES, RECOLOURED. EARTH, FIRE AND WATER ARE ALSO BUILT.",
]

VARIANTS = {
    "base": {
        "anims": ANIMS,
        "recolour": False,
        "manifest": MANIFEST_LUA,
        "cells_dir": CELLS_DIR,
        "fighter": FIGHTER_ASE,
        "sheet_src": SHEET_ASE,
        "sheet_png": SHEET_PNG,
        "panels_png": ROOT / "build" / "benderz_panels.png",
        "gif": GIF_OUT,
        "header": "BASE FIGHTER - ANIMATION SHEET",
        "sub": "MARTIAL HERO 3 PACK (CC0) / SWORD REMOVED / SCALED 2X / FACES RIGHT",
        "palette_title": "PACK PALETTE",
        "palette_note": "RECOLOUR THIS FOR EACH ELEMENT",
        "notes": BASE_NOTES,
    },
    "earth": {
        "anims": ANIMS + EARTH_MOVES,
        "recolour": "earth",
        "manifest": ROOT / "build" / "benderz_frames_earth.lua",
        "cells_dir": ROOT / "build" / "benderz_cells_earth",
        "fighter": ROOT / "out" / "benderz_earth_fighter.aseprite",
        "sheet_src": ROOT / "build" / "benderz_sheet_src_earth.aseprite",
        "sheet_png": ROOT / "out" / "benderz_earth_animation_sheet.png",
        "panels_png": ROOT / "build" / "benderz_panels_earth.png",
        "gif": ROOT / "out" / "benderz_earth_fighter_preview.gif",
        "header": "EARTH FIGHTER - ANIMATION SHEET",
        "sub": "MARTIAL HERO 3 PACK (CC0) / EARTH RECOLOUR / SCALED 2X / FACES RIGHT",
        "palette_title": "EARTH PALETTE",
        "palette_note": "EARTH TONES + STONE, DUST AND MOSS EFFECTS",
        "notes": EARTH_NOTES,
    },
    "fire": {
        "anims": ANIMS + FIRE_MOVES,
        "recolour": "fire",
        "manifest": ROOT / "build" / "benderz_frames_fire.lua",
        "cells_dir": ROOT / "build" / "benderz_cells_fire",
        "fighter": ROOT / "out" / "benderz_fire_fighter.aseprite",
        "sheet_src": ROOT / "build" / "benderz_sheet_src_fire.aseprite",
        "sheet_png": ROOT / "out" / "benderz_fire_animation_sheet.png",
        "panels_png": ROOT / "build" / "benderz_panels_fire.png",
        "gif": ROOT / "out" / "benderz_fire_fighter_preview.gif",
        "header": "FIRE FIGHTER - ANIMATION SHEET",
        "sub": "MARTIAL HERO 3 PACK (CC0) / FIRE RECOLOUR / SCALED 2X / FACES RIGHT",
        "palette_title": "FIRE PALETTE",
        "palette_note": "FIRE TONES + FLAME, FIREBALL AND EMBER EFFECTS",
        "notes": FIRE_NOTES,
    },
    "water": {
        "anims": ANIMS + WATER_MOVES,
        "recolour": "water",
        "manifest": ROOT / "build" / "benderz_frames_water.lua",
        "cells_dir": ROOT / "build" / "benderz_cells_water",
        "fighter": ROOT / "out" / "benderz_water_fighter.aseprite",
        "sheet_src": ROOT / "build" / "benderz_sheet_src_water.aseprite",
        "sheet_png": ROOT / "out" / "benderz_water_animation_sheet.png",
        "panels_png": ROOT / "build" / "benderz_panels_water.png",
        "gif": ROOT / "out" / "benderz_water_fighter_preview.gif",
        "header": "WATER FIGHTER - ANIMATION SHEET",
        "sub": "MARTIAL HERO 3 PACK (CC0) / WATER RECOLOUR / SCALED 2X / FACES RIGHT",
        "palette_title": "WATER PALETTE",
        "palette_note": "WATER TONES + WATER, FOAM, DROPLET AND MIST EFFECTS",
        "notes": WATER_NOTES,
    },
    "air": {
        "anims": ANIMS + AIR_MOVES,
        "recolour": "air",
        "manifest": ROOT / "build" / "benderz_frames_air.lua",
        "cells_dir": ROOT / "build" / "benderz_cells_air",
        "fighter": ROOT / "out" / "benderz_air_fighter.aseprite",
        "sheet_src": ROOT / "build" / "benderz_sheet_src_air.aseprite",
        "sheet_png": ROOT / "out" / "benderz_air_animation_sheet.png",
        "panels_png": ROOT / "build" / "benderz_panels_air.png",
        "gif": ROOT / "out" / "benderz_air_fighter_preview.gif",
        "header": "AIR FIGHTER - ANIMATION SHEET",
        "sub": "MARTIAL HERO 3 PACK (CC0) / AIR RECOLOUR / SCALED 2X / FACES RIGHT",
        "palette_title": "AIR PALETTE",
        "palette_note": "AIR TONES + WIND, DUST AND FLECK EFFECTS",
        "notes": AIR_NOTES,
    },
}


def sheet_geometry(n_tags: int, n_palette: int, n_notes: int) -> dict:
    """Sheet size and vertical layout for a tag / palette / note count."""
    rows = (n_tags + PANELS_PER_ROW - 1) // PANELS_PER_ROW
    last_y = PANEL_Y0 + (rows - 1) * PANEL_STEP
    footer_y = last_y + (PANEL_H - 1) + 19
    pal_rows = (n_palette + PAL_COLS - 1) // PAL_COLS
    pal_top = footer_y + 24
    pal_bottom = pal_top + PAL_ROW_H * (pal_rows - 1) + 16
    credit_y = footer_y + 22
    notes_y = max(pal_bottom, footer_y + 56) + 12
    sheet_h = notes_y + 12 * (n_notes - 1) + 12
    return {
        "rows": rows, "last_panel_y": last_y, "footer_y": footer_y,
        "pal_top": pal_top, "credit_y": credit_y, "notes_y": notes_y,
        "sheet_w": 900, "sheet_h": sheet_h,
        "panel_crop": (PANEL_Y0, last_y + PANEL_H + 2, 24, 876),
    }


def raw_cell_path(variant: str, g: int, anim_id: str, i: int) -> Path:
    """Raw RGBA cell for global frame g (frame i inside animation anim_id)."""
    return VARIANTS[variant]["cells_dir"] / f"{g:02d}_{anim_id}_{i:02d}.raw"


def anim_counts(variant: str = "base") -> list[int]:
    from PIL import Image

    return [Image.open(SRC_DIR / a["file"]).width // SRC_FRAME if a.get("file") else a["frames"]
            for a in VARIANTS[variant]["anims"]]
