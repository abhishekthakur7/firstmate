// One made-up Mac on one busy evening. Every drawn visual and every live figure on the page reads from here.
// Process counts are those of assets/screenshots/app-list.webp, which sits right under the dots. At beat 0 the
// readings are those of assets/screenshots/overview-pebble-dark.webp, the picture at the top of the page.
import { mix, noise, smooth } from './curves.js';

// Milliseconds between two readings.
export const READING_INTERVAL = 2000;

export const mac = {
  chip: 'Apple M3 Pro',
  cores: 11,
  averageLoad: 51,
  memory: 18,
  swap: 2.5,
  batteryCharge: 90,
  batteryHealth: 87,
  chargeCycles: 304,
  fanSpeeds: { slowest: 2317, fastest: 6800 },
  countingSince: '9:53 AM',
  fastestDownload: '24.6 MB/s',
};

export const apps = {
  macos: { name: 'macOS', processes: 571, rgb: [149, 168, 196] },
  claude: { name: 'claude', processes: 55, rgb: [181, 164, 101] },
  t3: { name: 'T3 Code (Nightly)', processes: 30, rgb: [201, 131, 157] },
  notion: { name: 'Notion', processes: 8, rgb: [103, 162, 206] },
  firstmate: { name: 'First Mate', processes: 7, rgb: [255, 224, 154] },
  claudeApp: { name: 'Claude', processes: 20, rgb: [158, 140, 210] },
  grokBot: { name: 'Grok Bot', processes: 21, rgb: [138, 177, 118] },
  chrome: { name: 'Google Chrome', processes: 26, rgb: [207, 133, 101] },
};

// How many processes each app has that is too small to name.
export const smallApps = [...Array(5).fill(3), ...Array(11).fill(2), ...Array(20).fill(1)];

const sum = values => Object.values(values).reduce((total, value) => total + value, 0);

export const totals = {
  processes: sum(Object.values(apps).map(app => app.processes)) + sum(smallApps),
  // macOS is counted apart from the apps.
  apps: Object.keys(apps).length - 1 + smallApps.length,
};

export const alerts = [
  { about: 'memory', sentence: 'Memory was nearly full. claude was holding 6.2 GB.', at: '8:03 PM' },
  { about: 'disk', sentence: 'claude wrote 24 GB in an hour.', at: '7:56 PM' },
  { about: 'cpu', sentence: 'claude kept the processor busy for 10 minutes.', at: '7:54 PM' },
  { about: 'cpu', sentence: 'T3 Code (Nightly) kept the processor busy for 10 minutes.', at: '7:15 PM' },
];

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
    claude: percent(419, 300 + 240 * drift(n, 2.6, 40)),
    macos: percent(145, 130 + 70 * drift(n, 3, 90)),
    t3: percent(54, 40 + 30 * drift(n, 2, 140)),
    grokBot: percent(35, 28 + 14 * drift(n, 2, 840)),
    firstmate: percent(25, 12 + 14 * drift(n, 2, 190)),
    notion: percent(10, 8 + 6 * drift(n, 2, 240)),
    others: percent(38, 25 + 18 * drift(n, 4, 290)),
  };
  const total = Math.min(100, Math.round(sum(by) / mac.cores));
  const system = Math.round(total * settle(.41, .3 + .06 * drift(n, 5, 340)));
  return { by, total, system, user: total - system, load: tenth(settle(11.7, 10.6 + 2 * drift(n, 20, 640))) };
};

const memoryAt = n => {
  const by = {
    macos: 7.13,
    claude: tenth(settling(n)(5.7, 5.4 + .7 * drift(n, 14, 400))),
    chrome: 2.14,
    t3: 1.94,
    claudeApp: 1.62,
    grokBot: 1.23,
    notion: 1.23,
    others: 1.62,
  };
  const kinds = { apps: tenth(1.1 + by.claude), wired: 3.4, compressed: 3.7, reserved: .6 };
  return { by, kinds, used: tenth(sum(kinds)), held: tenth(sum(by)) };
};

const networkAt = n => {
  const settle = settling(n);
  const down = Math.round(settle(8, 18 + 24 * drift(n, 2, 500) + spike(n, 520, 58)));
  const up = Math.round(settle(8, 14 + 20 * drift(n, 2, 560) + spike(n, 580, 50)));
  const claude = Math.ceil((down + up) * .7);
  const t3 = Math.ceil((down + up - claude) * .5);
  return { down, up, by: { claude, t3, macos: down + up - claude - t3 }, received: 4.9, sent: 1.12 };
};

const energyAt = cpu => {
  const by = {
    claude: tenth(3.7 + .0095 * cpu.by.claude),
    macos: tenth(.0125 * cpu.by.macos),
    t3: tenth(.5 + .011 * cpu.by.t3),
    grokBot: .3,
    firstmate: .2,
    notion: .1,
    others: .2,
  };
  return { watts: tenth(7.7 + .3 * cpu.total), by, usedByApps: tenth(sum(by)) };
};

const heatAt = n => {
  // A processor warms up slowly, so its heat follows the load of the last beats and not that of this one.
  const recentLoad = [0, 1, 2, 3, 4].reduce((total, ago) => total + processorAt(n - ago).total / 5, 0);
  const hottest = Math.round(settling(n)(83, Math.min(89, Math.max(83, 66 + .28 * recentLoad))));
  return {
    fastHottest: hottest,
    fastAverage: hottest - 7,
    efficientHottest: hottest - 10,
    efficientAverage: hottest - 13,
    graphicsHottest: hottest - 21,
    graphicsAverage: hottest - 23,
    elsewhere: hottest - 20,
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
    gpu: Math.round(settling(n)(31, 14 + 20 * drift(n, 2, 440))),
    disk: { free: 78, write: tenth(settling(n)(48.1, 2 + 9 * drift(n, 2, 780) + spike(n, 800, 90))) },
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
