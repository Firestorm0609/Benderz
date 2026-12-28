"""New Benderz frames in the pack style: BLOCK, WIN, KICK, the earth element and the fire element.

The Martial Hero 3 pack has no block, victory or kick frames. These are drawn here at
pack scale (126x100): a cleaned pack frame is the base, the old arm or leg is erased and
a hand-placed pixel stamp (or a short limb helper) draws the new one. Only colours
already in the pack are used. tools/benderz_frames.py scales the result 2x like the pack frames.

Each element adds two things: <name>_recolour() swaps the 37 pack colours for 37
element tones, and four element moves draw effects on cleaned pack frames with a
small effect palette. Earth: clay skin, moss green, stone grey; stone, dust and
moss effects (ECOL). Fire: charred hair, ember red trim, warm skin; blobby cartoon
flames with round puffs, a yellow core, a dark outline and loose square embers
(FCOL: 9 colours). Water: deep navy hair, sea blue trim, cool skin; water,
foam, droplet and mist effects (WCOL). Air: storm grey hair, teal trim, pale skin;
wind, dust and fleck effects (ACOL).
"""
from __future__ import annotations

import math

import numpy as np

# Pack colours, one letter each (same letters as the debug pixel maps).
COL = {
    "k": (0x0B, 0x0A, 0x10), "K": (0x0E, 0x0D, 0x15), "d": (0x18, 0x16, 0x20),
    "D": (0x18, 0x16, 0x24), "h": (0x1A, 0x17, 0x25), "g": (0x23, 0x20, 0x2E),
    "G": (0x2B, 0x27, 0x35), "H": (0x2F, 0x2B, 0x3A), "m": (0x45, 0x42, 0x25),
    "M": (0x4D, 0x51, 0x31), "n": (0x56, 0x52, 0x2D), "N": (0x5E, 0x5A, 0x32),
    "c": (0x6E, 0x6F, 0x5C), "C": (0x84, 0x86, 0x6F), "s": (0x7E, 0x5E, 0x4C),
    "S": (0x83, 0x61, 0x4F), "t": (0x83, 0x63, 0x52), "T": (0x89, 0x68, 0x56),
    "u": (0x8F, 0x6A, 0x56), "U": (0x99, 0x74, 0x60), "v": (0x9B, 0x76, 0x54),
    "w": (0xA1, 0x77, 0x61), "W": (0xA3, 0x7B, 0x65), "x": (0xB2, 0x83, 0x6B),
    "y": (0xB4, 0x89, 0x71), "z": (0xB5, 0x89, 0x72), "1": (0xB6, 0x8A, 0x73),
    "2": (0xB7, 0x87, 0x6E), "3": (0xB9, 0x8C, 0x74), "4": (0xC0, 0x92, 0x79),
    "5": (0xC4, 0x95, 0x7B), "6": (0xCF, 0x9D, 0x82), "7": (0xDC, 0xA7, 0x8A),
    "8": (0xDF, 0xA9, 0x8C), "9": (0xE7, 0xAF, 0x91), "A": (0xF2, 0xB8, 0x98),
    "B": (0xFF, 0xFF, 0xFF),
}

# Earth element effect colours (stone, dust, moss). New colours, not pack colours.
ECOL = {
    "P": (0x2B, 0x24, 0x1D), "p": (0x4A, 0x3C, 0x2C), "O": (0x70, 0x5C, 0x43),  # stone: outline, shade, mid
    "o": (0x9A, 0x81, 0x5E), "L": (0xC4, 0xAA, 0x7E), "Y": (0xEA, 0xD8, 0xAE),  # stone: light, highlight, glint
    "Q": (0xA8, 0x8E, 0x66), "I": (0xDC, 0xC6, 0x9A), "J": (0xF6, 0xE9, 0xC6),  # dust: shade, mid, light
    "R": (0x4A, 0x72, 0x36), "r": (0x7E, 0xB6, 0x4C), "E": (0xC4, 0xE8, 0x84),  # moss: dark, mid, light
}


def stamp(px: np.ndarray, x0: int, y0: int, rows: list[str]) -> None:
    """Paste ASCII pixel art at pack position (x0, y0). '.' keeps the pixel below."""
    for dy, row in enumerate(rows):
        for dx, ch in enumerate(row):
            if ch == ".":
                continue
            r, g, b = COL[ch] if ch in COL else ECOL[ch]
            px[y0 + dy, x0 + dx] = (r, g, b, 255)


def erase(px: np.ndarray, x0: int, y0: int, x1: int, y1: int) -> None:
    """Clear a box (inclusive) to transparent."""
    px[y0:y1 + 1, x0:x1 + 1] = 0


# ---------------------------------------------------------------------
# WIN: standing tall, the raised arm straight up with a clenched fist.
# ---------------------------------------------------------------------

# Raised arm and fist (pack coords x42..54, y23..47).
WIN_ARM = [
    "....w6A6A6w...",   # y23  knuckle row
    "...w6A9A9A94..",   # y24
    "...69A999944..",   # y25
    "...69999944w..",   # y26
    "....699944w...",   # y27  fist bottom
    "....w6994W....",   # y28  wrist
    "....6994W.....",   # y29  forearm
    "....6994W.....",   # y30
    "....6994W.....",   # y31
    "....6W944.....",   # y32
    "....6W44W.....",   # y33  elbow
    "....6944W.....",   # y34  upper arm
    "....6944W.....",   # y35
    "....6944W.....",   # y36
    "....6944W.....",   # y37
    "....6944W.....",   # y38
    "....6944W.....",   # y39
    "...W6944W.....",   # y40
    "...W69444W....",   # y41
    "...W69444W....",   # y42
    "...W69444W....",   # y43
    "..W669444W....",   # y44
    "..W6694444W...",   # y45
    "..W6994444W...",   # y46
    "..W6994444W...",   # y47
]

# Right hand closed into a fist (pack coords x62..71, y51..56).
WIN_FIST_R = [
    "..w6A6A6w.",   # y51  knuckles
    "..6A9A994.",   # y52
    "..69A9944w",   # y53
    "..699944w.",   # y54
    "...6994w..",   # y55
    "....w6w...",   # y56
]


def win_frames(clean: dict) -> list[np.ndarray]:
    """WIN: upright stance from Attack1 frame 3, raised fist overhead."""
    out = []
    for dy in (0, 2):   # fist pump: arm up, then 2 px down
        px = clean[("attack1", 3)].copy()
        erase(px, 0, 28, 49, 49)              # old raised arm (pointed hand)
        stamp(px, 42, 23 + dy, WIN_ARM)       # new raised arm and fist
        erase(px, 64, 50, 84, 62)             # old low open hand
        stamp(px, 62, 51, WIN_FIST_R)         # close the low hand
        out.append(px)
    return out * 2      # A B A B


# ---------------------------------------------------------------------
# BLOCK: guard up - front forearm raised, fist in front of the face.
# ---------------------------------------------------------------------

# Guard forearm and fist (pack coords x68..78, y50..63). Pack arm size: a 5 px
# forearm and a compact 8 px fist at chin height, elbow tucked at the ribs.
BLOCK_ARM = [
    ".w6A96w....",    # y50  knuckle row
    ".w6A996w...",    # y51
    ".69A9964w..",    # y52
    ".6999964w..",    # y53  fist bottom
    "..699964w..",    # y54
    "...w694W...",    # y55  wrist
    "...6994W...",    # y56  forearm
    "...6994W...",    # y57
    "...6994W...",    # y58
    "...6994W...",    # y59
    "...6994W...",    # y60
    "..w6994W...",    # y61
    "..66944W...",    # y62  elbow tucked to the chest
    "...6694w...",    # y63
]


def block_frames(clean: dict) -> list[np.ndarray]:
    """BLOCK: idle stance, front forearm raised into a high guard."""
    out = []
    for dx, dy in ((0, 0), (-1, 1)):   # guard, then 1 px tighter (leaning in)
        px = clean[("idle", 0)].copy()
        erase(px, 69, 59, 90, 68)         # old extended forearm and open hand
        stamp(px, 68 + dx, 50 + dy, BLOCK_ARM)
        out.append(px)
    return out * 2      # A B A B


# ---------------------------------------------------------------------
# RUN: the pack run is a sword run: the far arm is held up behind the head
# (the sword hand) and the near arm only reaches between the chin and the
# belt, the same way on both strides. After sword removal the raised hand
# hangs there with nothing in it. `fix_run` rebuilds both arms as a normal
# run cycle that follows the pack legs: the arm opposite the lead leg goes
# forward, elbows stay bent and both hands are fists.
#   frames 0-1: far leg leads   -> near arm forward (pack arm, fist at the
#               chin), far arm back (fist behind the hip)
#   frames 2-3: passing         -> near arm at the belt (pack arm), far arm
#               passing the hip (elbow behind the back)
#   frames 4-5: near leg leads  -> far arm forward (fist at the chin), near
#               arm back (fist behind the hip)
#   frames 6-7: passing         -> same as frames 2-3
# The raised arm and hilt bits above the shoulder (rows 42-48) are erased
# first.
# ---------------------------------------------------------------------

RUN_FIST = [              # x0 = 78, y0 = 49  fist at the chin, knuckles up
    ".w6A6w.",
    "w6A996w",
    "69A9964",
    "699994w",
    "w6994w.",
    ".w69w..",
]
RUN_ARM_BACK = [          # x0 = 47, y0 = 50  far arm back, fist behind the hip
    "............wuw..",
    "...........wuuw..",
    "..........wuuT...",
    ".w6A6w...wuuT....",
    "w6A996w.wuuT.....",
    "w6A9994w.uuT.....",
    ".w69994wuuTw.....",
    "...w694Tww.......",
    ".....www.........",
]
RUN_ARM_FWD = [           # x0 = 73, y0 = 53  far arm forward, forearm from the ribs
    "...wuuuw.",
    ".wuuuuuuw",
    "wuuuuuw..",
    ".TTTTTw..",
]
RUN_ARM_MID = [           # x0 = 53, y0 = 50  far arm passing, elbow behind the hip
    "......wuw..",
    ".....wuuw..",
    "....wuuT...",
    "...wuuT....",
    "..wuuT.....",
    ".wuuT......",
    ".wuuTw.....",
    "..wuuw.....",
    "...ww......",
]


def _arm_limb(px: np.ndarray, x0: float, y0: float, x1: float, y1: float,
              r0: float, r1: float) -> None:
    """Tapered arm segment in the pack skin colours, lit from the top."""
    dx, dy = x1 - x0, y1 - y0
    ln2 = dx * dx + dy * dy or 1.0
    ln = math.sqrt(ln2)
    lo, hi = int(min(x0, x1) - max(r0, r1) - 3), int(max(x0, x1) + max(r0, r1) + 3)
    tp, bt = int(min(y0, y1) - max(r0, r1) - 3), int(max(y0, y1) + max(r0, r1) + 3)
    for y in range(tp, bt + 1):
        for x in range(lo, hi + 1):
            t = max(0.0, min(1.0, ((x - x0) * dx + (y - y0) * dy) / ln2))
            cx, cy = x0 + dx * t, y0 + dy * t
            d = math.hypot(x - cx, y - cy)
            r = r0 + (r1 - r0) * t
            if d > r + 0.7:
                continue
            if d > r - 0.2:
                ch = "w"
            else:
                k = ((x - cx) * (-dy) + (y - cy) * dx) / (ln * max(r, 0.8))
                ch = "4" if k > 0.35 else ("S" if k < -0.4 else "v")
            rr, gg, bb = COL[ch]
            px[y, x] = (rr, gg, bb, 255)


def _run_near_back(px: np.ndarray) -> None:
    """Near arm swung back: bent elbow, fist behind the hip (run frames 4-5)."""
    _arm_limb(px, 68.5, 52.0, 65.0, 57.0, 1.9, 1.7)    # upper arm down the back
    _arm_limb(px, 65.0, 57.0, 61.0, 56.5, 1.7, 1.5)    # forearm back to the fist
    stamp(px, 53, 54, RUN_FIST)                       # fist behind the hip


def fix_run(fr: np.ndarray, i: int) -> np.ndarray:
    """RUN frame i: both arms as a run cycle, opposite the leading leg."""
    px = fr.copy()
    erase(px, 53, 42, 67, 48)          # raised sword arm and hilt bits above the shoulder
    if i in (0, 1):                    # far leg leads: near arm forward, far arm back
        erase(px, 78, 49, 86, 56)      # pack open hand -> fist at the chin
        stamp(px, 78, 49, RUN_FIST)
        arm = np.zeros_like(px)
        stamp(arm, 47, 50, RUN_ARM_BACK)
        clear = px[:, :, 3] == 0       # far arm behind the body
        px[clear] = arm[clear]
    elif i in (4, 5):                  # near leg leads: far arm forward, near arm back
        erase(px, 73, 49, 86, 58)      # pack near reaching arm (hand and forearm)
        erase(px, 70, 56, 72, 56)      # its underside bits
        stamp(px, 73, 53, RUN_ARM_FWD)  # far arm forward, fist at the chin
        stamp(px, 78, 49, RUN_FIST)
        _run_near_back(px)             # near arm back, fist behind the hip
    else:                              # passing: pack near arm at the belt, far arm at the hip
        arm = np.zeros_like(px)
        stamp(arm, 53, 50, RUN_ARM_MID)
        clear = px[:, :, 3] == 0       # far arm behind the body
        px[clear] = arm[clear]
    return px


# ---------------------------------------------------------------------
# KICKS: ten leg moves from the idle stance, drawn with a small two-bone rig.
# ---------------------------------------------------------------------

# Boot pointing right, heel at its ankle point (BOOT_AX, BOOT_AY): toe forward, flat sole.
KICK_BOOT = [
    "..dnnnN.",
    ".dnnNnnN",
    ".dNNnnNN",
    "ddnnnnNN",
    ".dddddd.",
]
BOOT_AX, BOOT_AY = 2, 2
# Leg bone lengths in pack pixels, hip to knee and knee to ankle. The idle stance is wide
# and low, so its legs are long: these lengths let a fighter stand up on one leg.
THIGH, SHIN = 9.0, 9.0
HIP_Y = 68                  # hip joints at idle height, just under the sash
WAIST_X = 64                # middle of the idle waist
GROUND_ANKLE = 79.0         # ankle height when the foot stands on the ground (sole on row 81)


