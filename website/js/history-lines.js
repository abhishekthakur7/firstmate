// The hairline under each promise turns into a chart as it comes into view.
import { clamp01, noise } from './curves.js';
import { animate, isMotionReduced } from './motion.js';

const POINTS = 101, SPACING = 10;
const HEIGHT = 44, BASELINE = 43;
const GROWTH = 1400;
// How much later the last point starts to rise than the first, as a share of one point's own rise.
const STAGGER = .35;

const easeOut = t => 1 - (1 - t) ** 3;

const heightsOf = seed => Array.from({ length: POINTS }, (_, i) => {
  const isSpike = noise(i + seed * 200) > .88;
  return isSpike ? 34 : 4 + 13 * noise(i * 1.7 + seed * 60);
});

const curveThrough = points => {
  const segments = points.slice(1).map(([x, y], i) => {
    const middle = x - SPACING / 2;
    return `C${middle},${points[i][1]} ${middle},${y} ${x},${y}`;
  });
  return `M${points[0]}${segments.join('')}`;
};

document.querySelectorAll('.promise').forEach((promise, index) => {
  promise.insertAdjacentHTML('beforeend', `<svg viewBox="0 0 ${(POINTS - 1) * SPACING} ${HEIGHT}" preserveAspectRatio="none" aria-hidden="true"><path/></svg>`);
  const path = promise.querySelector('path');
  const heights = heightsOf(index);
  let start;

  animate(promise, now => {
    start ??= now;
    const growth = isMotionReduced() ? 1 : Math.min(1, (now - start) / GROWTH);
    const points = heights.map((height, i) => {
      const risen = easeOut(clamp01(growth * (1 + STAGGER) - i / (POINTS - 1) * STAGGER));
      const sway = .8 + .2 * Math.sin(now / 900 + i * .6);
      return [i * SPACING, (BASELINE - height * risen * sway).toFixed(1)];
    });
    path.setAttribute('d', curveThrough(points));
    path.style.strokeOpacity = .25 + .7 * growth;
  }, { rootMargin: '0px 0px -12%' });
});
