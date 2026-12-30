// Draws First Mate's pages beside the words about them, and lights the part of each page that the words are about.
// Pieces marked `wide-only` are left out on a phone; the `spotlit` piece is the one the words are about.
import { appIcon, badge, bar, cardTitle, chart, dot, glyph, many, nameOf, read, spark, verdict } from './drawn-parts.js';
import { keepLive } from './live-readings.js';
import { alerts, apps, mac, projects, totals } from './sample-mac.js';

const MONITOR = [
  ['cpu', 'CPU', read('cpu')],
  ['memory', 'Memory', read('memory')],
  ['disk', 'Disk', `${read('free')} GB`],
  ['network', 'Network', `↓ ${read('down')}`],
  ['gpu', 'GPU', read('gpu')],
  ['energy', 'Energy', read('charge')],
];
const THIS_MAC = [
  ['sensors', 'Sensors', read('heat')],
  ['sound', 'Sound'],
  ['projects', 'Projects', projects.length],
];

const sidebar = page => {
  const entry = ([id, label, reading]) => `<li${id === page ? ' class="chosen"' : ''}>${badge(id)}<span>${label}</span>${reading ? `<small>${reading}</small>` : ''}</li>`;
  return `
    <div class="side">
      <div class="lights"><i></i><i></i><i></i></div>
      <p class="side-brand"><img loading="lazy" src="assets/icons/icon-small.svg" width="22" height="22" alt="">First Mate</p>
      <ul>${entry(['overview', 'Overview'])}</ul>
      <p class="side-group">Monitor</p><ul>${many(MONITOR, entry)}</ul>
      <p class="side-group">This Mac</p><ul>${many(THIS_MAC, entry)}</ul>
      <ul class="side-end">${entry(['settings', 'Settings'])}${entry(['about', 'About'])}</ul>
    </div>`;
};

const opening = (sentence, detail) => `<div class="opening">${verdict('steady', sentence, detail)}</div>`;

const leader = (figure, remark) => `
  <section class="card leader wide-only">
    ${cardTitle('Using the most')}
    <p class="who">${appIcon('claude')}<span><b>claude</b><small>${read('processes:claude')} processes</small></span></p>
    <p class="big">${figure}</p>
    <p>${remark}</p>
  </section>`;

const facts = rows => `<dl class="facts">${many(rows, ([label, reading, hue]) => `<div>${dot(`var(--pebble-${hue})`)}<dt>${label}</dt><dd>${read(reading)}</dd></div>`)}</dl>`;

const historyCard = (heading, series, key, role = '') => `
  <section class="card ${role}">
    ${cardTitle(heading)}
    <p class="key">${many(key, ([label, name, hue]) => `<span>${dot(`var(--pebble-${hue})`)}<b>${label}</b> ${read(`average:${name}`)}</span>`)}</p>
    ${chart(series, ['4 min ago', '3 min', '2 min', '1 min', 'Now'])}
  </section>`;

const appTable = (figure, heading, order) => `
  <section class="card table wide-only">
    ${cardTitle(`Apps <small>${totals.apps} apps and macOS, ${totals.processes} processes</small>`)}
    <div class="table-row table-head"><span>App</span><b>${heading} ↓</b><span>Processor</span><span>Share</span><span>Processes</span></div>
    ${many(order, id => `
    <div class="table-row">
      <span class="who">${appIcon(id)}<b>${nameOf(id)}</b></span>
      <span>${read(`${figure}:${id}`)}</span>
      <span>${read(`cpu:${id}`)}</span>
      <span>${bar(`${figure}:${id}`)}${read(`${figure}Share:${id}`)}</span>
      <span>${read(`processes:${id}`)}</span>
    </div>`)}
  </section>`;

const HOLDERS = ['macos', 'claude', 'chrome', 't3', 'claudeApp', 'grokBot', 'notion'];

