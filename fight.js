/* Benderz fight screen - 1v1 versus: two players on one keyboard, one player vs the CPU,
   or training on a straw dummy.
   Fighters come from the four element .aseprite files, packed into fight/assets/*.png
   by tools/benderz_fight_atlas.py. All arena art, text and effects are drawn here. */
(() => {
  'use strict';

  const A = window.BENDERZ_ATLAS;
  // Touch play: on phones and tablets there are no move buttons. Finger gestures on the fight
  // do the same moves as the keyboard (see the Touch gestures section).
  // Add ?touch=1 to the page address to try the touch gestures on a computer.
  const TOUCH = (window.matchMedia && window.matchMedia('(pointer: coarse)').matches) || /[?&]touch=1/.test(location.search);
  const W = 640, H = 360, GROUND = 304;
  // The canvas backing store is SS times the logical 640x360 space, so the HD fighter cells
  // (2 pixels per logical pixel) land 1:1 on the screen. Everything else draws in logical units.
  const SS = 2;
  const MINX = 64, MAXX = 576, SEP = 46;
  const RUN_SPEED = 172, AIR_SPEED = 150, BACK_JUMP_VX = 190;
  const MAX_HP = 100, ROUND_TIME = 60;
  const INTRO_TIME = 1.15, RESULT_DELAY = 1.0;
  const JUMP_VZ = 260, JUMP_G = 600;

  // ------------------------------------------------------------------
  // 5x7 pixel font (same glyphs as src/font.lua, plus semicolon)
  // ------------------------------------------------------------------
  const FONT = {
    A: ['01110', '10001', '10001', '11111', '10001', '10001', '10001'],
    B: ['11110', '10001', '10001', '11110', '10001', '10001', '11110'],
    C: ['01110', '10001', '10000', '10000', '10000', '10001', '01110'],
    D: ['11110', '10001', '10001', '10001', '10001', '10001', '11110'],
    E: ['11111', '10000', '10000', '11110', '10000', '10000', '11111'],
    F: ['11111', '10000', '10000', '11110', '10000', '10000', '10000'],
    G: ['01110', '10001', '10000', '10111', '10001', '10001', '01111'],
    H: ['10001', '10001', '10001', '11111', '10001', '10001', '10001'],
    I: ['11111', '00100', '00100', '00100', '00100', '00100', '11111'],
    J: ['00111', '00010', '00010', '00010', '00010', '10010', '01100'],
    K: ['10001', '10010', '10100', '11000', '10100', '10010', '10001'],
    L: ['10000', '10000', '10000', '10000', '10000', '10000', '11111'],
    M: ['10001', '11011', '10101', '10101', '10001', '10001', '10001'],
    N: ['10001', '11001', '10101', '10011', '10001', '10001', '10001'],
    O: ['01110', '10001', '10001', '10001', '10001', '10001', '01110'],
    P: ['11110', '10001', '10001', '11110', '10000', '10000', '10000'],
    Q: ['01110', '10001', '10001', '10001', '10101', '10010', '01101'],
    R: ['11110', '10001', '10001', '11110', '10100', '10010', '10001'],
    S: ['01111', '10000', '10000', '01110', '00001', '00001', '11110'],
    T: ['11111', '00100', '00100', '00100', '00100', '00100', '00100'],
    U: ['10001', '10001', '10001', '10001', '10001', '10001', '01110'],
    V: ['10001', '10001', '10001', '10001', '10001', '01010', '00100'],
    W: ['10001', '10001', '10001', '10101', '10101', '11011', '10001'],
    X: ['10001', '10001', '01010', '00100', '01010', '10001', '10001'],
    Y: ['10001', '10001', '01010', '00100', '00100', '00100', '00100'],
    Z: ['11111', '00001', '00010', '00100', '01000', '10000', '11111'],
    0: ['01110', '10001', '10011', '10101', '11001', '10001', '01110'],
    1: ['00100', '01100', '00100', '00100', '00100', '00100', '01110'],
    2: ['01110', '10001', '00001', '00010', '00100', '01000', '11111'],
    3: ['11110', '00001', '00001', '01110', '00001', '00001', '11110'],
    4: ['00010', '00110', '01010', '10010', '11111', '00010', '00010'],
    5: ['11111', '10000', '11110', '00001', '00001', '10001', '01110'],
    6: ['01110', '10000', '10000', '11110', '10001', '10001', '01110'],
    7: ['11111', '00001', '00010', '00100', '01000', '01000', '01000'],
    8: ['01110', '10001', '10001', '01110', '10001', '10001', '01110'],
    9: ['01110', '10001', '10001', '01111', '00001', '00001', '01110'],
    '!': ['00100', '00100', '00100', '00100', '00100', '00000', '00100'],
    '?': ['01110', '10001', '00001', '00010', '00100', '00000', '00100'],
    '.': ['00000', '00000', '00000', '00000', '00000', '00000', '00100'],
    ',': ['00000', '00000', '00000', '00000', '00000', '00100', '01000'],
    "'": ['00100', '00100', '00000', '00000', '00000', '00000', '00000'],
    '-': ['00000', '00000', '00000', '11111', '00000', '00000', '00000'],
    ':': ['00000', '00100', '00000', '00000', '00000', '00100', '00000'],
    ';': ['00000', '00100', '00000', '00000', '00100', '00100', '01000'],
    '/': ['00001', '00001', '00010', '00100', '01000', '10000', '10000'],
    '+': ['00000', '00100', '00100', '11111', '00100', '00100', '00000'],
    '=': ['00000', '00000', '11111', '00000', '11111', '00000', '00000'],
    '<': ['00010', '00100', '01000', '10000', '01000', '00100', '00010'],
    '>': ['01000', '00100', '00010', '00001', '00010', '00100', '01000'],
    ' ': ['00000', '00000', '00000', '00000', '00000', '00000', '00000'],
  };

  function textWidth(str, scale = 1, gap = 1) {
    let w = 0;
    for (const ch of String(str).toUpperCase()) w += (ch === ' ' ? 3 + gap : 5 + gap) * scale;
    return w - gap * scale;
  }

  function drawText(g, str, x, y, scale = 1, color = '#fff', opts = {}) {
    str = String(str).toUpperCase();
    const gap = opts.gap === undefined ? 1 : opts.gap;
    const w = textWidth(str, scale, gap);
    x = Math.round(x);
    if (opts.align === 'center') x = Math.round(x - w / 2);
    else if (opts.align === 'right') x = Math.round(x - w);
    y = Math.round(y);
    const pass = (ox, oy, col) => {
      let px0 = x;
      g.fillStyle = col;
      for (const ch of str) {
        if (ch === ' ') { px0 += (3 + gap) * scale; continue; }
        const glyph = FONT[ch] || FONT['?'];
        for (let r = 0; r < 7; r++) {
          const row = glyph[r];
          for (let c = 0; c < 5; c++) {
            if (row[c] === '1') g.fillRect(px0 + c * scale + ox, y + r * scale + oy, scale, scale);
          }
        }
        px0 += (5 + gap) * scale;
      }
    };
    if (opts.alpha !== undefined) g.save(), g.globalAlpha *= opts.alpha;
    if (opts.shadow) pass(opts.shadowDx === undefined ? 2 : opts.shadowDx, opts.shadowDy === undefined ? 2 : opts.shadowDy, opts.shadow);
    if (opts.outline) {
      const o = opts.outlineW === undefined ? (scale >= 3 ? 2 : 1) : opts.outlineW;
      for (const [ox, oy] of [[-o, 0], [o, 0], [0, -o], [0, o], [-o, -o], [o, -o], [-o, o], [o, o]]) pass(ox, oy, opts.outline);
    }
    pass(0, 0, color);
    if (opts.alpha !== undefined) g.restore();
    return w;
  }

  // ------------------------------------------------------------------
  // Small helpers
  // ------------------------------------------------------------------
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const inRect = (p, r) => p.x >= r.x && p.x <= r.x + r.w && p.y >= r.y && p.y <= r.y + r.h;

  function hexToRgb(h) {
    h = h.replace('#', '');
    return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)];
  }
  function rgbStr(r, g, b) { return `rgb(${Math.round(clamp(r, 0, 255))},${Math.round(clamp(g, 0, 255))},${Math.round(clamp(b, 0, 255))})`; }
  function shadeHex(hex, f) { const [r, g, b] = hexToRgb(hex); return rgbStr(r * f, g * f, b * f); }
  function hexA(hex, a) { const [r, g, b] = hexToRgb(hex); return `rgba(${r},${g},${b},${a})`; }
  function mixHex(a, b, t) {
    const A1 = hexToRgb(a), B1 = hexToRgb(b);
    return rgbStr(A1[0] + (B1[0] - A1[0]) * t, A1[1] + (B1[1] - A1[1]) * t, A1[2] + (B1[2] - A1[2]) * t);
  }
  function px(g, x, y, w, h, c) {
    g.fillStyle = c;
    g.fillRect(Math.round(x), Math.round(y), Math.round(w), Math.round(h));
  }
  function strokePx(g, x, y, w, h, t, c) {
    px(g, x, y, w, t, c); px(g, x, y + h - t, w, t, c);
    px(g, x, y, t, h, c); px(g, x + w - t, y, t, h, c);
  }
  function rng(seed) {
    let s = seed >>> 0;
    return () => { s = (Math.imul(s, 1664525) + 1013904223) >>> 0; return s / 4294967296; };
  }
  function pxCircle(g, cx, cy, r, c) {
    g.fillStyle = c;
    for (let y = -r; y <= r; y++) {
      const w = Math.floor(Math.sqrt(Math.max(0, r * r - y * y)));
      g.fillRect(cx - w, cy + y, 2 * w + 1, 1);
    }
  }
  function pxEllipseRing(g, cx, cy, rx, ry, c, th = 1) {
    g.fillStyle = c;
    for (let x = -rx; x <= rx; x++) {
      const t = x / rx;
      const yy = Math.round(ry * Math.sqrt(Math.max(0, 1 - t * t)));
      g.fillRect(cx + x, cy - yy, 1, th);
      g.fillRect(cx + x, cy + yy - th + 1, 1, th);
    }
  }
  function gradientAt(stops, t) {
    t = clamp(t, 0, 1);
    for (let i = 0; i < stops.length - 1; i++) {
      const [t0, c0] = stops[i], [t1, c1] = stops[i + 1];
      if (t <= t1) return mixHex(c0, c1, clamp((t - t0) / ((t1 - t0) || 1), 0, 1));
    }
    return stops[stops.length - 1][1];
  }

  // ------------------------------------------------------------------
  // Elements and moves
  // ------------------------------------------------------------------
  const ELEMENTS = {
    earth: {
      key: 'earth', name: 'EARTH', word: 'STONE', accent: '#9BCB5A', light: '#DEF5B0', dark: '#1E2A16',
      moves: { blast: 'STONE FIST', wall: 'ROCK WALL', burst: 'QUAKE STOMP', smash: 'EARTH SPIKES' },
    },
    fire: {
      key: 'fire', name: 'FIRE', word: 'FLAME', accent: '#FF7A2A', light: '#FFD98A', dark: '#35150E',
      moves: { blast: 'FIREBALL', wall: 'FLAME WALL', burst: 'FIRE PILLAR', smash: 'BLAZE FIST' },
    },
    water: {
      key: 'water', name: 'WATER', word: 'TIDE', accent: '#3FA8F0', light: '#BDEFFF', dark: '#0C2440',
      moves: { blast: 'WATER JET', wall: 'TIDE WAVE', burst: 'WATER SPOUT', smash: 'TIDE SLASH' },
    },
    air: {
      key: 'air', name: 'AIR', word: 'WIND', accent: '#B9E4DC', light: '#F4FFFC', dark: '#223C3A',
      moves: { blast: 'WIND BLAST', wall: 'GALE SHIELD', burst: 'WHIRL WIND', smash: 'AIR SLASH' },
    },
  };
  const ORDER = ['earth', 'fire', 'water', 'air'];

  // Hit boxes are measured in front of the attacker (x * facing), in canvas pixels.
  // hitZ is the highest jump height the move can still reach. lunge is forward speed.
  const ATTACKS = {
    // Jab, rising punch, dash punch: the 3-hit strike combo. The jab plays only the punch part
    // of attack3 (sub = [first frame, frame count] inside that animation).
    combo: [
      { anim: 'attack3', sub: [1, 4], dmg: 6,  r0: 4, r1: 96,  kb: 16, ms: 55, hit: [1, 2], hitZ: 36, kind: 'combo', lunge: 30, lungeFrames: [1] },
      { anim: 'attack2', dmg: 9,  r0: 4, r1: 104, kb: 28, ms: 70, hit: [2, 3], hitZ: 36, kind: 'combo', lunge: 90, lungeFrames: [1, 2] },
      { anim: 'attack3', dmg: 13, r0: 4, r1: 110, kb: 40, ms: 72, hit: [2, 4], hitZ: 36, kind: 'combo', lunge: 130, lungeFrames: [1, 2, 3] },
    ],
    // Overhead punch: the high strike comes down on the foe.
    over:  { anim: 'attack1', dmg: 10, r0: 4, r1: 108, kb: 30, ms: 68, hit: [3, 4], hitZ: 36, kind: 'over', lunge: 80, lungeFrames: [1, 2] },
    // Shove: open-hand push. Almost no damage, but it throws the foe far away.
    shove: { anim: 'attack1', dmg: 2, r0: 4, r1: 92, kb: 120, ms: 52, hit: [2, 3], hitZ: 36, kind: 'shove', lunge: 24, lungeFrames: [1] },
    // The ten kicks: gesture-only (bottom half, one finger). Every kick uses the same leg
    // rig in tools/benderz_extra.py, so all ten share one natural leg length.
    // hop: a jump kick rises off the ground from hopFrame on (pixels per second).
    // hitZ is the highest jump height the move can reach: low kicks and the sweep hit only a grounded foe.
    high:      { anim: 'kick_high',      dmg: 12, r0: 4, r1: 108, kb: 40, ms: 74, hit: [2, 3], hitZ: 62, kind: 'high',      lunge: 65,  lungeFrames: [1] },
    front:     { anim: 'kick_front',     dmg: 9,  r0: 4, r1: 104, kb: 30, ms: 70, hit: [1, 2], hitZ: 40, kind: 'front',     lunge: 55,  lungeFrames: [1] },
    back:      { anim: 'kick_back',      dmg: 11, r0: 4, r1: 104, kb: 38, ms: 78, hit: [1, 2], hitZ: 44, kind: 'back',      lunge: 50,  lungeFrames: [1] },
    sweep:     { anim: 'kick_sweep',     dmg: 10, r0: 4, r1: 112, kb: 34, ms: 86, hit: [1, 2], hitZ: 8,  kind: 'sweep',     lunge: 85,  lungeFrames: [1, 2] },
    spinkick:  { anim: 'kick_spinjump',  dmg: 13, r0: 4, r1: 110, kb: 42, ms: 92, hit: [2, 3], hitZ: 58, kind: 'spinkick',  lunge: 95,  lungeFrames: [1, 2, 3], hop: 110, hopFrame: 1 },
    frontjump: { anim: 'kick_frontjump', dmg: 11, r0: 4, r1: 108, kb: 38, ms: 92, hit: [1, 2], hitZ: 50, kind: 'frontjump', lunge: 120, lungeFrames: [1, 2, 3], hop: 110, hopFrame: 1 },
    low:       { anim: 'kick_low',       dmg: 8,  r0: 4, r1: 104, kb: 26, ms: 74, hit: [1, 2], hitZ: 8,  kind: 'low',       lunge: 55,  lungeFrames: [1] },
    highknee:  { anim: 'kick_highknee',  dmg: 10, r0: 4, r1: 78,  kb: 30, ms: 68, hit: [1, 2], hitZ: 50, kind: 'highknee',  lunge: 45,  lungeFrames: [1] },
    knee:      { anim: 'kick_knee',      dmg: 7,  r0: 4, r1: 72,  kb: 22, ms: 58, hit: [1, 2], hitZ: 36, kind: 'knee',      lunge: 30,  lungeFrames: [1] },
    shortjump: { anim: 'kick_shortjump', dmg: 9,  r0: 4, r1: 98,  kb: 30, ms: 80, hit: [1, 2], hitZ: 40, kind: 'shortjump', lunge: 70,  lungeFrames: [1, 2], hop: 80, hopFrame: 1 },
    blast: { anim: 'm1', dmg: 15, r0: 4, r1: 150, kb: 44, ms: 80, hit: [2, 3], hitZ: 36, kind: 'blast', cdKey: 'blast', cd: 1.15 },
    smash: { anim: 'm4', dmg: 17, r0: 4, r1: 104, kb: 50, ms: 85, hit: [2, 3], hitZ: 36, kind: 'smash', cdKey: 'smash', cd: 1.05 },
    burst: { anim: 'm3', dmg: 14, r0: 14, r1: 165, kb: 36, ms: 85, hit: [2, 3], hitZ: 8,  kind: 'burst', cdKey: 'burst', cd: 1.7 },
    wall:  { anim: 'm2', dmg: 0,  ms: 90, hit: [], kind: 'wall', cdKey: 'wall', cd: 2.7, shieldTime: 1.25 },
  };
  // The gesture kinds that start a kick (see ATTACKS above and gLegSwipe below).
  const KICK_KINDS = new Set(['high', 'front', 'back', 'sweep', 'spinkick', 'frontjump', 'low',
                              'highknee', 'knee', 'shortjump']);
  const EL_TWEAK = {
    earth: { blast: { r1: 112, lunge: 230, lungeFrames: [0, 1, 2] }, smash: { r1: 128, kb: 42, hitZ: 24 } },
    fire: {},
    water: { blast: { cd: 1.2 } },
    air: {},
  };
  function moveDef(elKey, kind, idx = 0) {
    const base = kind === 'combo' ? ATTACKS.combo[idx] : ATTACKS[kind];
    const tw = kind === 'combo' ? {} : ((EL_TWEAK[elKey] && EL_TWEAK[elKey][kind]) || {});
    return Object.assign({}, base, tw);
  }

  const COMBO_GRACE = 0.3; // seconds a quick next tap still continues a combo
  const P1_KEYS = { left: 'KeyA', right: 'KeyD', jump: 'KeyW', block: 'KeyS', strike: 'KeyF', blast: 'KeyG', slash: 'KeyH' };
  const P2_KEYS = { left: 'ArrowLeft', right: 'ArrowRight', jump: 'ArrowUp', block: 'ArrowDown', strike: 'KeyK', blast: 'KeyL', slash: 'Semicolon' };

  // Layout rectangles (logical canvas pixels)
  const CARD_W = 150, CARD_H = 108, CARD_X = [11, 168, 325, 482], CARD_Y = [72, 194];
  const SELECT_MODE_PVP = { x: 176, y: 42, w: 92, h: 16 };
  const SELECT_MODE_CPU = { x: 274, y: 42, w: 84, h: 16 };
  const SELECT_MODE_TRAIN = { x: 364, y: 42, w: 100, h: 16 };
  const MODES = ['pvp', 'cpu', 'train'];
  const SELECT_START = { x: 200, y: 306, w: 240, h: 26 };
  const PAUSE_RESUME = { x: 112, y: 184, w: 192, h: 28 };
  const PAUSE_QUIT = { x: 336, y: 184, w: 192, h: 28 };
  const OVER_REMATCH = { x: 108, y: 206, w: 200, h: 28 };
  const OVER_CHANGE = { x: 332, y: 206, w: 200, h: 28 };
  const cardRect = (playerIdx, elIdx) => ({ x: CARD_X[elIdx], y: CARD_Y[playerIdx], w: CARD_W, h: CARD_H });

  // ------------------------------------------------------------------
  // Game state
  // ------------------------------------------------------------------
  const canvas = document.getElementById('game');
  const ctx = canvas.getContext('2d');
  ctx.imageSmoothingEnabled = false;

  // Touch landscape: make the canvas as wide as the screen, so the fight fills the whole screen
  // with no black bars. The 640x360 game stays in the middle; OX extra pixels are added on each side.
  let CW = W, OX = 0, ROT = false;
  function layoutCanvas() {
    // When the screen rotation is locked (or the browser cannot turn the page), portrait phones
    // get the CSS class rot90: the page is turned 90 degrees, so the game still fills the screen
    // in landscape. Then the logical landscape width is the window height and the height is the width.
    const rot = TOUCH && window.innerHeight > window.innerWidth;
    const vw = rot ? window.innerHeight : window.innerWidth;
    const vh = rot ? window.innerWidth : window.innerHeight;
    let ox = 0;
    if (TOUCH && vw > vh) {
      ox = Math.max(0, Math.round((H * vw / vh - W) / 2));
    }
    ROT = rot;
    document.documentElement.classList.toggle('rot90', rot);
    document.documentElement.classList.toggle('wide', TOUCH && vw * 9 >= vh * 16);
    if (ox !== OX || canvas.width !== (W + ox * 2) * SS) {
      OX = ox; CW = W + ox * 2;
      canvas.width = CW * SS; canvas.height = H * SS;
      ctx.imageSmoothingEnabled = false;
    }
  }
  window.addEventListener('resize', layoutCanvas);
  window.addEventListener('orientationchange', layoutCanvas);

  const G = {
    phase: 'select', paused: false, mode: TOUCH ? 'cpu' : 'pvp', picks: ['fire', 'water'],
    p1: null, p2: null, timeLeft: ROUND_TIME, introT: 0, fightBannerT: 0, overT: 0,
    winner: null, reason: 'ko', resultShown: false,
    shake: 0, shakeMag: 0, particles: [], floaters: [], t: 0,
    mouse: { x: -999, y: -999 }, bg: null, help: false, train: null,
    shots: [], fx: [],
  };

  const images = {};
  let loadedCount = 0, ready = false, loadError = false;
  for (const key of ORDER) {
    const img = new Image();
    img.onload = () => { loadedCount++; if (loadedCount === ORDER.length) ready = true; };
    img.onerror = () => { loadedCount++; loadError = true; if (loadedCount === ORDER.length) ready = true; };
    img.src = A.elements[key].sheet;
    images[key] = img;
  }

  // ------------------------------------------------------------------
  // Input
  // ------------------------------------------------------------------
  const HANDLED = new Set([
    'ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Space', 'Enter', 'Escape', 'Semicolon', 'Tab',
    'KeyA', 'KeyD', 'KeyW', 'KeyS', 'KeyF', 'KeyG', 'KeyH', 'KeyK', 'KeyL', 'KeyM', 'KeyP', 'KeyR',
  ]);
  const keys = new Set(), pressed = new Set();
  // Touch gestures hold walk and block in these per-side sets and put each finished
  // gesture (a tap, a swipe) into GEST[side].act (see Touch gestures).
  const tHeld = [new Set(), new Set()];
  const just = (code) => pressed.has(code);
  // Fighters read input through these helpers: keyboard or held gestures for people, CPU plan for the computer.
  const hasDown = (f, code) => (f.isCPU ? f.ai.held.has(code) : (keys.has(code) || tHeld[f.side].has(code)));
  const justDown = (f, code) => (f.isCPU ? f.ai.just.has(code) : just(code));
  function clearPresses() {
    pressed.clear();
  }

  window.addEventListener('keydown', (e) => {
    if (HANDLED.has(e.code)) e.preventDefault();
    if (e.repeat) return;
    keys.add(e.code);
    pressed.add(e.code);
    onMenuKey(e.code);
  });
  window.addEventListener('keyup', (e) => { keys.delete(e.code); });
  window.addEventListener('blur', () => { keys.clear(); clearPresses(); gReset(); });
  document.addEventListener('visibilitychange', () => { if (document.hidden) { keys.clear(); clearPresses(); gReset(); } });

  // ------------------------------------------------------------------
  // Touch gestures (phones and tablets). There are no move buttons: every
  // move is a finger gesture on the fight area. The fight area is split in two:
  // the TOP half does upper-body moves (arms) and the BOTTOM half does
  // lower-body moves (legs). Each gesture makes the body move it looks like.
  // Gestures do the same moves as the keyboard, so cooldowns, damage and the
  // combo rules stay the same.
  //   TOP HALF - UPPER BODY (arms)
  //     one finger  tap                  Jab (3 taps fast = 3-hit combo)
  //     one finger  swipe up             Rising punch
  //     one finger  swipe forward (flat) Dash punch
  //     one finger  swipe down           Overhead punch
  //     one finger  swipe back, any way  Shove: push the foe far away
  //     two fingers hold                 Block (works in either half)
  //     two fingers swipe up             Wall (element)
  //     two fingers swipe down           Smash (element)
  //     two fingers swipe toward foe     Blast (element)
  //   BOTTOM HALF - LOWER BODY (legs; every kick is one finger only)
  //     one finger  hold still + slide   Walk
  //     one finger  swipe up             Jump
  //     one finger  swipe back (flat)    Leap back: a jump away from the foe
  //     one finger  tap                  Knee kick
  //     one finger  two quick taps       High knee kick
  //     one finger  swipe forward, short Front kick
  //     one finger  swipe forward, long  High kick: reaches a foe in the air
  //     one finger  swipe down, short    Low kick: hits only a grounded foe
  //     one finger  swipe down, long     Sweep kick: hits only a grounded foe
  //     one finger  swipe down-forward   Sweep kick
  //     one finger  swipe up-forward, short  Short jump kick
  //     one finger  swipe up-forward, long   Front jump kick
  //     one finger  swipe up-back        Spinning jump kick
  //     one finger  swipe down-back      Back kick: turns away and drives the heel back
  //     two fingers tap                  Burst (element)
  // A swipe is straight up or straight down only when its sideways part is at most
  // half its up/down part. Every other swipe goes by its left/right direction.
  // A long swipe travels G_LONG pixels; a short swipe is a quick flick that stops
  // before that, and its move fires when the finger lifts.
  // Forward means toward the opponent. A swipe must start at once. If the finger
  // rests in place first, or moves too slowly for a swipe, the slide becomes a
  // walk (bottom half only) and never fires an attack. In 2 PLAYERS mode the
  // left half is P1 and the right half is P2; in each half the top is the arms
  // and the bottom is the legs.
  // ------------------------------------------------------------------
  const G_DIR = 20, G_FLICK = 48, G_LONG = 120, G_TWO_FLICK = 44, G_TAP_DIST = 14;   // canvas pixels
  const G_TAP_MS = 300, G_FLICK_MS = 220, G_TWO_FLICK_MS = 220, G_TWO_TAP_MS = 260, G_BURST_MS = 340;
  const G_ACT_MS = 260, G_HOLD_MS = 130, G_DBL_MS = 340;   // G_DBL_MS: two quick taps = High knee kick
  const G_WIDE = 0.5;                     // flat or straight swipe: the short side is at most half the long side
  const touchBarEl = document.getElementById('touchbar');
  const pauseBtn = document.getElementById('pauseBtn');
  const gCtl = (side) => (side === 0 ? P1_KEYS : P2_KEYS);
  const GEST = TOUCH ? [{ side: 0, ptrs: new Map(), two: null, act: null, tapT: 0 }, { side: 1, ptrs: new Map(), two: null, act: null, tapT: 0 }] : null;

  function gReset() {
    for (let i = 0; i < 2; i++) {
      tHeld[i].clear();
      if (GEST) { GEST[i].ptrs.clear(); GEST[i].two = null; GEST[i].act = null; GEST[i].tapT = 0; }
    }
  }
  // A finished gesture waits a moment for its fighter to be free to act.
  function gQueue(side, kind) { GEST[side].act = { kind, t: performance.now() }; }
  function gTake(side) {
    if (!GEST) return null;
    const a = GEST[side].act;
    if (!a) return null;
    GEST[side].act = null;
    return performance.now() - a.t > G_ACT_MS ? null : a.kind;
  }
  // During a combo, a strike gesture (tap, rising or dash swipe) queues the next hit.
  function gTakeStrike(side) {
    if (!GEST) return false;
    const a = GEST[side].act;
    if (!a || performance.now() - a.t > G_ACT_MS) return false;
    if (a.kind !== 'jab' && a.kind !== 'rising' && a.kind !== 'dash') return false;
    GEST[side].act = null;
    return true;
  }
  // Which way this side's fighter faces: +1 = right, -1 = left. Forward is toward the opponent.
  function gFacing(side) {
    const f = side === 0 ? G.p1 : G.p2;
    return f ? f.face : (side === 0 ? 1 : -1);
  }
  function gWalk(side, dir) {
    const K = gCtl(side);
    tHeld[side].delete(K.left); tHeld[side].delete(K.right);
    if (dir < 0) tHeld[side].add(K.left);
    else if (dir > 0) tHeld[side].add(K.right);
  }
  // Bottom half, one finger: the leg gesture map. Straight up = jump, flat back = leap back.
  // Flat forward, straight down and the up-forward diagonal each give two kicks: the short
  // one waits for the lift, the long one (G_LONG pixels) fires at once. Down-back = back kick,
  // up-back = spinning jump kick, down-forward = sweep kick.
  function gLegSwipe(side, ptr, dx, dy, adx, ady) {
    const fwd = dx * ptr.face0;
    const diag = adx > G_WIDE * ady && ady > G_WIDE * adx;
    if (adx <= G_WIDE * ady) {                    // straight up or straight down
      if (dy < 0) { gQueue(side, 'jump'); return; }
      ptr.pend = ['low', 'sweep']; return;
    }
    if (diag) {
      if (fwd > 0) {
        if (dy < 0) { ptr.pend = ['shortjump', 'frontjump']; return; }
        gQueue(side, 'sweep'); return;
      }
      gQueue(side, dy > 0 ? 'back' : 'spinkick'); return;
    }
    if (fwd < 0) { gQueue(side, 'leap'); return; }
    ptr.pend = ['front', 'high'];
  }
  function gSideOf(e) {
    if (G.mode !== 'pvp') return 0;
    return canvasPoint(e).x < W / 2 ? 0 : 1;
  }
  function gTrim(hist, now) {
    while (hist.length > 1 && (hist.length > 12 || now - hist[0].t > 240)) hist.shift();
  }
  function gCentroid(s) {
    const ps = Array.from(s.ptrs.values());
    return { x: (ps[0].x + ps[1].x) / 2, y: (ps[0].y + ps[1].y) / 2 };
  }

  function gDown(e) {
    if (!GEST || !ready || G.phase !== 'fight' || G.paused || G.help) return;
    if (e.pointerType === 'mouse' && e.button !== 0) return;
    e.preventDefault();
    const side = gSideOf(e), s = GEST[side], K = gCtl(side);
    const p = canvasPoint(e), now = performance.now();
    try { canvas.setPointerCapture(e.pointerId); } catch (_) { /* older browsers */ }
    // face0: the fighter's facing when the finger lands. The swipe uses it for forward/back,
    // so a fast slide back that starts a walk cannot turn the fighter and flip the swipe.
    s.ptrs.set(e.pointerId, { id: e.pointerId, x0: p.x, y0: p.y, x: p.x, y: p.y, t0: now, hist: [{ t: now, x: p.x, y: p.y }], fired: false, ignore: false, walk: 0, face0: gFacing(side), hold: false, lx: p.x, ly: p.y, lastT: now, zone: p.y < H / 2 ? 'up' : 'low', pend: null });
    const n = s.ptrs.size;
    if (n === 1) {
      s.two = null;
    } else if (n === 2) {
      // Second finger: Block starts. A quick lift of both fingers is a Burst tap.
      for (const q of s.ptrs.values()) { q.ignore = true; q.fired = true; q.walk = 0; q.pend = null; }
      gWalk(side, 0);
      tHeld[side].add(K.block);
      const base = new Map();
      for (const q of s.ptrs.values()) base.set(q.id, { x: q.x, y: q.y });
      const c = gCentroid(s);
      // The two-finger gesture belongs to the half where the first finger landed.
      const first = s.ptrs.values().next().value;
      s.two = { t0: now, fired: false, tapPending: false, moved: false, base, hist: [{ t: now, x: c.x, y: c.y }], zone: first.zone };
    } else if (s.two) {
      // Three or more fingers: keep Block, cancel the two-finger tap and flick.
      s.two.fired = true; s.two.tapPending = false;
    }
  }

  function gMove(e) {
    if (!GEST) return;
    for (let side = 0; side < 2; side++) {
      const s = GEST[side], ptr = s.ptrs.get(e.pointerId);
      if (!ptr) continue;
      e.preventDefault();
      const p = canvasPoint(e), now = performance.now();
      ptr.x = p.x; ptr.y = p.y;
      ptr.hist.push({ t: now, x: p.x, y: p.y });
      gTrim(ptr.hist, now);
      if (s.ptrs.size === 1) {
        // One finger: tap (on lift), hold-still-and-slide sideways to walk, or a fast swipe for a body move.
        // A finger that rests in place before it slides is walking, not swiping. The same
        // is true once the swipe time has passed without a swipe, so a late fast move
        // cannot turn a walk into a swipe.
        if (!ptr.fired && !ptr.hold) {
          if (Math.hypot(ptr.x - ptr.lx, ptr.y - ptr.ly) >= 2) {
            if (now - ptr.lastT >= G_HOLD_MS) ptr.hold = true;
            ptr.lx = ptr.x; ptr.ly = ptr.y; ptr.lastT = now;
          }
          if (now - ptr.t0 > G_FLICK_MS) ptr.hold = true;
        }
        if (!ptr.fired && !ptr.hold) {
          const h0 = ptr.hist[0], dx = ptr.x - h0.x, dy = ptr.y - h0.y;
          const adx = Math.abs(dx), ady = Math.abs(dy);
          if (now - h0.t <= G_FLICK_MS && dx * dx + dy * dy >= G_FLICK * G_FLICK) {
            ptr.fired = true; ptr.walk = 0; gWalk(side, 0);
            if (ptr.zone === 'up') {
              // Top half = arms: up / down = rising / overhead punch, back = shove, forward = dash punch.
              if (adx <= G_WIDE * ady) gQueue(side, dy < 0 ? 'rising' : 'over');
              else if (dx * ptr.face0 < 0) gQueue(side, 'shove');
              else if (ady <= G_WIDE * adx) gQueue(side, 'dash');
              else gQueue(side, dy < 0 ? 'rising' : 'over');
            } else {
              // Bottom half = legs. Every swipe is a kick (or jump / leap back); see gLegSwipe.
              gLegSwipe(side, ptr, dx, dy, adx, ady);
            }
            return;
          }
        }
        if (ptr.fired && ptr.pend) {
          // A short/long pair: the long move fires as soon as the finger reaches G_LONG.
          if (Math.hypot(ptr.x - ptr.x0, ptr.y - ptr.y0) >= G_LONG) {
            gQueue(side, ptr.pend[1]); ptr.pend = null;
          }
        }
        const wx = ptr.x - ptr.x0, wy = ptr.y - ptr.y0;
        if (Math.abs(wx) + Math.abs(wy) > 10) {
          ptr.ignore = false;
          if (s.two) s.two.tapPending = false;
        }
        // Walk is a leg move: only a finger in the bottom half can walk.
        let dir = 0;
        if (ptr.zone === 'low' && !ptr.fired && Math.abs(wx) >= G_DIR && Math.abs(wx) >= Math.abs(wy)) dir = wx > 0 ? 1 : -1;
        if (dir !== ptr.walk) { ptr.walk = dir; gWalk(side, dir); }
      } else if (s.ptrs.size === 2 && s.two) {
        const t = s.two, c = gCentroid(s);
        t.hist.push({ t: now, x: c.x, y: c.y });
        gTrim(t.hist, now);
        for (const b of t.base) { const q = s.ptrs.get(b[0]); if (q && Math.abs(q.x - b[1].x) + Math.abs(q.y - b[1].y) > 14) t.moved = true; }
        if (!t.fired) {
          const h0 = t.hist[0], dx = c.x - h0.x, dy = c.y - h0.y;
          if (now - h0.t <= G_TWO_FLICK_MS && dx * dx + dy * dy >= G_TWO_FLICK * G_TWO_FLICK) {
            t.fired = true; t.tapPending = false;
            if (t.zone === 'up') {
              // Top half, two fingers (element arm moves): up = Wall (the element rises in front),
              // down = Smash, toward the opponent = Blast.
              if (Math.abs(dy) >= Math.abs(dx)) {
                gQueue(side, dy < 0 ? 'wall' : 'smash');
              } else if (dx * gFacing(side) > 0) {
                gQueue(side, 'blast');
              }
            }
          }
        }
      }
      return;
    }
  }

  function gUp(e, cancelled) {
    if (!GEST) return;
    for (let side = 0; side < 2; side++) {
      const s = GEST[side], ptr = s.ptrs.get(e.pointerId);
      if (!ptr) continue;
      const K = gCtl(side), now = performance.now();
      s.ptrs.delete(e.pointerId);
      const n = s.ptrs.size;
      if (n === 0) {
        gWalk(side, 0);
        tHeld[side].delete(K.block);
        if (!cancelled) {
          if (s.two) {
            // Bottom half, two-finger tap = Burst: the element bursts out of the ground around you.
            if (s.two.tapPending && s.two.zone === 'low' && now - s.two.t0 <= G_BURST_MS) gQueue(side, 'burst');
          } else if (ptr.pend) {
            // A short swipe: it lifted before G_LONG, so the short kick of the pair fires now.
            gQueue(side, ptr.pend[0]);
          } else if (!ptr.fired && !ptr.ignore && now - ptr.t0 <= G_TAP_MS &&
                     Math.hypot(ptr.x - ptr.x0, ptr.y - ptr.y0) <= G_TAP_DIST) {
            if (ptr.zone === 'low') {
              // Tap in the bottom half = Knee kick; two quick taps = High knee kick.
              if (now - (s.tapT || 0) <= G_DBL_MS) { gQueue(side, 'highknee'); s.tapT = 0; }
              else { gQueue(side, 'knee'); s.tapT = now; }
            } else {
              // Tap in the top half = Jab. Three taps in a row make the combo.
              gQueue(side, 'jab');
            }
          }
        }
        s.two = null;
      } else if (n === 1) {
        // One finger lifted from a two-finger touch: Block ends. The other finger starts fresh.
        tHeld[side].delete(K.block);
        gWalk(side, 0);
        if (s.two && !s.two.fired && !s.two.moved && !cancelled && now - s.two.t0 <= G_TWO_TAP_MS) s.two.tapPending = true;
        const q = s.ptrs.values().next().value;
        q.x0 = q.x; q.y0 = q.y; q.t0 = now; q.fired = false; q.ignore = true; q.walk = 0; q.face0 = gFacing(side); q.pend = null;
        q.hold = false; q.lx = q.x; q.ly = q.y; q.lastT = now; q.hist = [{ t: now, x: q.x, y: q.y }];
      }
      return;
    }
  }

  if (TOUCH) {
    document.documentElement.classList.add('touch');
    document.body.classList.add('touch');
    if (touchBarEl) touchBarEl.hidden = false;
    canvas.addEventListener('pointerdown', gDown);
    canvas.addEventListener('pointermove', gMove);
    canvas.addEventListener('pointerup', (e) => gUp(e, false));
    canvas.addEventListener('pointercancel', (e) => gUp(e, true));
    canvas.addEventListener('contextmenu', (e) => e.preventDefault());
    if (pauseBtn) {
      pauseBtn.addEventListener('pointerdown', (e) => { e.preventDefault(); if (ready) onMenuKey('KeyP'); });
      pauseBtn.addEventListener('contextmenu', (e) => e.preventDefault());
    }
    const helpBtn = document.getElementById('helpBtn');
    if (helpBtn) {
      helpBtn.addEventListener('pointerdown', (e) => { e.preventDefault(); toggleHelp(); });
      helpBtn.addEventListener('contextmenu', (e) => e.preventDefault());
    }
    // Full screen from the start: the first touch goes full screen and asks the browser to turn
    // to landscape. That turn works even when the device has screen rotation locked. Browsers
    // that cannot turn the screen (some iPhones) still get the same sideways game through the
    // rot90 class that layoutCanvas adds in portrait.
    const fullBtn = document.getElementById('fullBtn');
    const fsEl = () => document.fullscreenElement || document.webkitFullscreenElement || null;
    const fsCan = !!(document.documentElement.requestFullscreen || document.documentElement.webkitRequestFullscreen);
    function lockLandscape() {
      const so = screen.orientation;
      if (!so || typeof so.lock !== 'function') return;
      try { const p = so.lock('landscape'); if (p && p.catch) p.catch(() => {}); } catch (_) { /* not allowed */ }
    }
    function enterFull() {
      if (fsEl() || !fsCan) return;
      const el = document.documentElement;
      try {
        if (el.requestFullscreen) {
          const p = el.requestFullscreen({ navigationUI: 'hide' });
          if (p && p.then) p.then(lockLandscape, () => {});
        } else {
          el.webkitRequestFullscreen();
          lockLandscape();
        }
      } catch (_) { /* not allowed */ }
    }
    function exitFull() {
      const ex = document.exitFullscreen || document.webkitExitFullscreen;
      if (!ex) return;
      try { const p = ex.call(document); if (p && p.catch) p.catch(() => {}); } catch (_) { /* not allowed */ }
    }
    function syncFullBtn() { if (fullBtn) fullBtn.hidden = !fsCan || !!fsEl(); }
    if (fullBtn) {
      fullBtn.addEventListener('pointerdown', (e) => { e.preventDefault(); if (fsEl()) exitFull(); else enterFull(); });
      fullBtn.addEventListener('contextmenu', (e) => e.preventDefault());
      syncFullBtn();
    }
    let fsAuto = false;
    document.addEventListener('pointerdown', () => { if (fsAuto) return; fsAuto = true; enterFull(); }, true);
    const onFsChange = () => { syncFullBtn(); layoutCanvas(); };
    document.addEventListener('fullscreenchange', onFsChange);
    document.addEventListener('webkitfullscreenchange', onFsChange);
  }

  // ------------------------------------------------------------------
  // Arena background (drawn once)
  // ------------------------------------------------------------------
  function buildBackground() {
    const c = document.createElement('canvas');
    c.width = W; c.height = H;
    const g = c.getContext('2d');
    const R = rng(20261223);

    // Sky: banded dusk gradient with dithered joins.
    const sky = [[0, '#070A18'], [0.32, '#101534'], [0.58, '#232455'], [0.80, '#49315F'], [1, '#7A4767']];
    for (let y = 0; y < 246; y += 2) px(g, 0, y, W, 2, gradientAt(sky, y / 246));
    for (let y = 6; y < 240; y += 6) {
      const col = gradientAt(sky, (y + 6) / 246);
      for (let x = ((y / 6) % 2 ? 0 : 2); x < W; x += 4) px(g, x, y, 2, 1, col);
    }
    // Stars
    for (let i = 0; i < 120; i++) {
      const x = Math.floor(R() * W), y = Math.floor(R() * 186);
      const pick = R();
      const col = pick < 0.55 ? '#8E9AD0' : (pick < 0.82 ? '#C8D2F6' : '#FFF1CC');
      const big = R() < 0.11;
      px(g, x, y, big ? 2 : 1, big ? 2 : 1, col);
      if (big && R() < 0.35) { px(g, x - 1, y, 1, 1, '#5E6AA0'); px(g, x + 2, y, 1, 1, '#5E6AA0'); }
    }
    // High wisps of cloud
    for (let i = 0; i < 7; i++) {
      const cx = Math.floor(R() * W), cy = 152 + Math.floor(R() * 34);
      px(g, cx - 50, cy, 100 + Math.floor(R() * 50), 2, 'rgba(70,62,110,0.45)');
      px(g, cx - 28, cy + 2, 70 + Math.floor(R() * 40), 1, 'rgba(96,80,128,0.35)');
    }
    // Moon
    for (const [rr, al] of [[60, 0.03], [49, 0.05], [41, 0.07]]) pxCircle(g, 474, 112, rr, `rgba(255,226,170,${al})`);
    pxCircle(g, 471, 115, 31, '#D6C09A');
    pxCircle(g, 475, 111, 30, '#F3E3C5');
    pxCircle(g, 464, 102, 5, '#E2D0AC');
    pxCircle(g, 486, 112, 7, '#E7D6B4');
    pxCircle(g, 470, 123, 4, '#E2D0AC');
    pxCircle(g, 493, 124, 3, '#E2D0AC');
    pxCircle(g, 479, 96, 3, '#E7D6B4');
    px(g, 459, 98, 2, 2, '#FFF6E0');

    // Mountains: back and mid ridges, drawn as pixel columns.
    const ridgeY = (pts, x) => {
      for (let i = 0; i < pts.length - 1; i++) {
        const [x0, y0] = pts[i], [x1, y1] = pts[i + 1];
        if (x >= x0 && x <= x1) return x0 === x1 ? Math.min(y0, y1) : y0 + (y1 - y0) * (x - x0) / (x1 - x0);
      }
      return null;
    };
    const drawRidge = (pts, baseY, col) => {
      g.fillStyle = col;
      for (let x = 0; x < W; x++) {
        const y = ridgeY(pts, x);
        if (y !== null) g.fillRect(x, Math.round(y), 1, baseY - Math.round(y));
      }
    };
    const snowCap = (x, y, w, h, col) => {
      for (let i = 0; i < h; i++) {
        const half = Math.round(w * i / h);
        px(g, x - half, y + i, half * 2 + 1, 1, col);
      }
    };
    const backPts = [[0, 212], [34, 196], [62, 176], [84, 188], [108, 199], [140, 181], [168, 200], [196, 172], [226, 198],
      [258, 186], [288, 204], [318, 192], [348, 206], [380, 186], [410, 204], [442, 166], [468, 186], [500, 204],
      [534, 178], [562, 198], [596, 172], [620, 196], [640, 186]];
    drawRidge(backPts, 246, '#1A1D44');
    for (const [sx, sy, sw, sh] of [[62, 177, 10, 11], [140, 182, 8, 8], [196, 173, 10, 11], [442, 167, 11, 12], [534, 179, 8, 9], [596, 173, 9, 10]]) {
      snowCap(sx, sy, sw, sh, '#4B4F84');
      snowCap(sx, sy + 2, Math.max(2, sw - 4), Math.max(3, sh - 4), '#6C70A4');
    }
    const midPts = [[0, 226], [40, 214], [78, 222], [120, 206], [160, 224], [205, 212], [250, 226], [296, 214],
      [340, 228], [382, 216], [426, 226], [470, 212], [512, 224], [552, 206], [590, 218], [620, 208], [640, 216]];
    drawRidge(midPts, 250, '#23264F');

    // Distant pagoda on the right hill.
    const pc = 430;
    px(g, pc - 4, 214, 8, 14, '#14152F');
    px(g, pc - 12, 212, 24, 3, '#14152F');
    px(g, pc - 15, 209, 3, 3, '#14152F'); px(g, pc + 12, 209, 3, 3, '#14152F');
    px(g, pc - 3, 203, 6, 10, '#14152F');
    px(g, pc - 9, 201, 18, 3, '#14152F');
    px(g, pc - 12, 198, 3, 3, '#14152F'); px(g, pc + 9, 198, 3, 3, '#14152F');
    px(g, pc - 2, 193, 4, 9, '#14152F');
    px(g, pc - 6, 191, 12, 3, '#14152F');
    px(g, pc - 8, 188, 2, 3, '#14152F'); px(g, pc + 6, 188, 2, 3, '#14152F');
    px(g, pc - 1, 182, 2, 10, '#14152F');
    px(g, pc - 2, 180, 4, 2, '#14152F');
    px(g, pc - 1, 217, 2, 3, '#FFC65C'); px(g, pc - 1, 206, 2, 2, '#FFC65C'); px(g, pc, 195, 1, 2, '#FFD98A');

    // Courtyard wall.
    const wallTop = 218, wallBottom = 290;
    px(g, 0, wallTop, W, 5, '#464B7A');
    px(g, 0, wallTop, W, 2, '#60669C');
    px(g, 0, wallTop + 5, W, 2, '#101124');
    px(g, 0, wallTop + 7, W, wallBottom - wallTop - 7, '#21223B');
    let row = 0;
    for (let y = wallTop + 7; y <= 270; y += 15, row++) {
      px(g, 0, y, W, 1, '#15162B');
      const off = row % 2 ? 22 : 44;
      for (let x = off; x < W; x += 44) px(g, x, y + 1, 1, 14, '#15162B');
      for (let i = 0; i < 7; i++) {
        const bx = Math.floor(R() * 14) * 44 + off + 2;
        if (bx + 22 < W) px(g, bx, y + 2, 16 + Math.floor(R() * 16), 1, '#2B2D4D');
      }
    }
    px(g, 0, 285, W, 5, '#15162B');

    // Hanging banners.
    for (const bx of [96, 516]) {
      const bw = 28;
      px(g, bx - 5, 226, bw + 10, 2, '#C69A48');
      px(g, bx - 5, 226, bw + 10, 1, '#F2CE7A');
      px(g, bx, 228, bw, 44, '#124E52');
      px(g, bx, 228, 2, 44, '#0C3538');
      px(g, bx + bw - 2, 228, 2, 44, '#0C3538');
      const cx = bx + bw / 2, cy = 250;
      for (let dy = -8; dy <= 8; dy++) {
        const w = 8 - Math.abs(dy);
        if (w > 0) px(g, cx - w, cy + dy, w * 2, 1, dy === 0 ? '#D9A84A' : '#3FB8B0');
      }
      px(g, cx - 2, cy - 2, 4, 4, '#D9A84A');
      for (let i = 0; i < 8; i++) {
        const tw = bw / 2 - Math.min(bw / 2, i);
        px(g, bx, 272 + i, tw, 1, '#124E52');
        px(g, bx + bw - tw, 272 + i, tw, 1, '#124E52');
      }
      px(g, bx, 272, 1, 8, '#0C3538');
      px(g, bx + bw - 1, 272, 1, 8, '#0C3538');
      px(g, bx, 272, bw, 1, '#0C3538');
    }

    // Pillars with braziers.
    const pillar = (cx) => {
      px(g, cx - 22, 280, 44, 12, '#2A2C4C');
      px(g, cx - 22, 280, 44, 2, '#4A4F7E');
      px(g, cx - 18, 276, 36, 5, '#34375C');
      px(g, cx - 18, 276, 36, 1, '#555A8C');
      px(g, cx - 14, 162, 28, 115, '#2A2C4C');
      px(g, cx - 14, 162, 8, 115, '#393C66');
      px(g, cx - 14, 162, 2, 115, '#4A4F7E');
      px(g, cx + 9, 162, 5, 115, '#1D1E36');
      for (const by of [178, 202, 226, 250]) {
        px(g, cx - 14, by, 28, 2, '#1A1B32');
        px(g, cx - 14, by + 2, 28, 1, '#3D406B');
      }
      px(g, cx - 20, 150, 40, 12, '#2E3052');
      px(g, cx - 20, 150, 40, 2, '#5A5F93');
      px(g, cx - 16, 146, 32, 5, '#3A3D64');
      px(g, cx - 16, 146, 32, 1, '#6A6FA3');
      px(g, cx - 17, 138, 34, 3, '#3A3D64');
      px(g, cx - 17, 138, 34, 1, '#7A80B4');
      px(g, cx - 14, 141, 28, 3, '#2A2C4C');
      px(g, cx - 10, 144, 20, 2, '#20213A');
      px(g, cx - 6, 135, 12, 3, '#1A1B32');
      px(g, cx - 4, 135, 8, 1, '#E6481A');
      px(g, cx - 2, 136, 4, 1, '#FFB52E');
      for (let i = 0; i < 9; i++) {
        const mx = cx - 20 + Math.floor(R() * 40), my = 287 + Math.floor(R() * 4);
        px(g, mx, my, 2, 1, '#2F5B3B');
      }
    };
    pillar(48);
    pillar(592);

    // Floor.
    px(g, 0, 290, W, 3, '#4B507E');
    px(g, 0, 290, W, 1, '#666CA2');
    px(g, 0, 293, W, 2, '#121327');
    px(g, 0, 295, W, 12, '#282A46');
    px(g, 0, 307, W, 19, '#242640');
    px(g, 0, 326, W, 21, '#20223A');
    px(g, 0, 347, W, 13, '#1A1C31');
    for (const yy of [307, 326, 347]) px(g, 0, yy, W, 1, '#121327');
    const floorRows = [[295, 306, 64, 0], [308, 325, 80, 24], [327, 346, 100, 50], [348, 359, 128, 16]];
    for (const [y0, y1, step, off] of floorRows) {
      for (let x = off; x < W; x += step) {
        px(g, x, y0, 1, y1 - y0 + 1, '#14152A');
        px(g, x + 1, y0, 1, Math.min(6, y1 - y0 + 1), '#2F3252');
      }
      for (let i = 0; i < 4; i++) {
        const sx = Math.floor(R() * W), sy = y0 + 2 + Math.floor(R() * Math.max(1, y1 - y0 - 4));
        px(g, sx, sy, 3 + Math.floor(R() * 8), 1, y0 < 310 ? '#303357' : '#292C48');
      }
    }
    // Inlaid duel ring on the floor.
    pxEllipseRing(g, 320, 324, 244, 25, '#3A3F6A', 2);
    pxEllipseRing(g, 320, 324, 228, 20, '#2E3256', 1);
    // Cracks and tufts at the wall foot.
    for (const [cx, len] of [[148, 16], [492, 18], [204, 10], [438, 10]]) {
      let yy = 292;
      for (let i = 0; i < len; i++) {
        const xx = cx + i;
        if (R() < 0.3) yy += R() < 0.5 ? 1 : -1;
        yy = clamp(yy, 290, 296);
        px(g, xx, yy, 1, 1, '#101124');
      }
    }
    for (const [gx, gw] of [[136, 6], [162, 4], [478, 7], [506, 4], [224, 3], [411, 4]]) {
      for (let i = 0; i < gw; i++) px(g, gx + i * 2, 290 - Math.floor(R() * 3), 1, 1 + Math.floor(R() * 3), '#3B7348');
    }

    // Soft vignette.
    let lg = g.createLinearGradient(0, 0, 60, 0);
    lg.addColorStop(0, 'rgba(3,5,12,0.5)'); lg.addColorStop(1, 'rgba(3,5,12,0)');
    g.fillStyle = lg; g.fillRect(0, 0, 60, H);
    lg = g.createLinearGradient(W - 60, 0, W, 0);
    lg.addColorStop(0, 'rgba(3,5,12,0)'); lg.addColorStop(1, 'rgba(3,5,12,0.5)');
    g.fillStyle = lg; g.fillRect(W - 60, 0, 60, H);
    lg = g.createLinearGradient(0, 0, 0, 68);
    lg.addColorStop(0, 'rgba(3,5,12,0.55)'); lg.addColorStop(1, 'rgba(3,5,12,0)');
    g.fillStyle = lg; g.fillRect(0, 0, W, 68);
    lg = g.createLinearGradient(0, H - 34, 0, H);
    lg.addColorStop(0, 'rgba(3,5,12,0)'); lg.addColorStop(1, 'rgba(3,5,12,0.4)');
    g.fillStyle = lg; g.fillRect(0, H - 34, W, 34);
    return c;
  }

  // ------------------------------------------------------------------
  // Animated arena details
  // ------------------------------------------------------------------
  const EMBERS = (() => {
    const r = rng(99), list = [];
    for (let i = 0; i < 24; i++) {
      list.push({
        x: r() * W, off: r(), sp: 0.018 + 0.028 * r(), sway: 4 + 6 * r(), ph: r() * 6.28,
        c: r() < 0.65 ? '#FFB45A' : (r() < 0.5 ? '#FFE0A0' : '#6FE6D2'), s: r() < 0.25 ? 2 : 1,
      });
    }
    return list;
  })();

  function drawTorches(t) {
    // On a wide touch screen the mirrored side strips get their own flames at -48 and 640 + 48.
    const xs = OX > 0 ? [48, 592, -48, W + 48] : [48, 592];
    for (let i = 0; i < xs.length; i++) {
      const bx = xs[i], by = 137;
      const fl = 0.86 + 0.14 * Math.sin(t * 11 + i * 2.1);
      const grd = ctx.createRadialGradient(bx, by - 8, 2, bx, by - 8, 54 * fl);
      grd.addColorStop(0, 'rgba(255,170,70,0.26)');
      grd.addColorStop(0.45, 'rgba(255,140,50,0.09)');
      grd.addColorStop(1, 'rgba(255,140,50,0)');
      ctx.fillStyle = grd;
      ctx.fillRect(bx - 62, by - 68, 124, 124);
      const cols = ['#7A1C14', '#E6481A', '#FF7A1C', '#FFB52E', '#FFE488', '#FFF8DC'];
      for (let k = 0; k < 5; k++) {
        const h = 9 + 9 * Math.abs(Math.sin(t * (6.4 + k * 0.9) + i * 1.7 + k * 1.31)) + (k === 2 ? 6 : 0);
        const cx = bx + (k - 2) * 3.4 + Math.sin(t * 6 + k * 1.4 + i) * 1.3;
        for (let y = 0; y < h; y++) {
          const f = y / h;
          const w = Math.max(0, Math.round((1 - f) * 3.1 * (k === 2 ? 1.15 : 0.8)));
          for (let x = -w; x <= w; x++) {
            const rel = Math.abs(x) / (w + 0.5);
            let ci = Math.floor((1 - f) * (1 - rel * 0.7) * 5.4 + (k === 2 ? 0.9 : 0));
            ci = clamp(ci, 0, 5);
            px(ctx, cx + x, by - y - 2, 1, 1, cols[ci]);
          }
        }
      }
    }
  }

  function drawEmbers(t) {
    for (const e of EMBERS) {
      const prog = ((t * e.sp + e.off) % 1 + 1) % 1;
      const y = H - 14 - prog * (H - 56);
      const x = ((e.x + Math.sin(t * 0.8 + e.ph) * e.sway + prog * 26) % W + W) % W;
      ctx.globalAlpha = 0.42 * Math.sin(Math.PI * prog);
      px(ctx, x, y, e.s, e.s, e.c);
    }
    ctx.globalAlpha = 1;
  }

  // ------------------------------------------------------------------
  // Fighters
  // ------------------------------------------------------------------
  function createFighter(side, elKey) {
    const atlas = A.elements[elKey];
    const f = {
      side, elKey, el: ELEMENTS[elKey], atlas,
      controls: side === 0 ? P1_KEYS : P2_KEYS,
      x: side === 0 ? 150 : 490, z: 0, vz: 0, vx: 0, jvx: 0,
      face: side === 0 ? 1 : -1,
      hp: MAX_HP, hpShow: MAX_HP, hpGhost: MAX_HP, ghostDelay: 0,
      state: 'idle', anim: 'idle', animStart: atlas.anims.idle[0], animLen: atlas.anims.idle[1],
      animT: 0, animDone: false, frameIdx: 0, frame: atlas.anims.idle[0],
      attack: null, comboIdx: 0, comboQueue: 0, comboGrace: 0, hitDone: false, shotFired: false,
      shield: 0, cd: { blast: 0, wall: 0, burst: 0, smash: 0 },
    };
    f.isCPU = side === 1 && G.mode === 'cpu';
    if (f.isCPU) resetAI(f);
    return f;
  }

  // Training dummy: same fields as a fighter so moves, range checks and facing work on it,
  // but it never acts, never moves and never loses health.
  function createDummy() {
    return {
      side: 1, dummy: true, elKey: 'straw',
      el: { key: 'straw', name: 'STRAW', accent: '#D9B25C', light: '#F5E3A8', dark: '#3A2C14',
        moves: { blast: '-', wall: '-', burst: '-', smash: '-' } },
      x: 462, z: 0, vz: 0, vx: 0, jvx: 0, face: -1,
      hp: 1, hpShow: 1, hpGhost: 1, ghostDelay: 0,
      state: 'idle', anim: 'idle', animT: 0, animDone: false, frameIdx: 0, frame: 0,
      attack: null, comboIdx: 0, comboQueue: 0, comboGrace: 0, hitDone: false,
      shield: 0, cd: { blast: 0, wall: 0, burst: 0, smash: 0 },
      isCPU: false, wob: 0, flash: 0,
    };
  }
  function updateDummy(d, dt) {
    if (d.wob > 0) d.wob = Math.max(0, d.wob - dt * 2.2);
    if (d.flash > 0) d.flash = Math.max(0, d.flash - dt * 6);
  }

  // off / len: play only a window of the animation (for example the punch part of attack3).
  function setAnim(f, name, off = 0, len = 0) {
    const info = f.atlas.anims[name] || f.atlas.anims.idle;
    f.anim = name in f.atlas.anims ? name : 'idle';
    f.animStart = info[0] + off;
    f.animLen = len || (info[1] - off);
    f.animT = 0; f.animDone = false; f.frameIdx = 0; f.frame = f.animStart;
  }
  function setState(f, state) {
    f.state = state;
    if (state === 'idle') setAnim(f, 'idle');
    else if (state === 'run') setAnim(f, 'run');
    else if (state === 'block') setAnim(f, 'block');
  }
  function stepAnim(f, dt, ms, loop) {
    f.animT += dt * 1000;
    let idx = Math.floor(f.animT / ms);
    if (loop) { idx %= f.animLen; f.animDone = false; }
    else if (idx >= f.animLen) { idx = f.animLen - 1; f.animDone = true; }
    f.frameIdx = idx;
    f.frame = f.animStart + idx;
  }
  function moveX(f, opp, dx) {
    let nx = clamp(f.x + dx, MINX, MAXX);
    if (Math.abs(nx - opp.x) < SEP) nx = opp.x + (f.x <= opp.x ? -SEP : SEP);
    f.x = clamp(nx, MINX, MAXX);
  }
  function startAttack(f, opp, kind, idx, keepQueue = false) {
    const m = moveDef(f.elKey, kind, idx);
    f.face = opp.x >= f.x ? 1 : -1;
    f.state = 'attack'; f.attack = m; f.comboIdx = kind === 'combo' ? idx : 0;
    f.hitDone = false; f.shotFired = false; f.hopDone = false; f.vx = 0; f.comboGrace = 0;
    // A fresh combo clears the tap buffer; a chained hit keeps what is left of it.
    if (!(kind === 'combo' && keepQueue)) f.comboQueue = 0;
    setAnim(f, m.anim, m.sub ? m.sub[0] : 0, m.sub ? m.sub[1] : 0);
    if (m.cdKey) f.cd[m.cdKey] = m.cd;
  }
  function startWall(f, opp) {
    f.face = opp.x >= f.x ? 1 : -1;
    f.state = 'shield'; f.attack = null; f.comboQueue = 0; f.comboGrace = 0; f.hitDone = false; f.vx = 0;
    setAnim(f, ATTACKS.wall.anim);
    f.shield = ATTACKS.wall.shieldTime;
    f.cd.wall = ATTACKS.wall.cd;
  }
  function startJump(f, back) {
    f.state = 'jump'; f.vz = JUMP_VZ; f.vx = 0; f.jvx = back ? -f.face * BACK_JUMP_VX : 0; f.comboGrace = 0;
    setAnim(f, 'jump_up');
  }
  function endAttack(f, keepBlock) {
    f.attack = null; f.comboQueue = 0; f.hitDone = false;
    if (keepBlock) setState(f, 'block'); else setState(f, 'idle');
  }
  function targetInRange(f, opp, m) {
    const dx = (opp.x - f.x) * f.face;
    return dx >= m.r0 && dx <= m.r1 && opp.z <= (m.hitZ === undefined ? 36 : m.hitZ);
  }

  // Element Blast: Fire, Water and Air shoot a projectile from the fist at the key frame.
  // It flies across the whole arena and hits the first foe in its path (or a Wall, which absorbs
  // it; holding Block cuts its damage). Earth's Blast is a short dash punch, so it has no shot.
  const SHOT_SPEED = 520, SHOT_HIT_W = 20, SHOT_HIT_Z = 36;
  function spawnShot(f, m) {
    G.shots.push({
      side: f.side, atk: f, move: m, el: f.elKey, dir: f.face,
      x: f.x + f.face * 44, y: GROUND - 58, vx: f.face * SHOT_SPEED,
      hitZ: m.hitZ === undefined ? SHOT_HIT_Z : m.hitZ, t: 0,
    });
  }
  function updateShots(dt) {
    const hits = [];
    for (const s of G.shots) {
      const prev = s.x;
      s.x += s.vx * dt; s.t += dt;
      const def = s.side === 0 ? G.p2 : G.p1;
      if (def && def.state !== 'death' && def.state !== 'win') {
        const lo = Math.min(prev, s.x) - SHOT_HIT_W, hi = Math.max(prev, s.x) + SHOT_HIT_W;
        if (def.x >= lo && def.x <= hi && def.z <= s.hitZ) {
          s.dead = true;
          hits.push({ atk: s.atk, def, move: s.move, hx: s.x, hy: s.y + 2 });
        }
      }
      if (s.x < MINX - 30 || s.x > MAXX + 30 || s.t > 2.5) s.dead = true;
    }
    G.shots = G.shots.filter((s) => !s.dead);
    return hits;
  }
  // Short ground eruption at the foe when a Burst lands, so its reach is easy to see.
  function spawnGroundBurst(x, elKey) {
    G.fx.push({ x: Math.round(clamp(x, MINX, MAXX)), el: elKey, t: 0, life: 0.26 });
  }
  function updateFx(dt) {
    for (const q of G.fx) q.t += dt;
    G.fx = G.fx.filter((q) => q.t < q.life);
  }

  // ------------------------------------------------------------------
  // CPU opponent (P2 in VS CPU mode)
  // ------------------------------------------------------------------
  const AI_REACT = 0.42;       // chance to answer an incoming attack
  const AI_WALL_CHANCE = 0.3;  // chance to raise a wall against a Blast

  function resetAI(f) {
    f.ai = {
      held: new Set(), just: new Set(), act: null, t: 0.55, blockT: 0, moveT: 0, moveDir: 0,
      mash: 0, mashT: 0, seenAttack: null,
    };
  }

  // Called once per fight frame before the CPU fighter updates. It fills the
  // same kind of held/just key sets a player would produce on the keyboard.
  function cpuThink(f, opp, dt) {
    const ai = f.ai, K = f.controls;
    ai.held.clear(); ai.just.clear(); ai.act = null;
    const dist = Math.abs(opp.x - f.x);
    const toward = opp.x >= f.x ? 1 : -1;
    const away = -toward;

    ai.t -= dt;
    if (ai.blockT > 0) ai.blockT -= dt;
    if (ai.moveT > 0) ai.moveT -= dt;
    if (ai.mashT > 0) ai.mashT -= dt;

    // Delayed combo taps: press Strike again while the combo plays.
    if (ai.mash > 0 && ai.mashT <= 0) { ai.just.add(K.strike); ai.mash--; ai.mashT = 0.11; }

    // React once to each new opponent attack.
    const oppAtk = opp.state === 'attack' && opp.attack && !opp.hitDone ? opp.attack : null;
    if (oppAtk && ai.seenAttack !== opp.attack) {
      ai.seenAttack = opp.attack;
      if (dist <= 185 && f.state !== 'hit' && f.state !== 'death') {
        const roll = Math.random();
        if (oppAtk.kind === 'burst' && f.z === 0 && roll < 0.55) {
          // Burst cannot reach a fighter in the air.
          ai.just.add(K.jump);
          ai.moveDir = away; ai.moveT = 0.3;
        } else if (oppAtk.kind === 'blast' && f.cd.wall <= 0 && dist >= 96 && roll < AI_WALL_CHANCE) {
          ai.held.add(K.block); ai.just.add(K.blast); ai.blockT = 0.2;
        } else if (roll < AI_REACT) {
          ai.blockT = 0.24 + Math.random() * 0.1;
        }
      }
    } else if (!oppAtk) ai.seenAttack = null;

    // Keep blocking while the block timer runs.
    const canHoldBlock = f.state === 'idle' || f.state === 'run' || f.state === 'block' || f.state === 'shield';
    if (ai.blockT > 0 && canHoldBlock) {
      ai.held.add(K.block);
      return;
    }

    // Travel input from the last decision.
    if (ai.moveT > 0 && ai.moveDir !== 0) ai.held.add(ai.moveDir > 0 ? K.right : K.left);

    const busy = f.state === 'attack' || f.state === 'shield' || f.state === 'jump';
    if (ai.t <= 0) {
      ai.t = 0.16 + Math.random() * 0.2;
      if (!busy) decideCPU(f, opp, dist, toward, away, ai);
    }
  }

  function decideCPU(f, opp, dist, toward, away, ai) {
    const K = f.controls;
    const r = Math.random();

    // Wait out an opponent wall; poke with Blast at times.
    if (opp.state === 'shield') {
      ai.moveDir = dist < 170 ? away : toward; ai.moveT = 0.3;
      if (f.cd.blast <= 0 && dist >= 110 && dist <= 200 && r < 0.35) ai.just.add(K.blast);
      return;
    }

    if (dist <= 100) {
      // Close: Burst on a grounded foe, one of the kicks, overhead, Smash, shove or the 3-hit combo.
      if (opp.z <= 8 && f.cd.burst <= 0 && r < 0.13) { ai.held.add(K.block); ai.just.add(K.slash); return; }
      if (r < 0.25) { ai.act = 'high'; return; }
      if (r < 0.35) { ai.act = 'front'; return; }
      if (r < 0.45) { ai.act = 'knee'; return; }
      if (r < 0.53) { ai.act = 'highknee'; return; }
      if (opp.z === 0 && r < 0.63) { ai.act = 'low'; return; }
      if (opp.z === 0 && r < 0.71) { ai.act = 'sweep'; return; }
      if (r < 0.77) { ai.act = 'back'; return; }
      if (opp.z === 0 && r < 0.83) { ai.act = 'shortjump'; return; }
      if (r < 0.89) { ai.act = 'over'; return; }
      if (f.cd.smash <= 0 && r < 0.94) { ai.just.add(K.slash); return; }
      if (r < 0.97) { ai.act = 'shove'; return; }
      if (r < 0.99 || (f.cd.smash > 0 && f.cd.burst > 0)) { ai.mash = 3; ai.mashT = 0; return; }
      ai.moveDir = away; ai.moveT = 0.22;
      return;
    }
    if (dist <= 170) {
      if (f.cd.blast <= 0 && r < 0.34) { ai.just.add(K.blast); return; }
      if (opp.z === 0 && r < 0.46) { ai.act = 'sweep'; return; }
      if (r < 0.58) { ai.act = 'frontjump'; return; }
      if (r < 0.68) { ai.act = 'high'; return; }
      ai.moveDir = toward; ai.moveT = 0.3;
      return;
    }
    // Far: Fire, Water and Air Blasts fly across the arena; Earth's Blast is a short dash.
    if (f.cd.blast <= 0 && (f.elKey !== 'earth' || dist <= 205) && r < 0.4) { ai.just.add(K.blast); return; }
    if (r > 0.9) { ai.just.add(K.jump); ai.moveDir = toward; ai.moveT = 0.45; return; }
    ai.moveDir = toward; ai.moveT = 0.45;
  }

  function updateFighter(f, opp, dt, canAct) {
    for (const k in f.cd) if (f.cd[k] > 0) f.cd[k] = Math.max(0, f.cd[k] - dt);
    if (f.comboGrace > 0) f.comboGrace = Math.max(0, f.comboGrace - dt);

    // Health bars follow HP quickly; the pale ghost bar lags behind.
    f.hpShow += (f.hp - f.hpShow) * Math.min(1, dt * 16);
    if (Math.abs(f.hpShow - f.hp) < 0.05) f.hpShow = f.hp;
    if (f.ghostDelay > 0) f.ghostDelay = Math.max(0, f.ghostDelay - dt);
    else if (f.hpGhost > f.hp) f.hpGhost = Math.max(f.hp, f.hpGhost - 38 * dt);

    if (f.state === 'idle' || f.state === 'run' || f.state === 'jump' || f.state === 'block') {
      if (opp.x !== f.x) f.face = opp.x > f.x ? 1 : -1;
    }
    if (f.vx !== 0) {
      moveX(f, opp, f.vx * dt);
      f.vx *= Math.exp(-9 * dt);
      if (Math.abs(f.vx) < 3) f.vx = 0;
    }

    const K = f.controls;
    const blockHeld = hasDown(f, K.block);
    let pending = null;

    switch (f.state) {
      case 'idle':
      case 'run':
      case 'block': {
        if (!canAct) {
          if (f.state !== 'block') setState(f, 'idle');
          stepAnim(f, dt, f.state === 'block' ? 130 : 110, true);
          break;
        }
        let acted = false;
        // Touch: the last finished gesture does the move it stands for. The CPU uses the same moves
        // through its action slot (kick and overhead have no keyboard key).
        const ga = f.isCPU ? (f.ai.act || null) : gTake(f.side);
        if (f.isCPU) f.ai.act = null;
        if (ga) {
          acted = true;
          if (ga === 'jab') {
            const chain = f.comboGrace > 0 && f.comboIdx < 2;
            startAttack(f, opp, 'combo', chain ? f.comboIdx + 1 : 0);
          } else if (ga === 'rising') {
            startAttack(f, opp, 'combo', 1);
          } else if (ga === 'dash') {
            startAttack(f, opp, 'combo', 2);
          } else if (KICK_KINDS.has(ga)) {
            startAttack(f, opp, ga, 0);
          } else if (ga === 'over') {
            startAttack(f, opp, 'over', 0);
          } else if (ga === 'shove') {
            startAttack(f, opp, 'shove', 0);
          } else if (ga === 'leap') {
            startJump(f, true);
          } else if (ga === 'jump') {
            startJump(f);
          } else if (ga === 'blast') {
            if (f.cd.blast <= 0) startAttack(f, opp, 'blast', 0);
          } else if (ga === 'wall') {
            if (f.cd.wall <= 0) startWall(f, opp);
          } else if (ga === 'burst') {
            if (f.cd.burst <= 0) startAttack(f, opp, 'burst', 0);
          } else if (ga === 'smash') {
            if (f.cd.smash <= 0) startAttack(f, opp, 'smash', 0);
          }
          if (acted) break;
        }
        if (justDown(f, K.strike)) {
          // A quick tap right after a combo hit continues the combo instead of restarting it.
          const chain = f.comboGrace > 0 && f.comboIdx < 2;
          startAttack(f, opp, 'combo', chain ? f.comboIdx + 1 : 0); acted = true;
        } else if (justDown(f, K.blast)) {
          if (blockHeld) { if (f.cd.wall <= 0) startWall(f, opp); }
          else if (f.cd.blast <= 0) startAttack(f, opp, 'blast', 0);
          acted = true;
        } else if (justDown(f, K.slash)) {
          if (blockHeld) { if (f.cd.burst <= 0) startAttack(f, opp, 'burst', 0); }
          else if (f.cd.smash <= 0) startAttack(f, opp, 'smash', 0);
          acted = true;
        } else if (justDown(f, K.jump)) {
          startJump(f); acted = true;
        }
        if (acted) break;

        if (blockHeld && f.state !== 'block') setState(f, 'block');
        if (f.state === 'block') {
          if (!blockHeld) { setState(f, 'idle'); stepAnim(f, dt, 110, true); }
          else stepAnim(f, dt, 130, true);
          break;
        }
        const dir = (hasDown(f, K.right) ? 1 : 0) - (hasDown(f, K.left) ? 1 : 0);
        if (dir !== 0) {
          if (f.state !== 'run') setState(f, 'run');
          moveX(f, opp, dir * RUN_SPEED * dt);
          f.face = dir;
          stepAnim(f, dt, 70, true);
        } else {
          if (f.state !== 'idle') setState(f, 'idle');
          stepAnim(f, dt, 110, true);
        }
        break;
      }
      case 'jump': {
        f.z += f.vz * dt;
        f.vz -= JUMP_G * dt;
        if (f.jvx) moveX(f, opp, f.jvx * dt);   // leap back: carry the fighter away from the foe
        if (canAct) {
          const dir = (hasDown(f, K.right) ? 1 : 0) - (hasDown(f, K.left) ? 1 : 0);
          if (dir !== 0) { moveX(f, opp, dir * AIR_SPEED * dt); f.face = dir; }
        }
        const want = f.vz > 0 ? 'jump_up' : 'jump_down';
        if (f.anim !== want) setAnim(f, want);
        stepAnim(f, dt, 90, true);
        if (f.z <= 0) {
          f.z = 0; f.vz = 0; f.jvx = 0;
          if (canAct && blockHeld) setState(f, 'block'); else setState(f, 'idle');
        }
        break;
      }
      case 'attack': {
        const m = f.attack;
        if (m.hop && !f.hopDone && f.frameIdx >= (m.hopFrame || 0)) { f.hopDone = true; f.vz = m.hop; }
        if (f.z > 0 || f.vz > 0) {
          // Jump kick: rise, then fall like a normal jump, and land as the last frame ends.
          f.z += f.vz * dt; f.vz -= JUMP_G * dt;
          if (f.z <= 0) { f.z = 0; f.vz = 0; }
        }
        if (m.lunge && m.lungeFrames && m.lungeFrames.indexOf(f.frameIdx) !== -1) {
          moveX(f, opp, f.face * m.lunge * dt);
        }
        if (canAct && m.kind === 'combo' && f.comboIdx + f.comboQueue < 2 &&
            (justDown(f, K.strike) || gTakeStrike(f.side))) f.comboQueue++;
        stepAnim(f, dt, m.ms, false);
        if (m.kind === 'blast' && f.elKey !== 'earth') {
          // The shot leaves at the first hit frame; the melee check is skipped for it.
          if (!f.shotFired && f.frameIdx >= m.hit[0]) { f.shotFired = true; spawnShot(f, m); }
        } else if (!f.hitDone && m.hit.indexOf(f.frameIdx) !== -1 && targetInRange(f, opp, m)) {
          f.hitDone = true;
          pending = { atk: f, def: opp, move: m };
        }
        if (f.animDone) {
          f.z = 0; f.vz = 0;
          if (m.kind === 'combo' && f.comboQueue > 0 && f.comboIdx < 2) {
            f.comboQueue--;
            startAttack(f, opp, 'combo', f.comboIdx + 1, true);
          } else {
            // Keep the combo step open for a short moment so 3 separate taps still chain.
            if (m.kind === 'combo' && f.comboIdx < 2) f.comboGrace = COMBO_GRACE;
            endAttack(f, canAct && blockHeld);
          }
        }
        break;
      }
      case 'shield': {
        stepAnim(f, dt, ATTACKS.wall.ms, false);
        f.shield = Math.max(0, f.shield - dt);
        if (f.shield <= 0) {
          f.shield = 0;
          if (canAct && blockHeld) setState(f, 'block'); else setState(f, 'idle');
        }
        break;
      }
      case 'hit': {
        stepAnim(f, dt, 80, false);
        if (f.animDone) { if (canAct && blockHeld) setState(f, 'block'); else setState(f, 'idle'); }
        break;
      }
      case 'death': {
        stepAnim(f, dt, 85, false);
        break;
      }
      case 'win': {
        stepAnim(f, dt, 160, true);
        break;
      }
    }
    return pending;
  }

  // ------------------------------------------------------------------
  // Hits, KO, round flow
  // ------------------------------------------------------------------
  function addFloater(text, x, y, color, life = 0.65, scale = 2) {
    G.floaters.push({ text, x, y, color, life, max: life, scale, vy: -34 });
  }
  function spawnSparks(x, y, el, heavy, guarded) {
    const n = heavy ? 13 : (guarded ? 7 : 8);
    const cols = [el.light, el.accent, '#FFFFFF', el.accent];
    for (let i = 0; i < n; i++) {
      const a = Math.random() * Math.PI * 2;
      const sp = (guarded ? 50 : 70) + Math.random() * (heavy ? 180 : 105);
      G.particles.push({
        x, y, vx: Math.cos(a) * sp, vy: Math.sin(a) * sp - 40, g: 420,
        life: 0.28 + Math.random() * 0.22, max: 0.5, size: Math.random() < 0.35 ? 3 : 2,
        c: cols[i % cols.length],
      });
    }
    G.particles.push({ star: true, x, y, life: 0.09, max: 0.09, r: heavy ? 17 : (guarded ? 9 : 11), c: guarded ? '#DCE4FF' : '#FFFFFF' });
  }
  function kickShake(time, mag) {
    G.shake = Math.max(G.shake, time);
    G.shakeMag = Math.max(G.shakeMag, mag);
  }
  function applyDamage(f, dmg) {
    f.hp = Math.max(0, f.hp - dmg);
    f.ghostDelay = 0.35;
  }

  function resolveHits(pending) {
    for (const p of pending) {
      const atk = p.atk, def = p.def, m = p.move;
      if (def.hp <= 0 || def.state === 'death' || def.state === 'win') continue;
      const hx = p.hx !== undefined ? p.hx : (atk.x + def.x) / 2;
      const hy = p.hy !== undefined ? p.hy : GROUND - 52 - def.z;

      // An element wall (shield state) soaks up one whole hit.
      if (def.state === 'shield' && def.shield > 0) {
        def.shield = 0;
        const keep = hasDown(def, def.controls.block);
        setState(def, keep ? 'block' : 'idle');
        addFloater('WALL!', def.x, GROUND - 98 - def.z, def.el.light, 0.6, 2);
        spawnSparks(hx, hy, def.el, false, true);
        kickShake(0.09, 2);
        continue;
      }

      // Holding block cuts damage to a quarter and stops hit stun.
      if (def.state === 'block' && def.z === 0) {
        const chip = Math.max(1, Math.round(m.dmg * 0.25));
        applyDamage(def, chip);
        addFloater('BLOCK', def.x, GROUND - 96, '#DCE4FF', 0.5, 2);
        spawnSparks(hx, hy, def.el, false, true);
        kickShake(0.06, 1.2);
        continue;
      }

            // Clean hit.
      applyDamage(def, m.dmg);
      if (m.kind === 'burst') spawnGroundBurst(def.x, atk.elKey);
      addFloater('- ' + m.dmg, def.x, GROUND - 96 - def.z, m.dmg >= 14 ? atk.el.light : '#FFF4DC', 0.65, 2);
      spawnSparks(hx, hy, atk.el, m.dmg >= 14, false);
      kickShake(m.dmg >= 14 ? 0.18 : 0.1, m.dmg >= 14 ? 3.2 : 1.8);
      def.attack = null; def.comboQueue = 0; def.comboGrace = 0; def.shield = 0; def.hitDone = false;
      def.z = 0; def.vz = 0; def.jvx = 0;
      def.vx = atk.face * m.kb * 6;
      def.face = atk.x >= def.x ? 1 : -1;
      if (def.hp <= 0) { def.state = 'death'; setAnim(def, 'death'); }
      else { def.state = 'hit'; setAnim(def, 'hit'); }
    }
    if (G.phase === 'fight') {
      const d1 = G.p1.hp <= 0, d2 = G.p2.hp <= 0;
      if (d1 || d2) endRound(d1 && d2 ? -1 : (d1 ? 1 : 0), 'ko');
    }
  }

  // Training: a hit on the dummy rocks it, counts the combo and damage, and never ends the round.
  function resolveHitsTrain(pending) {
    const d = G.p2, tr = G.train;
    for (const p of pending) {
      const atk = p.atk, m = p.move;
      if (!m.dmg) continue;
      tr.combo++; tr.comboDmg += m.dmg; tr.comboT = 1.35;
      tr.total += m.dmg;
      if (tr.combo > tr.best) tr.best = tr.combo;
      if (tr.comboDmg > tr.bestDmg) tr.bestDmg = tr.comboDmg;
      d.wob = 1; d.flash = 1;
      const heavy = m.dmg >= 14;
      const hx = p.hx !== undefined ? p.hx : (atk.x + d.x) / 2, hy = p.hy !== undefined ? p.hy : GROUND - 54;
      if (m.kind === 'burst') spawnGroundBurst(d.x, atk.elKey);
      addFloater('-' + m.dmg, d.x + (Math.random() * 14 - 7), GROUND - 108 - Math.random() * 8, heavy ? atk.el.light : '#FFF4DC', 0.65, 2);
      spawnSparks(hx, hy, atk.el, heavy, false);
      kickShake(heavy ? 0.18 : 0.1, heavy ? 3.2 : 1.8);
    }
  }

  function endRound(winner, reason) {
    if (G.phase === 'over') return;
    G.phase = 'over'; G.overT = 0; G.winner = winner; G.reason = reason; G.resultShown = false;
    G.fightBannerT = 0;
    G.shots.length = 0; G.fx.length = 0;
    if (reason === 'time') {
      for (const f of [G.p1, G.p2]) {
        if (f.state !== 'death') {
          f.face = (f === G.p1 ? 1 : -1);
          setState(f, 'idle');
          f.attack = null; f.comboQueue = 0; f.vx = 0; f.z = 0; f.vz = 0; f.jvx = 0; f.shield = 0;
        }
      }
    }
    clearPresses();
    gReset();
    updateCursor();
  }

  function startFight() {
    if (!ready || loadError) return;
    const train = G.mode === 'train';
    G.p1 = createFighter(0, G.picks[0]);
    G.p2 = train ? createDummy() : createFighter(1, G.picks[1]);
    if (train) G.p1.x = 236;
    G.train = { combo: 0, comboDmg: 0, comboT: 0, best: 0, bestDmg: 0, total: 0 };
    G.phase = 'intro'; G.introT = 0; G.timeLeft = ROUND_TIME; G.fightBannerT = 0;
    G.overT = 0; G.winner = null; G.reason = 'ko'; G.resultShown = false; G.paused = false;
    G.particles.length = 0; G.floaters.length = 0; G.shake = 0; G.shakeMag = 0;
    G.shots.length = 0; G.fx.length = 0;
    keys.clear(); clearPresses(); gReset();
    updateCursor();
  }
  function quitToSelect() {
    G.phase = 'select'; G.paused = false; G.p1 = null; G.p2 = null; G.train = null;
    G.particles.length = 0; G.floaters.length = 0; G.shake = 0; G.shakeMag = 0;
    G.shots.length = 0; G.fx.length = 0;
    keys.clear(); clearPresses(); gReset();
    updateCursor();
  }
  function cyclePick(playerIdx, dir) {
    const idx = ORDER.indexOf(G.picks[playerIdx]);
    G.picks[playerIdx] = ORDER[(idx + dir + ORDER.length) % ORDER.length];
    updateLegend();
  }
  function setMode(m) {
    G.mode = m;
    updateLegend();
    updateCursor();
  }
  function cycleMode(dir) {
    setMode(MODES[(MODES.indexOf(G.mode) + dir + MODES.length) % MODES.length]);
  }

  function toggleHelp(force) {
    if (!TOUCH) return;
    G.help = force === undefined ? !G.help : !!force;
    clearPresses();
    gReset();
    updateCursor();
  }

  function onMenuKey(code) {
    if (!ready) return;
    if (G.help) { G.help = false; clearPresses(); gReset(); return; }
    if (G.phase === 'select') {
      if (code === 'Enter' || code === 'Space') { startFight(); return; }
      if (code === 'Tab' || code === 'KeyM') { cycleMode(1); return; }
      if (code === 'KeyA' || code === 'KeyD') { cyclePick(0, code === 'KeyD' ? 1 : -1); return; }
      if (G.mode !== 'train' && (code === 'ArrowLeft' || code === 'ArrowRight')) { cyclePick(1, code === 'ArrowRight' ? 1 : -1); return; }
      return;
    }
    if (G.phase === 'over') {
      if (G.overT < 0.7) return;
      if (code === 'Enter' || code === 'KeyR' || code === 'Space') startFight();
      else if (code === 'Escape') quitToSelect();
      return;
    }
    // intro or fight
    if (G.paused) {
      if (code === 'KeyP' || code === 'Enter') { G.paused = false; gReset(); clearPresses(); }
      else if (code === 'Escape') quitToSelect();
    } else if (G.phase === 'fight') {
      if (code === 'KeyP' || code === 'Escape') { G.paused = true; gReset(); clearPresses(); }
    }
  }

  function updateParticles(dt) {
    for (const p of G.particles) {
      p.life -= dt;
      if (!p.star) {
        p.x += p.vx * dt; p.y += p.vy * dt; p.vy += p.g * dt;
      }
    }
    G.particles = G.particles.filter((p) => p.life > 0);
  }
  function updateFloaters(dt) {
    for (const f of G.floaters) { f.y += f.vy * dt; f.vy *= Math.exp(-2.2 * dt); f.life -= dt; }
    G.floaters = G.floaters.filter((f) => f.life > 0);
  }

  function update(dt) {
    if (G.help) { clearPresses(); return; }
    if (G.phase === 'select') { clearPresses(); return; }
    if (G.paused) { clearPresses(); return; }
    updateParticles(dt);
    updateFloaters(dt);
    updateFx(dt);
    if (G.shake > 0) { G.shake = Math.max(0, G.shake - dt); if (G.shake === 0) G.shakeMag = 0; }

    if (G.phase === 'intro') {
      G.introT += dt;
      const dummy = G.p2 && G.p2.dummy;
      updateFighter(G.p1, G.p2, dt, false);
      if (dummy) updateDummy(G.p2, dt); else updateFighter(G.p2, G.p1, dt, false);
      if (G.introT >= INTRO_TIME) { G.phase = 'fight'; G.fightBannerT = 0.32; }
      clearPresses();
      return;
    }
    if (G.phase === 'fight') {
      if (G.fightBannerT > 0) G.fightBannerT = Math.max(0, G.fightBannerT - dt);
      const dummy = G.p2 && G.p2.dummy;
      if (!dummy) G.timeLeft = Math.max(0, G.timeLeft - dt);
      else if (G.train.comboT > 0) {
        G.train.comboT -= dt;
        if (G.train.comboT <= 0) { G.train.combo = 0; G.train.comboDmg = 0; }
      }
      const pending = updateShots(dt);
      const h1 = updateFighter(G.p1, G.p2, dt, true);
      if (G.p2.isCPU) cpuThink(G.p2, G.p1, dt);
      let h2 = null;
      if (dummy) updateDummy(G.p2, dt); else h2 = updateFighter(G.p2, G.p1, dt, true);
      if (h1) pending.push(h1);
      if (h2) pending.push(h2);
      if (pending.length) { if (dummy) resolveHitsTrain(pending); else resolveHits(pending); }
      clearPresses();
      if (!dummy && G.phase === 'fight' && G.timeLeft <= 0) {
        let win = -1;
        if (G.p1.hp > G.p2.hp) win = 0; else if (G.p2.hp > G.p1.hp) win = 1;
        endRound(win, 'time');
      }
      return;
    }
    if (G.phase === 'over') {
      G.overT += dt;
      updateFighter(G.p1, G.p2, dt, false);
      if (G.p2 && G.p2.dummy) updateDummy(G.p2, dt); else updateFighter(G.p2, G.p1, dt, false);
      if (G.winner === 0 || G.winner === 1) {
        const w = G.winner === 0 ? G.p1 : G.p2;
        if (G.overT > 0.55 && w.state !== 'win' && w.state !== 'death') {
          w.state = 'win'; w.attack = null; w.comboQueue = 0; w.vx = 0; w.z = 0; w.vz = 0; w.jvx = 0; w.shield = 0;
          w.face = w.side === 0 ? 1 : -1;
          setAnim(w, 'win');
        }
      }
      if (G.overT >= RESULT_DELAY) G.resultShown = true;
      clearPresses();
      return;
    }
    clearPresses();
  }

  // ------------------------------------------------------------------
  // Rendering: world
  // ------------------------------------------------------------------
  // Straw dummy for training mode: a wooden post with a burlap body, straw tufts and a target.
  // It rocks and flashes when a move lands, and it never attacks or falls.
  const STRAW_COL = {
    skin: '#C9A14E', skinHi: '#E4C477', skinLo: '#8E6A2E',
    rope: '#8B4A2B', ropeHi: '#B86A42',
    wood: '#7A5630', woodHi: '#A07644', woodLo: '#4E351C',
    ink: '#3A2712', red: '#C8452E', cream: '#F1E2B8',
  };

  function drawStrawDummy(d) {
    const f = d || { x: 566, wob: 0, flash: 0 };
    const S = STRAW_COL;
    const tint = (hex) => (f.flash > 0.02 ? mixHex(hex, '#FFFFFF', Math.min(0.8, f.flash * 0.85)) : hex);
    const ang = Math.sin(G.t * 30) * (f.wob || 0) * 0.13;
    const x = Math.round(f.x);
    ctx.fillStyle = 'rgba(2,4,10,0.55)';
    ctx.beginPath(); ctx.ellipse(x, GROUND + 1, 30, 6, 0, 0, Math.PI * 2); ctx.fill();
    ctx.save();
    ctx.translate(x, GROUND);
    ctx.rotate(ang);
    const P = (lx, ly, w, h, c) => px(ctx, lx, ly, w, h, tint(c));
    // Base and post.
    P(-22, -8, 44, 6, S.wood); P(-22, -8, 44, 2, S.woodHi); P(-7, -12, 14, 8, S.woodLo);
    P(-4, -46, 8, 36, S.wood); P(-4, -46, 3, 36, S.woodHi); P(2, -46, 2, 36, S.woodLo);
    P(-5, -26, 10, 3, S.rope);
    // Cross pole arms with straw hands.
    P(-36, -71, 72, 5, S.wood); P(-36, -71, 72, 1, S.woodHi); P(-36, -67, 72, 1, S.woodLo);
    P(-42, -73, 6, 8, S.skin); P(-42, -73, 6, 2, S.skinHi); P(36, -73, 6, 8, S.skin); P(36, -73, 6, 2, S.skinHi);
    // Torso (burlap sack).
    for (let yy = -76; yy <= -40; yy++) {
      const e = Math.min(yy + 76, -40 - yy);
      const hw = e < 3 ? 12 + e : 16;
      P(-hw, yy, hw * 2, 1, S.skin);
    }
    P(-14, -73, 3, 30, S.skinHi); P(-10, -73, 1, 30, S.skinHi); P(11, -73, 4, 30, S.skinLo);
    P(-19, -72, 4, 7, S.rope); P(15, -72, 4, 7, S.rope);
    // Straw tufts at the shoulders.
    P(-20, -68, 4, 2, S.skinHi); P(-20, -61, 3, 2, S.skinHi); P(-20, -55, 4, 2, S.skinLo);
    P(16, -66, 4, 2, S.skinHi); P(17, -58, 3, 2, S.skinLo);
    // Waist rope and knot.
    P(-17, -47, 34, 4, S.rope); P(-17, -47, 34, 1, S.ropeHi);
    P(7, -45, 5, 5, S.rope); P(7, -40, 2, 9, S.rope); P(11, -41, 2, 8, S.rope);
    // Target on the chest.
    pxCircle(ctx, 0, -60, 6, tint(S.red));
    pxCircle(ctx, 0, -60, 4, tint(S.cream));
    pxCircle(ctx, 0, -60, 2, tint(S.red));
    // Neck rope and head.
    P(-10, -80, 20, 3, S.rope); P(-10, -80, 20, 1, S.ropeHi);
    pxCircle(ctx, 0, -91, 11, tint(S.skin));
    P(-7, -99, 5, 2, S.skinHi); P(5, -84, 5, 2, S.skinLo);
    // Straw hair tufts.
    P(-4, -104, 2, 4, S.skinHi); P(0, -105, 2, 5, S.skin); P(4, -103, 2, 3, S.skinHi);
    P(-13, -94, 2, 4, S.skinHi); P(11, -94, 2, 4, S.skinLo);
    // Stitched X eyes and mouth.
    for (const ex of [-5, 4]) {
      P(ex - 1, -93, 1, 1, S.ink); P(ex, -92, 1, 1, S.ink); P(ex + 1, -91, 1, 1, S.ink);
      P(ex + 1, -93, 1, 1, S.ink); P(ex - 1, -91, 1, 1, S.ink);
    }
    P(-3, -86, 7, 1, S.ink); P(-3, -87, 1, 1, S.ink); P(0, -87, 1, 1, S.ink); P(3, -87, 1, 1, S.ink);
    ctx.restore();
  }

  function drawFighter(f) {
    if (f.dummy) { drawStrawDummy(f); return; }
    const sh = 1 - Math.min(0.55, f.z / 110);
    ctx.fillStyle = 'rgba(2,4,10,0.55)';
    ctx.beginPath();
    ctx.ellipse(Math.round(f.x), GROUND + 1, 26 * sh, 5.5 * sh, 0, 0, Math.PI * 2);
    ctx.fill();
    if (f.state !== 'death') {
      const gy = GROUND - 36 - f.z;
      const grd = ctx.createRadialGradient(f.x, gy, 4, f.x, gy, 58);
      grd.addColorStop(0, hexA(f.el.accent, 0.15));
      grd.addColorStop(1, hexA(f.el.accent, 0));
      ctx.fillStyle = grd;
      ctx.fillRect(f.x - 60, GROUND - 100 - f.z, 120, 110);
    }
    const img = images[f.elKey];
    if (!img || !img.complete || !img.naturalWidth) return;
    // A solid white blink on the death frame and during the victory pose? No: keep pure sprites.
    // Atlas cells are HD: cellW/cellH/pivotX/baseline are logical pixels, scale is source pixels
    // per logical pixel (2). The sprite is drawn at logical size, so the HD pixels land 1:1.
    const at = f.atlas, S = at.scale || 1;
    const col = f.frame % at.cols, row = Math.floor(f.frame / at.cols);
    ctx.save();
    ctx.translate(Math.round(f.x), Math.round(GROUND - f.z));
    ctx.scale(f.face, 1);
    ctx.imageSmoothingEnabled = true;
    ctx.imageSmoothingQuality = 'high';
    const sx = col * at.cellW * S, sy = row * at.cellH * S;
    ctx.drawImage(img, sx, sy, at.cellW * S, at.cellH * S, -at.pivotX, -at.baseline, at.cellW, at.cellH);
    ctx.restore();
  }

  // Element Blast projectile, drawn in game space so it reaches the foe across the arena.
  function drawShots() {
    for (const s of G.shots) {
      const d = s.dir, x = Math.round(s.x), y = Math.round(s.y), el = ELEMENTS[s.el];
      const pulse = 0.7 + 0.3 * Math.sin(G.t * 34);
      const grd = ctx.createRadialGradient(x, y, 2, x, y, 26);
      grd.addColorStop(0, hexA(el.accent, 0.3 * pulse));
      grd.addColorStop(1, hexA(el.accent, 0));
      ctx.fillStyle = grd; ctx.fillRect(x - 28, y - 28, 56, 56);
      if (s.el === 'fire') {
        // Blobby cartoon fireball: shrinking trail puffs behind, a round head with a
        // yellow core and dark outline, and loose square embers flying around it.
        for (let i = 5; i >= 1; i--) {
          const r = Math.max(2, Math.round(7 - i * 1.05));
          const tx = x - d * (5 + i * 4.2), ty = y + Math.round(Math.sin(G.t * 30 + i * 1.1) * (0.6 + i * 0.45));
          pxCircle(ctx, tx, ty, r + 1, '#5A1E16');
          pxCircle(ctx, tx, ty, r, i >= 3 ? '#C0381C' : '#F2782C');
          if (r >= 4) pxCircle(ctx, tx - d * 0.5, ty, Math.max(1, r - 3), i >= 3 ? '#F2782C' : '#FFAC38');
        }
        const bob = Math.round(Math.sin(G.t * 26) * 1.2);
        const hr = Math.round(9 * pulse);
        pxCircle(ctx, x + d * 2, y + bob, hr + 1, '#5A1E16');
        pxCircle(ctx, x + d * 2, y + bob, hr, '#C0381C');
        pxCircle(ctx, x + d * 2.4, y - 1, hr - 2, '#F2782C');
        pxCircle(ctx, x + d * 2.8, y, hr - 4, '#FFAC38');
        pxCircle(ctx, x + d * 3, y + 1, Math.max(2, hr - 6), '#FFDC5C');
        px(ctx, x + d * 3 - 2, y - 3, 2, 2, '#FFF6C0');
        for (let i = 0; i < 4; i++) {
          const a = G.t * 9 + i * 1.7;
          const ex = x + d * (10 + i * 4) + Math.round(Math.cos(a) * 5);
          const ey = y + Math.round(Math.sin(a * 1.3) * (9 + i * 2));
          px(ctx, ex, ey, i % 2 ? 3 : 2, i % 2 ? 3 : 2, '#FF9C44');
          px(ctx, ex, ey, 1, 1, '#FFDC5C');
        }
      } else if (s.el === 'water') {
        for (let i = 0; i < 13; i++) {
          const tx = x - d * (6 + i * 2.4), wob = Math.round(Math.sin(G.t * 24 + i * 0.7) * (2.5 - i * 0.12));
          const h = Math.max(1, Math.round((5 - i * 0.32) * pulse));
          px(ctx, tx, y + wob - h, 3, h * 2, i < 5 ? el.accent : shadeHex(el.accent, 0.65));
          if (i < 8) px(ctx, tx, y + wob - h, 1, 1, el.light);
          if (i % 3 === 1) px(ctx, tx, y + wob + (i % 2 ? 7 : -8), 2, 2, el.light);
        }
        pxCircle(ctx, x, y, 8, shadeHex(el.accent, 0.7));
        pxCircle(ctx, x + d, y, 7, el.accent);
        pxCircle(ctx, x + d * 2, y - 1, 4, el.light);
        px(ctx, x + d * 2 - 2, y - 3, 2, 2, '#FFFFFF');
      } else {
        // Air: a spinning gust with curved streaks and flecks.
        for (let i = 0; i < 12; i++) {
          const tx = x - d * (7 + i * 2.3), wob = Math.round(Math.sin(G.t * 26 + i * 0.9) * (3 - i * 0.15));
          px(ctx, tx, y + wob, 3, 1, i < 6 ? el.light : el.accent);
          if (i % 2 === 0) px(ctx, tx, y + wob + (i % 4 ? -4 : 4), 2, 1, el.accent);
          if (i % 3 === 0) px(ctx, tx, y + wob + (i % 2 ? 8 : -9), 2, 2, el.light);
        }
        pxEllipseRing(ctx, x, y, 9, 8, el.accent, 2);
        pxEllipseRing(ctx, x + d, y, 5, 5, el.light, 2);
        px(ctx, x - 1, y - 1, 2, 2, '#FFFFFF');
      }
    }
  }

  // Burst eruption at the impact spot.
  function drawFx() {
    for (const q of G.fx) {
      const el = ELEMENTS[q.el], k = clamp(q.t / q.life, 0, 1);
      const grow = Math.sin(Math.PI * Math.min(1, k * 1.25));
      const h = Math.round(8 + 46 * grow), w = Math.round(9 - 3 * k);
      const flic = Math.round(Math.sin(q.t * 60 + q.x) * 2);
      ctx.save();
      ctx.globalAlpha = clamp(1.2 - k, 0.25, 1);
      if (q.el === 'fire') {
        // Blobby fire column: round puffs stacked from the ground up, swelling and fading.
        const baseR = Math.max(4, 13 - 6 * k), topY = GROUND - 9 - 48 * grow;
        const sway = Math.sin(q.t * 24 + q.x) * 4;
        const n = 4;
        for (let i = 0; i < n; i++) {
          const f = i / (n - 1);
          const cy = Math.round(GROUND - 10 - (GROUND - 10 - topY) * f * 0.94);
          const cx = Math.round(q.x + sway * f);
          const r = Math.max(2, Math.round(baseR * (1 - 0.42 * f) * (1 + 0.10 * Math.sin(q.t * 40 + i))));
          pxCircle(ctx, cx, cy, r + 1, '#5A1E16');
          pxCircle(ctx, cx, cy, r, '#F2782C');
          pxCircle(ctx, cx - 1, cy - 1, Math.max(1, r - 2), '#FFAC38');
          pxCircle(ctx, cx - 1, cy + 1, Math.max(1, r - 4), '#FFDC5C');
          px(ctx, cx - 1, cy - 1, 1, 1, '#FFF6C0');
        }
        for (let i = 0; i < 4; i++) {
          const a = (i / 4) * Math.PI + q.t * 6, r = 8 + 22 * k;
          const ex = q.x + Math.round(Math.cos(a) * r), ey = GROUND - Math.round(Math.abs(Math.sin(a)) * r * 0.9) - 2;
          px(ctx, ex, ey, i % 2 ? 3 : 2, i % 2 ? 3 : 2, '#FF9C44');
          px(ctx, ex, ey, 1, 1, '#FFDC5C');
        }
        ctx.restore();
        continue;
      }
      for (let yy = 0; yy < h; yy++) {
        const f = yy / h, hw = Math.max(1, Math.round(w * (1 - f * 0.55) + (yy % 5 === 0 ? 1 : 0)));
        px(ctx, q.x - hw + flic * f, GROUND - yy, hw * 2, 1, f < 0.25 ? shadeHex(el.accent, 0.7) : (f < 0.7 ? el.accent : el.light));
      }
      px(ctx, q.x + flic - 2, GROUND - h, 4, 3, el.light);
      for (let i = 0; i < 4; i++) {
        const a = (i / 4) * Math.PI + q.t * 6, r = 8 + 22 * k;
        px(ctx, q.x + Math.round(Math.cos(a) * r), GROUND - Math.round(Math.abs(Math.sin(a)) * r * 0.9) - 2, 2, 2, el.light);
      }
      ctx.restore();
    }
  }

  function drawParticles() {
    for (const p of G.particles) {
      const k = clamp(p.life / p.max, 0, 1);
      if (p.star) {
        ctx.globalAlpha = k * 0.95;
        const r = p.r * (1.15 - k * 0.4);
        px(ctx, p.x - r, p.y - 1, r * 2, 2, p.c);
        px(ctx, p.x - 1, p.y - r, 2, r * 2, p.c);
      } else {
        ctx.globalAlpha = Math.min(1, k * 1.7);
        px(ctx, p.x, p.y, p.size, p.size, p.c);
      }
    }
    ctx.globalAlpha = 1;
  }

  function drawFloaters() {
    for (const f of G.floaters) {
      const a = clamp(f.life / 0.22, 0, 1);
      drawText(ctx, f.text, f.x, f.y, f.scale, f.color, { align: 'center', outline: '#05070E', outlineW: 1, alpha: a });
    }
  }

  // Arena backdrop: the 640x360 art in the middle, plus mirrored edge strips on wide touch screens.
  function drawBackground() {
    if (!G.bg) return;
    ctx.save();
    ctx.translate(-OX, 0);
    ctx.drawImage(G.bg, OX, 0);
    if (OX > 0) {
      ctx.save();
      ctx.translate(OX, 0); ctx.scale(-1, 1);
      ctx.drawImage(G.bg, 0, 0, OX, H, 0, 0, OX, H);
      ctx.restore();
      ctx.save();
      ctx.translate(CW, 0); ctx.scale(-1, 1);
      ctx.drawImage(G.bg, W - OX, 0, OX, H, 0, 0, OX, H);
      ctx.restore();
    }
    ctx.restore();
  }

  function renderWorld() {
    px(ctx, -OX, 0, CW, H, '#05070E');
    ctx.save();
    if (G.shake > 0) {
      const k = G.shakeMag * (G.shake / 0.18);
      ctx.translate(Math.round((Math.random() * 2 - 1) * k), Math.round((Math.random() * 2 - 1) * k));
    }
    drawBackground();
    drawTorches(G.t);
    drawEmbers(G.t);
    if (G.phase !== 'select' && G.p1 && G.p2) {
      const list = [G.p1, G.p2].sort((a, b) => a.x - b.x);
      for (const f of list) drawFighter(f);
      drawShots();
      drawFx();
      drawParticles();
      drawFloaters();
    }
    ctx.restore();
  }

  // ------------------------------------------------------------------
  // Rendering: HUD
  // ------------------------------------------------------------------
  function drawHealth(f, side) {
    const w = 250, h = 12, x = side === 0 ? 14 : 376, y = 18;
    const el = f.el;
    if (side === 0) drawText(ctx, 'P1  ' + el.name, 14, 5, 1, el.light, { outline: '#05070E' });
    else drawText(ctx, el.name + (f.isCPU ? '  CPU' : '  P2'), 626, 5, 1, el.light, { align: 'right', outline: '#05070E' });

    px(ctx, x - 2, y - 2, w + 4, h + 4, '#05070E');
    strokePx(ctx, x - 1, y - 1, w + 2, h + 2, 1, '#3A4569');
    px(ctx, x, y, w, h, '#141A2C');

    const frac = clamp(f.hpShow / MAX_HP, 0, 1);
    const ghost = clamp(f.hpGhost / MAX_HP, 0, 1);
    const drawBar = (v, col, top, bot) => {
      if (v <= 0) return;
      const bw = Math.round(w * v);
      const bx = side === 0 ? x : x + w - bw;
      if (top) { px(ctx, bx, y, bw, 4, top); px(ctx, bx, y + 4, bw, 5, col); px(ctx, bx, y + 9, bw, 3, bot || col); }
      else px(ctx, bx, y, bw, h, col);
    };
    drawBar(Math.max(ghost, frac), '#FFF4DC');
    drawBar(frac, el.accent, el.light, shadeHex(el.accent, 0.6));
    px(ctx, x + 1, y + 1, w - 2, 1, 'rgba(255,255,255,0.18)');
    for (let i = 1; i < 4; i++) px(ctx, x + Math.round(w * i / 4), y, 1, h, 'rgba(5,8,16,0.4)');

    // Special move chips: short key hint + cooldown fill.
    const labels = TOUCH ? ['BLAST', 'WALL', 'BURST', 'SMASH'] : (side === 0 ? ['G', 'S+G', 'S+H', 'H'] : ['L', 'DN+L', 'DN+;', ';']);
    const order = ['blast', 'wall', 'burst', 'smash'];
    const cw = 58, chh = 12, gap = 4;
    const x0 = side === 0 ? 14 : 626 - (cw * 4 + gap * 3);
    for (let i = 0; i < 4; i++) {
      const cxp = x0 + i * (cw + gap), cyp = 34;
      const cd = f.cd[order[i]];
      const maxCd = ATTACKS[order[i]].cd;
      const ok = cd <= 0.0001;
      px(ctx, cxp, cyp, cw, chh, ok ? el.dark : '#0C1120');
      if (!ok) px(ctx, cxp, cyp, Math.round(cw * (1 - cd / maxCd)), chh, shadeHex(el.accent, 0.32));
      strokePx(ctx, cxp, cyp, cw, chh, 1, ok ? el.accent : '#2A3352');
      drawText(ctx, labels[i], cxp + cw / 2, cyp + 3, 1, ok ? el.light : '#6B7698', { align: 'center' });
    }
  }

  function drawHUD() {
    if (G.mode === 'train') { drawTrainingHUD(); return; }
    px(ctx, -OX, 0, CW, 50, 'rgba(5,8,16,0.62)');
    px(ctx, -OX, 50, CW, 1, 'rgba(120,140,200,0.18)');
    // Health bars sit at the screen edges, also on a wide touch screen.
    ctx.save(); ctx.translate(-OX, 0); drawHealth(G.p1, 0); ctx.restore();
    ctx.save(); ctx.translate(OX, 0); drawHealth(G.p2, 1); ctx.restore();
    const tl = Math.max(0, Math.ceil(G.timeLeft));
    const low = G.phase === 'fight' && G.timeLeft <= 10;
    const tcol = low ? '#FF6B5E' : '#FFF4DC';
    drawText(ctx, String(tl).padStart(2, '0'), 320, 8, 3, tcol, {
      align: 'center', outline: '#05070E', outlineW: 1, shadow: '#000000', shadowDx: 2, shadowDy: 2,
    });
    px(ctx, 296, 32, 48, 1, '#3A4569');
    drawText(ctx, 'ROUND 1', 320, 36, 1, '#9AA3C7', { align: 'center' });
  }

  // Training HUD: P1 health and move chips on the left, no timer in the middle,
  // and the combo, damage and best run on the right.
  function drawTrainingHUD() {
    const tr = G.train;
    px(ctx, -OX, 0, CW, 50, 'rgba(5,8,16,0.62)');
    px(ctx, -OX, 50, CW, 1, 'rgba(120,140,200,0.18)');
    ctx.save(); ctx.translate(-OX, 0); drawHealth(G.p1, 0); ctx.restore();
    drawText(ctx, 'TRAIN', 320, 10, 2, '#57E0CC', { align: 'center', outline: '#05070E', outlineW: 1 });
    px(ctx, 296, 30, 48, 1, '#3A4569');
    drawText(ctx, 'DUMMY', 320, 35, 1, '#9AA3C7', { align: 'center' });
    ctx.save(); ctx.translate(OX, 0);
    drawText(ctx, 'STRAW DUMMY', 626, 5, 1, '#F5E3A8', { align: 'right', outline: '#05070E' });
    drawText(ctx, 'COMBO ' + tr.combo, 376, 16, 2, tr.combo >= 2 ? '#FFE08A' : '#FFF4DC', { outline: '#05070E', outlineW: 1 });
    drawText(ctx, 'DMG ' + tr.comboDmg, 376, 38, 1, '#C8D0E8');
    drawText(ctx, 'TOTAL ' + tr.total, 500, 38, 1, '#9AA3C7', { align: 'right' });
    drawText(ctx, 'BEST ' + tr.best + ' HIT ' + tr.bestDmg + ' DMG', 626, 38, 1, '#9AA3C7', { align: 'right' });
    ctx.restore();
  }

  function drawAnnouncer() {
    let text = null, color = '#FFF4DC', t = 0;
    if (G.phase === 'intro') {
      if (G.introT < 0.6) { text = 'READY?'; color = '#FFF4DC'; t = G.introT; }
      else { text = 'FIGHT!'; color = '#FFE08A'; t = G.introT - 0.6; }
    } else if (G.phase === 'fight' && G.fightBannerT > 0) {
      text = 'FIGHT!'; color = '#FFE08A'; t = 0.32 - G.fightBannerT;
    } else if (G.phase === 'over' && G.overT < 0.95) {
      text = G.reason === 'time' ? 'TIME!' : 'K.O.!';
      color = G.reason === 'time' ? '#FFF4DC' : '#FF8A70';
      t = G.overT;
    }
    if (!text) return;
    const a = Math.min(1, t / 0.08 + 0.2);
    drawText(ctx, text, 320, 112, 5, color, {
      align: 'center', gap: 1, outline: '#05070E', outlineW: 2, shadow: '#000000', shadowDx: 3, shadowDy: 3, alpha: a,
    });
  }

  // ------------------------------------------------------------------
  // Rendering: shared buttons and overlays
  // ------------------------------------------------------------------
  function drawButton(r, label, primary, hovered) {
    const bg = primary ? (hovered ? '#6BE9D6' : '#2FB8A8') : (hovered ? '#465485' : '#2A3352');
    const hi = primary ? '#9BF4E6' : '#5E6EA6';
    const lo = primary ? '#1C6F69' : '#1A2038';
    const col = primary ? '#06121A' : '#FFF4DC';
    px(ctx, r.x, r.y, r.w, r.h, '#05070E');
    px(ctx, r.x + 1, r.y + 1, r.w - 2, r.h - 2, bg);
    px(ctx, r.x + 1, r.y + 1, r.w - 2, 2, hi);
    px(ctx, r.x + 1, r.y + r.h - 4, r.w - 2, 3, lo);
    drawText(ctx, label, r.x + r.w / 2, r.y + Math.round((r.h - 14) / 2), 2, col, { align: 'center' });
  }

  function drawPauseOverlay() {
    px(ctx, -OX, 0, CW, H, 'rgba(4,7,14,0.66)');
    px(ctx, -OX, 104, CW, 152, 'rgba(7,11,22,0.95)');
    px(ctx, -OX, 104, CW, 2, '#2FB8A8');
    px(ctx, -OX, 254, CW, 2, '#1D6E68');
    drawText(ctx, 'PAUSED', 320, 118, 5, '#FFF4DC', {
      align: 'center', outline: '#05070E', outlineW: 2, shadow: '#1D6E68', shadowDx: 3, shadowDy: 3,
    });
    drawButton(PAUSE_RESUME, 'RESUME', true, inRect(G.mouse, PAUSE_RESUME));
    drawButton(PAUSE_QUIT, 'QUIT', false, inRect(G.mouse, PAUSE_QUIT));
    drawText(ctx, TOUCH ? 'TAP RESUME OR QUIT' : 'P / ENTER - RESUME     ESC - QUIT TO SELECT', 320, 226, 1, '#9AA3C7', { align: 'center' });
  }

  // Touch: the full gesture list, with the P1 element's move names.
  function drawHelpOverlay() {
    const el = ELEMENTS[G.picks[0]];
    const pvp = G.mode === 'pvp';
    px(ctx, -OX, 0, CW, H, 'rgba(4,7,14,0.8)');
    px(ctx, -OX, 2, CW, 294, 'rgba(7,11,22,0.97)');
    px(ctx, -OX, 2, CW, 2, '#2FB8A8');
    px(ctx, -OX, 294, CW, 2, '#1D6E68');
    drawText(ctx, 'HOW TO PLAY', 320, 9, 3, '#FFF4DC', {
      align: 'center', outline: '#05070E', outlineW: 2, shadow: '#1D6E68', shadowDx: 2, shadowDy: 2,
    });
    const row = (x, y, gest, move, gc, mc) => {
      drawText(ctx, gest, x, y, 1, gc);
      drawText(ctx, move, x + textWidth(gest, 1) + 9, y, 1, mc);
    };
    const gcol = '#9AA3C7', mcol = '#FFF4DC', hcol = '#57E0CC';
    drawText(ctx, 'TOP HALF = UPPER BODY', 30, 40, 2, hcol, { outline: '#05070E' });
    drawText(ctx, 'LOWER BODY: ONE FINGER', 318, 40, 2, hcol, { outline: '#05070E' });
    row(30, 60, 'TAP', 'JAB', hcol, mcol);
    row(30, 72, 'TAP 3 TIMES', '3-HIT COMBO', gcol, mcol);
    row(30, 84, 'SWIPE UP', 'RISING PUNCH', gcol, mcol);
    row(30, 96, 'SWIPE FORWARD', 'DASH PUNCH', gcol, mcol);
    row(30, 108, 'SWIPE DOWN', 'OVERHEAD PUNCH', gcol, mcol);
    row(30, 120, 'SWIPE BACK', 'SHOVE', gcol, mcol);
    row(30, 132, '2-FINGER HOLD', 'BLOCK, ANY HALF', gcol, el.light);
    row(318, 60, 'HOLD STILL + SLIDE', 'WALK', gcol, mcol);
    row(318, 72, 'SWIPE UP', 'JUMP', gcol, mcol);
    row(318, 84, 'SWIPE BACK', 'LEAP BACK', gcol, mcol);
    row(318, 96, 'TAP', 'KNEE KICK', hcol, mcol);
    row(318, 108, '2 QUICK TAPS', 'HIGH KNEE KICK', gcol, mcol);
    row(318, 120, 'SWIPE FORWARD SHORT', 'FRONT KICK', gcol, mcol);
    row(318, 132, 'SWIPE FORWARD LONG', 'HIGH KICK', gcol, mcol);
    row(318, 144, 'SWIPE DOWN SHORT', 'LOW KICK', gcol, mcol);
    row(318, 156, 'SWIPE DOWN LONG', 'SWEEP KICK', gcol, mcol);
    row(318, 168, 'SWIPE DOWN-FORWARD', 'SWEEP KICK', gcol, mcol);
    row(318, 180, 'SWIPE UP-FORWARD SHORT', 'SHORT JUMP KICK', gcol, mcol);
    row(318, 192, 'SWIPE UP-FORWARD LONG', 'FRONT JUMP KICK', gcol, mcol);
    row(318, 204, 'SWIPE UP-BACK', 'SPINNING JUMP KICK', gcol, mcol);
    row(318, 216, 'SWIPE DOWN-BACK', 'BACK KICK', gcol, mcol);
    row(318, 228, '2-FINGER TAP', 'BURST: ' + el.moves.burst, gcol, mcol);
    drawText(ctx, 'TWO FINGERS - ' + (pvp ? 'P1 ' : '') + el.name, 30, 150, 2, el.light, { outline: '#05070E' });
    row(30, 170, 'SWIPE UP', 'WALL: ' + el.moves.wall, gcol, mcol);
    row(30, 182, 'SWIPE DOWN', 'SMASH: ' + el.moves.smash, gcol, mcol);
    row(30, 194, 'SWIPE AT FOE', 'BLAST: ' + el.moves.blast, gcol, mcol);
    drawText(ctx, 'DIAGONALS: FORWARD ONES GO TOWARD THE FOE, BACK ONES GO AWAY.', 320, 240, 1, '#9AA3C7', { align: 'center' });
    drawText(ctx, 'SHORT SWIPES STOP BEFORE 120 PX AND FIRE ON LIFT. LONG SWIPES REACH 120 PX.', 320, 251, 1, '#9AA3C7', { align: 'center' });
    drawText(ctx, pvp ? '2 PLAYERS: P1 LEFT HALF, P2 RIGHT HALF. IN EACH HALF, TOP = ARMS, BOTTOM = LEGS.' : 'SWIPES START AT ONCE. TO WALK, HOLD STILL, THEN SLIDE IN THE BOTTOM HALF.', 320, 262, 1, '#9AA3C7', { align: 'center' });
    drawText(ctx, 'TAP ANYWHERE TO CLOSE', 320, 274, 2, '#57E0CC', { align: 'center', outline: '#05070E' });
  }

  function drawOverOverlay() {
    if (!G.resultShown) return;
    px(ctx, -OX, 0, CW, H, 'rgba(4,7,14,0.55)');
    const win = G.winner;
    const el = win === 0 ? G.p1.el : win === 1 ? G.p2.el : null;
    const accent = el ? el.accent : '#8A94B8';
    px(ctx, -OX, 96, CW, 188, 'rgba(7,11,22,0.95)');
    px(ctx, -OX, 96, CW, 2, accent);
    px(ctx, -OX, 282, CW, 2, shadeHex(accent, 0.55));
    px(ctx, -OX, 100, CW, 1, 'rgba(255,255,255,0.06)');
    let title, sub, tcol;
    if (win === 0 || win === 1) {
      const f = win === 0 ? G.p1 : G.p2;
      const who = win === 0 ? 'P1' : (f.isCPU ? 'CPU' : 'P2');
      title = `${who} ${f.el.name} WINS!`;
      sub = G.reason === 'ko' ? 'KNOCK OUT' : 'TIME UP';
      tcol = f.el.light;
    } else {
      title = 'DRAW';
      sub = G.reason === 'ko' ? 'DOUBLE KNOCK OUT' : 'TIME UP';
      tcol = '#FFF4DC';
    }
    drawText(ctx, title, 320, title === 'DRAW' ? 106 : 110, title === 'DRAW' ? 5 : 4, tcol, {
      align: 'center', gap: 1, outline: '#05070E', outlineW: 2, shadow: '#000000', shadowDx: 2, shadowDy: 3,
    });
    drawText(ctx, sub, 320, 152, 2, accent, { align: 'center', outline: '#05070E' });
    px(ctx, 240, 178, 160, 1, '#3A4569');
    drawButton(OVER_REMATCH, 'REMATCH', true, inRect(G.mouse, OVER_REMATCH));
    drawButton(OVER_CHANGE, 'CHANGE FIGHTERS', false, inRect(G.mouse, OVER_CHANGE));
    drawText(ctx, TOUCH ? 'TAP REMATCH OR CHANGE FIGHTERS' : 'ENTER / R - REMATCH     ESC - CHANGE FIGHTERS', 320, 246, 1, '#9AA3C7', { align: 'center' });
  }

  // ------------------------------------------------------------------
  // Rendering: pick screen
  // ------------------------------------------------------------------
  function drawSelectCard(playerIdx, elIdx) {
    const key = ORDER[elIdx], el = ELEMENTS[key];
    const r = cardRect(playerIdx, elIdx);
    const selected = G.picks[playerIdx] === key;
    const hov = inRect(G.mouse, r);
    px(ctx, r.x + 3, r.y + 3, r.w, r.h, 'rgba(0,0,0,0.35)');
    px(ctx, r.x, r.y, r.w, r.h, selected ? mixHex(el.dark, '#111729', 0.3) : (hov ? '#182037' : '#111729'));
    px(ctx, r.x, r.y, r.w, 3, selected ? el.accent : hexA(el.accent, 0.55));
    px(ctx, r.x + 2, r.y + r.h - 6, r.w - 4, 4, 'rgba(0,0,0,0.25)');
    if (selected) {
      strokePx(ctx, r.x, r.y, r.w, r.h, 2, el.accent);
      strokePx(ctx, r.x + 3, r.y + 3, r.w - 6, r.h - 6, 1, hexA(el.accent, 0.3));
    } else {
      strokePx(ctx, r.x, r.y, r.w, r.h, 1, hov ? el.accent : '#2A3352');
    }

    const img = images[key], atlas = A.elements[key], S = atlas.scale || 1;
    if (img && img.complete && img.naturalWidth) {
      const fr = atlas.anims.idle[0] + 3;
      const col = fr % atlas.cols, row = Math.floor(fr / atlas.cols);
      // The fighter figure (head to feet) of the idle frame, cut from the HD cell.
      // Crop window in HD cell pixels (cell origin 34,24 logical) is the old pack crop 90,82.
      const cropX = 90 - 34, cropY = 82 - 24, cropW = 92, cropH = 86;
      ctx.drawImage(img, col * atlas.cellW * S + cropX * S, row * atlas.cellH * S + cropY * S, cropW * S, cropH * S,
        r.x + r.w - cropW - 5, r.y + r.h - cropH - 1, cropW, cropH);
    }
    drawText(ctx, el.name, r.x + 8, r.y + 11, 2, selected ? el.light : '#E8ECF8', {
      gap: 0, shadow: '#05070E', shadowDx: 1, shadowDy: 1,
    });
    drawText(ctx, el.word, r.x + 8, r.y + 29, 1, selected ? el.accent : '#8A94B8');
    if (selected) {
      const tag = playerIdx === 0 ? 'P1' : (G.mode === 'cpu' ? 'CPU' : 'P2');
      const bw = textWidth(tag, 1) + 8;
      const bx = r.x + r.w - bw - 6, by = r.y + 7;
      px(ctx, bx, by, bw, 11, el.accent);
      drawText(ctx, tag, bx + bw / 2, by + 2, 1, '#071018', { align: 'center' });
    }
    if (hov && !selected) {
      drawText(ctx, 'PICK', r.x + r.w - 8, r.y + 9, 1, el.light, { align: 'right', outline: '#05070E' });
    }
  }

  function drawModeButton(r, label, active) {
    px(ctx, r.x, r.y, r.w, r.h, '#05070E');
    px(ctx, r.x + 1, r.y + 1, r.w - 2, r.h - 2, active ? '#2FB8A8' : (inRect(G.mouse, r) ? '#465485' : '#2A3352'));
    if (active) px(ctx, r.x + 1, r.y + 1, r.w - 2, 2, '#9BF4E6');
    drawText(ctx, label, r.x + r.w / 2, r.y + 5, 1, active ? '#06121A' : '#FFF4DC', { align: 'center' });
  }

  function renderSelect() {
    const cpu = G.mode === 'cpu', train = G.mode === 'train';
    drawBackground();
    px(ctx, -OX, 0, CW, H, 'rgba(6,9,18,0.72)');
    px(ctx, -OX, 0, CW, 3, '#2FB8A8');
    drawText(ctx, 'BENDERZ', 320, 4, 5, '#FFF4DC', {
      align: 'center', gap: 1, outline: '#05070E', outlineW: 2, shadow: '#1D6E68', shadowDx: 3, shadowDy: 3,
    });
    drawText(ctx, '1 V 1 ELEMENT FIGHTER', 6, 47, 1, '#9AA3C7', { outline: '#05070E' });
    drawModeButton(SELECT_MODE_PVP, '2 PLAYERS', G.mode === 'pvp');
    drawModeButton(SELECT_MODE_CPU, 'VS CPU', cpu);
    drawModeButton(SELECT_MODE_TRAIN, 'TRAINING', train);
    drawText(ctx, TOUCH ? 'TAP TO SWITCH' : 'TAB - MODE', 634, 47, 1, '#7C88AD', { align: 'right', outline: '#05070E' });

    for (let p = 0; p < 2; p++) {
      if (p === 1 && train) continue;
      const el = ELEMENTS[G.picks[p]];
      const tag = p === 0 ? 'P1' : (cpu ? 'CPU' : 'P2');
      const y = p === 0 ? 62 : 184;
      const sub = p === 0 ? ' - PICK YOUR ELEMENT' : (cpu ? ' - PICK THE CPU FIGHTER' : ' - PICK YOUR ELEMENT');
      drawText(ctx, tag, 12, y, 1, el.light, { outline: '#05070E' });
      drawText(ctx, sub, 12 + textWidth(tag, 1) + 1, y, 1, '#9AA3C7', { outline: '#05070E' });
      drawText(ctx, 'NOW: ' + el.name, 631, y, 1, el.accent, { align: 'right', outline: '#05070E' });
      for (let i = 0; i < ORDER.length; i++) drawSelectCard(p, i);
    }
    if (train) {
      px(ctx, 11, 184, 621, 118, '#111729');
      px(ctx, 11, 184, 621, 3, '#D9B25C');
      strokePx(ctx, 11, 184, 621, 118, 1, '#2A3352');
      drawText(ctx, 'TRAINING - STRAW DUMMY', 24, 198, 2, '#F5E3A8', { outline: '#05070E' });
      drawStrawDummy();
      drawText(ctx, 'TRAIN ON A STRAW DUMMY THAT STAYS STILL AND DOES NOT FIGHT BACK.', 24, 224, 1, '#C8D0E8');
      drawText(ctx, 'PRACTICE EVERY MOVE, COMBO AND ELEMENT MOVE.', 24, 238, 1, '#C8D0E8');
      drawText(ctx, 'THE SCREEN SHOWS YOUR COMBO, DAMAGE AND BEST RUN.', 24, 252, 1, '#C8D0E8');
      drawText(ctx, 'NO TIMER AND NO KNOCK OUT. PRESS P OR ESC TO LEAVE.', 24, 266, 1, '#9AA3C7');
      drawText(ctx, TOUCH ? 'PICK THE P1 ELEMENT ABOVE, THEN TAP START FIGHT' : 'A/D - P1 CARD   ENTER - START TRAINING', 24, 286, 1, '#57E0CC');
    }

    drawButton(SELECT_START, 'START FIGHT', true, inRect(G.mouse, SELECT_START));
    drawText(ctx, TOUCH ? 'TAP A CARD TO PICK  -  TAP START FIGHT  -  ? MOVES FOR GESTURES' : 'A/D - P1 CARD   LEFT/RIGHT - ' + (cpu ? 'CPU' : 'P2') + ' CARD   ENTER - FIGHT', 320, 340, 1, '#7C88AD', { align: 'center' });
  }

  // Touch: in 2 PLAYERS mode a dashed line marks the P1 half (left) and the P2 half (right).
  // The upper/lower body split is not drawn; the ? MOVES card explains it.
  function drawTouchSplit() {
    if (!TOUCH || !G.p1 || !G.p2 || G.mode !== 'pvp') return;
    for (let y = 56; y < 300; y += 12) px(ctx, 319, y, 2, 6, 'rgba(255,244,220,0.3)');
    ctx.save(); ctx.translate(-OX, 0);
    drawText(ctx, 'P1', 12, 344, 2, G.p1.el.light, { outline: '#05070E', alpha: 0.85 });
    ctx.restore();
    ctx.save(); ctx.translate(OX, 0);
    drawText(ctx, 'P2', 628, 344, 2, G.p2.el.light, { align: 'right', outline: '#05070E', alpha: 0.85 });
    ctx.restore();
  }

  function render() {
    ctx.setTransform(SS, 0, 0, SS, 0, 0);
    ctx.imageSmoothingEnabled = false;
    ctx.save();
    if (OX > 0) ctx.translate(OX, 0);
    if (!ready) {
      px(ctx, -OX, 0, CW, H, '#060912');
      drawBackground();
      px(ctx, -OX, 0, CW, H, 'rgba(5,8,16,0.84)');
      drawText(ctx, loadError ? 'SPRITE SHEET MISSING' : 'LOADING...', 320, 168, 3, '#FFF4DC', {
        align: 'center', outline: '#05070E', outlineW: 2,
      });
      ctx.restore();
      return;
    }
    if (G.phase === 'select') { renderSelect(); if (G.help) drawHelpOverlay(); ctx.restore(); return; }
    renderWorld();
    drawHUD();
    drawTouchSplit();
    drawAnnouncer();
    if (G.phase === 'over') drawOverOverlay();
    if (G.paused) drawPauseOverlay();
    if (G.help) drawHelpOverlay();
    ctx.restore();
  }

  // ------------------------------------------------------------------
  // Pointer input and legend
  // ------------------------------------------------------------------
  function interactiveAt(p) {
    if (!ready) return false;
    if (G.help) return true;
    if (G.phase === 'select') {
      if (inRect(p, SELECT_START) || inRect(p, SELECT_MODE_PVP) || inRect(p, SELECT_MODE_CPU) || inRect(p, SELECT_MODE_TRAIN)) return true;
      for (let i = 0; i < ORDER.length; i++) {
        if (inRect(p, cardRect(0, i)) || (G.mode !== 'train' && inRect(p, cardRect(1, i)))) return true;
      }
    } else if (G.paused) {
      if (inRect(p, PAUSE_RESUME) || inRect(p, PAUSE_QUIT)) return true;
    } else if (G.phase === 'over' && G.resultShown) {
      if (inRect(p, OVER_REMATCH) || inRect(p, OVER_CHANGE)) return true;
    }
    return false;
  }
  function updateCursor() { canvas.style.cursor = interactiveAt(G.mouse) ? 'pointer' : 'default'; }

  function canvasPoint(e) {
    const r = canvas.getBoundingClientRect();
    // rot90: the canvas is turned 90 degrees on screen (see layoutCanvas and style.css).
    if (ROT) return { x: (e.clientY - r.top) * CW / r.height - OX, y: (r.right - e.clientX) * H / r.width };
    return { x: (e.clientX - r.left) * CW / r.width - OX, y: (e.clientY - r.top) * H / r.height };
  }
  canvas.addEventListener('pointermove', (e) => { G.mouse = canvasPoint(e); updateCursor(); });
  canvas.addEventListener('pointerleave', () => { G.mouse = { x: -999, y: -999 }; updateCursor(); });
  canvas.addEventListener('pointerdown', (e) => {
    if (e.button !== undefined && e.button !== 0) return;
    e.preventDefault();
    const p = canvasPoint(e);
    G.mouse = p;
    if (!ready) return;
    if (G.help) { G.help = false; if (TOUCH) gReset(); updateCursor(); return; }
    if (G.phase === 'select') {
      if (inRect(p, SELECT_MODE_PVP)) { if (G.mode !== 'pvp') setMode('pvp'); return; }
      if (inRect(p, SELECT_MODE_CPU)) { if (G.mode !== 'cpu') setMode('cpu'); return; }
      if (inRect(p, SELECT_MODE_TRAIN)) { if (G.mode !== 'train') setMode('train'); return; }
      if (inRect(p, SELECT_START)) { startFight(); return; }
      for (let i = 0; i < ORDER.length; i++) {
        if (inRect(p, cardRect(0, i))) { G.picks[0] = ORDER[i]; updateLegend(); updateCursor(); return; }
        if (G.mode !== 'train' && inRect(p, cardRect(1, i))) { G.picks[1] = ORDER[i]; updateLegend(); updateCursor(); return; }
      }
    } else if (G.paused) {
      if (inRect(p, PAUSE_RESUME)) { G.paused = false; updateCursor(); }
      else if (inRect(p, PAUSE_QUIT)) quitToSelect();
    } else if (G.phase === 'over' && G.resultShown) {
      if (inRect(p, OVER_REMATCH)) startFight();
      else if (inRect(p, OVER_CHANGE)) quitToSelect();
    }
  });

  function updateLegend() {
    const cpu = G.mode === 'cpu', train = G.mode === 'train';
    for (let p = 0; p < 2; p++) {
      const el = ELEMENTS[G.picks[p]], pre = p === 0 ? 'p1' : 'p2';
      const nameEl = document.getElementById(pre + 'name');
      if (p === 1 && train) { nameEl.textContent = 'STRAW DUMMY'; nameEl.style.color = '#F5E3A8'; }
      else { nameEl.textContent = el.name; nameEl.style.color = el.light; }
      for (const k of ['blast', 'wall', 'burst', 'smash']) {
        const node = document.getElementById(pre + k);
        if (node) node.textContent = el.moves[k];
        const note = document.getElementById(pre + k + 'c');
        if (note) note.textContent = el.moves[k];
      }
    }
    const tag = document.getElementById('p2tag');
    if (tag) tag.textContent = cpu ? 'CPU' : (train ? 'DUMMY' : 'P2');
    const rows = document.getElementById('p2rows'), note = document.getElementById('p2cpu'), tnote = document.getElementById('p2train');
    if (rows) rows.hidden = cpu || train;
    if (note) note.hidden = !cpu;
    if (tnote) tnote.hidden = !train;
    // Touch gesture list: show the picked element's move names.
    const mvLine = (p) => {
      const el = ELEMENTS[G.picks[p]], who = p === 0 ? 'P1' : (cpu ? 'CPU' : 'P2');
      return `${who} ${el.name}:  BLAST ${el.moves.blast}  -  SMASH ${el.moves.smash}  -  WALL ${el.moves.wall}  -  BURST ${el.moves.burst}`;
    };
    const tn0 = document.getElementById('tnames0'), tn1 = document.getElementById('tnames1'), ts = document.getElementById('tsplit');
    if (tn0) tn0.textContent = mvLine(0);
    if (tn1) { tn1.hidden = cpu || train; tn1.textContent = cpu || train ? '' : mvLine(1); }
    if (ts) ts.hidden = cpu || train;
  }

  // ------------------------------------------------------------------
  // Boot
  // ------------------------------------------------------------------
  layoutCanvas();
  G.bg = buildBackground();
  updateLegend();

  let last = performance.now();
  function frame(now) {
    let dt = (now - last) / 1000;
    last = now;
    if (!(dt > 0)) dt = 0;
    if (dt > 0.05) dt = 0.05;
    G.t += dt;
    update(dt);
    render();
    updateCursor();
    // Touch gestures keep Block held with two fingers. Lifting both fingers, pausing or opening the moves guide clears them.
    if (TOUCH && G.phase !== 'fight' && GEST) { for (let i = 0; i < 2; i++) { if (GEST[i].ptrs.size) gReset(); } }
    requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);

  // Small handle for tests and console checks.
  window.BENDERZ_FIGHT = { G };
})();
