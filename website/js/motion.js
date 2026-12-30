const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');

const redraws = [];
let isPaused = false;

const redrawAll = () => redraws.forEach(redraw => redraw());
reducedMotion.addEventListener('change', redrawAll);

// Motion is reduced while the system asks for it or the reader has paused it.
export const isMotionReduced = () => isPaused || reducedMotion.matches;

export const pauseMotion = paused => {
  isPaused = paused;
  document.documentElement.classList.toggle('motion-paused', paused);
  redrawAll();
};

// Calls `act` with each element the first time it is seen.
export const onceSeen = (elements, options, act) => {
  const watcher = new IntersectionObserver(entries => entries.forEach(({ isIntersecting, target }) => {
    if (!isIntersecting) return;
    watcher.unobserve(target);
    act(target);
  }), options);
  elements.forEach(element => watcher.observe(element));
};

// Calls `draw` with the current time on every frame while `host` is on screen, or once per change when motion is reduced.
// Returns a function that asks for a new frame, for changes that happen while nothing moves.
export const animate = (host, draw, options) => {
  let isShowing = false, frame = 0;
  const run = now => {
    draw(now);
    frame = isShowing && !isMotionReduced() ? requestAnimationFrame(run) : 0;
  };
  const redraw = () => { frame ||= requestAnimationFrame(run); };
  new IntersectionObserver(entries => {
    isShowing = entries.at(-1).isIntersecting;
    if (isShowing) redraw();
  }, options).observe(host);
  redraws.push(redraw);
  return redraw;
};

// More pixels than this cost time on every frame and are not seen.
const DENSEST = 2;

// Matches the canvas to its box and the screen's density, and returns what is needed to draw on it in CSS pixels.
// Setting the size also clears the canvas.
export const fitCanvas = canvas => {
  const { width, height } = canvas.getBoundingClientRect();
  const density = Math.min(devicePixelRatio, DENSEST);
  canvas.width = Math.round(width * density);
  canvas.height = Math.round(height * density);
  const g = canvas.getContext('2d');
  g.setTransform(density, 0, 0, density, 0, 0);
  return { g, width, height };
};

// The style sheet pauses the CSS animations of a section that is off screen.
const sectionWatcher = new IntersectionObserver(entries => entries.forEach(({ target, isIntersecting }) => {
  target.classList.toggle('off-screen', !isIntersecting);
}));
document.querySelectorAll('main > section').forEach(section => sectionWatcher.observe(section));