const holding = (role = '') => {
  const colourOf = id => `rgb(${apps[id].rgb})`;
  // macOS is a holder but not one of the apps.
  const unnamed = totals.apps - (HOLDERS.length - 1);
  return `
    <section class="card holding ${role}">
      ${cardTitle('Who is holding your memory')}
      <div class="pieces">
        ${many(HOLDERS, id => `<i data-piece="memory:${id}" style="background:${colourOf(id)}">${appIcon(id)}</i>`)}
        <i data-piece="memory:others" style="background:var(--pebble-track)"></i>
      </div>
      <div class="holders">
        ${many(HOLDERS, id => `<p>${dot(colourOf(id))}${appIcon(id)}<span>${nameOf(id)}</span><b>${read(`memory:${id}`)}</b></p>`)}
        <p>${dot('var(--pebble-track)')}${appIcon('none')}<span>${unnamed} others</span><b>${read('memory:others')}</b></p>
      </div>
      <small>${read('held')} in all. Part of it is squeezed or on disk, so it can be more than what is in use.</small>
    </section>`;
};

const reading = (id, name, figure, remark, details, series) => `
  <section class="card reading">
    ${cardTitle(`${badge(id)}${name}`)}
    <p class="big">${figure}</p>
    <p><b>${remark}</b></p>
    <small>${details.map(detail => `<span>${detail}</span>`).join(' · ')}</small>
    ${spark(series)}
  </section>`;

const memoryInUse = `${read('memoryNumber')}<em> GB of ${mac.memory}</em>`;

const overview = `
  <section class="card verdict-card spotlit">${verdict('busy', 'claude is working hard.', 'Your Mac can handle it.')}<span class="pill">Show CPU</span></section>
  ${holding()}
  <div class="grid-3">
    ${reading('cpu', 'CPU', read('cpu'), read('cpuRemark'), [`User ${read('user')}`, `System ${read('system')}`, `Load ${read('load')}`], 'cpu')}
    ${reading('memory', 'Memory', memoryInUse, 'Enough to go around.', [`Wired ${read('kind:wired')}`, `Compressed ${read('kind:compressed')}`], 'memory')}
    ${reading('gpu', 'GPU', read('gpu'), 'Comfortable, with plenty to spare.', ['Memory 1.2 GB'], 'gpu')}
    ${reading('disk', 'Disk', `${read('free')}<em> GB free</em>`, 'Plenty of room left.', [`Writing ${read('diskWrite')}`], 'disk')}
    ${reading('network', 'Network', `↓ ${read('downNumber')}<em> KB/s</em>`, 'Light traffic.', [`Up ${read('up')}`, 'Through Wi-Fi'], 'down')}
    ${reading('energy', 'Energy', read('charge'), 'Not charging right now.', [`Drawing ${read('watts')}`], 'power')}
  </div>
  <div class="grid-2 wide-only">
    <section class="card busiest">
      ${cardTitle('Busiest right now <small>100% is one processor core, fully busy</small>')}
      ${many(['claude', 'macos', 't3', 'grokBot', 'firstmate'], id => `<p class="who">${appIcon(id)}<b>${nameOf(id)}</b><small>${read(`processes:${id}`)} processes</small>${bar(`cpu:${id}`)}<span>${read(`cpu:${id}`)}</span></p>`)}
    </section>
    <section class="card alerts">
      ${cardTitle('Recent alerts')}
      ${many(alerts, ({ about, sentence, at }) => `<div>${badge(about)}<p>${sentence}<small>${at}</small></p></div>`)}
    </section>
  </div>`;

const KINDS = [
  ['Apps', 'kind:apps', 'memory'],
  ['Wired', 'kind:wired', 'cpu'],
  ['Compressed', 'kind:compressed', 'gpu'],
  ['Reserved', 'kind:reserved', 'overview'],
];

