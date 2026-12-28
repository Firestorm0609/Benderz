// Shadow fighter: one skeleton with fixed bone lengths, drawn live. Edit POSES to change a move.
// Angles are degrees from straight down, positive toward the foe (torso: lean from upright).
// Pose: [lean, frontThigh, frontShin, backThigh, backShin, frontUpper, frontFore, backUpper, backFore, lift]
(() => {
  const L = { torso: 25, neck: 9, thigh: 22, shin: 22, upper: 14, fore: 14 };
  const I  = [8, 34, -2, -14, -38, 40, 135, 5, 140];           // guard stance
  const G  = [40, 135, 5, 140];                                // guard arms
  const K  = (lean, ft, fs, bt, bs, lift = 0, arms = G) => [lean, ft, fs, bt, bs, ...arms, lift];
  const P  = (base, lean, ...arms) => [lean, ...base.slice(1, 5), ...arms];
  const i2 = [10, 37, -4, -16, -41, 42, 132, 8, 137];
  const jab = P(I, 14, 88, 92, 0, 145), cross = P(I, 20, 20, 130, 90, 90);
  const low = [22, 65, -15, -35, -70, 20, 110, -20, 100];
  const rise = P(I, -4, 140, 170, -30, 60), wind = P(I, -8, 175, 215, 20, 130);
  const slam = P(low, 30, 65, 55, -20, 100), lunge = [24, 62, 0, -38, -52, 90, 90, -40, 60];
  const PUNCH = [I, jab, jab, I];
  const POSES = {
    idle: [I, i2, I],
    run: [[20, 55, 5, -30, -90, -35, 45, 55, 140], [20, 15, -40, 5, -5, 10, 95, 15, 100],
          [20, -30, -90, 55, 5, 55, 140, -35, 45], [20, 5, -5, 15, -40, 15, 100, 10, 95]],
    attack1: [I, wind, wind, slam, slam, I],
    attack2: [low, low, rise, rise, rise, I],
    attack3: [I, cross, lunge, lunge, lunge, cross, I],
    block: [[2, 30, -8, -18, -40, 65, 170, 50, 175]],
    hit: [[-22, 25, 5, -30, -40, -10, 60, -40, 30], [-28, 20, 0, -35, -45, -20, 40, -55, 10], I],
    jump_up: [[10, 75, -20, 10, -75, 60, 150, -10, 120]],
    jump_down: [[4, 35, -5, -5, -45, 70, 120, -40, 60]],
    death: [[-30, 25, 0, -30, -45, -20, 30, -50, 10], [-62, 65, 25, 20, -20, -60, -20, -90, -60],
            [-90, 90, 90, 78, 70, -110, -100, -80, -90]],
    win: [P(I, 0, 170, 180, 0, 40), P([0, 14, 6, -12, -6], -4, 178, 182, -10, 30)],
    kick_high:  [K(-6, 95, 0, -6, -16), K(-24, 122, 112, -8, -14), K(-30, 138, 138, -8, -14), K(-18, 112, 70, -8, -16), I],
    kick_front: [K(-4, 85, -25, -4, -18), K(-14, 92, 88, -6, -12), K(-18, 94, 94, -8, -12), K(-8, 88, 20, -6, -16), I],
    kick_knee:  [K(4, 55, -20, -8, -22), K(-6, 95, -35, -6, -12), K(-10, 108, -30, -4, -8), K(-4, 75, -30, -8, -20), I],
    kick_highknee: [K(0, 70, -25, -8, -22), K(-10, 115, -20, -4, -10), K(-14, 135, -10, -2, -6), K(-8, 100, -25, -6, -16), I],
    kick_low:   [K(0, 45, -30, -12, -45), K(-6, 48, 30, -10, -44), K(-10, 52, 52, -10, -44), K(-4, 45, 15, -12, -45), I],
    kick_sweep: [K(20, 75, -30, -10, -95), K(30, 72, 68, 30, -105), K(34, 70, 76, 35, -110), K(28, 72, 55, 25, -100), I],
    kick_back:  [K(22, -35, -130, 5, -12), K(35, -85, -95, 8, -8), K(42, -100, -100, 10, -6), K(28, -60, -100, 8, -10), I],
    kick_frontjump: [low, K(0, 90, -15, 40, -65, 12), K(-16, 96, 96, 55, -75, 18), K(-6, 80, 40, 35, -50, 10), I],
    kick_shortjump: [low, K(0, 75, -20, 25, -55, 6), K(-10, 85, 82, 35, -60, 10), K(-4, 70, 15, 25, -40, 5), I],
    kick_spinjump:  [low, K(-10, 60, -40, -20, -80, 12), K(-34, 122, 120, -35, -100, 20), K(-20, 85, 70, -20, -70, 10), I],
    m1: [I, cross, lunge, lunge, I], m2: [[2, 30, -8, -18, -40, 65, 170, 50, 175]],
    m3: [I, low, rise, rise, I], m4: PUNCH,
  };
  const ease = (t) => t * t * (3 - 2 * t);
  function poseAt(anim, u, count) {
    const keys = POSES[anim] || POSES.idle, n = keys.length;
    const loop = anim === 'idle' || anim === 'run';
    const k = loop ? (u / count) * n : Math.min(u / Math.max(1, count - 1), 1) * (n - 1);
    const i = Math.floor(k), a = keys[loop ? i % n : Math.min(i, n - 1)], b = keys[loop ? (i + 1) % n : Math.min(i + 1, n - 1)];
    const t = ease(k - i);
    return Array.from({ length: 10 }, (_, j) => (a[j] || 0) + ((b[j] || 0) - (a[j] || 0)) * t);
  }
  const at = (p, len, deg) => [p[0] + len * Math.sin(deg * Math.PI / 180), p[1] + len * Math.cos(deg * Math.PI / 180)];
  function solve(p) {
    const hip = [0, 0], chest = at(hip, L.torso, 180 - p[0]), head = at(chest, L.neck, 180 - p[0] * 0.5);
    const leg = (t, s) => { const k = at(hip, L.thigh, t), a = at(k, L.shin, s); return [hip, k, a, at(a, 7, Math.abs(s) < 60 ? 90 : s + 75)]; };
    const arm = (u, f) => { const e = at(chest, L.upper, u); return [chest, e, at(e, L.fore, f)]; };
    const s = { hip, chest, head, legF: leg(p[1], p[2]), legB: leg(p[3], p[4]), armF: arm(p[5], p[6]), armB: arm(p[7], p[8]) };
    // The lowest point of the body rests on the floor; lift raises jumps off it.
    const low = Math.max(3, head[1] + 7, ...[...s.legF, ...s.legB, ...s.armF, ...s.armB].map((q) => q[1] + 2.5));
    s.y = -low - p[9];
    return s;
  }
  function capsule(c, a, b, r0, r1) {
    const th = Math.atan2(b[1] - a[1], b[0] - a[0]);
    c.beginPath();
    c.arc(a[0], a[1], r0, th + Math.PI / 2, th - Math.PI / 2);
    c.arc(b[0], b[1], r1, th - Math.PI / 2, th + Math.PI / 2);
    c.fill();
  }
  function parts(c, s, g, col, far) {
    c.fillStyle = col;
    const limb = (j, r) => j.slice(1).forEach((q, i) => capsule(c, j[i], q, r[i] + g, r[i + 1] + g));
    if (far) { limb(s.armB, [4, 3, 2.6]); limb(s.legB, [5.8, 3.8, 2.4, 1.8]); return; }
    capsule(c, s.hip, s.chest, 5.8 + g, 8.2 + g);
    capsule(c, s.chest, s.head, 3 + g, 3 + g);
    capsule(c, s.head, [s.head[0] + 1, s.head[1] - 1], 6.6 + g, 6.2 + g);
    limb(s.legF, [6.2, 4, 2.5, 1.9]);
    limb(s.armF, [4.3, 3.1, 2.8]);
  }
  // Draws at the context origin (the point on the floor under the hips), facing right.
  window.drawShadow = (c, anim, u, count, accent) => {
    const s = solve(poseAt(anim, u, count));
    c.save();
    c.translate(0, s.y);
    parts(c, s, 1.3, accent, true); parts(c, s, 1.3, accent, false);   // element rim
    parts(c, s, 0, '#141829', true); parts(c, s, 0, '#05060c', false); // far limbs, then near
    c.restore();
  };
})();
