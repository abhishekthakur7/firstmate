// The small pieces First Mate's drawn pages, popovers and panels are built from, as HTML.
import { apps } from './sample-mac.js';

const GLYPHS = {
  overview: '<circle cx="12" cy="12" r="8.2"/><path d="m12 12.6-3.6-4.2"/><circle cx="12" cy="12.6" r=".7"/>',
  cpu: '<rect x="6.5" y="6.5" width="11" height="11" rx="2"/><rect x="10" y="10" width="4" height="4" rx=".6"/><path d="M9.5 6.5V4M14.5 6.5V4M9.5 20v-2.5M14.5 20v-2.5M6.5 9.5H4M6.5 14.5H4M20 9.5h-2.5M20 14.5h-2.5"/>',
  memory: '<rect x="3.5" y="7" width="17" height="9" rx="2"/><path d="M6.5 16v2.4M10.2 16v2.4M13.8 16v2.4M17.5 16v2.4"/>',
  disk: '<path d="M4 14 6.4 7.4A2 2 0 0 1 8.3 6h7.4a2 2 0 0 1 1.9 1.4L20 14v3a1.6 1.6 0 0 1-1.6 1.6H5.6A1.6 1.6 0 0 1 4 17zM4.2 14h15.6M13.5 16.4h3.6"/>',
  network: '<circle cx="12" cy="12" r="8"/><ellipse cx="12" cy="12" rx="3.6" ry="8"/><path d="M4.8 9h14.4M4.8 15h14.4"/>',
  gpu: '<path d="m12 3.8 7.2 4.1v8.2L12 20.2l-7.2-4.1V7.9zM4.8 7.9 12 12l7.2-4.1M12 12v8.2"/>',
  energy: '<path d="M13.2 3.6 6 13.4h5l-.8 7L17.6 10.6h-5z"/>',
  sensors: '<path d="M10.6 13.4V6a2.2 2.2 0 0 1 4.4 0v7.4a4 4 0 1 1-4.4 0zM12.8 9v7"/>',
  sound: '<path d="M4 9.6h3.2L11.6 6v12l-4.4-3.6H4zM14.6 9.4a3.8 3.8 0 0 1 0 5.2M17.2 7a7.2 7.2 0 0 1 0 10"/>',
  projects: '<path d="M3.8 17.4V7.2a1.4 1.4 0 0 1 1.4-1.4h4l1.9 2h7.7a1.4 1.4 0 0 1 1.4 1.4v8.2a1.4 1.4 0 0 1-1.4 1.4H5.2a1.4 1.4 0 0 1-1.4-1.4zM3.8 10.6h16.4"/>',
  settings: '<circle cx="12" cy="12" r="2.8"/><circle cx="12" cy="12" r="6.4"/><path d="M12 3.4v2.2M12 18.4v2.2M3.4 12h2.2M18.4 12h2.2M5.9 5.9l1.6 1.6M16.5 16.5l1.6 1.6M18.1 5.9l-1.6 1.6M7.5 16.5l-1.6 1.6"/>',
  about: '<circle cx="12" cy="12" r="8"/><path d="M12 11.2v4.6M12 8.2v.1"/>',
  fan: '<circle cx="12" cy="12" r="1.4"/><path d="M12 10.6c-3-2-2.6-6.4.4-6.6 2.6-.2 2.8 3.6-.4 6.6M13.4 12c2-3 6.4-2.6 6.6.4.2 2.6-3.6 2.8-6.6-.4M12 13.4c3 2 2.6 6.4-.4 6.6-2.6.2-2.8-3.6.4-6.6M10.6 12c-2 3-6.4 2.6-6.6-.4-.2-2.6 3.6-2.8 6.6.4"/>',
  mouse: '<rect x="7" y="3.5" width="10" height="17" rx="5"/><path d="M12 7v3"/>',
  wifi: '<path d="M4 9.8a11.6 11.6 0 0 1 16 0M6.8 12.8a7.6 7.6 0 0 1 10.4 0M9.6 15.7a3.6 3.6 0 0 1 4.8 0M12 18.4v.1"/>',
};

export const many = (list, draw) => list.map(draw).join('');
export const glyph = name => `<svg class="glyph" viewBox="0 0 24 24" aria-hidden="true">${GLYPHS[name]}</svg>`;
export const badge = name => `<span class="badge" data-hue="${name}">${glyph(name)}</span>`;
export const read = name => `<span data-read="${name}"></span>`;
export const bar = name => `<i class="meter-bar" data-bar="${name}"></i>`;
export const dot = colour => `<i class="dot" style="background:${colour}"></i>`;
export const spark = series => `<canvas data-chart="${series}" data-spark></canvas>`;
export const nameOf = id => apps[id].name;
export const appIcon = id => `<i class="app-icon app-icon-${id}"></i>`;
export const biscuit = mood => `<img loading="lazy" src="assets/brand/biscuit-${mood}.svg" width="240" height="240" alt="">`;
export const cardTitle = text => `<strong class="card-title">${text}</strong>`;

export const verdict = (mood, sentence, detail) => `${biscuit(mood)}<div><strong class="headline">${sentence}</strong><p>${detail}</p></div>`;

export const memoryOf = servers => servers.reduce((sum, { memory }) => sum + memory, 0);

const PERCENT_SCALE = ['100%', '50%', '0%'];
const SCALES = {
  cpu: PERCENT_SCALE,
  memory: PERCENT_SCALE,
  'down up': ['100 KB/s', '50 KB/s', '0'],
  power: ['60 W', '30 W', '0 W'],
};

export const chart = (series, times) => `
  <div class="plot">
    <div class="plot-scale">${many(SCALES[series], value => `<span>${value}</span>`)}</div>
    <canvas data-chart="${series}"></canvas>
    <div class="plot-time">${many(times, time => `<span>${time}</span>`)}</div>
  </div>`;
