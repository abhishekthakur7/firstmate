// One made-up Mac on one busy afternoon. Every drawn visual and every live figure on the page reads from here.
// Process counts are those of assets/screenshots/app-list.webp, which sits right under the dots. At beat 0 the
// readings are those of assets/screenshots/overview-pebble-dark.webp, the picture at the top of the page.
import { mix, noise, smooth } from './curves.js';

// Milliseconds between two readings.
export const READING_INTERVAL = 2000;

export const mac = {
  chip: 'Apple M3 Pro',
  cores: 11,
  memory: 18,
  swap: 2.1,
  batteryCharge: 90,
  batteryHealth: 87,
  chargeCycles: 304,
  fanSpeeds: { slowest: 2317, fastest: 6800 },
  countingSince: '9:53 AM',
};

export const apps = {
  macos: { name: 'macOS', processes: 692, rgb: [149, 168, 196] },
  claude: { name: 'claude', processes: 65, rgb: [181, 164, 101] },
  t3: { name: 'T3 Code (Nightly)', processes: 20, rgb: [201, 131, 157] },
  notion: { name: 'Notion', processes: 8, rgb: [103, 162, 206] },
  firstmate: { name: 'First Mate', processes: 6, rgb: [255, 224, 154] },
  claudeApp: { name: 'Claude', processes: 20, rgb: [158, 140, 210] },
  grok: { name: 'Grok Build', processes: 12, rgb: [138, 177, 118] },
  chrome: { name: 'Google Chrome', processes: 9, rgb: [207, 133, 101] },
};

// How many processes each app has that is too small to name.
export const smallApps = [6, 5, 4, 4, 3, 3, 3, ...Array(18).fill(2), ...Array(12).fill(1)];

const sum = values => Object.values(values).reduce((total, value) => total + value, 0);

export const totals = {
  processes: sum(Object.values(apps).map(app => app.processes)) + sum(smallApps),
  // macOS is counted apart from the apps.
  apps: Object.keys(apps).length - 1 + smallApps.length,
};

export const projects = [
  { name: 'handbook', servers: [
    { kind: 'python', name: 'http.server', port: 8000, up: '5 hours', memory: 13 },
  ] },
  { name: 'storefront', servers: [
    { kind: 'node', name: 'dev.js', port: 5173, up: '5 hours', memory: 13, folder: 'web' },
    { kind: 'node', name: 'server.js', port: 4000, up: '5 hours', memory: 13, folder: 'api' },
  ] },
  { name: 'weather-station', servers: [
    { kind: 'node', name: 'server.js', port: 3000, up: '2 hours', memory: 13 },
  ] },
];

export const soundApps = [
  { name: 'Music', kind: 'music', hue: 'memory', isPlaying: true, volume: 35 },
  { name: 'Video player', kind: 'film', hue: 'network', isPlaying: true, volume: 100 },
  { name: 'Game', kind: 'game', hue: 'gpu', isPlaying: false, volume: 100 },
];

const tenth = x => Math.round(x * 10) / 10;

// Wanders between 0 and 1, reaching a new value every `pace` beats.
const drift = (n, pace, seed) => {
  const u = n / pace, i = Math.floor(u);
  return mix(noise(i + seed), noise(i + 1 + seed), smooth(u - i));
};

// Rests near 0 and now and then shoots up, to `height` at most.
const spike = (n, seed, height) => Math.max(0, height * (drift(n, .9, seed) - .86) / .14);

// A value that is `start` at beat 0 and `value` from three beats on.
const settling = n => {
  const pull = Math.max(0, 1 - Math.abs(n) / 3);
  return (start, value) => mix(value, start, pull);
};

const processorAt = n => {
  const settle = settling(n), percent = (start, value) => Math.round(settle(start, value));
  const by = {
    claude: percent(727, 285 + 360 * drift(n, 2.6, 40)),
    macos: percent(225, 200 + 85 * drift(n, 3, 90)),
    t3: percent(88, 58 + 34 * drift(n, 2, 140)),
    firstmate: percent(9, 7 + 4 * drift(n, 2, 190)),
    notion: percent(5, 3 + 3 * drift(n, 2, 240)),
    others: percent(43, 20 + 18 * drift(n, 4, 290)),
  };
  const total = Math.min(100, Math.round(sum(by) / mac.cores));
  const system = Math.round(total * (.25 + .04 * drift(n, 5, 340)));
  return { by, total, system, user: total - system, load: tenth(settle(9.6, 8.6 + 2 * drift(n, 20, 640))) };
};

const memoryAt = n => {
  const by = {
    macos: 7.7,
    claude: tenth(settling(n)(3.7, 3.4 + .7 * drift(n, 14, 400))),
    t3: 2.1,
    claudeApp: 1.4,
    notion: 1.3,
    chrome: .621,
    grok: .512,
    others: 2.2,
  };
  const kinds = { apps: tenth(1.5 + by.claude), wired: 4, compressed: 3.7, reserved: .6 };
  return { by, kinds, used: tenth(sum(kinds)), held: tenth(sum(by)) };
};

const networkAt = n => {
  const settle = settling(n);
  const down = Math.round(settle(1, 1 + 5 * drift(n, 2, 500) + spike(n, 520, 38)));
  const up = Math.round(settle(1, 1 + 4 * drift(n, 2, 560) + spike(n, 580, 30)));
  const claude = Math.ceil((down + up) * .62);
  const t3 = Math.ceil((down + up - claude) * .6);
  return { down, up, by: { claude, t3, macos: down + up - claude - t3 }, received: 3.24, sent: .49 };
};

const energyAt = cpu => {
  const by = {
    claude: tenth(3.7 + .0095 * cpu.by.claude),
    macos: tenth(.0125 * cpu.by.macos),
    t3: tenth(1.4 + .011 * cpu.by.t3),
    firstmate: .3,
    notion: .1,
    others: .3,
  };
  return { watts: tenth(6.4 + .3 * cpu.total), by, usedByApps: tenth(sum(by)) };
};

const heatAt = n => {
  // A processor warms up slowly, so its heat follows the load of the last beats and not that of this one.
  const recentLoad = [0, 1, 2, 3, 4].reduce((total, ago) => total + processorAt(n - ago).total / 5, 0);
  const hottest = Math.min(94, Math.round(settling(n)(93, 72 + .25 * recentLoad)));
  return {
    fastHottest: hottest,
    fastAverage: hottest - 7,
    efficientHottest: hottest - 14,
    efficientAverage: hottest - 17,
    graphicsHottest: hottest - 21,
    graphicsAverage: hottest - 24,
    elsewhere: hottest - 21,
    storage: 42,
    battery: 35,
  };
};

const measure = n => {
  const cpu = processorAt(n), heat = heatAt(n);
  const fan = 3080 + 20 * (heat.fastHottest - 90) + 60 * drift(n, 5, 700);
  return {
    cpu,
    memory: memoryAt(n),
    gpu: Math.round(settling(n)(30, 14 + 20 * drift(n, 2, 440))),
    disk: { free: 87, write: tenth(settling(n)(2, .8 + 2 * drift(n, 2, 780) + spike(n, 800, 32))) },
    network: networkAt(n),
    energy: energyAt(cpu),
    heat,
    fans: [Math.round(fan), Math.round(fan + 214)],
  };
};

const CACHE_LIMIT = 900;
const measured = new Map();

// All readings at beat `n`, the same every time they are asked for. Negative beats are the past.
export const at = n => {
  if (!measured.has(n)) {
    if (measured.size > CACHE_LIMIT) measured.clear();
    measured.set(n, measure(n));
  }
  return measured.get(n);
};