def _kick_limb(px: np.ndarray, x0: float, y0: float, x1: float, y1: float, r0: float, r1: float,
               far: bool = False) -> None:
    """Tapered leg segment in the pack trouser colours, with a dark outline and light top edge."""
    dx, dy = x1 - x0, y1 - y0
    ln2 = dx * dx + dy * dy or 1.0
    ln = math.sqrt(ln2)
    lo = int(min(x0, x1) - max(r0, r1) - 3)
    hi = int(max(x0, x1) + max(r0, r1) + 3)
    top = int(min(y0, y1) - max(r0, r1) - 3)
    bot = int(max(y0, y1) + max(r0, r1) + 3)
    for y in range(top, bot + 1):
        for x in range(lo, hi + 1):
            t = max(0.0, min(1.0, ((x - x0) * dx + (y - y0) * dy) / ln2))
            cx, cy = x0 + dx * t, y0 + dy * t
            d = math.hypot(x - cx, y - cy)
            r = r0 + (r1 - r0) * t
            if d > r + 1.0:
                continue
            if d > r - 0.35:
                ch = "d"                       # outline
            else:
                k = -((x - cx) * (-dy) + (y - cy) * dx) / (ln * max(r, 0.8))   # +1 top, -1 bottom
                ch = "H" if k > 0.3 and not far else ("g" if k < -0.35 and not far else "h")
            r0c, g0c, b0c = COL[ch]
            px[y, x] = (r0c, g0c, b0c, 255)


def _boot(px: np.ndarray, ax: float, ay: float, rot: float = 0) -> None:
    """Paste the boot with its ankle at (ax, ay), turned rot degrees clockwise (0 = toe forward,
    90 = toe down, -90 = toe up, 180 = toe back)."""
    r = math.radians(rot)
    c, s = math.cos(r), math.sin(r)
    # Snap the ankle to the pixel grid once, then offset every boot pixel from it with one
    # rounding rule, so the stamp never opens a 1 px gap in the middle.
    ax0, ay0 = math.floor(ax + 0.5), math.floor(ay + 0.5)
    for ly, row in enumerate(KICK_BOOT):
        for lx, ch in enumerate(row):
            if ch == ".":
                continue
            dx, dy = lx - BOOT_AX, ly - BOOT_AY
            x = int(ax0 + math.floor(dx * c - dy * s + 0.5))
            y = int(ay0 + math.floor(dx * s + dy * c + 0.5))
            rr, gg, bb = COL[ch]
            px[y, x] = (rr, gg, bb, 255)


def _polar(start: tuple[float, float], length: float, deg: float) -> tuple[float, float]:
    """The point length away from start. 0 degrees is straight down, 90 is toward the foe."""
    r = math.radians(deg)
    return start[0] + length * math.sin(r), start[1] + length * math.cos(r)


def _draw_leg(px: np.ndarray, hip, knee, ankle, boot: float, far: bool = False) -> None:
    _kick_limb(px, hip[0], hip[1], knee[0], knee[1], 3.2, 2.5, far)     # thigh
    _kick_limb(px, knee[0], knee[1], ankle[0], ankle[1], 2.5, 1.8, far) # shin
    _boot(px, ankle[0], ankle[1], boot)


def _support_knee(hip, ankle, facing: int):
    """Two-bone IK for the standing leg: the knee always bends the way the fighter faces."""
    dx, dy = ankle[0] - hip[0], ankle[1] - hip[1]
    d0 = math.hypot(dx, dy) or 1.0
    d = min(d0, (THIGH + SHIN) * 0.995)
    ux, uy = dx / d0, dy / d0
    ankle = (hip[0] + ux * d, hip[1] + uy * d)
    a = (THIGH * THIGH - SHIN * SHIN + d * d) / (2 * d)
    h = math.sqrt(max(0.0, THIGH * THIGH - a * a))
    kx, ky = hip[0] + ux * a + uy * h * facing, hip[1] + uy * a - ux * h * facing
    return (kx, ky), ankle


def _upper_body(clean: dict, dx: int, dy: int, lean: float, flip: bool) -> np.ndarray:
    """Idle head, arms and torso down to the sash. lean shears the top of the body by that many
    pixels (negative = away from the foe); dx and dy move the whole upper body."""
    src = clean[("idle", 0)].copy()
    src[66:100, :] = 0                      # drop the wide idle hips and legs
    if flip:
        src = src[:, ::-1]
    out = np.zeros_like(src)
    top = 43
    for y in range(top, 66):
        sx = dx + int(math.floor(lean * (65 - y) / (65 - top) + 0.5))
        for x in np.nonzero(src[y, :, 3])[0]:
            out[y + dy, x + sx] = src[y, x]
    return out


def _pose(clean: dict, kick: tuple, support=None, other=None, dx: int = 0, rise: int = 0,
          lean: float = 0, flip: bool = False) -> np.ndarray:
    """One kick frame.
    kick    (thigh angle, shin angle, boot turn) of the kicking leg, angles as in _polar.
    support ankle x of the standing leg; its foot is planted on the ground.
    other   (thigh, shin, boot) of the second leg in a jump, instead of support.
    rise    pixels the hips move up from idle height (negative = crouch, large = airborne)."""
    hip_y = HIP_Y - rise
    mid = (125 - WAIST_X if flip else WAIST_X) + dx
    hip_k, hip_s = (mid + 3, hip_y), (mid - 3, hip_y)
    facing = -1 if flip else 1
    px = np.zeros_like(clean[("idle", 0)])

    # Far leg first, so the pelvis and the kicking leg sit over it.
    if other is None:
        knee, ankle = _support_knee(hip_s, (support, GROUND_ANKLE), facing)
        _draw_leg(px, hip_s, knee, ankle, 180 if flip else 0, far=True)
    else:
        knee = _polar(hip_s, THIGH, other[0])
        _draw_leg(px, hip_s, knee, _polar(knee, SHIN, other[1]), other[2], far=True)

    _kick_limb(px, hip_s[0], hip_y - 0.5, hip_k[0], hip_y - 0.5, 3.4, 3.4)   # pelvis
    body = _upper_body(clean, dx, -rise, lean, flip)
    solid = body[:, :, 3] > 0
    px[solid] = body[solid]

    knee = _polar(hip_k, THIGH, kick[0])
    ankle = _polar(knee, SHIN, kick[1])
    if ankle[1] > GROUND_ANKLE:             # the kicking foot never goes through the floor
        knee, ankle = _support_knee(hip_k, (ankle[0], GROUND_ANKLE), facing)
    _draw_leg(px, hip_k, knee, ankle, kick[2] if ankle[1] < GROUND_ANKLE else 0)

    # Sash knot and a short hanging flap cover the joint between torso and legs.
    for row, (lo, hi) in enumerate([(-4, 4), (-4, 4), (-2, 2), (-2, 1), (-1, 1), (-1, 0)]):
        for x in range(mid + lo, mid + hi + 1):
            ch = "M" if x < mid + hi - 1 and row > 0 else "m"
            rr, gg, bb = COL[ch]
            px[hip_y - 2 + row, x] = (rr, gg, bb, 255)
    return px


# Each kick has 5 frames: chamber, extend, hit (key, frame 2), retract, set down.

def kick_low_frames(clean: dict) -> list[np.ndarray]:
    """LOW KICK: the front leg snaps out low in front, at shin height."""
    return [
        _pose(clean, (45, -10, 20), 60, rise=3),
        _pose(clean, (48, 35, 10), 59, rise=3, lean=-1),
        _pose(clean, (50, 52, 0), 59, rise=3, lean=-2),
        _pose(clean, (46, 30, 10), 59, rise=3, lean=-1),
        _pose(clean, (35, -5, 15), 60, rise=2),
    ]


def kick_high_frames(clean: dict) -> list[np.ndarray]:
    """HIGH KICK: the front leg swings up to head height, the body leans back to balance."""
    return [
        _pose(clean, (95, 10, 40), 61, rise=4, lean=-2),
        _pose(clean, (120, 100, -35), 60, rise=5, lean=-5),
        _pose(clean, (132, 132, -55), 60, rise=5, lean=-7),
        _pose(clean, (115, 85, -30), 60, rise=5, lean=-4),
        _pose(clean, (60, -15, 25), 60, rise=3, lean=-1),
    ]


def kick_front_frames(clean: dict) -> list[np.ndarray]:
    """FRONT KICK: a straight snap kick forward at waist height."""
    return [
        _pose(clean, (90, -15, 25), 61, rise=4, lean=-1),
        _pose(clean, (92, 65, 0), 60, rise=5, lean=-3),
        _pose(clean, (93, 93, -15), 60, rise=5, lean=-4),
        _pose(clean, (90, 40, 5), 60, rise=5, lean=-2),
        _pose(clean, (50, -15, 20), 60, rise=3),
    ]


def kick_knee_frames(clean: dict) -> list[np.ndarray]:
    """KNEE KICK: a quick close knee from the front leg, the boot tucked under."""
    return [
        _pose(clean, (50, -20, 45), 61, rise=3),
        _pose(clean, (78, -35, 55), 61, dx=1, rise=4, lean=-1),
        _pose(clean, (95, -35, 60), 62, dx=2, rise=4, lean=-2),
        _pose(clean, (75, -30, 50), 61, dx=1, rise=4, lean=-1),
        _pose(clean, (40, -15, 25), 60, rise=2),
    ]


def kick_highknee_frames(clean: dict) -> list[np.ndarray]:
    """HIGH KNEE KICK: the knee drives up to chest height, the boot tucked under."""
    return [
        _pose(clean, (70, -20, 45), 61, rise=3),
        _pose(clean, (105, -20, 55), 61, dx=1, rise=5, lean=-2),
        _pose(clean, (128, -15, 60), 62, dx=2, rise=6, lean=-3),
        _pose(clean, (100, -20, 50), 61, dx=1, rise=5, lean=-2),
        _pose(clean, (45, -15, 25), 60, rise=2),
    ]


def kick_sweep_frames(clean: dict) -> list[np.ndarray]:
    """SWEEP KICK: a deep crouch, the front leg sweeps low along the ground in front."""
    return [
        _pose(clean, (70, 0, 10), 58, rise=-2, lean=1),
        _pose(clean, (68, 68, 0), 57, rise=-5, lean=2),
        _pose(clean, (64, 77, 0), 57, rise=-5, lean=3),
        _pose(clean, (68, 68, 0), 58, rise=-4, lean=2),
        _pose(clean, (60, 5, 10), 59, rise=-1),
    ]


def kick_back_frames(clean: dict) -> list[np.ndarray]:
    """BACK KICK: the fighter turns away and drives the heel back at the foe."""
    return [
        _pose(clean, (-30, 70, 100), 59, rise=4, lean=-2, flip=True),
        _pose(clean, (55, 90, 95), 58, rise=5, lean=-5, flip=True),
        _pose(clean, (100, 100, 85), 58, rise=5, lean=-7, flip=True),
        _pose(clean, (65, 90, 95), 58, rise=5, lean=-4, flip=True),
        _pose(clean, (-10, 50, 110), 60, rise=3, lean=-1, flip=True),
    ]


def kick_frontjump_frames(clean: dict) -> list[np.ndarray]:
    """FRONT JUMP KICK: a jump forward with the front leg extended in the air."""
    return [
        _pose(clean, (50, -10, 20), 59, rise=-2, lean=2),
        _pose(clean, (90, -10, 30), other=(40, -60, 70), rise=9),
        _pose(clean, (96, 96, -10), other=(55, -70, 75), dx=1, rise=12, lean=-4),
        _pose(clean, (85, 45, 10), other=(35, -45, 60), dx=1, rise=8, lean=-2),
        _pose(clean, (35, -10, 0), 59, rise=-1, lean=1),
    ]


def kick_shortjump_frames(clean: dict) -> list[np.ndarray]:
    """SHORT JUMP KICK: a small hop with a quick snap kick forward."""
    return [
        _pose(clean, (45, -10, 20), 59, rise=-1, lean=1),
        _pose(clean, (80, -5, 30), other=(30, -50, 60), rise=6),
        _pose(clean, (85, 82, -10), other=(35, -55, 65), dx=1, rise=8, lean=-2),
        _pose(clean, (75, 20, 15), other=(25, -40, 50), dx=1, rise=5, lean=-1),
        _pose(clean, (35, -10, 0), 59),
    ]


def kick_spinjump_frames(clean: dict) -> list[np.ndarray]:
    """SPINNING JUMP KICK: a jump with a half turn, the leg whips high across the front."""
    return [
        _pose(clean, (50, -10, 20), 59, rise=-2, lean=2),
        _pose(clean, (50, 20, 60), other=(-35, 45, 150), rise=9, lean=-2, flip=True),
        _pose(clean, (115, 115, 70), other=(-45, 50, 150), rise=12, lean=-6, flip=True),
        _pose(clean, (80, 75, 80), other=(-30, 35, 140), rise=8, lean=-3, flip=True),
        _pose(clean, (35, -10, 0), 59, rise=-1),
    ]


# ---------------------------------------------------------------------
# EARTH element
# ---------------------------------------------------------------------

# Pack colour -> earth tone, one entry per letter of COL. Same shading order: the
# figure keeps its 37-colour ramp, moved to clay skin, moss green hair and trim,
# and stone grey cloth. tools/benderz_frames.py applies this to every earth frame.
EARTH_COL = {
    "k": (0x08, 0x0E, 0x0B), "K": (0x0B, 0x14, 0x10), "d": (0x13, 0x1D, 0x17),  # hair, outline: deep moss
    "D": (0x16, 0x21, 0x1B), "h": (0x18, 0x24, 0x1C), "g": (0x1F, 0x2E, 0x24),
    "G": (0x28, 0x38, 0x2B), "H": (0x32, 0x44, 0x32),
    "m": (0x37, 0x4D, 0x25), "M": (0x43, 0x5C, 0x2C), "n": (0x55, 0x70, 0x33),  # sash and trim: moss green
    "N": (0x6D, 0x8C, 0x3E),
    "c": (0x69, 0x62, 0x54), "C": (0x89, 0x7F, 0x6D),                            # cloth wraps: stone grey
    "s": (0x78, 0x52, 0x3C), "S": (0x80, 0x58, 0x40), "t": (0x84, 0x5C, 0x44),  # skin: clay and ochre
    "T": (0x8C, 0x62, 0x48), "u": (0x92, 0x67, 0x4C), "U": (0x9E, 0x70, 0x52),
    "v": (0xA2, 0x74, 0x54), "w": (0xA8, 0x7A, 0x58), "W": (0xAC, 0x7F, 0x5C),
    "x": (0xB8, 0x88, 0x64), "y": (0xBC, 0x8E, 0x6A), "z": (0xBE, 0x90, 0x6C),
    "1": (0xC0, 0x92, 0x6E), "2": (0xC0, 0x90, 0x6C), "3": (0xC4, 0x94, 0x70),
    "4": (0xCC, 0x9C, 0x76), "5": (0xD0, 0xA0, 0x7A), "6": (0xDA, 0xAC, 0x84),
    "7": (0xE4, 0xB8, 0x90), "8": (0xE8, 0xBC, 0x94), "9": (0xF0, 0xC4, 0x9C),
    "A": (0xF8, 0xD0, 0xAA), "B": (0xFF, 0xF4, 0xE0),
}


