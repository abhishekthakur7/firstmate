// The hero window leans toward the pointer, a little behind it.
import { isMotionReduced } from './motion.js';

const CATCH_UP = .06, SETTLED = .002;

const hero = document.querySelector('.hero'), heroWindow = document.querySelector('.hero-window');
// Both run from -1 to 1 across the browser window, with 0 at its centre.
const aim = { x: 0, y: 0 }, lean = { x: 0, y: 0 };
let frame = 0;

const follow = () => {
  lean.x += (aim.x - lean.x) * CATCH_UP;
  lean.y += (aim.y - lean.y) * CATCH_UP;
  heroWindow.style.setProperty('--tilt-x', (-lean.y * 5).toFixed(3));
  heroWindow.style.setProperty('--tilt-y', (lean.x * 9).toFixed(3));
  heroWindow.style.setProperty('--glare-x', `${(50 + lean.x * 45).toFixed(1)}%`);
  heroWindow.style.setProperty('--glare-y', `${(40 + lean.y * 45).toFixed(1)}%`);
  const distance = Math.abs(aim.x - lean.x) + Math.abs(aim.y - lean.y);
  frame = distance > SETTLED ? requestAnimationFrame(follow) : 0;
};
const aimAt = (x, y) => {
  if (isMotionReduced()) return;
  Object.assign(aim, { x, y });
  frame ||= requestAnimationFrame(follow);
};

if (matchMedia('(hover: hover)').matches) {
  hero.addEventListener('pointermove', event => aimAt(event.clientX / innerWidth * 2 - 1, event.clientY / innerHeight * 2 - 1));
  hero.addEventListener('pointerleave', () => aimAt(0, 0));
}
