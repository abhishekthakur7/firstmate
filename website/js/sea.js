// The night sea behind the page: every wave is the chart of a reading, and the wake of Biscuit's boat is the processor's.
import { mix, noise, smooth } from './curves.js';
import { animate, fitCanvas, isMotionReduced } from './motion.js';

const HUES = {
  cpu: '69, 179, 166', memory: '217, 142, 80', disk: '126, 156, 203', gpu: '160, 139, 214', energy: '127, 178, 111',
};
const LAMP = '255, 224, 154', SLATE = '143, 169, 198', WATER = '8, 20, 34', PAGE = '7, 17, 30';
const PHONE = 860;
// The moment, in seconds, that is shown when motion is reduced.
const STILL_MOMENT = 4;
const STARS = 70, GLINTS = 26;

// Each wave moves the way that reading moves in the app: the processor spikes, memory barely stirs.
const CHARACTERS = {
  cpu: { spacing: 21, at: i => noise(i) > .87 ? .95 : .14 + .34 * noise(i + 500) },
  memory: { spacing: 46, at: i => .55 + .22 * noise(i + 90) },
  disk: { spacing: 15, at: i => noise(i + 31) > .84 ? .5 + .5 * noise(i + 3) : .06 },
  gpu: { spacing: 11, at: i => .25 + .5 * noise(i + 210) },
  energy: { spacing: 27, at: i => .3 + .3 * Math.sin(i * .37) + .32 * noise(i + 77) },
};
const levelOf = (reading, x) => {
  const { spacing, at } = CHARACTERS[reading];
  const position = x / spacing, i = Math.floor(position);
  return mix(at(i), at(i + 1), smooth(position - i));
};

const FAR_WAVES = [
  { reading: 'disk', offset: -148, height: 34, speed: 5 },
  { reading: 'gpu', offset: -112, height: 30, speed: 8 },
  { reading: 'energy', offset: -76, height: 42, speed: 11 },
];

const rgba = (hue, opacity) => `rgba(${hue}, ${opacity})`;

const withStops = (gradient, stops) => {
  stops.forEach(([at, colour]) => gradient.addColorStop(at, colour));
  return gradient;
};
const downward = (g, top, bottom, stops) => withStops(g.createLinearGradient(0, top, 0, bottom), stops);
const across = (g, width, stops) => withStops(g.createLinearGradient(0, 0, width, 0), stops);
const lampGlow = (g, x, y, inner, outer, stops) =>
  withStops(g.createRadialGradient(x, y, inner, x, y, outer), stops.map(([at, opacity]) => [at, rgba(LAMP, opacity)]));

// Waves run past both edges of the canvas, so the ends of their lines are never seen.
const OVERHANG = 4;
const waveOf = (width, y) => {
  const path = new Path2D();
  path.moveTo(-OVERHANG, y(-OVERHANG));
  for (let x = 0; x <= width + OVERHANG; x += 3) path.lineTo(x, y(x));
  return path;
};
const below = (path, { width, height }) => {
  const area = new Path2D(path);
  area.lineTo(width + OVERHANG, height);
  area.lineTo(-OVERHANG, height);
  area.closePath();
  return area;
};
const fill = (g, area, style) => {
  g.fillStyle = style;
  g.fill(area);
};
const stroke = (g, path, lineWidth, style) => {
  g.lineWidth = lineWidth;
  g.strokeStyle = style;
  g.stroke(path);
};

const drawStars = ({ g, width }, t, { line, scale }) => {
  for (let i = 0; i < STARS; i++) {
    const x = noise(i * 3.1) * width, y = noise(i * 7.7) ** 1.4 * (line - 210 * scale);
    const brightness = .12 + .4 * noise(i * 1.9), twinkle = .75 + .25 * Math.sin(t * .7 + i);
    g.fillStyle = `rgba(214, 228, 240, ${brightness * twinkle})`;
    g.fillRect(x, y, 1.3, 1.3);
  }
};

const drawFar = (layer, t, sea) => {
  const { g, width, height } = layer, { line, scale } = sea;
  g.clearRect(0, 0, width, height);
  drawStars(layer, t, sea);
  for (const { reading, offset, height: rise, speed } of FAR_WAVES) {
    const base = line + offset * scale, hue = HUES[reading];
    const path = waveOf(width, x => base - levelOf(reading, x + t * speed) * rise * scale), water = below(path, layer);
    fill(g, water, downward(g, base - rise, base + 90, [[0, rgba(WATER, .92)], [1, rgba(WATER, 1)]]));
    fill(g, water, downward(g, base - rise * scale, base + 46, [[0, rgba(hue, .2)], [1, rgba(hue, 0)]]));
    stroke(g, path, 1.4, across(g, width, [[0, rgba(hue, .22)], [.45, rgba(hue, .7)], [1, rgba(hue, .5)]]));
  }
};

