// Puts the sample Mac's readings into the page and keeps them moving, all on one beat, so a figure, its bar and its
// chart always show the same moment. Elements inside a [data-live] host ask for a reading by name:
//   data-read="cpu"            the text
//   data-bar="cpu:claude"      the length of a bar, as --part from 0 to 1
//   data-piece="memory:claude" the share of a divided bar, as flex-grow, so the pieces always fill it together
//   <canvas data-chart="cpu">  the last minutes, with "now" at the right edge
import { mix, smooth } from './curves.js';
import { animate, isMotionReduced } from './motion.js';
import { READING_INTERVAL, apps, at, mac } from './sample-mac.js';

// How many beats a chart, a spark and the notification's ten minutes look back.
const CHART_SPAN = 120, SPARK_SPAN = 45, TEN_MINUTES = 300;

const gigabytes = value => value < 1 ? `${Math.round(value * 1000)} MB` : `${value.toFixed(1)} GB`;
const kilobytesPerSecond = value => value < 1 ? '<1 KB/s' : `${Math.round(value)} KB/s`;
const megabytesPerSecond = value => value < 1 ? `${Math.round(value * 1000)} KB/s` : `${value.toFixed(1)} MB/s`;
const percent = value => `${Math.round(value)}%`;
const watts = value => `${value.toFixed(1)} W`;
const degrees = value => `${Math.round(value)}°`;
const share = (part, whole) => percent(part / whole * 100);

const warmth = temperature => temperature < 50 ? 'Cool' : temperature < 70 ? 'Warm' : 'Working';
const remarkOnLoad = load => load < 60 ? 'Half of what it can do.' : load < 85 ? 'Most of what it can do.' : 'Nearly everything it can do.';

const SERIES = {
  cpu: { of: m => m.cpu.total, max: 100, hue: 'cpu' },
  memory: { of: m => m.memory.used / mac.memory * 100, max: 100, hue: 'memory', format: percent },
  gpu: { of: m => m.gpu, max: 60, hue: 'gpu' },
  disk: { of: m => m.disk.write, max: 100, hue: 'disk' },
  down: { of: m => m.network.down, max: 100, hue: 'network', format: kilobytesPerSecond },
  up: { of: m => m.network.up, max: 100, hue: 'memory', format: kilobytesPerSecond, isLineOnly: true },
  power: { of: m => m.energy.watts, max: 60, hue: 'energy', format: watts },
  heat: { of: m => m.heat.fastHottest, max: 100, hue: 'sensors' },
};

const average = values => values.reduce((total, value) => total + value, 0) / values.length;

// The last `beats` values up to beat `n`, newest first.
const past = (of, n, beats) => Array.from({ length: beats }, (_, ago) => of(at(n - ago)));

const averageAndPeak = (series, n) => {
  const { of, format } = SERIES[series], values = past(of, n, CHART_SPAN);
  return `average ${format(average(values))}, peak ${format(Math.max(...values))}`;
};

const claudeOverTenMinutes = percent(average(past(m => m.cpu.by.claude, 0, TEN_MINUTES)));

const TEXT = {
  cpu: (m, app) => percent(app ? m.cpu.by[app] : m.cpu.total),
  cpuRemark: m => remarkOnLoad(m.cpu.total),
  user: m => percent(m.cpu.user),
  system: m => percent(m.cpu.system),
  load: m => m.cpu.load.toFixed(1),
  tenMinutes: () => claudeOverTenMinutes,
  processes: (m, app) => String(apps[app].processes),
  memory: (m, app) => gigabytes(app ? m.memory.by[app] : m.memory.used),
  memoryNumber: m => m.memory.used.toFixed(1),
  memoryPercent: m => share(m.memory.used, mac.memory),
  held: m => gigabytes(m.memory.held),
  kind: (m, kind) => gigabytes(m.memory.kinds[kind]),
  gpu: m => percent(m.gpu),
  free: m => String(m.disk.free),
  diskWrite: m => megabytesPerSecond(m.disk.write),
  down: m => kilobytesPerSecond(m.network.down),
  downNumber: m => String(m.network.down),
  up: m => kilobytesPerSecond(m.network.up),
  traffic: (m, app) => kilobytesPerSecond(m.network.by[app]),
  trafficShare: (m, app) => share(m.network.by[app], m.network.down + m.network.up),
  moved: m => `${TEXT.movedNumber(m)} GB`,
  movedNumber: m => (m.network.received + m.network.sent).toFixed(2),
  received: m => `${m.network.received.toFixed(2)} GB`,
  sent: m => `${m.network.sent.toFixed(2)} GB`,
  charge: () => percent(mac.batteryCharge),
  watts: m => watts(m.energy.watts),
  wattsNumber: m => m.energy.watts.toFixed(1),
  power: (m, app) => `~${watts(m.energy.by[app])}`,
  powerShare: (m, app) => share(m.energy.by[app], m.energy.usedByApps),
  heat: (m, part = 'fastHottest') => degrees(m.heat[part]),
  warmth: (m, part) => warmth(m.heat[part]),
  fan: (m, number) => m.fans[number].toLocaleString('en'),
  average: (m, series, n) => averageAndPeak(series, n),
};

