// A repeatable pseudo-random number from 0 to 1 for each `n`.
export const noise = n => {
  const s = Math.sin(n * 127.1 + 11.7) * 43758.5453;
  return s - Math.floor(s);
};

export const clamp01 = t => Math.min(1, Math.max(0, t));

// Eases 0...1 in and out, and clamps everything outside it.
export const smooth = t => {
  const clamped = clamp01(t);
  return clamped * clamped * (3 - 2 * clamped);
};

export const mix = (a, b, t) => a + (b - a) * t;