const memory = `
  ${opening('Memory is doing fine.', `${read('memory')} of ${mac.memory} GB is in use, and your Mac is not short of room.`)}
  <div class="grid-4">
    <section class="card wide-only">
      ${cardTitle('In use')}
      <p class="big">${memoryInUse}</p>
      <p>Enough to go around.</p>
      ${bar('memory')}
      <p class="line">Pressure <span class="pill">Normal</span></p>
    </section>
    <section class="card wide-only">
      ${cardTitle('What it is made of')}
      <div class="pieces thin">${many(KINDS, ([, kind, hue]) => `<i data-piece="${kind}" style="background:var(--pebble-${hue})"></i>`)}</div>
      ${facts(KINDS)}
    </section>
    <section class="card wide-only">
      ${cardTitle('Swap')}
      <p class="big">${mac.swap}<em> GB</em></p>
      <p>Parked on your storage to make room.</p>
    </section>
    ${leader(read('memory:claude'), 'about a third of your memory')}
  </div>
  ${holding('spotlit')}
  ${historyCard('How full memory has been', 'memory', [['In use', 'memory', 'memory']], 'wide-only')}`;

const network = `
  ${opening('Light traffic.', 'claude accounts for the largest part.')}
  <div class="grid-4">
    <section class="card">
      ${cardTitle('Right now')}
      <p class="line-label">${dot('var(--pebble-network)')}Coming in</p>
      <p class="mid">${read('down')}</p>
      <p class="line-label">${dot('var(--pebble-memory)')}Going out</p>
      <p class="mid">${read('up')}</p>
    </section>
    <section class="card spotlit">
      ${cardTitle('Moved so far')}
      <p class="big">${read('movedNumber')}<em> GB</em></p>
      <p>Since ${mac.countingSince}</p>
      <div class="pieces thin">
        <i data-piece="moved:received" style="background:var(--pebble-network)"></i>
        <i data-piece="moved:sent" style="background:var(--pebble-memory)"></i>
      </div>
      ${facts([['Down', 'received', 'network'], ['Up', 'sent', 'memory']])}
    </section>
    <section class="card wide-only">
      ${cardTitle('Connection')}
      <p class="who"><span class="badge big-badge" data-hue="network">${glyph('wifi')}</span><span><b>Wi-Fi</b><small>Harbour Wi-Fi</small></span></p>
      <p class="line">Signal <span class="pill">Strong</span></p>
    </section>
    ${leader(read('traffic:claude'), 'in and out')}
  </div>
  ${historyCard('Traffic in and out', 'down up', [['Down', 'down', 'network'], ['Up', 'up', 'memory']])}
  ${appTable('traffic', 'Total', ['claude', 't3', 'macos'])}`;

const energy = `
  ${opening(`Plugged in, with the battery at ${mac.batteryCharge}%.`, 'claude uses most of the power that apps are using.')}
  <div class="grid-4">
    <section class="card battery wide-only">
      ${cardTitle('Battery')}
      <div><span class="ring">${read('charge')}</span><p><b>Plugged in</b>Not charging right now.</p></div>
      <p class="awake"><small>Keeping your Mac awake</small>${nameOf('claudeApp')}<br>${nameOf('t3')}</p>
    </section>
    <section class="card">
      ${cardTitle('Power draw')}
      <p class="big">${read('wattsNumber')}<em> W</em></p>
      <p>Above the average so far.</p>
      <p class="line">Source <b>90 W adapter</b></p>
    </section>
    <section class="card">
      ${cardTitle('Battery health')}
      <p class="big">${mac.batteryHealth}%</p>
      <p>In good shape.</p>
      <p class="line">Charge cycles <b>${mac.chargeCycles}</b></p>
    </section>
    ${leader(read('power:claude'), `${read('powerShare:claude')} of what apps use`)}
  </div>
  ${historyCard('Power draw', 'power', [['Power', 'power', 'energy']], 'spotlit')}
  ${appTable('power', 'Power', ['claude', 'macos', 't3'])}`;