const drawMemoryWave = (layer, t, { line, scale }) => {
  const { g, width } = layer, base = line - 34 * scale, hue = HUES.memory;
  const path = waveOf(width, x => base - levelOf('memory', x + t * 14) * 30 * scale), water = below(path, layer);
  fill(g, water, rgba(WATER, .9));
  fill(g, water, downward(g, base - 30, base + 60, [[0, rgba(hue, .24)], [1, rgba(hue, 0)]]));
  stroke(g, path, 1.6, across(g, width, [[0, rgba(hue, .25)], [.5, rgba(hue, .85)], [1, rgba(hue, .6)]]));
};

// The height of the water at `x`: the processor's chart behind the boat, a calm swell ahead of it.
const wakeOf = (t, { line, scale, boatX, roughness }) => {
  const swell = x => Math.sin(x * .011 + t * .5) * 5 * scale + Math.sin(x * .027 - t * .7) * 2.4 * scale;
  const chart = x => {
    const roughening = smooth((boatX - 30 - x) / (260 * scale));
    return levelOf('cpu', x + t * 20) * roughness * scale * mix(.12, 1, roughening);
  };
  const bowWave = x => chart(boatX) * (1 - smooth((x - boatX) / 90));
  return x => line + swell(x) - (x < boatX ? chart(x) : bowWave(x));
};

// The boat rides on the average of the water under its hull, and leans with half its slope and a slow roll of its own.
const rideOn = (wake, t, { boatX, scale }) => ({
  afloat: (wake(boatX - 26 * scale) + wake(boatX) + wake(boatX + 26 * scale)) / 3,
  lean: Math.atan2(wake(boatX + 34 * scale) - wake(boatX - 34 * scale), 68 * scale) * .5 + Math.sin(t * .9) * .025,
});

const BOAT_PIXELS = 480;
const boat = new Image();
// Drawing an SVG on every frame would lay it out on every frame, so the boat is painted once and reused.
const paintedBoat = Object.assign(document.createElement('canvas'), { width: BOAT_PIXELS, height: BOAT_PIXELS });
boat.addEventListener('load', () => paintedBoat.getContext('2d').drawImage(boat, 0, 0, BOAT_PIXELS, BOAT_PIXELS));
boat.src = 'assets/brand/biscuit-afloat.svg';

const drawBoat = (g, { afloat, lean }, { boatX, boatSize }) => {
  const lampY = afloat - boatSize * .4;
  g.fillStyle = lampGlow(g, boatX, lampY, boatSize * .1, boatSize * 1.6, [[0, .42], [.28, .14], [1, 0]]);
  g.fillRect(boatX - boatSize * 2, lampY - boatSize * 2, boatSize * 4, boatSize * 4);
  g.save();
  g.translate(boatX, afloat);
  g.rotate(lean);
  // The water line crosses the picture this far down.
  g.drawImage(paintedBoat, -boatSize / 2, -boatSize * .835, boatSize, boatSize);
  g.restore();
};

const drawGlints = (g, t, { x, y, spread, depth, hue, strength, seed }) => {
  g.lineCap = 'round';
  for (let i = 0; i < GLINTS; i++) {
    const down = noise(i + seed) ** 1.3, reach = spread * (.35 + .65 * down);
    const opacity = strength * (1 - down * .8) * (.45 + .55 * Math.sin(t * (.7 + noise(i)) + i * 2));
    if (opacity <= 0) continue;
    const centre = x + (noise(i * 2.3 + seed) - .5) * 2 * reach + Math.sin(t * .8 + i) * 4;
    const halfLength = (5 + 24 * noise(i * 5.1 + seed)) * (.6 + down) / 2;
    const glint = new Path2D();
    glint.moveTo(centre - halfLength, y + 12 + down * depth);
    glint.lineTo(centre + halfLength, y + 12 + down * depth);
    stroke(g, glint, 1.2 + down, rgba(hue, opacity));
  }
};

