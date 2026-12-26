// One dot for each process, drifting together into one cluster for each app as the page scrolls.
import { clamp01, mix, noise } from './curves.js';
import { animate, fitCanvas, isMotionReduced } from './motion.js';
import { apps, smallApps, totals } from './sample-mac.js';

const SLATE = [150, 172, 194];
const OTHER_HUES = [[158, 140, 210], [138, 177, 118], [207, 133, 101], [126, 156, 203], [211, 127, 157], [79, 163, 209]];
const FONT = '-apple-system, "Helvetica Neue", sans-serif';
const DOT_RADIUS = 1.65;
// Each dot turns this many radians from the one before, which packs a spiral evenly, as in a sunflower.
const GOLDEN_ANGLE = 2.39996;
// The share of the scroll in which one dot gathers. Dots set off at different moments in the rest of it.
const GATHERING = .65;
const LABELS_FROM = .8;

const canvas = document.querySelector('.processes');
const named = ['macos', 'claude', 't3', 'notion', 'firstmate'].map(id => apps[id]);
const otherCounts = [...Object.values(apps).filter(app => !named.includes(app)).map(app => app.processes), ...smallApps];
const others = { name: `${otherCounts.length} other apps`, processes: otherCounts.reduce((sum, count) => sum + count, 0) };

const namedCounts = named.map(({ name, processes }) => `${name} has ${processes}`).join(', ');
canvas.setAttribute('aria-label', `${totals.processes} dots, one for each process, drift together into ${totals.apps + 1} groups. ${namedCounts}, and ${others.name} share ${others.processes}.`);

const easeInOut = t => t < .5 ? 4 * t ** 3 : 1 - (-2 * t + 2) ** 3 / 2;

// `spots` are the centres of the named apps and `field` is the grid of the others. Both are in shares of the canvas,
// except `rowHeight` and `lift`, which are in pixels, like the `gap` between dots.
const LAYOUTS = {
  narrow: {
    spots: [[.3, .27], [.79, .25], [.14, .66], [.44, .66], [.78, .66]],
    field: () => ({ x: .07, y: .85, columns: 10, columnWidth: .0955, rowHeight: 19, lift: 14 }),
    gap: () => 3.5,
  },
  wide: {
    spots: [[.125, .44], [.335, .44], [.455, .44], [.545, .44], [.64, .44]],
    field: height => ({ x: .745, y: .245, columns: 8, columnWidth: .034, rowHeight: height * .1, lift: 0 }),
    gap: width => Math.min(5.4, width / 235),
  },
};

const arrange = (width, height) => {
  const isNarrow = width < 760, layout = isNarrow ? LAYOUTS.narrow : LAYOUTS.wide;
  const gap = layout.gap(width), field = layout.field(height);
  const dots = [], labels = [];

  const addCluster = (centreX, centreY, count, rgb) => {
    for (let i = 0; i < count; i++) {
      const radius = gap * Math.sqrt(i + .5), seed = dots.length;
      dots.push({
        x: centreX + radius * Math.cos(i * GOLDEN_ANGLE), y: centreY + radius * Math.sin(i * GOLDEN_ANGLE),
        fromX: noise(seed) * width, fromY: noise(seed * 2.7 + 9) * height,
        rgb, wait: noise(seed * 4.4) * (1 - GATHERING), phase: seed,
      });
    }
  };

  // Side by side, all labels share one line under the largest cluster.
  const sharedLabelY = height * .44 + gap * Math.sqrt(named[0].processes) + 32;
  named.forEach(({ name, processes, rgb }, i) => {
    const [spotX, spotY] = layout.spots[i];
    const x = spotX * width, y = spotY * height;
    addCluster(x, y, processes, rgb);
    labels.push({ name: name.replace(' (Nightly)', ''), figure: processes, x, y: isNarrow ? y + gap * Math.sqrt(processes) + 24 : sharedLabelY });
  });

  otherCounts.forEach((count, i) => {
    const column = i % field.columns, row = Math.floor(i / field.columns);
    const x = (field.x + column * field.columnWidth) * width, y = field.y * height + row * field.rowHeight - field.lift;
    addCluster(x, y, count, OTHER_HUES[i % OTHER_HUES.length]);
  });
  const fieldCentre = field.x + (field.columns - 1) / 2 * field.columnWidth;
  labels.push(isNarrow
    ? { name: `${others.name}, ${others.processes}`, x: width / 2, y: height - 14 }
    : { name: others.name, figure: others.processes, x: fieldCentre * width, y: sharedLabelY });

  return { dots, labels };
};

const drawDots = (g, dots, t, progress) => {
  for (const { x, y, fromX, fromY, rgb, wait, phase } of dots) {
    const gathered = easeInOut(clamp01((progress - wait) / GATHERING)), loose = 1 - gathered;
    const [red, green, blue] = rgb.map((channel, i) => Math.round(mix(SLATE[i], channel, gathered)));
    const swayX = Math.sin(t * .5 + phase) * (7 * loose + .5);
    const swayY = Math.cos(t * .6 + phase * 1.3) * (6 * loose + .5);
    g.fillStyle = `rgba(${red}, ${green}, ${blue}, ${.4 + .5 * gathered})`;
    g.beginPath();
    g.arc(mix(fromX, x, gathered) + swayX, mix(fromY, y, gathered) + swayY, DOT_RADIUS, 0, 2 * Math.PI);
    g.fill();
  }
};

const drawLabels = (g, labels, opacity) => {
  g.textAlign = 'center';
  for (const { name, figure, x, y } of labels) {
    g.fillStyle = `rgba(245, 236, 223, ${opacity})`;
    g.font = `600 15px ${FONT}`;
    g.fillText(name, x, y);
    if (figure === undefined) continue;
    g.fillStyle = `rgba(138, 157, 174, ${opacity})`;
    g.font = `400 14px ${FONT}`;
    g.fillText(figure, x, y + 20);
  }
};

// From 0, as the top of the canvas comes into view, to 1, when it is about halfway up the screen.
const scrollProgress = () => {
  const { top, height } = canvas.getBoundingClientRect();
  return clamp01((innerHeight * .9 - top) / (innerHeight * .42 + height * .2));
};

let layer, arrangement;

const redraw = animate(canvas, now => {
  if (!layer) return;
  const { g, width, height } = layer, { dots, labels } = arrangement;
  const progress = isMotionReduced() ? 1 : scrollProgress();
  g.clearRect(0, 0, width, height);
  drawDots(g, dots, now / 1000, progress);
  if (progress > LABELS_FROM) drawLabels(g, labels, (progress - LABELS_FROM) / (1 - LABELS_FROM));
});

new ResizeObserver(() => {
  layer = fitCanvas(canvas);
  arrangement = arrange(layer.width, layer.height);
  redraw();
}).observe(canvas);