const PART = {
  cpu: (m, app) => m.cpu.by[app] / m.cpu.by.claude,
  memory: m => m.memory.used / mac.memory,
  traffic: (m, app) => m.network.by[app] / m.network.by.claude,
  power: (m, app) => m.energy.by[app] / m.energy.by.claude,
  heat: (m, part) => m.heat[part] / 100,
  fan: (m, number) => m.fans[number] / mac.fanSpeeds.fastest,
};

const PIECE = {
  memory: (m, app) => m.memory.by[app],
  kind: (m, kind) => m.memory.kinds[kind],
  moved: (m, way) => m.network[way],
};

const lookUp = (table, name, n) => {
  const [key, argument] = name.split(':');
  return table[key](at(n), argument, n);
};

const startedAt = performance.now();
// The first frame can carry a time from before this script ran.
const beatsAt = now => isMotionReduced() ? 0 : Math.max(0, now - startedAt) / READING_INTERVAL;

const write = (host, n) => {
  host.querySelectorAll('[data-read]').forEach(element => {
    if ('counting' in element.dataset) return;
    const text = lookUp(TEXT, element.dataset.read, n);
    if (element.textContent !== text) element.textContent = text;
  });
  host.querySelectorAll('[data-bar]').forEach(element => {
    element.style.setProperty('--part', lookUp(PART, element.dataset.bar, n).toFixed(3));
  });
  host.querySelectorAll('[data-piece]').forEach(element => {
    element.style.flexGrow = lookUp(PIECE, element.dataset.piece, n);
  });
};

const plot = (canvas, beats) => {
  const bounds = canvas.getBoundingClientRect();
  if (!bounds.width) return;
  const density = Math.min(devicePixelRatio, 2);
  const width = Math.round(bounds.width * density), height = Math.round(bounds.height * density);
  if (canvas.width !== width || canvas.height !== height) Object.assign(canvas, { width, height });

  const g = canvas.getContext('2d'), styles = getComputedStyle(canvas), isSpark = 'spark' in canvas.dataset;
  // The page around the canvas is scaled, so the line is measured against the canvas as laid out, not as seen.
  const line = (isSpark ? 1.5 : 1.9) * width / canvas.offsetWidth;
  const span = isSpark ? SPARK_SPAN : CHART_SPAN;
  // Room for the dot at the right edge, and above the highest value.
  const right = width - line * 2.2, floor = height - line, tallest = height - line * 3.4;
  const n = Math.floor(beats), t = beats - n;
  g.clearRect(0, 0, width, height);

  canvas.dataset.chart.split(' ').forEach(name => {
    const { of, max, hue, isLineOnly } = SERIES[name];
    const colour = styles.getPropertyValue(`--pebble-${hue}`);
    const [arriving, ...points] = past(of, n, span + 2).map((value, ago) => [
      right - (ago - 1 + t) * right / span,
      floor - Math.min(1, value / max) * tallest,
    ]);
    // The dot reaches a reading during the beat in which the figure shows it.
    const now = [right, mix(points[0][1], arriving[1], smooth(t))];

    const path = new Path2D();
    path.moveTo(...now);
    let before = now;
    for (const point of points) {
      const middle = (before[0] + point[0]) / 2;
      path.bezierCurveTo(middle, before[1], middle, point[1], ...point);
      before = point;
    }
    if (!isLineOnly) {
      const area = new Path2D(path), fade = g.createLinearGradient(0, 0, 0, floor);
      area.lineTo(before[0], floor);
      area.lineTo(right, floor);
      area.closePath();
      // 36% of the colour at the top and 4% at the bottom, as hexadecimal alpha.
      fade.addColorStop(0, `${colour}5C`);
      fade.addColorStop(1, `${colour}0A`);
      g.fillStyle = fade;
      g.fill(area);
    }
    g.strokeStyle = g.fillStyle = colour;
    g.lineWidth = line;
    g.lineJoin = 'round';
    g.stroke(path);
    g.beginPath();
    g.arc(...now, line * 1.9, 0, 2 * Math.PI);
    g.fill();
  });
};

// The text of the reading called `name`, at this moment.
export const readingText = name => lookUp(TEXT, name, Math.floor(beatsAt(performance.now())));

// Keeps the readings inside `host` up to date while it is on screen.
export const keepLive = host => {
  let written = 0;
  write(host, written);
  const redraw = animate(host, now => {
    const beats = beatsAt(now), n = Math.floor(beats);
    if (n !== written) {
      write(host, n);
      written = n;
    }
    // While motion is reduced nothing redraws a window when it is uncovered, so its charts are drawn while it is covered.
    if (isMotionReduced() || !host.closest('.covered')) host.querySelectorAll('canvas').forEach(canvas => plot(canvas, beats));
  }, { rootMargin: '80px' });
  new ResizeObserver(redraw).observe(host);
};

document.querySelectorAll('[data-live]').forEach(keepLive);