const drawReflections = ({ g, height }, t, afloat, { line, scale, boatX, boatSize, lights }) => {
  const depth = height - line;
  g.fillStyle = lampGlow(g, boatX, afloat, 0, boatSize * 1.3, [[0, .3], [1, 0]]);
  g.fillRect(boatX - boatSize * 1.4, afloat - 40, boatSize * 2.8, boatSize * 1.6);
  drawGlints(g, t, { x: boatX, y: line, spread: boatSize * .5, depth: depth * .62, hue: LAMP, strength: .7, seed: 4 });
  lights.forEach(({ x, reading }, i) => {
    drawGlints(g, t, { x, y: line, spread: 90 * scale, depth: depth * .6, hue: HUES[reading], strength: .42, seed: 40 * i + 60 });
  });
};

const drawWakeLine = ({ g, width }, path, { boatX }) => {
  // Short of 1, so there is room for the stop after it when the boat is past the right edge.
  const bow = Math.min(.98, boatX / width);
  g.lineJoin = 'round';
  stroke(g, path, 2.4, across(g, width, [
    [0, rgba(HUES.cpu, .3)], [bow * .5, rgba(HUES.cpu, .95)], [bow, rgba(HUES.cpu, 1)],
    [Math.min(1, bow + .06), rgba(SLATE, .4)], [1, rgba(SLATE, .22)],
  ]));
};

const fadeIntoPage = ({ g, width, height }) => {
  g.fillStyle = downward(g, height - 70, height, [[0, rgba(PAGE, 0)], [1, rgba(PAGE, 1)]]);
  g.fillRect(0, height - 70, width, 70);
};

const drawNear = (layer, t, sea) => {
  const { g, width, height } = layer, { line, scale, roughness } = sea;
  g.clearRect(0, 0, width, height);
  if (roughness) drawMemoryWave(layer, t, sea);

  const wake = wakeOf(t, sea), ride = rideOn(wake, t, sea);
  drawBoat(g, ride, sea);

  const path = waveOf(width, wake), water = below(path, layer);
  fill(g, water, downward(g, line - 40, height, [[0, 'rgb(10, 27, 43)'], [.5, rgba(WATER, 1)], [1, rgba(PAGE, 1)]]));
  fill(g, water, downward(g, line - 60 * scale, line + 70 * scale, [[0, rgba(HUES.cpu, .34)], [1, rgba(HUES.cpu, 0)]]));
  g.save();
  g.clip(water);
  drawReflections(layer, t, ride.afloat, sea);
  g.restore();

  drawWakeLine(layer, path, sea);
  fadeIntoPage(layer);
};

// Draws a sea in `host`. `layOut` places it for a size: where the water line and the boat are, how rough it is, and
// which readings shine on the water.
const drawSeaIn = (host, layOut) => {
  // The harbour has no far canvas.
  const farCanvas = host.querySelector('.sea-far'), nearCanvas = host.querySelector('.sea-near');
  let far, near, sea;
  const redraw = animate(host, now => {
    if (!sea) return;
    const t = isMotionReduced() ? STILL_MOMENT : now / 1000;
    if (far) drawFar(far, t, sea);
    drawNear(near, t, sea);
  });
  new ResizeObserver(() => {
    far = farCanvas && fitCanvas(farCanvas);
    near = fitCanvas(nearCanvas);
    sea = layOut(near.width, near.height);
    redraw();
  }).observe(host);
  boat.addEventListener('load', redraw);
};

drawSeaIn(document.querySelector('.hero'), (width, height) => width <= PHONE
  ? {
    line: height - 118, scale: .72, boatX: width * .56, boatSize: 124, roughness: 60,
    lights: [{ x: width * .85, reading: 'memory' }],
  }
  : {
    line: height - Math.max(120, height * .155), scale: Math.max(.78, Math.min(width / 1440, height / 900)),
    boatX: width * .425, boatSize: Math.max(140, width * .112), roughness: 82,
    lights: [{ x: width * .62, reading: 'disk' }, { x: width * .76, reading: 'memory' }, { x: width * .9, reading: 'gpu' }],
  });

// The boat is past the right edge here, so the whole line is its wake.
drawSeaIn(document.querySelector('.glance'), (width, height) => ({
  line: height - 104, scale: width <= PHONE ? .7 : 1, boatX: width + 400, boatSize: 112, roughness: 62,
  lights: [{ x: width * .3, reading: 'disk' }, { x: width * .68, reading: 'memory' }, { x: width * .86, reading: 'gpu' }],
}));

drawSeaIn(document.querySelector('.harbour'), (width, height) => ({
  line: height - 128, scale: .9, boatX: width * (width <= PHONE ? .72 : .84), boatSize: 112, roughness: 0, lights: [],
}));