def earth_recolour(px: np.ndarray) -> np.ndarray:
    """Swap every pack colour for its earth tone. Effect colours (ECOL) stay as they are."""
    out = px.copy()
    opaque = out[:, :, 3] > 0
    rgb = out[:, :, :3]
    for letter, (r, g, b) in COL.items():
        er, eg, eb = EARTH_COL[letter]
        m = opaque & (rgb[:, :, 0] == r) & (rgb[:, :, 1] == g) & (rgb[:, :, 2] == b)
        out[m, 0] = er
        out[m, 1] = eg
        out[m, 2] = eb
    return out


def _rand(x: int, y: int, seed: int = 0) -> float:
    """Stable hash in 0..1, so every build gives the same pixels."""
    n = (x * 374761393 + y * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def _put(px: np.ndarray, x: int, y: int, ch: str, pal: dict | None = None) -> None:
    x, y = int(round(x)), int(round(y))
    if 0 <= y < px.shape[0] and 0 <= x < px.shape[1]:
        r, g, b = (ECOL if pal is None else pal)[ch]
        px[y, x] = (r, g, b, 255)


def rock(px: np.ndarray, cx: float, cy: float, rx: float, ry: float, seed: int = 0,
         moss: float = 0.0, crack: bool = True) -> None:
    """Chunky boulder: lit from the top left, dark outline, optional moss and a crack."""
    def inside(u: float, v: float) -> bool:
        jag = 0.22 * (_rand(int((cx + u * rx) * 1.3), int((cy + v * ry) * 1.3), seed) - 0.5)
        return (u * u + v * v) ** 0.5 <= 1.0 + jag

    for y in range(int(cy - ry - 2), int(cy + ry + 3)):
        for x in range(int(cx - rx - 2), int(cx + rx + 3)):
            u, v = (x - cx) / rx, (y - cy) / ry
            if not inside(u, v):
                continue
            edge = any(not inside(((x + dx) - cx) / rx, ((y + dy) - cy) / ry) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge:
                _put(px, x, y, "P")
                continue
            s = -0.55 * u - 0.83 * v          # light from the top left, about -1..1
            if s > 0.58:
                ch = "Y"
            elif s > 0.28:
                ch = "L"
            elif s > -0.05:
                ch = "o"
            elif s > -0.42:
                ch = "O"
            else:
                ch = "p"
            if moss and v > -0.55 and _rand(x, y, seed + 7) < moss:
                ch = "R" if s < 0.1 else ("r" if s < 0.5 else "E")
            if crack and rx >= 4 and abs((u * 0.8 + v * 0.5) - 0.42 + 0.14 * (_rand(y, 3, seed + 11) - 0.5)) < 0.07:
                ch = "P"                       # a fissure across the lower right face
            _put(px, x, y, ch)


def puff(px: np.ndarray, cx: float, cy: float, rx: float, ry: float, seed: int = 0) -> None:
    """Soft dust cloud: pale top, shaded base, broken dithered edge."""
    def inside(x: float, y: float) -> bool:
        u, v = (x - cx) / rx, (y - cy) / ry
        return (u * u + v * v) ** 0.5 <= 1.0 + 0.25 * (_rand(int(x), int(y), seed) - 0.5)

    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            if not inside(x, y):
                continue
            edge = any(not inside(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge and _rand(x, y, seed + 3) < 0.45:
                continue
            s = -0.55 * (x - cx) / rx - 0.83 * (y - cy) / ry
            ch = "J" if s > 0.42 else ("I" if s > -0.3 else "Q")
            if _rand(x, y, seed + 5) < 0.08:
                ch = "Q" if ch == "I" else "I"
            _put(px, x, y, ch)


def spike(px: np.ndarray, xc: float, base_y: int, h: int, half_w: float,
          seed: int = 0, clip_h: int | None = None) -> None:
    """Jagged stone shard that rises from base_y: wide base, sharp tip.
    clip_h shows only that many px, so the shard looks cut off while it pushes out."""
    show = h if clip_h is None else max(1, min(h, clip_h))
    top = base_y - show + 1
    for y in range(top, base_y + 1):
        k = base_y - y                                   # 0 at the ground, h-1 at the tip
        f = 1.0 - k / h                                  # 1 at the base, 0 at the tip
        band = k // 4
        w = half_w * (f ** 0.55)
        w += 1.1 * (_rand(band, 1, seed) - 0.5)          # rough sides, in steps
        if _rand(band, 2, seed) < 0.30:
            w -= 1.4                                     # a notch bitten out of the side
        w = max(0.0, w)
        xa, xb = int(round(xc - w)), int(round(xc + w))
        for x in range(xa, xb + 1):
            if x == xa or x == xb or y == top:
                ch = "P"
            else:
                rel = (x - xa) / max(1, xb - xa)
                if rel < 0.30:
                    ch = "L"
                elif rel < 0.58:
                    ch = "o"
                elif rel < 0.82:
                    ch = "O"
                else:
                    ch = "p"
                if y <= top + 2 and rel < 0.45:
                    ch = "Y"                           # lit facet near the tip
                if abs(rel - 0.58) < 0.06 and k > 3:
                    ch = "p"                           # ridge between lit and shaded faces
                if k < 8 and _rand(x, y, seed + 9) < 0.36:
                    ch = "R" if rel > 0.5 else "r"    # moss at the base
                elif k > 5 and _rand(x, y, seed + 13) < 0.05:
                    ch = "P"                           # dark pit
            _put(px, x, y, ch)


def wall(px: np.ndarray, blocks: list[tuple[int, int, int]], ground_y: int,
         clip_top: int | None = None, seed: int = 0) -> None:
    """Stone wall from jagged blocks [(x0, x1, top_y), ...] down to the ground."""
    x0, x1 = blocks[0][0], blocks[-1][1]
    for x in range(x0, x1 + 1):
        bx0, bx1, btop = next(b for b in blocks if b[0] <= x <= b[1])
        jag = int(round(2 * (_rand(x // 2, 0, seed) - 0.5))) if bx0 < x < bx1 else 1
        top = btop + jag
        for y in range(top, ground_y + 1):
            if clip_top is not None and y < clip_top:
                continue
            if y == top or y == ground_y or x == x0 or x == x1 or (clip_top is not None and y == clip_top):
                ch = "P"
            else:
                rel = (x - x0) / (x1 - x0)
                if rel < 0.10:
                    ch = "L"
                elif rel < 0.26:
                    ch = "o"
                elif rel < 0.74:
                    ch = "O"
                else:
                    ch = "p"
                if y == top + 1 and rel < 0.26:
                    ch = "Y"
                if y in (46, 55, 64, 73) and _rand(x, y, seed + 1) < 0.72 and rel > 0.10:
                    ch = "P"                       # broken strata lines
                if x == bx1 and y > top + 2 and _rand(y // 3, 2, seed) < 0.7 and y not in (46, 55, 64, 73):
                    ch = "P"                       # joint between blocks
                if y > 68 and _rand(x, y, seed + 5) < 0.32:
                    ch = "r" if rel < 0.5 else "R"    # moss at the base
                elif y <= 44 and _rand(x, y, seed + 6) < 0.18 and rel < 0.6:
                    ch = "r"                       # moss on the top blocks
            _put(px, x, y, ch)


def crack(px: np.ndarray, x_from: int, x_to: int, y_base: int, seed: int = 0,
          depth: int = 3, sparse: float = 0.0) -> None:
    """Jagged ground crack around row y_base, from x_from to x_to, with grit on the lip."""
    step = 1 if x_to >= x_from else -1
    y = y_base
    for x in range(x_from, x_to + 1 if step > 0 else x_to - 1, step):
        r = _rand(x, 7, seed)
        if r < 0.30:
            y += 1
        elif r > 0.72:
            y -= 1
        y = max(y_base - 1, min(y_base + depth, y))
        if sparse and _rand(x, y_base, seed + 3) < sparse:
            continue
        _put(px, x, y, "P")
        if y > y_base - 1 and _rand(x, 9, seed + 2) < 0.4:
            _put(px, x, y - 1, "p")               # lit lip above the crack
        if _rand(x, 11, seed + 4) < 0.18 and x % 3 == 0:
            _put(px, x, y + 1, "O")               # broken grit below


def earth1_frames(clean: dict) -> list[np.ndarray]:
    """EARTH 1 STONE FIST: dash lunge; a rock gauntlet grows on the front fist and lands."""
    out = []
    px = clean[("attack3", 0)].copy()                  # f0: rock gathers on the open hand
    rock(px, 83, 61, 5.5, 5.0, seed=11, moss=0.25, crack=False)
    out.append(px)
    px = clean[("attack3", 1)].copy()                  # f1: gauntlet half grown, first chip
    rock(px, 84, 60, 8.0, 7.5, seed=12, moss=0.22)
    rock(px, 95, 53, 2.2, 2.0, seed=13)
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f2: full gauntlet, heavy punch (key)
    rock(px, 86, 60, 10.5, 9.5, seed=14, moss=0.20)
    puff(px, 76, 81, 6, 2.5, seed=15)                  # dust kicked up by the lunge
    for cx, cy, r in ((100, 49, 2.6), (103, 58, 2.0), (97, 72, 2.2)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = clean[("attack3", 3)].copy()                  # f3: chips spread further
    rock(px, 86, 60, 10.5, 9.5, seed=14, moss=0.20)
    puff(px, 78, 82, 8, 2.5, seed=16)
    for cx, cy, r in ((105, 45, 2.4), (110, 55, 1.8), (106, 68, 2.0), (112, 73, 1.4)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f4: pull back, gauntlet shrinks, last chips
    rock(px, 84, 61, 8.5, 8.0, seed=12, moss=0.22)
    for cx, cy, r in ((107, 52, 1.6), (108, 70, 1.3), (99, 77, 1.5)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    return out


def earth2_frames(clean: dict) -> list[np.ndarray]:
    """EARTH 2 ROCK WALL: guard behind a stone slab that pushes up from the ground."""
    guard = block_frames(clean)                        # A B A B
    a_pose, b_pose = guard[0], guard[1]
    blocks = [(84, 91, 39), (92, 99, 33), (100, 108, 41)]
    ground = 82
    out = []
    px = a_pose.copy()                                 # f0: slab pushes up, dust at the base
    wall(px, blocks, ground, clip_top=60, seed=21)
    for cx, cy, rx, ry, sd in ((88, 81, 6, 3.5, 22), (104, 80, 7, 4.0, 23), (96, 83, 9, 3.0, 24)):
        puff(px, cx, cy, rx, ry, seed=sd)
    out.append(px)
    px = b_pose.copy()                                 # f1: slab full, dust kicks out both sides (key)
    wall(px, blocks, ground, seed=21)
    for cx, cy, rx, ry, sd in ((81, 80, 5, 3.5, 25), (110, 79, 6, 4.0, 26), (97, 84, 12, 2.5, 27)):
        puff(px, cx, cy, rx, ry, seed=sd)
    for cx, cy, r in ((86, 50, 1.6), (112, 66, 1.8), (114, 74, 1.4)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = b_pose.copy()                                 # f2: slab holds, a little grit drops
    wall(px, blocks, ground, seed=21)
    for cx, cy, rx, ry, sd in ((112, 72, 4, 3.0, 28), (83, 79, 4, 2.5, 29)):
        puff(px, cx, cy, rx, ry, seed=sd)
    for cx, cy, r in ((91, 29, 1.5), (113, 62, 1.3)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = a_pose.copy()                                 # f3: dust gone, slab stays
    wall(px, blocks, ground, seed=21)
    out.append(px)
    return out


def earth3_frames(clean: dict) -> list[np.ndarray]:
    """EARTH 3 QUAKE STOMP: a crouch slam sends cracks, dust and stones along the ground."""
    pre, slam = clean[("attack2", 1)], clean[("attack2", 0)]
    ground = 83
    out = []
    px = pre.copy()                                    # f0: crouch and brace, light dust at the feet
    for cx, cy, rx, ry, sd in ((50, 82, 5, 2.5, 31), (85, 82, 5, 2.5, 32)):
        puff(px, cx, cy, rx, ry, seed=sd)
    out.append(px)
    px = slam.copy()                                   # f1: the slam lands, cracks start
    crack(px, 42, 96, ground, seed=33, depth=3)
    for cx, cy, rx, ry, sd in ((42, 80, 7, 4.5, 34), (95, 79, 7, 5.0, 35), (68, 84, 10, 2.5, 36)):
        puff(px, cx, cy, rx, ry, seed=sd)
    for cx, cy, r in ((36, 74, 2.4), (101, 73, 2.4), (46, 78, 1.8)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = slam.copy()                                   # f2: cracks reach out, stones fly higher (key)
    crack(px, 28, 110, ground, seed=37, depth=3)
    for cx, cy, rx, ry, sd in ((36, 77, 9, 6.0, 38), (102, 76, 9, 6.5, 39), (68, 85, 13, 2.5, 40)):
        puff(px, cx, cy, rx, ry, seed=sd)
    for cx, cy, r in ((30, 66, 2.6), (108, 64, 2.8), (40, 72, 2.0), (99, 70, 2.0), (22, 76, 1.6)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = pre.copy()                                    # f3: cracks fade, dust drifts, stones drop
    crack(px, 32, 106, ground, seed=41, depth=3, sparse=0.35)
    for cx, cy, rx, ry, sd in ((38, 80, 7, 4.0, 42), (100, 79, 7, 4.0, 43)):
        puff(px, cx, cy, rx, ry, seed=sd)
    for cx, cy, r in ((34, 74, 2.0), (104, 72, 2.0), (92, 77, 1.6)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = pre.copy()                                    # f4: last cracks and low dust
    crack(px, 42, 96, ground, seed=45, depth=2, sparse=0.5)
    for cx, cy, rx, ry, sd in ((40, 82, 5, 2.5, 46), (98, 82, 5, 2.5, 47)):
        puff(px, cx, cy, rx, ry, seed=sd)
    out.append(px)
    return out


# Earth spikes: (centre x, full height, half width). In front of the fighter, faces right.
SPIKES = [(91, 26, 5.5), (102, 38, 7.0), (113, 22, 5.0)]


def earth4_frames(clean: dict) -> list[np.ndarray]:
    """EARTH 4 EARTH SPIKES: three stone pillars burst from the ground in front."""
    gather, lift, slam = clean[("attack2", 2)], clean[("attack2", 1)], clean[("attack2", 0)]
    ground = 82

    def spikes(px: np.ndarray, frac: float, seed: int) -> None:
        for i, (xc, h, hw) in enumerate(SPIKES):
            spike(px, xc, ground, h, hw, seed=seed + i * 17, clip_h=max(1, int(round(h * frac))))

    out = []
    px = gather.copy()                                 # f0: the ground heaves, dust and small chips
    for cx, cy, rx, ry, sd in ((92, 82, 8, 3.0, 51), (106, 83, 8, 3.5, 52), (99, 80, 6, 3.0, 53)):
        puff(px, cx, cy, rx, ry, seed=sd)
    for cx, cy, r in ((85, 79, 1.6), (100, 75, 1.8), (116, 80, 1.5)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = lift.copy()                                   # f1: shards push halfway out
    spikes(px, 0.45, 54)
    for cx, cy, rx, ry, sd in ((87, 83, 7, 3.0, 57), (106, 84, 9, 3.5, 58), (117, 82, 4, 2.5, 59)):
        puff(px, cx, cy, rx, ry, seed=sd)
    out.append(px)
    px = slam.copy()                                   # f2: full shards, dust at the base (key)
    spikes(px, 1.0, 60)
    for cx, cy, rx, ry, sd in ((86, 83, 7, 3.0, 61), (106, 84, 10, 3.5, 62), (118, 82, 4, 2.5, 63)):
        puff(px, cx, cy, rx, ry, seed=sd)
    for cx, cy, r in ((96, 48, 1.8), (111, 48, 2.0), (116, 64, 1.6), (88, 60, 1.5)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = slam.copy()                                   # f3: shards hold, grit falls
    spikes(px, 1.0, 60)
    puff(px, 106, 84, 8, 3.0, seed=65)
    for cx, cy, r in ((90, 68, 1.6), (113, 56, 1.8), (99, 74, 1.5), (118, 70, 1.3)):
        rock(px, cx, cy, r, r, seed=cx)
    out.append(px)
    px = lift.copy()                                   # f4: shards sink, dust at the base
    spikes(px, 0.3, 68)
    for cx, cy, rx, ry, sd in ((93, 83, 8, 3.0, 69), (110, 83, 7, 3.0, 70)):
        puff(px, cx, cy, rx, ry, seed=sd)
    out.append(px)
    return out


# ---------------------------------------------------------------------
# FIRE element
# ---------------------------------------------------------------------

# Fire element effect colours: blobby cartoon flames. Deep red-brown outline,
# red-orange rim, orange body, amber light band, yellow core, white-hot glint,
# loose square embers, and two greys for smoke. New colours, not fighter tones.
FCOL = {
    "k": (0x5A, 0x1E, 0x16), "R": (0xC0, 0x38, 0x1C), "O": (0xF2, 0x78, 0x2C),
    "Y": (0xFF, 0xAC, 0x38), "y": (0xFF, 0xDC, 0x5C), "w": (0xFF, 0xF6, 0xC0),
    "S": (0xFF, 0x9C, 0x44), "s": (0x5C, 0x44, 0x40), "g": (0xA0, 0x88, 0x78),
}

# Pack colour -> fire tone, one entry per letter of COL. Same shading order: hair
# and outline to charred brown, sash and trim to ember red, cloth wraps to warm
# charcoal, skin to warm sunlit tones.
FIRE_COL = {
    "k": (0x14, 0x09, 0x08), "K": (0x1A, 0x0B, 0x09), "d": (0x26, 0x11, 0x0D),  # hair, outline: charred brown
    "D": (0x2A, 0x13, 0x0E), "h": (0x2E, 0x15, 0x10), "g": (0x3E, 0x1C, 0x14),
    "G": (0x4C, 0x22, 0x18), "H": (0x5C, 0x2A, 0x1C),
    "m": (0x62, 0x19, 0x11), "M": (0x7A, 0x1F, 0x14), "n": (0x98, 0x28, 0x17),  # sash and trim: ember red
    "N": (0xB8, 0x34, 0x1A),
    "c": (0x5C, 0x48, 0x42), "C": (0x80, 0x64, 0x58),                            # cloth wraps: warm charcoal
    "s": (0x82, 0x4C, 0x34), "S": (0x8E, 0x54, 0x3A), "t": (0x94, 0x58, 0x3C),  # skin: warm and sunlit
    "T": (0x9E, 0x60, 0x42), "u": (0xA8, 0x68, 0x48), "U": (0xB4, 0x72, 0x4E),
    "v": (0xBC, 0x7A, 0x54), "w": (0xC4, 0x82, 0x5A), "W": (0xCA, 0x88, 0x60),
    "x": (0xD6, 0x94, 0x6A), "y": (0xDC, 0x9C, 0x72), "z": (0xDE, 0x9E, 0x74),
    "1": (0xE0, 0xA0, 0x76), "2": (0xDE, 0x9C, 0x72), "3": (0xE4, 0xA4, 0x7A),
    "4": (0xEA, 0xAE, 0x84), "5": (0xEE, 0xB4, 0x8A), "6": (0xF4, 0xC0, 0x94),
    "7": (0xFA, 0xCC, 0x9E), "8": (0xFC, 0xD2, 0xA4), "9": (0xFF, 0xDA, 0xAE),
    "A": (0xFF, 0xE2, 0xBA), "B": (0xFF, 0xF8, 0xE8),
}


def fire_recolour(px: np.ndarray) -> np.ndarray:
    """Swap every pack colour for its fire tone. Effect colours (FCOL) stay as they are."""
    out = px.copy()
    opaque = out[:, :, 3] > 0
    rgb = out[:, :, :3]
    for letter, (r, g, b) in COL.items():
        er, eg, eb = FIRE_COL[letter]
        m = opaque & (rgb[:, :, 0] == r) & (rgb[:, :, 1] == g) & (rgb[:, :, 2] == b)
        out[m, 0] = er
        out[m, 1] = eg
        out[m, 2] = eb
    return out


def _fire_put(px: np.ndarray, x: int, y: int, ch: str) -> None:
    if 0 <= y < px.shape[0] and 0 <= x < px.shape[1]:
        r, g, b = FCOL[ch]
        px[y, x] = (r, g, b, 255)


def _fire_band(d: float, hot: float) -> str:
    """Flame colour for a normalised radius d (0 centre .. 1 edge) and heat."""
    if d > 0.86:
        return "R"
    if d > 0.64:
        return "O"
    if d > 0.42:
        return "Y" if hot > 0.82 else "O"
    if d > 0.18:
        return "y" if hot > 0.72 else ("Y" if hot > 0.5 else "O")
    return "w" if hot > 1.12 else ("y" if hot > 0.55 else "Y")


def _lobe(px: np.ndarray, cx: float, cy: float, rx: float, ry: float, seed: int = 0,
          hot: float = 1.0, outline: bool = True, y_lo: int | None = None) -> None:
    """One round puff of flame: concentric hard bands (orange, amber, yellow core)
    with a 1 px dark outline. y_lo cuts off rows above that line (for growing flames)."""
    if rx < 0.8 or ry < 0.8:
        return
    ph = (seed % 97) * 0.37
    inside = set()
    for y in range(int(math.floor(cy - ry - 2)), int(math.ceil(cy + ry + 2))):
        for x in range(int(math.floor(cx - rx - 2)), int(math.ceil(cx + rx + 2))):
            u, v = (x - cx) / rx, (y - cy) / ry
            ang = math.atan2(v, u)
            lim = 1.0 + 0.10 * math.sin(3.0 * ang + ph)
            if math.hypot(u, v) <= lim:
                inside.add((x, y))
    for (x, y) in inside:
        if outline:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                n = (x + dx, y + dy)
                if n not in inside and (y_lo is None or n[1] >= y_lo):
                    _fire_put(px, n[0], n[1], "k")
    for (x, y) in inside:
        if y_lo is not None and y < y_lo:
            continue
        u, v = (x - cx) / rx, (y - cy) / ry
        # the hot core sits low in the puff, like a flame seen from the side
        d = math.hypot(u, (v + 0.22) / 1.12)
        _fire_put(px, x, y, _fire_band(d, hot))
    if rx >= 3.0 and outline and (y_lo is None or cy - ry * 0.35 >= y_lo):
        _fire_put(px, int(round(cx - rx * 0.30)), int(round(cy - ry * 0.36)), "w")


def flame(px: np.ndarray, cx: float, base_y: int, h: int, half_w: float,
          seed: int = 0, sway: float = 0.0, clip_h: int | None = None,
          curl: float = 0.0) -> None:
    """One cartoon flame: stacked round puffs, widest at the base, tapering to a
    small tip puff that leans with sway/curl. clip_h shows only the lowest part."""
    y_lo = None if clip_h is None else int(base_y - max(1, min(h, clip_h)) + 1)
    if h < 8:
        _lobe(px, cx + sway * 0.3, base_y - h * 0.46, half_w * 0.92, h * 0.52 + 0.6, seed, 1.0,
              True, y_lo)
        return
    _lobe(px, cx + sway * 0.15, base_y - h * 0.30, half_w, h * 0.32 + 0.6, seed, 1.0, True, y_lo)
    _lobe(px, cx + sway * 0.55 + curl * 0.25, base_y - h * 0.62, half_w * 0.72, h * 0.27 + 0.6,
          seed + 7, 1.02, True, y_lo)
    _lobe(px, cx + sway * 0.95 + curl * 0.65, base_y - h * 0.88, half_w * 0.46, h * 0.20 + 0.6,
          seed + 13, 1.06, True, y_lo)
    _lobe(px, cx + sway * 1.25 + curl * 1.10, base_y - h * 1.08, half_w * 0.27, half_w * 0.30,
          seed + 19, 1.10, True, y_lo)


def flame_wall(px: np.ndarray, x0: float, x1: float, base_y: int, h: int,
               seed: int = 0, frac: float = 1.0) -> None:
    """Curtain of fire across x0..x1: a low bed of puffs joins the base, with shorter
    back flames and taller front flames, tallest near the middle. frac < 1 shows
    only the lowest part, as the wall rises."""
    span = x1 - x0
    n = max(3, int(span // 10))
    bed_h = max(5, int(round(h * 0.34)))
    step = 4.5
    count = int(span // step) + 1
    for i in range(count):
        bx = x0 + i * step + 0.8
        hh = bed_h * (0.82 + 0.30 * _rand(i, 13, seed))
        clip = None if frac >= 1 else max(2, int(round(hh * min(1.0, frac * 1.5))))
        _lobe(px, bx, base_y - hh * 0.46 * (min(1.0, 0.55 + 0.45 * frac)), 4.4,
              hh * 0.50 * min(1.0, 0.55 + 0.45 * frac) + 0.5, seed + i * 5, 1.0, True,
              None if clip is None else base_y - clip + 1)
    for i in range(n):
        cx = x0 + span * (i + 0.5) / n + 1.6 * (_rand(i, 2, seed) - 0.5)
        peak = 1.0 - abs((i + 0.5) / n - 0.5) * 0.9
        hh = max(6, int(round(h * (0.56 + 0.26 * peak + 0.14 * _rand(i, 1, seed)))))
        clip = None if frac >= 1 else max(2, int(round(hh * frac)))
        flame(px, cx, base_y, hh, 5.6, seed=seed + i * 7,
              sway=2.4 * (_rand(i, 4, seed) - 0.5), curl=2.4 * (_rand(i, 8, seed) - 0.5), clip_h=clip)
    for i in range(n - 1):
        cx = x0 + span * (i + 1.0) / n + 1.6 * (_rand(i, 6, seed) - 0.5)
        peak = 1.0 - abs((i + 1.0) / n - 0.5) * 1.0
        hh = max(7, int(round(h * (0.74 + 0.30 * max(0.0, peak) * (0.7 + 0.3 * _rand(i + 20, 1, seed))))))
        clip = None if frac >= 1 else max(2, int(round(hh * frac)))
        flame(px, cx, base_y, hh, 6.8, seed=seed + i * 11 + 50,
              sway=2.8 * (_rand(i + 20, 4, seed) - 0.5), curl=2.8 * (_rand(i + 20, 8, seed) - 0.5),
              clip_h=clip)


def fire_column(px: np.ndarray, cx: float, base_y: int, h: int, w_base: float, w_top: float,
                seed: int = 0, frac: float = 1.0, twist: float = 1.0) -> None:
    """Twisting pillar of fire: a wide base of puffs that narrows and snakes up,
    with side puffs and a round head puff. frac < 1 shows only the lowest part."""
    show = h if frac >= 1 else max(1, int(round(h * frac)))
    y_lo = None if frac >= 1 else int(base_y - show + 1)
    m = 6
    for i in range(m):
        t = i / (m - 1.0)
        k = 1 if frac >= 1 else max(0.2, min(1.0, frac))
        tt = t * (0.30 + 0.70 * k)
        cy = base_y - h * (0.10 + 0.86 * tt)
        xc = cx + twist * 4.2 * math.sin(tt * 4.4 + 0.5 + (seed % 7) * 0.09) * (0.25 + 0.75 * tt)
        rx = (w_base + (w_top - w_base) * tt) * (1.0 - 0.18 * max(0.0, tt - 0.72) / 0.28)
        ry = max(4.2, h * 0.135) * (1.0 - 0.25 * tt)
        _lobe(px, xc, cy, rx, ry, seed + i * 9, 0.94 + 0.10 * tt, True, y_lo)
    # side puffs near the base and a couple of loose puffs up the column
    for i, (fx_, fy_, rr) in enumerate(((0.62, 0.16, 0.52), (-0.60, 0.20, 0.50), (0.70, 0.44, 0.42),
                                        (-0.66, 0.50, 0.40))):
        cy = base_y - h * fy_
        if frac < 1 and cy < base_y - show + 3:
            continue
        _lobe(px, cx + fx_ * w_base, cy, w_base * rr, w_base * rr * 0.92, seed + 60 + i * 5,
              0.86, True, y_lo)
    if frac >= 1:
        xc = cx + twist * 4.2 * math.sin(1.0 * 4.4 + 0.5 + (seed % 7) * 0.09)
        _lobe(px, xc, base_y - h * 1.01, w_top * 1.15, w_top * 1.15, seed + 77, 1.12, True)


def fireball(px: np.ndarray, cx: float, cy: float, r: float, seed: int = 0,
             tail: int = 0) -> None:
    """Round cartoon fireball: one big puff with a small hot cap, a trail of shrinking
    puffs behind it (left), and loose square embers ahead."""
    for i in range(tail, 0, -1):
        f = i / (tail + 0.8)
        tr = r * (0.86 - 0.56 * f) + 0.6
        tx = cx - r * 0.70 - i * 1.5
        ty = cy + 2.2 * (_rand(i // 2, 3, seed) - 0.5) * f
        _lobe(px, tx, ty, tr, tr * 0.92, seed + i * 13, 0.80, True)
    _lobe(px, cx, cy, r, r * 0.96, seed, 1.0, True)
    if r >= 3.4:
        _lobe(px, cx - r * 0.30, cy - r * 0.34, r * 0.44, r * 0.40, seed + 5, 1.14, False)
    for i in range(3 if r >= 5 else 2):
        ex = cx + r + 1.5 + 2.2 * i + 1.5 * _rand(i, 7, seed)
        ey = cy + (_rand(i, 9, seed) - 0.5) * r * 1.5
        _ember(px, ex, ey, big=(i == 0 and r >= 6))


def _ember(px: np.ndarray, x: float, y: float, big: bool = False) -> None:
    """Loose square ember: a 2x2 (or 3x3) block of orange with a yellow top pixel."""
    xi, yi = int(round(x)), int(round(y))
    if big:
        for dy in range(3):
            for dx in range(3):
                if (dx, dy) in ((0, 0), (2, 0), (0, 2), (2, 2)):
                    continue
                _fire_put(px, xi + dx, yi + dy, "S" if dy else "y")
        _fire_put(px, xi + 1, yi, "w")
    else:
        _fire_put(px, xi, yi, "y")
        _fire_put(px, xi + 1, yi, "S")
        _fire_put(px, xi, yi + 1, "S")
        _fire_put(px, xi + 1, yi + 1, "R")


def spark(px: np.ndarray, x: float, y: float, seed: int = 0, big: bool = False) -> None:
    """Ember fleck thrown off a flame: a small orange block with a yellow top."""
    jx = 1.4 * (_rand(int(round(x)), int(round(y)), seed) - 0.5)
    jy = 1.6 * (_rand(int(round(x)), int(round(y)), seed + 3) - 0.5)
    _ember(px, x + jx, y + jy, big)


def smoke(px: np.ndarray, cx: float, cy: float, rx: float, ry: float, seed: int = 0) -> None:
    """Soft smoke puff: broken grey oval, light on top, dark below."""
    def inside(x: float, y: float) -> bool:
        u, v = (x - cx) / rx, (y - cy) / ry
        return (u * u + v * v) ** 0.5 <= 1.0 + 0.22 * (_rand(int(x), int(y), seed) - 0.5)

    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            if not inside(x, y):
                continue
            edge = any(not inside(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge and _rand(x, y, seed + 3) < 0.5:
                continue
            if _rand(x, y, seed + 5) < 0.12:
                continue
            _fire_put(px, x, y, "g" if y < cy else "s")


def _fire_band_arc(t: float, rel: float) -> str:
    """Arc colour: t 0 tail .. 1 head, rel -1..1 across the stroke (0 centre)."""
    heat = (1.0 - abs(rel)) * (0.52 + 0.58 * t) + 0.10 * t
    if heat > 0.98:
        return "w"
    if heat > 0.80:
        return "y"
    if heat > 0.60:
        return "Y"
    if heat > 0.36:
        return "O"
    return "R"


def fire_arc(px: np.ndarray, cx: float, cy: float, radius: float, a0: float, a1: float,
             half_t: float, seed: int = 0) -> None:
    """Crescent slash of fire around (cx, cy) from angle a0 to a1 (degrees, y up):
    a thick bubbly trail that is thinnest at the tail and ends in a round head puff."""
    for y in range(int(cy - radius - half_t - 6), int(cy + 6)):
        for x in range(int(cx - radius - half_t - 6), int(cx + radius + half_t + 7)):
            dx, dy = x - cx, cy - y
            d = math.hypot(dx, dy)
            a = math.degrees(math.atan2(dy, dx))
            if not min(a0, a1) <= a <= max(a0, a1):
                continue
            t = (a - a0) / (a1 - a0)              # 0 tail .. 1 head
            w = half_t * (0.38 + 0.78 * t) * (1.0 + 0.20 * math.sin(a * 0.42 + seed * 0.7))
            off = d - radius
            if abs(off) > w + 0.4:
                continue
            rel = off / max(w, 0.5)
            _fire_put(px, x, y, _fire_band_arc(t, rel))
    # round puffs riding the head of the slash
    for k, (t, rr) in enumerate(((0.72, 0.55), (0.90, 0.75), (1.0, 0.95))):
        a = math.radians(a0 + (a1 - a0) * t)
        rr_ = half_t * rr
        _lobe(px, cx + radius * math.cos(a), cy - radius * math.sin(a), rr_, rr_, seed + 31 + k * 7,
              1.08, True)


def fire1_frames(clean: dict) -> list[np.ndarray]:
    """FIRE 1 FIREBALL: dash lunge; a flame kindles on the front fist and bursts off it.
    No ball is drawn ahead in these frames: the game draws the flying fireball itself,
    so the sprite only shows the flame at the fist (no second fireball on screen)."""
    out = []
    px = clean[("attack3", 0)].copy()                  # f0: an ember kindles on the fist
    fireball(px, 85, 60, 3.2, seed=111)
    for sx, sy in ((93, 54), (92, 68)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = clean[("attack3", 1)].copy()                  # f1: the flame swells on the fist
    fireball(px, 85, 60, 5.2, seed=112)
    for sx, sy in ((94, 52), (95, 66), (89, 70)):   # loose embers
        spark(px, sx, sy, seed=sx, big=(sx == 94))
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f2: the flame bursts forward off the fist (key)
    fireball(px, 88, 60, 7.0, seed=113)
    flame(px, 82, 70, 13, 3.6, seed=118, sway=-1.0, curl=-1.0)
    for sx, sy in ((99, 51), (100, 68), (95, 74), (102, 59)):
        spark(px, sx, sy, seed=sx, big=(sx == 99))
    out.append(px)
    px = clean[("attack3", 3)].copy()                  # f3: the flame shrinks, embers scatter ahead
    fireball(px, 86, 61, 4.8, seed=114)
    flame(px, 81, 69, 10, 3.0, seed=119, sway=-1.0, curl=-1.0)
    for sx, sy in ((98, 53), (102, 64), (95, 73)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f4: only a small flame at the fist and embers
    flame(px, 84, 67, 8, 3.0, seed=116, sway=1.0)
    for sx, sy in ((93, 55), (97, 66), (89, 72)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    return out


def fire2_frames(clean: dict) -> list[np.ndarray]:
    """FIRE 2 FLAME WALL: guard behind a wall of fire that rises from the ground in front."""
    guard = block_frames(clean)                        # A B A B
    a_pose, b_pose = guard[0], guard[1]
    ground = 82
    out = []
    px = a_pose.copy()                                 # f0: first puffs rise
    flame_wall(px, 90, 114, ground, 24, seed=131, frac=0.55)
    for sx, sy in ((93, 58), (104, 55), (111, 64)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = b_pose.copy()                                 # f1: full wall blazes (key)
    flame_wall(px, 89, 114, ground, 44, seed=132)
    for sx, sy in ((88, 35), (102, 28), (113, 37), (95, 48), (108, 52)):
        spark(px, sx, sy, seed=sx, big=(sx == 102))
    out.append(px)
    px = b_pose.copy()                                 # f2: wall flickers and sways
    flame_wall(px, 87, 116, ground, 46, seed=133)
    for sx, sy in ((86, 41), (99, 31), (111, 34), (117, 53), (92, 24)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = a_pose.copy()                                 # f3: wall sinks to low flames and embers
    flame_wall(px, 90, 112, ground, 22, seed=134, frac=0.5)
    for sx, sy in ((95, 60), (106, 56), (111, 65)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    return out


def fire3_frames(clean: dict) -> list[np.ndarray]:
    """FIRE 3 FIRE PILLAR: a low crouch calls a twisting pillar of fire up from the ground in front."""
    gather, lift, slam = clean[("attack2", 2)], clean[("attack2", 1)], clean[("attack2", 0)]
    ground = 82
    out = []
    px = gather.copy()                                 # f0: ground glows, first puffs
    for i, (tx, hh, hw) in enumerate(((95, 10, 4.0), (101, 15, 5.0), (107, 9, 3.5))):
        flame(px, tx, ground, hh, hw, seed=141 + i * 7, sway=1.0)
    for sx, sy in ((92, 71), (99, 64), (104, 69), (111, 73)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = lift.copy()                                   # f1: pillar pushes halfway up
    fire_column(px, 101, ground, 54, 12.0, 4.6, seed=151, frac=0.5)
    flame(px, 91, ground, 20, 5.4, seed=152, sway=-1.5, clip_h=12)
    flame(px, 111, ground, 22, 5.4, seed=153, sway=1.5, clip_h=13)
    for sx, sy in ((89, 63), (101, 50), (113, 59), (98, 44)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = slam.copy()                                   # f2: full pillar erupts (key)
    fire_column(px, 101, ground, 54, 13.0, 5.2, seed=151)
    flame(px, 90, ground, 26, 6.0, seed=152, sway=-2.0, curl=-2.0)
    flame(px, 112, ground, 30, 6.0, seed=153, sway=2.0, curl=2.0)
    flame(px, 86, ground, 14, 4.2, seed=154, sway=-2.0)
    flame(px, 117, ground, 16, 4.2, seed=155, sway=2.0)
    for sx, sy in ((88, 47), (101, 22), (113, 39), (96, 31), (107, 33), (119, 55)):
        spark(px, sx, sy, seed=sx, big=(sx == 101))
    out.append(px)
    px = slam.copy()                                   # f3: pillar roars, top sways the other way
    fire_column(px, 100, ground, 57, 13.0, 5.2, seed=161, twist=-1.0)
    flame(px, 90, ground, 24, 6.0, seed=162, sway=2.0, curl=2.0)
    flame(px, 111, ground, 30, 6.0, seed=163, sway=-2.0, curl=-2.0)
    flame(px, 115, ground, 16, 4.2, seed=164, sway=3.0)
    for sx, sy in ((91, 33), (99, 21), (111, 28), (103, 40), (121, 49)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = lift.copy()                                   # f4: pillar sinks, embers rise
    fire_column(px, 101, ground, 54, 12.0, 4.6, seed=151, frac=0.34)
    flame(px, 91, ground, 18, 5.2, seed=152, sway=-1.5, clip_h=9)
    flame(px, 111, ground, 20, 5.2, seed=153, sway=1.5, clip_h=10)
    for sx, sy in ((92, 61), (101, 53), (110, 59)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    return out


def fire4_frames(clean: dict) -> list[np.ndarray]:
    """FIRE 4 BLAZE FIST: the cocked fist ignites and the high strike sweeps a crescent of fire."""
    out = []
    px = clean[("attack1", 0)].copy()                  # f0: the fist starts to glow
    flame(px, 48, 50, 10, 3.8, seed=171)
    for sx, sy in ((43, 37), (50, 33), (55, 39)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = clean[("attack1", 1)].copy()                  # f1: flame wraps the cocked fist
    flame(px, 46, 49, 15, 4.8, seed=172)
    for sx, sy in ((41, 34), (50, 28), (56, 35), (43, 25)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = clean[("attack1", 2)].copy()                  # f2: the strike sweeps a fire crescent (key)
    fire_arc(px, 60, 56, 33, 143, 14, 5.6, seed=173)
    for sx, sy in ((91, 49), (98, 39), (84, 27), (70, 19)):
        spark(px, sx, sy, seed=sx, big=(sx == 91))
    out.append(px)
    px = clean[("attack1", 3)].copy()                  # f3: crescent thins and breaks up
    fire_arc(px, 60, 56, 33, 118, 26, 3.6, seed=174)
    for sx, sy in ((88, 50), (96, 42), (78, 28), (62, 20), (102, 54)):
        spark(px, sx, sy, seed=sx)
    out.append(px)
    px = clean[("attack1", 4)].copy()                  # f4: embers fall and smoke drifts up
    for sx, sy in ((90, 44), (97, 48), (82, 40)):
        spark(px, sx, sy, seed=sx)
    smoke(px, 92, 61, 7, 3.5, seed=175)
    smoke(px, 98, 52, 5, 3, seed=176)
    out.append(px)
    return out


# ---------------------------------------------------------------------
# WATER element
# ---------------------------------------------------------------------

# Water element effect colours (water, foam, droplet, mist). New colours, not pack colours.
WCOL = {
    "k": (0x0C, 0x22, 0x3C), "R": (0x14, 0x44, 0x78), "r": (0x1C, 0x66, 0xA8),  # deep rim, deep blue, blue
    "O": (0x28, 0x8C, 0xC8), "o": (0x40, 0xB4, 0xE0), "Y": (0x70, 0xD8, 0xF0),  # sea blue, cyan blue, light cyan
    "y": (0xA8, 0xEC, 0xF8), "W": (0xE0, 0xFA, 0xFF), "w": (0xF8, 0xFF, 0xFF),  # pale cyan, foam, glint
    "S": (0x58, 0xC8, 0xEC), "s": (0x16, 0x54, 0x70), "g": (0xC8, 0xE4, 0xEC),  # droplet fleck, wave shade, mist light
}

# Pack colour -> water tone, one entry per letter of COL. Same shading order: hair
# and outline to deep navy, sash and trim to sea blue, cloth wraps to cool slate,
# skin to cool pale blue-grey tones.
WATER_COL = {
    "k": (0x07, 0x0C, 0x18), "K": (0x0A, 0x12, 0x22), "d": (0x10, 0x1B, 0x30),  # hair, outline: deep navy
    "D": (0x14, 0x20, 0x38), "h": (0x18, 0x26, 0x40), "g": (0x20, 0x30, 0x50),
    "G": (0x2A, 0x3E, 0x62), "H": (0x36, 0x4C, 0x74),
    "m": (0x10, 0x3C, 0x66), "M": (0x16, 0x4E, 0x80), "n": (0x1E, 0x62, 0x98),  # sash and trim: sea blue
    "N": (0x2A, 0x78, 0xB2),
    "c": (0x4A, 0x62, 0x7C), "C": (0x6C, 0x86, 0xA0),                            # cloth wraps: cool slate
    "s": (0x54, 0x6C, 0x84), "S": (0x5C, 0x76, 0x8E), "t": (0x64, 0x7E, 0x96),  # skin: cool pale blue-grey
    "T": (0x6E, 0x88, 0xA0), "u": (0x78, 0x92, 0xAA), "U": (0x86, 0x9E, 0xB4),
    "v": (0x8C, 0xA4, 0xBA), "w": (0x94, 0xAC, 0xC0), "W": (0x9C, 0xB4, 0xC8),
    "x": (0xAC, 0xC2, 0xD4), "y": (0xB4, 0xCA, 0xDA), "z": (0xB6, 0xCC, 0xDC),
    "1": (0xB8, 0xCE, 0xDE), "2": (0xB4, 0xC8, 0xD6), "3": (0xBC, 0xD2, 0xE2),
    "4": (0xC2, 0xD8, 0xE6), "5": (0xC6, 0xDC, 0xE8), "6": (0xD2, 0xE4, 0xEE),
    "7": (0xDA, 0xEA, 0xF2), "8": (0xDE, 0xEE, 0xF4), "9": (0xE6, 0xF2, 0xF8),
    "A": (0xEE, 0xF8, 0xFC), "B": (0xF6, 0xFC, 0xFF),
}


def water_recolour(px: np.ndarray) -> np.ndarray:
    """Swap every pack colour for its water tone. Effect colours (WCOL) stay as they are."""
    out = px.copy()
    opaque = out[:, :, 3] > 0
    rgb = out[:, :, :3]
    for letter, (r, g, b) in COL.items():
        er, eg, eb = WATER_COL[letter]
        m = opaque & (rgb[:, :, 0] == r) & (rgb[:, :, 1] == g) & (rgb[:, :, 2] == b)
        out[m, 0] = er
        out[m, 1] = eg
        out[m, 2] = eb
    return out


def _water_col(px: np.ndarray, x: int, y: int, cool: float, seed: int = 0) -> None:
    """One water pixel from a cool value: 0 deep rim, 1 white foam."""
    c = cool + 0.14 * (_rand(x, y, seed + 31) - 0.5)
    if c > 0.98:
        ch = "w"
    elif c > 0.88:
        ch = "W"
    elif c > 0.76:
        ch = "y"
    elif c > 0.64:
        ch = "Y"
    elif c > 0.52:
        ch = "o"
    elif c > 0.40:
        ch = "O"
    elif c > 0.28:
        ch = "r"
    elif c > 0.14:
        ch = "R"
    else:
        ch = "k"
    _put(px, x, y, ch, WCOL)


def water_blob(px: np.ndarray, cx: float, cy: float, rx: float, ry: float,
               seed: int = 0, gain: float = 1.0, rim: str | None = "k") -> None:
    """Small oval of water with a rim; gain scales the brightness."""
    for y in range(int(cy - ry - 2), int(cy + ry + 3)):
        for x in range(int(cx - rx - 2), int(cx + rx + 3)):
            u, v = (x - cx) / max(rx, 0.6), (y - cy) / max(ry, 0.6)
            j = 0.18 * (_rand(x * 2, y * 2, seed) - 0.5)
            d = (u * u + v * v) ** 0.5
            if d > 1.0 + j:
                continue
            if d > 0.80 + j:
                if rim:
                    _put(px, x, y, rim, WCOL)
            else:
                cool = (0.25 + 0.85 * (1.0 - d)) * gain
                if (u + 0.35) ** 2 + (v + 0.40) ** 2 < 0.12:
                    cool += 0.35                       # glint on the upper left
                _water_col(px, x, y, cool, seed)


def droplet(px: np.ndarray, x: float, y: float, big: bool = False, seed: int = 0) -> None:
    """Water droplet: bright top, blue base; big is a 2x3 drop with a tail."""
    x, y = int(round(x)), int(round(y))
    if big:
        _put(px, x, y, "w", WCOL)
        _put(px, x + 1, y, "y", WCOL)
        _put(px, x, y + 1, "W", WCOL)
        _put(px, x + 1, y + 1, "O", WCOL)
        _put(px, x, y + 2, "r", WCOL)
        _put(px, x + 1, y + 2, "k", WCOL)
    else:
        _put(px, x, y, "W", WCOL)
        _put(px, x, y + 1, "S", WCOL)


def water_jet(px: np.ndarray, x0: float, y0: float, x1: float, y1: float, r: float,
              seed: int = 0, head: bool = True) -> None:
    """Tapering jet of water from (x0, y0) to a round head at (x1, y1)."""
    for x in range(int(x0), int(x1) + 1):
        t = (x - x0) / max(1, x1 - x0)
        cy = y0 + (y1 - y0) * t + 1.6 * (_rand(x // 3, 3, seed) - 0.5)
        w = r * (0.55 + 0.45 * t) + 0.5 * (_rand(x // 2, 1, seed) - 0.5)
        ya, yb = int(round(cy - w)), int(round(cy + w))
        for y in range(ya, yb + 1):
            rel = abs(y - cy) / max(w, 0.5)
            if rel >= 0.86:
                _put(px, x, y, "W" if t > 0.35 else "R", WCOL)   # foam along the edges
                continue
            cool = 0.30 + 0.75 * (1.0 - rel) * (0.75 + 0.35 * t)
            if rel < 0.34:
                cool += 0.22                       # bright core
            _water_col(px, x, y, cool, seed)
    if head:
        water_blob(px, x1, y1, r * 1.35, r * 1.30, seed + 5, gain=1.08, rim="k")
        _put(px, x1 - r * 0.3, y1 - r * 0.4, "w", WCOL)        # glint on the head


def crest(px: np.ndarray, cx: float, base_y: int, h: int, half_w: float,
          seed: int = 0, sway: float = 0.0, clip_h: int | None = None,
          curl: float = 4.0) -> None:
    """One wave tongue: wide base, a crest that leans and curls right, foam on top."""
    show = h if clip_h is None else max(1, min(h, clip_h))
    for k in range(1, show + 1):
        y = base_y - k + 1
        t = (k - 1) / h
        f = 1.0 - (k - 1) / show
        xc = cx + sway * t ** 1.6 + curl * t ** 2.2 + 1.8 * (_rand(k // 3, 3, seed) - 0.5) * t
        w = half_w * (f ** 0.55) + 0.55 * (_rand(k // 2, 1, seed) - 0.5)
        if t > 0.72:
            w += 1.2                               # the crest swells before it breaks
        if w < 0.5 and _rand(k, 5, seed) < 0.35:
            continue
        xa, xb = int(round(xc - w)), int(round(xc + w))
        for x in range(xa, xb + 1):
            rel = abs(x - xc) / max(w, 0.5)
            if k >= show - 2 and show >= 6 and _rand(x, k, seed + 4) < 0.30:
                continue                           # foam breaks up at the top
            if rel >= 0.82 or k == show:
                _put(px, x, y, "W" if t > 0.5 else "s", WCOL)
                continue
            inside = 1.0 - rel
            cool = 0.20 + 0.85 * inside * (1.0 - 0.35 * t) + 0.30 * t
            if k <= 3:
                cool += 0.22 * (1 - (k - 1) / 3) * inside  # brighter at the base
            _water_col(px, x, y, cool, seed)


def wave_wall(px: np.ndarray, x0: float, x1: float, base_y: int, h: int,
              seed: int = 0, frac: float = 1.0) -> None:
    """Rising wave across x0..x1: shorter back crests, taller front crests that
    lean and curl right; the front crests peak right of centre, like a breaker."""
    span = x1 - x0
    n = max(3, int(span // 6))
    for i in range(n):                                 # back row
        cx = x0 + span * (i + 0.5) / n + 1.5 * (_rand(i, 2, seed) - 0.5)
        hh = max(2, int(round(h * (0.48 + 0.22 * _rand(i, 1, seed)))))
        clip = None if frac >= 1 else max(1, int(round(hh * frac)))
        crest(px, cx, base_y, hh, 6.0, seed=seed + i * 7,
              sway=2.0 * (_rand(i, 4, seed) - 0.5), clip_h=clip, curl=5.0)
    for i in range(n - 1):                             # front row, taller, curls further
        cx = x0 + span * (i + 1.0) / n + 1.5 * (_rand(i, 6, seed) - 0.5)
        peak = 1.0 - abs((i + 1.0) / (n - 1) - 0.62) * 1.1       # tallest near 2/3 across
        hh = max(2, int(round(h * (0.66 + 0.34 * max(0.0, peak) * (0.6 + 0.4 * _rand(i + 20, 1, seed))))))
        clip = None if frac >= 1 else max(1, int(round(hh * frac)))
        crest(px, cx, base_y, hh, 7.5, seed=seed + i * 11 + 50,
              sway=3.0 * (_rand(i + 20, 4, seed) - 0.5), clip_h=clip, curl=9.0)


def spout(px: np.ndarray, cx: float, base_y: int, h: int, half_w: float,
          seed: int = 0, sway: float = 0.0, clip_h: int | None = None) -> None:
    """Swirling fountain spout: a column of water that narrows as it rises, with foam
    edges and a diagonal spiral highlight. The full spout ends in a fan of spray
    fingers, not a flat top. clip_h shows only the lowest clip_h px, as it pushes up."""
    full = clip_h is None or clip_h >= h
    show = h if full else max(1, min(h, clip_h))
    body = h - 6 if full else show                     # last 6 rows become spray when full
    for k in range(1, body + 1):
        t = (k - 1) / h                                # 0 base .. 1 top of the full spout
        y = base_y - k + 1
        xc = cx + sway * t ** 1.4 + 1.8 * (_rand(k // 3, 3, seed) - 0.5) * (0.3 + 0.7 * t)
        w = half_w * (1.05 - 0.38 * t) + 0.5 * (_rand(k // 2, 1, seed) - 0.5)
        if not full:
            w *= 0.72 + 0.28 * min(1.0, (show - k) / 6.0)      # rounded rising head
        if w < 0.5 and _rand(k, 5, seed) < 0.30:
            continue
        xa, xb = int(round(xc - w)), int(round(xc + w))
        for x in range(xa, xb + 1):
            rel = (x - xc) / max(w, 0.5)               # -1 left .. 1 right
            if abs(rel) >= 0.84 or k == show:
                _put(px, x, y, "W" if (rel > 0 or t > 0.55) else "y", WCOL)   # foam edge/top
                continue
            inside = 1.0 - abs(rel)
            band = (k * 0.50 + rel * 1.8 + 10.0) % 1.0
            cool = 0.24 + 0.55 * inside + (0.28 if band < 0.20 else 0.0) + 0.14 * t
            _water_col(px, x, y, cool, seed)
    if full:                                           # spray fingers fan out of the top
        top_y = base_y - body + 1
        n = max(3, int(round(half_w * 0.8)))
        for j in range(n):
            f = (j + 0.5) / n * 2 - 1                  # -1 left .. 1 right
            tx = cx + sway + f * half_w * 0.62
            hh = 6 + int(round(8 * _rand(j, 4, seed + 3)))
            crest(px, tx, top_y + 2, hh, 2.6, seed=seed + 90 + j * 5,
                  sway=f * 4.0, curl=f * 3.0)


def water_arc(px: np.ndarray, cx: float, cy: float, radius: float, a0: float, a1: float,
              half_t: float, seed: int = 0) -> None:
    """Crescent of water around (cx, cy) from angle a0 to a1 (degrees, y up).
    The head at a1 is thick and white foam; the tail at a0 thins and cools."""
    import math
    for y in range(int(cy - radius - half_t - 4), int(cy + 4)):
        for x in range(int(cx - radius - half_t - 4), int(cx + radius + half_t + 5)):
            dx, dy = x - cx, cy - y
            d = math.hypot(dx, dy)
            a = math.degrees(math.atan2(dy, dx))
            if not min(a0, a1) <= a <= max(a0, a1):
                continue
            t = (a - a0) / (a1 - a0)                   # 0 tail .. 1 head
            lick = half_t * (0.45 + 0.70 * t) + 2.5 * (_rand(int(a * 0.7), seed, 3) - 0.5)
            off = d - radius
            if abs(off) > lick or t < 0.04:
                continue
            if abs(off) > lick - 1.0:
                _put(px, x, y, "R" if t < 0.35 else "W", WCOL)
                continue
            inside = 1.0 - abs(off) / lick
            _water_col(px, x, y, 0.12 + inside * (0.40 + 0.70 * t), seed)


def mist(px: np.ndarray, cx: float, cy: float, rx: float, ry: float, seed: int = 0) -> None:
    """Soft mist puff: broken pale blue oval, light on top, shaded below."""
    def inside(x: float, y: float) -> bool:
        u, v = (x - cx) / rx, (y - cy) / ry
        return (u * u + v * v) ** 0.5 <= 1.0 + 0.22 * (_rand(int(x), int(y), seed) - 0.5)

    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            if not inside(x, y):
                continue
            edge = any(not inside(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge and _rand(x, y, seed + 3) < 0.5:
                continue
            if _rand(x, y, seed + 5) < 0.12:
                continue
            if _rand(x, y, seed + 7) < 0.08:
                _put(px, x, y, "W", WCOL)
            else:
                _put(px, x, y, "g" if y < cy else "Y", WCOL)


def water1_frames(clean: dict) -> list[np.ndarray]:
    """WATER 1 WATER JET: dash lunge; a ball of water grows on the front fist and a jet shoots forward."""
    out = []
    px = clean[("attack3", 0)].copy()                  # f0: water gathers on the fist
    water_blob(px, 85, 60, 3.0, 3.0, seed=211)
    for dx, dy in ((91, 55), (88, 66)):
        droplet(px, dx, dy)
    out.append(px)
    px = clean[("attack3", 1)].copy()                  # f1: the jet starts, first drops fly
    water_jet(px, 77, 61, 88, 60, 4.0, seed=212)
    for dx, dy in ((92, 54), (94, 65), (87, 70)):
        droplet(px, dx, dy, big=(dx == 92))
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f2: the jet fires, round head ahead (key)
    water_jet(px, 86, 61, 101, 60, 5.0, seed=213)
    for dx, dy in ((107, 52), (109, 67), (100, 73), (110, 59)):
        droplet(px, dx, dy, big=(dx == 107))
    out.append(px)
    px = clean[("attack3", 3)].copy()                  # f3: the jet stretches, drops scatter
    water_jet(px, 86, 62, 110, 57, 4.5, seed=214)
    for dx, dy in ((115, 46), (116, 68), (99, 48), (119, 62), (81, 52), (80, 68)):
        droplet(px, dx, dy, big=(dx == 115))
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f4: the jet fades far ahead
    water_jet(px, 92, 60, 110, 56, 3.2, seed=215)
    for dx, dy in ((104, 50), (108, 68), (118, 62), (96, 72)):
        droplet(px, dx, dy)
    out.append(px)
    return out


def water2_frames(clean: dict) -> list[np.ndarray]:
    """WATER 2 TIDE WAVE: guard behind a wave that rises from the ground in front and curls right."""
    guard = block_frames(clean)                        # A B A B
    a_pose, b_pose = guard[0], guard[1]
    ground = 82
    out = []
    px = a_pose.copy()                                 # f0: first crests rise
    wave_wall(px, 90, 112, ground, 24, seed=231, frac=0.6)
    for dx, dy in ((92, 56), (104, 50), (110, 61)):
        droplet(px, dx, dy, big=(dx == 104))
    out.append(px)
    px = b_pose.copy()                                 # f1: full wave curls forward (key)
    wave_wall(px, 88, 112, ground, 44, seed=232)
    for dx, dy in ((88, 30), (100, 22), (112, 34), (94, 40), (107, 44)):
        droplet(px, dx, dy, big=(dx == 88))
    out.append(px)
    px = b_pose.copy()                                 # f2: the wave rears and sways
    wave_wall(px, 87, 113, ground, 46, seed=233)
    for dx, dy in ((86, 34), (98, 24), (110, 28), (117, 46), (92, 20)):
        droplet(px, dx, dy, big=(dx == 98))
    out.append(px)
    px = a_pose.copy()                                 # f3: the wave sinks to low crests and drops
    wave_wall(px, 90, 111, ground, 22, seed=234, frac=0.55)
    for dx, dy in ((95, 57), (106, 52), (111, 64), (100, 70)):
        droplet(px, dx, dy, big=(dx == 106))
    out.append(px)
    return out


def water3_frames(clean: dict) -> list[np.ndarray]:
    """WATER 3 WATER SPOUT: a low crouch calls a swirling spout of water up from the ground in front."""
    gather, lift, slam = clean[("attack2", 2)], clean[("attack2", 1)], clean[("attack2", 0)]
    ground = 82
    out = []
    px = gather.copy()                                 # f0: a puddle swirls, first tongues rise
    water_blob(px, 101, 81, 12, 2.5, seed=241, gain=0.85, rim="R")
    for i, (tx, hh, hw) in enumerate(((95, 9, 3.5), (101, 13, 4.5), (107, 8, 3.0))):
        spout(px, tx, ground, hh, hw, seed=242 + i * 7, sway=1.0)
    for dx, dy in ((92, 70), (99, 63), (104, 68), (111, 72)):
        droplet(px, dx, dy)
    out.append(px)
    px = lift.copy()                                   # f1: the spout pushes halfway up
    water_blob(px, 101, 81, 11, 2.5, seed=256, gain=0.9, rim="R")
    spout(px, 101, ground, 54, 9.0, seed=251, clip_h=26)
    spout(px, 95, ground, 30, 6.0, seed=252, clip_h=15)
    spout(px, 108, ground, 34, 6.0, seed=253, clip_h=18)
    for dx, dy in ((89, 62), (101, 50), (113, 58), (97, 43)):
        droplet(px, dx, dy, big=(dx == 101))
    out.append(px)
    px = slam.copy()                                   # f2: full spout erupts (key)
    water_blob(px, 101, 81, 12, 2.8, seed=256, gain=0.95, rim="R")
    spout(px, 101, ground, 54, 9.0, seed=251)
    spout(px, 94, ground, 30, 6.5, seed=252)
    spout(px, 108, ground, 36, 6.5, seed=253)
    spout(px, 89, ground, 16, 5.0, seed=254, sway=-2.0)
    spout(px, 114, ground, 18, 5.0, seed=255, sway=2.0)
    for dx, dy in ((88, 46), (101, 22), (113, 38), (96, 29), (107, 31), (118, 54)):
        droplet(px, dx, dy, big=(dx == 101))
    out.append(px)
    px = slam.copy()                                   # f3: the spout twists and sways
    water_blob(px, 101, 81, 12, 2.8, seed=256, gain=0.95, rim="R")
    spout(px, 100, ground, 57, 9.0, seed=261, sway=-2.0)
    spout(px, 93, ground, 32, 6.5, seed=262, sway=2.0)
    spout(px, 107, ground, 33, 6.5, seed=263, sway=-1.0)
    spout(px, 112, ground, 20, 5.0, seed=264, sway=3.0)
    for dx, dy in ((91, 32), (99, 20), (111, 26), (103, 38), (120, 48)):
        droplet(px, dx, dy, big=(dx == 99))
    out.append(px)
    px = lift.copy()                                   # f4: the spout sinks, drops fall
    water_blob(px, 101, 81, 10, 2.5, seed=256, gain=0.85, rim="R")
    spout(px, 101, ground, 54, 9.0, seed=251, clip_h=18)
    spout(px, 95, ground, 30, 6.0, seed=252, clip_h=10)
    spout(px, 108, ground, 34, 6.0, seed=253, clip_h=12)
    for dx, dy in ((92, 60), (101, 52), (110, 58)):
        droplet(px, dx, dy)
    out.append(px)
    return out


def water4_frames(clean: dict) -> list[np.ndarray]:
    """WATER 4 TIDE SLASH: the raised fist fills with water and the high strike sweeps a crescent of water."""
    out = []
    px = clean[("attack1", 0)].copy()                  # f0: water gathers on the raised fist
    water_blob(px, 46, 42, 4.0, 3.5, seed=271)
    for dx, dy in ((42, 34), (50, 32), (54, 40)):
        droplet(px, dx, dy)
    out.append(px)
    px = clean[("attack1", 1)].copy()                  # f1: the water wraps the fist, a swirl beside it
    water_blob(px, 45, 40, 5.5, 5.0, seed=272)
    water_blob(px, 39, 33, 2.2, 2.0, seed=273, gain=0.9)
    for dx, dy in ((40, 28), (51, 26), (56, 36), (43, 22)):
        droplet(px, dx, dy, big=(dx == 56))
    out.append(px)
    px = clean[("attack1", 2)].copy()                  # f2: the strike sweeps a water crescent (key)
    water_arc(px, 60, 56, 33, 143, 14, 5.0, seed=274)
    for dx, dy in ((92, 48), (98, 38), (84, 26), (70, 18)):
        droplet(px, dx, dy, big=(dx == 92))
    out.append(px)
    px = clean[("attack1", 3)].copy()                  # f3: the crescent thins and breaks into drops
    water_arc(px, 60, 56, 33, 118, 26, 3.0, seed=275)
    for dx, dy in ((88, 50), (96, 42), (78, 28), (62, 20), (102, 54)):
        droplet(px, dx, dy)
    out.append(px)
    px = clean[("attack1", 4)].copy()                  # f4: drops fall and mist drifts up
    for dx, dy in ((90, 44), (97, 48), (82, 40)):
        droplet(px, dx, dy)
    mist(px, 92, 61, 7, 3.5, seed=276)
    mist(px, 98, 52, 5, 3, seed=277)
    out.append(px)
    return out


# ---------------------------------------------------------------------
# AIR element
# ---------------------------------------------------------------------

# Air element effect colours (wind, dust, fleck). New colours, not pack colours.
ACOL = {
    "k": (0x27, 0x33, 0x3B), "R": (0x55, 0x69, 0x73), "r": (0x7E, 0x96, 0x9E),  # dark rim, deep grey-teal, grey-teal
    "O": (0xA6, 0xBE, 0xC4), "o": (0xC6, 0xDA, 0xDC), "Y": (0xE2, 0xF0, 0xEC),  # soft grey, light grey, pale mint
    "y": (0xC2, 0xE4, 0xD2), "W": (0xF4, 0xFC, 0xF8), "w": (0xFD, 0xFF, 0xFF),  # mint, near white, white
    # (w is not pure #FFFFFF: that is pack colour B, which the air recolour swaps out.)
    "S": (0x9A, 0xCC, 0xB0), "s": (0x44, 0x56, 0x5E), "g": (0xD6, 0xE6, 0xC8),  # mint fleck, dark shade, pale sage dust
}

# Pack colour -> air tone, one entry per letter of COL. Same shading order: hair
# and outline to storm grey, sash and trim to teal green, cloth wraps to light
# slate, skin to pale cool ivory tones.
AIR_COL = {
    "k": (0x0A, 0x10, 0x14), "K": (0x0E, 0x16, 0x1B), "d": (0x18, 0x23, 0x29),  # hair, outline: storm grey
    "D": (0x1C, 0x28, 0x2F), "h": (0x21, 0x2E, 0x36), "g": (0x2C, 0x3C, 0x46),
    "G": (0x38, 0x4C, 0x58), "H": (0x46, 0x5C, 0x68),
    "m": (0x1E, 0x5C, 0x54), "M": (0x28, 0x76, 0x68), "n": (0x36, 0x92, 0x7E),  # sash and trim: teal green
    "N": (0x48, 0xAE, 0x94),
    "c": (0x6E, 0x7C, 0x7C), "C": (0x98, 0xA8, 0xA6),                            # cloth wraps: light slate
    "s": (0x86, 0x7E, 0x76), "S": (0x92, 0x8A, 0x82), "t": (0x9A, 0x92, 0x8A),  # skin: pale cool ivory
    "T": (0xA6, 0x9E, 0x94), "u": (0xB0, 0xA8, 0x9E), "U": (0xC0, 0xB8, 0xAC),
    "v": (0xC6, 0xBE, 0xB2), "w": (0xCE, 0xC6, 0xB8), "W": (0xD4, 0xCC, 0xBE),
    "x": (0xE2, 0xDA, 0xCC), "y": (0xE8, 0xE0, 0xD2), "z": (0xEA, 0xE2, 0xD4),
    "1": (0xEC, 0xE4, 0xD6), "2": (0xEA, 0xE0, 0xD0), "3": (0xF0, 0xE8, 0xDA),
    "4": (0xF4, 0xEC, 0xE0), "5": (0xF6, 0xEE, 0xE2), "6": (0xFA, 0xF4, 0xEA),
    "7": (0xFC, 0xF8, 0xF0), "8": (0xFE, 0xFA, 0xF4), "9": (0xFF, 0xFC, 0xF8),
    "A": (0xFF, 0xFE, 0xFC), "B": (0xFB, 0xFF, 0xFE),
}


def air_recolour(px: np.ndarray) -> np.ndarray:
    """Swap every pack colour for its air tone. Effect colours (ACOL) stay as they are."""
    out = px.copy()
    opaque = out[:, :, 3] > 0
    rgb = out[:, :, :3]
    for letter, (r, g, b) in COL.items():
        er, eg, eb = AIR_COL[letter]
        m = opaque & (rgb[:, :, 0] == r) & (rgb[:, :, 1] == g) & (rgb[:, :, 2] == b)
        out[m, 0] = er
        out[m, 1] = eg
        out[m, 2] = eb
    return out


def _air_col(px: np.ndarray, x: int, y: int, val: float, seed: int = 0) -> None:
    """One air pixel from a value: 0 dark rim, 1 white."""
    a = val + 0.12 * (_rand(x, y, seed + 41) - 0.5)
    if a > 0.97:
        ch = "w"
    elif a > 0.88:
        ch = "W"
    elif a > 0.78:
        ch = "Y"
    elif a > 0.68:
        ch = "o"
    elif a > 0.58:
        ch = "O"
    elif a > 0.48:
        ch = "r"
    elif a > 0.38:
        ch = "R"
    elif a > 0.28:
        ch = "s"
    else:
        ch = "k"
    _put(px, x, y, ch, ACOL)


def wind_blob(px: np.ndarray, cx: float, cy: float, rx: float, ry: float,
              seed: int = 0, gain: float = 1.0, rim: str | None = "Y") -> None:
    """Round gust of air: pale pinwheel swirl inside, soft rim (bright top, grey base)."""
    for y in range(int(cy - ry - 2), int(cy + ry + 3)):
        for x in range(int(cx - rx - 2), int(cx + rx + 3)):
            u, v = (x - cx) / max(rx, 0.6), (y - cy) / max(ry, 0.6)
            j = 0.18 * (_rand(x * 2, y * 2, seed) - 0.5)
            d = (u * u + v * v) ** 0.5
            if d > 1.0 + j:
                continue
            if d > 0.84 + j:
                if rim:
                    _put(px, x, y, rim if v < 0.15 else "O", ACOL)
            else:
                if (u + 0.36) ** 2 + (v + 0.40) ** 2 < 0.12:
                    _put(px, x, y, "w", ACOL)         # white glint on the upper left
                    continue
                ang = math.atan2(v, u) / (2 * math.pi)
                band = (d * 1.8 - ang + 10.0) % 1.0
                val = (0.30 + 0.62 * (1.0 - d)) * gain + (0.22 if band < 0.30 else -0.08)
                _air_col(px, x, y, val, seed)


def fleck(px: np.ndarray, x: float, y: float, seed: int = 0, big: bool = False) -> None:
    """Wind-blown fleck of grit or leaf dust: short mint dash with a pale tip."""
    x, y = int(round(x)), int(round(y))
    _put(px, x, y, "W" if big else "S", ACOL)
    _put(px, x - 1, y, "S" if big else "Y", ACOL)
    if big:
        _put(px, x + 1, y + 1, "Y", ACOL)
        _put(px, x - 2, y - 1, "O", ACOL)
    else:
        _put(px, x - 1, y - 1, "O", ACOL)


def dust(px: np.ndarray, cx: float, cy: float, rx: float, ry: float, seed: int = 0) -> None:
    """Pale dust puff: broken oval, light on top, shaded below."""
    def inside(x: float, y: float) -> bool:
        u, v = (x - cx) / rx, (y - cy) / ry
        return (u * u + v * v) ** 0.5 <= 1.0 + 0.22 * (_rand(int(x), int(y), seed) - 0.5)

    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            if not inside(x, y):
                continue
            edge = any(not inside(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if edge and _rand(x, y, seed + 3) < 0.5:
                continue
            if _rand(x, y, seed + 5) < 0.10:
                continue
            if y < cy - ry * 0.3:
                _put(px, x, y, "Y", ACOL)
            else:
                _put(px, x, y, "g" if y < cy else "O", ACOL)


def arc_line(px: np.ndarray, cx: float, cy: float, radius: float, a0: float, a1: float,
             thick: float, seed: int = 0, bright: float = 0.75) -> None:
    """Thin curved streak of air around (cx, cy) from angle a0 to a1 (degrees, y up).
    Thick and bright at the head a1, a broken tail at a0."""
    for y in range(int(cy - radius - thick - 3), int(cy + radius + thick + 4)):
        for x in range(int(cx - radius - thick - 3), int(cx + radius + thick + 4)):
            dx, dy = x - cx, cy - y
            d = math.hypot(dx, dy)
            a = math.degrees(math.atan2(dy, dx))
            if not min(a0, a1) <= a <= max(a0, a1):
                continue
            t = (a - a0) / (a1 - a0) if a1 != a0 else 1.0   # 0 tail .. 1 head
            w = thick * (0.35 + 0.65 * t) + 0.8 * (_rand(int(a * 0.6), seed, 5) - 0.5)
            off = d - radius
            if abs(off) > w:
                continue
            if t < 0.5 and _rand(int(a * 1.3), seed + 2, 6) < 0.40 * (1.0 - t):
                continue                                    # broken tail
            inside = 1.0 - abs(off) / max(w, 0.4)
            _air_col(px, x, y, bright * (0.25 + 0.75 * t) + 0.35 * inside * t, seed)


def wind_jet(px: np.ndarray, x0: float, y0: float, x1: float, y1: float, r: float,
             seed: int = 0, head: bool = True) -> None:
    """Spinning gust from (x0, y0) to a round head at (x1, y1), with a spiral stripe."""
    for x in range(int(x0), int(x1) + 1):
        t = (x - x0) / max(1, x1 - x0)
        cy = y0 + (y1 - y0) * t + 1.5 * (_rand(x // 3, 3, seed) - 0.5)
        w = r * (0.60 + 0.40 * t) + 0.5 * (_rand(x // 2, 1, seed) - 0.5)
        ya, yb = int(round(cy - w)), int(round(cy + w))
        for y in range(ya, yb + 1):
            rel = (y - cy) / max(w, 0.5)
            if abs(rel) >= 0.88:
                _put(px, x, y, "O" if t < 0.5 else "Y", ACOL)   # soft edge, brighter ahead
                continue
            stripe = (x * 0.55 + rel * 1.6 + 10.0) % 1.0
            val = 0.40 + 0.50 * (1.0 - abs(rel)) * (0.75 + 0.35 * t) + (0.22 if stripe < 0.28 else -0.08)
            _air_col(px, x, y, val, seed)
    if head:
        wind_blob(px, x1, y1, r * 1.35, r * 1.30, seed + 5, gain=1.08, rim="Y")
        _put(px, x1 - r * 0.3, y1 - r * 0.4, "w", ACOL)
        arc_line(px, x1, y1, r * 1.7, 25, 155, 1.4, seed + 9, bright=0.85)   # spin arc


def wind_wall(px: np.ndarray, x0: float, x1: float, base_y: int, top_y: int,
              seed: int = 0, frac: float = 1.0) -> None:
    """Barrier of curved wind streaks from the ground up: streaks bow right, tops break up."""
    h = base_y - top_y
    n = 5
    for i in range(n):
        f = (i + 0.5) / n                          # 0..1 across the wall
        bx = x0 + (x1 - x0) * f
        hh = h * (0.62 + 0.38 * _rand(i, 1, seed))
        if frac < 1:
            hh *= 0.55 + 0.45 * frac
        bow = 5.0 + 4.0 * _rand(i, 2, seed)
        thick = 2.2 + 1.2 * _rand(i, 3, seed)
        top = base_y - hh
        for y in range(int(top), int(base_y) + 1):
            t = (base_y - y) / max(1.0, hh)        # 0 ground .. 1 top
            xc = bx + bow * math.sin(math.pi * t) * (0.6 + 0.4 * (1 - f))
            w = thick * (0.45 + 0.55 * math.sin(math.pi * min(1.0, t * 1.1)) ** 0.6)
            if t > 0.78 and _rand(int(y), i, seed + 4) < 0.35 * (t - 0.6) * 3:
                continue                            # the top breaks into wisps
            xa, xb = int(round(xc - w)), int(round(xc + w))
            for x in range(xa, xb + 1):
                rel = abs(x - xc) / max(w, 0.5)
                if rel >= 0.86:
                    _put(px, x, y, "O" if t < 0.6 else "Y", ACOL)
                    continue
                val = 0.35 + 0.55 * (1.0 - rel) * math.sin(math.pi * min(1.0, 0.15 + t * 0.85)) + 0.18 * t
                _air_col(px, x, y, val, seed)


def tornado(px: np.ndarray, cx: float, base_y: int, h: int, w_base: float, w_top: float,
            seed: int = 0, sway: float = 0.0, clip_h: int | None = None) -> None:
    """Spinning funnel of wind: narrow at the ground, flaring at the top, with
    bright spiral bands and a ragged spray top. clip_h shows only the lowest clip_h px,
    as it pushes up."""
    show = h if clip_h is None else max(1, min(h, clip_h))
    for k in range(1, show + 1):
        t = (k - 1) / h
        y = base_y - k + 1
        xc = cx + sway * t ** 1.3 + 1.5 * (_rand(k // 3, 3, seed) - 0.5) * (0.4 + 0.6 * t)
        w = w_base + (w_top - w_base) * (t ** 0.8) + 0.5 * (_rand(k // 2, 1, seed) - 0.5)
        if clip_h is None and t > 0.80:
            w *= 1.0 + 0.55 * (t - 0.80) / 0.20    # flare out at the top
        xa, xb = int(round(xc - w)), int(round(xc + w))
        for x in range(xa, xb + 1):
            rel = (x - xc) / max(w, 0.5)
            if clip_h is None and t > 0.86 and _rand(x, k, seed + 6) < 0.30 * (t - 0.80) * 5:
                continue                            # ragged spray at the top
            if abs(rel) >= 0.86 or k == show:
                _put(px, x, y, "W" if t > 0.40 else "Y", ACOL)
                continue
            band = (k * 0.50 + rel * 0.35 + 10.0) % 1.0
            val = 0.34 + 0.26 * abs(rel) + (0.26 if band < 0.30 else 0.0) + 0.12 * t
            _air_col(px, x, y, val, seed)


def wind_crescent(px: np.ndarray, cx: float, cy: float, radius: float, a0: float, a1: float,
                  half_t: float, seed: int = 0) -> None:
    """Crescent slash of wind: a bright main streak with thinner feathers around it."""
    arc_line(px, cx, cy, radius, a0, a1, half_t, seed, bright=0.85)
    arc_line(px, cx, cy, radius + half_t * 1.1, a0 + 18, a1 - 8, half_t * 0.45, seed + 7, bright=0.70)
    arc_line(px, cx, cy, radius - half_t * 1.1, a0 + 30, a1 - 16, half_t * 0.40, seed + 13, bright=0.62)


def air1_frames(clean: dict) -> list[np.ndarray]:
    """AIR 1 WIND BLAST: dash lunge; a gust gathers on the front fist and a spinning blast shoots forward."""
    out = []
    px = clean[("attack3", 0)].copy()                  # f0: air swirls on the fist
    wind_blob(px, 85, 60, 3.0, 3.0, seed=311, rim="y")
    for dx, dy in ((91, 55), (88, 66)):
        fleck(px, dx, dy)
    out.append(px)
    px = clean[("attack3", 1)].copy()                  # f1: the blast starts, first flecks fly
    wind_jet(px, 77, 61, 88, 60, 4.0, seed=312)
    for dx, dy in ((92, 54), (94, 65), (87, 70)):
        fleck(px, dx, dy, big=(dx == 92))
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f2: the blast fires, round head ahead (key)
    wind_jet(px, 86, 61, 101, 60, 5.0, seed=313)
    for dx, dy in ((107, 52), (109, 67), (100, 73), (110, 59)):
        fleck(px, dx, dy, big=(dx == 107))
    out.append(px)
    px = clean[("attack3", 3)].copy()                  # f3: the blast stretches, flecks scatter
    wind_jet(px, 86, 62, 110, 57, 4.5, seed=315)
    for dx, dy in ((115, 46), (116, 68), (99, 48), (119, 62), (81, 52), (80, 68)):
        fleck(px, dx, dy, big=(dx == 115))
    out.append(px)
    px = clean[("attack3", 2)].copy()                  # f4: the blast fades far ahead
    wind_jet(px, 92, 60, 110, 56, 3.2, seed=316)
    for dx, dy in ((104, 50), (108, 68), (118, 62), (96, 72)):
        fleck(px, dx, dy)
    out.append(px)
    return out


def air2_frames(clean: dict) -> list[np.ndarray]:
    """AIR 2 GALE SHIELD: guard behind a barrier of curved wind streaks that rises in front."""
    guard = block_frames(clean)                        # A B A B
    a_pose, b_pose = guard[0], guard[1]
    ground = 82
    out = []
    px = a_pose.copy()                                 # f0: the first streaks rise
    wind_wall(px, 90, 112, ground, 42, seed=331, frac=0.65)
    dust(px, 90, 80, 5, 3.0, seed=332)
    for dx, dy in ((98, 58), (108, 52)):
        fleck(px, dx, dy)
    out.append(px)
    px = b_pose.copy()                                 # f1: full barrier of wind (key)
    wind_wall(px, 88, 113, ground, 30, seed=332)
    for cx, cy, rx, ry, sd in ((89, 81, 6, 3.5, 333), (110, 80, 6, 4.0, 334)):
        dust(px, cx, cy, rx, ry, seed=sd)
    for dx, dy in ((95, 26), (104, 34), (112, 46), (90, 40), (100, 20)):
        fleck(px, dx, dy, big=(dx == 95))
    out.append(px)
    px = b_pose.copy()                                 # f2: the barrier sways and sheds flecks
    wind_wall(px, 87, 114, ground, 28, seed=333)
    for cx, cy, rx, ry, sd in ((90, 81, 6, 3.0, 335), (111, 80, 5, 3.5, 336)):
        dust(px, cx, cy, rx, ry, seed=sd)
    for dx, dy in ((92, 30), (101, 22), (110, 28), (116, 46), (88, 52)):
        fleck(px, dx, dy, big=(dx == 101))
    out.append(px)
    px = a_pose.copy()                                 # f3: the barrier sinks to low wisps
    wind_wall(px, 91, 112, ground, 40, seed=334, frac=0.5)
    dust(px, 94, 81, 5, 3.0, seed=337)
    for dx, dy in ((97, 62), (108, 64), (104, 55)):
        fleck(px, dx, dy)
    out.append(px)
    return out


def air3_frames(clean: dict) -> list[np.ndarray]:
    """AIR 3 WHIRL WIND: a low crouch calls a spinning funnel of wind up from the ground in front."""
    gather, lift, slam = clean[("attack2", 2)], clean[("attack2", 1)], clean[("attack2", 0)]
    ground = 82
    out = []
    px = gather.copy()                                 # f0: dust swirls, the funnel starts
    dust(px, 101, 80, 11, 3.0, seed=341)
    tornado(px, 101, ground, 54, 4.5, 13.0, seed=342, clip_h=10)
    for dx, dy in ((92, 70), (99, 64), (106, 68), (112, 72)):
        fleck(px, dx, dy)
    out.append(px)
    px = lift.copy()                                   # f1: the funnel pushes halfway up
    dust(px, 101, 80, 11, 3.0, seed=341)
    tornado(px, 101, ground, 54, 4.5, 13.0, seed=342, clip_h=28)
    for dx, dy in ((89, 62), (101, 50), (113, 58), (97, 43)):
        fleck(px, dx, dy, big=(dx == 101))
    out.append(px)
    px = slam.copy()                                   # f2: full funnel spins up (key)
    dust(px, 101, 80, 12, 3.2, seed=343)
    tornado(px, 101, ground, 54, 4.5, 13.0, seed=342)
    for dx, dy in ((88, 46), (101, 22), (113, 38), (96, 29), (107, 31), (118, 54)):
        fleck(px, dx, dy, big=(dx == 101))
    out.append(px)
    px = slam.copy()                                   # f3: the funnel twists and sways
    dust(px, 101, 80, 12, 3.2, seed=343)
    tornado(px, 100, ground, 56, 4.5, 13.5, seed=351, sway=-2.0)
    for dx, dy in ((91, 32), (99, 20), (111, 26), (103, 38), (120, 48)):
        fleck(px, dx, dy, big=(dx == 99))
    out.append(px)
    px = lift.copy()                                   # f4: the funnel sinks, flecks fall
    dust(px, 101, 80, 10, 2.6, seed=344)
    tornado(px, 101, ground, 54, 4.5, 13.0, seed=342, clip_h=20)
    for dx, dy in ((92, 60), (101, 52), (110, 58)):
        fleck(px, dx, dy)
    out.append(px)
    return out


def air4_frames(clean: dict) -> list[np.ndarray]:
    """AIR 4 AIR SLASH: the raised fist fills with wind and the high strike sweeps a crescent slash."""
    out = []
    px = clean[("attack1", 0)].copy()                  # f0: wind gathers on the raised fist
    wind_blob(px, 46, 42, 4.0, 3.5, seed=361, rim="y")
    for dx, dy in ((42, 34), (50, 32), (54, 40)):
        fleck(px, dx, dy)
    out.append(px)
    px = clean[("attack1", 1)].copy()                  # f1: the wind wraps the fist, a wisp beside it
    wind_blob(px, 45, 40, 5.5, 5.0, seed=362)
    wind_blob(px, 39, 33, 2.2, 2.0, seed=363, gain=0.9, rim="y")
    for dx, dy in ((40, 28), (51, 26), (56, 36), (43, 22)):
        fleck(px, dx, dy, big=(dx == 56))
    out.append(px)
    px = clean[("attack1", 2)].copy()                  # f2: the strike sweeps a crescent of wind (key)
    wind_crescent(px, 60, 56, 33, 143, 14, 5.0, seed=364)
    for dx, dy in ((92, 48), (98, 38), (84, 26), (70, 18)):
        fleck(px, dx, dy, big=(dx == 92))
    out.append(px)
    px = clean[("attack1", 3)].copy()                  # f3: the crescent thins into streaks
    wind_crescent(px, 60, 56, 33, 118, 26, 3.0, seed=365)
    for dx, dy in ((88, 50), (96, 42), (78, 28), (62, 20), (102, 54)):
        fleck(px, dx, dy)
    out.append(px)
    px = clean[("attack1", 4)].copy()                  # f4: flecks fall and dust drifts up
    for dx, dy in ((90, 44), (97, 48), (82, 40)):
        fleck(px, dx, dy)
    dust(px, 92, 61, 7, 3.5, seed=366)
    dust(px, 98, 52, 5, 3, seed=367)
    out.append(px)
    return out


# Element palettes, checked by tools/benderz_preview.py.
PALETTES = {"earth": (EARTH_COL, ECOL), "fire": (FIRE_COL, FCOL), "water": (WATER_COL, WCOL),
            "air": (AIR_COL, ACOL)}

BUILDERS = {
    "win": win_frames,
    "block": block_frames,
    "kick_high": kick_high_frames,
    "kick_front": kick_front_frames,
    "kick_back": kick_back_frames,
    "kick_sweep": kick_sweep_frames,
    "kick_spinjump": kick_spinjump_frames,
    "kick_frontjump": kick_frontjump_frames,
    "kick_low": kick_low_frames,
    "kick_highknee": kick_highknee_frames,
    "kick_knee": kick_knee_frames,
    "kick_shortjump": kick_shortjump_frames,
    "earth1": earth1_frames,
    "earth2": earth2_frames,
    "earth3": earth3_frames,
    "earth4": earth4_frames,
    "fire1": fire1_frames,
    "fire2": fire2_frames,
    "fire3": fire3_frames,
    "fire4": fire4_frames,
    "water1": water1_frames,
    "water2": water2_frames,
    "water3": water3_frames,
    "water4": water4_frames,
    "air1": air1_frames,
    "air2": air2_frames,
    "air3": air3_frames,
    "air4": air4_frames,
}
