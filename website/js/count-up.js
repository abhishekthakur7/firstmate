// A figure counts up the first time it is seen; after that the readings take over.
import { clamp01 } from './curves.js';
import { isMotionReduced, onceSeen } from './motion.js';
import { readingText } from './live-readings.js';
import { totals } from './sample-mac.js';

const DURATION = 1500;

const easeOut = t => 1 - (1 - t) ** 4;

const scaleNumber = (text, factor) => text.replace(/[\d.]+/, number => {
  const decimals = number.split('.')[1]?.length ?? 0;
  return (number * factor).toFixed(decimals);
});

const countUp = element => {
  const { read, count } = element.dataset;
  // A reading can change while its figure is still counting, so the target is looked up on every frame.
  const target = () => read ? readingText(read) : String(totals[count]);
  if (isMotionReduced()) {
    element.textContent = target();
    return;
  }

  element.dataset.counting = '';
  const start = performance.now();
  const tick = now => {
    // The first frame can carry a time from just before `start`.
    const t = clamp01((now - start) / DURATION);
    element.textContent = scaleNumber(target(), easeOut(t));
    if (t < 1) requestAnimationFrame(tick);
    else delete element.dataset.counting;
  };
  requestAnimationFrame(tick);
};

onceSeen(document.querySelectorAll('[data-count], .figure [data-read]'), { threshold: .6 }, countUp);