const PROCESSOR_HEAT = [
  ['fastHottest', 'Fast cores, hottest'],
  ['fastAverage', 'Fast cores, average'],
  ['efficientHottest', 'Efficient cores, hottest'],
  ['efficientAverage', 'Efficient cores, average'],
];
const WARM_PARTS = [['graphicsHottest', 'Graphics, hottest'], ['graphicsAverage', 'Graphics, average'], ['elsewhere', 'Elsewhere on the chip']];
const COOL_PARTS = [['storage', 'Storage'], ['battery', 'Battery']];

const temperature = ([part, label]) => `<span>${label}</span>${bar(`heat:${part}`)}<b>${read(`heat:${part}`)}</b><small>${read(`warmth:${part}`)}</small>`;

const fan = number => `
  <div class="well">
    <p>${glyph('fan')}<b>Fan ${number + 1}</b></p>
    <p class="mid">${read(`fan:${number}`)}<em> rpm</em></p>
    ${bar(`fan:${number}`)}
    <small>${mac.fanSpeeds.slowest.toLocaleString('en')} to ${mac.fanSpeeds.fastest.toLocaleString('en')} rpm</small>
  </div>`;

const sensors = `
  ${opening('Warm, but comfortable.', `The hottest spot in the processor is at ${read('heat')}. The fans are helping.`)}
  <section class="card spotlit temperatures">
    ${cardTitle('Temperatures')}
    ${many(PROCESSOR_HEAT, part => `<p>${temperature(part)}</p>`)}
    ${many(WARM_PARTS, part => `<p class="warm">${temperature(part)}</p>`)}
    ${many(COOL_PARTS, part => `<p class="cool">${temperature(part)}</p>`)}
    <small>Up to about 95° is normal for the chip under heavy load.</small>
  </section>
  <section class="card fans wide-only">
    ${cardTitle('Fans')}
    <div>${fan(0)}${fan(1)}</div>
    <small>macOS runs the fans. First Mate only reads their speed.</small>
  </section>
  <div class="grid-2 wide-only">
    <section class="card electricity">
      ${cardTitle('Electricity')}
      <p class="line">Whole Mac <b>${read('watts')}</b></p>
      <p class="line">Battery <b>0.0 W</b></p>
    </section>
    <section class="card accessories">
      ${cardTitle('Accessories')}
      <p class="who"><span class="ring">${glyph('mouse')}</span><span><b>100%</b><small>Mouse</small></span></p>
    </section>
  </div>`;

const PAGES = {
  overview: ['Overview', 'How this Mac is doing', overview],
  memory: ['Memory', 'What is filling it up', memory],
  network: ['Network', 'What is coming in and going out', network],
  energy: ['Energy', 'Where the power goes', energy],
  sensors: ['Sensors', 'Heat, fans and batteries', sensors],
};

const WINDOW_SHAPE = 1506 / 2400;
// Below this width a whole window cannot be read, so only the part of the page that matters is drawn.
const NARROWEST_WINDOW = 720;

// The width a page is laid out at before it is scaled to its room: a whole one a little small, a part a little large.
const wholeWidth = room => Math.min(1040, Math.max(980, room / .9));
const partWidth = room => Math.max(390, room * .85);

const fit = (host, app) => {
  const room = host.clientWidth, isPart = room < NARROWEST_WINDOW;
  const width = isPart ? partWidth(room) : wholeWidth(room), scale = room / width;
  app.classList.toggle('small', isPart);
  app.style.width = `${width}px`;
  app.style.height = isPart ? '' : `${width * WINDOW_SHAPE}px`;
  app.style.transform = `scale(${scale})`;
  host.style.height = isPart ? `${app.offsetHeight * scale}px` : '';
};

document.querySelectorAll('[data-draw]').forEach(host => {
  const page = host.dataset.draw, [name, subtitle, body] = PAGES[page];
  host.innerHTML = `<div class="app">${sidebar(page)}<div class="main"><p class="title"><b>${name}</b>${subtitle}</p>${body}</div></div>`;
  keepLive(host);
  new ResizeObserver(() => fit(host, host.firstElementChild)).observe(host);
});
