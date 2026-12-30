// Draws First Mate's menu bar popovers and brings the chosen one to the front.
import { appIcon, badge, cardTitle, chart, glyph, many, memoryOf, nameOf, read, spark, verdict } from './drawn-parts.js';
import { keepLive } from './live-readings.js';
import { isMotionReduced } from './motion.js';
import { mac, projects } from './sample-mac.js';

const TABS = ['overview', 'cpu', 'memory', 'disk', 'network', 'gpu', 'energy', 'sensors', 'projects'];

const glance = ({ figure, remark, context, chartTitle, series, facts, note }) => `
  <section class="card">
    <p class="glance-figure">${figure}</p>
    <p><b>${remark}</b></p>
    <p class="context">${context}</p>
    ${chartTitle ? `<small class="chart-title">${chartTitle}</small>` : ''}
    ${chart(series, ['4 min ago', 'Now'])}
    <dl class="stats">${many(facts, ([label, value]) => `<div><dt>${label}</dt><dd>${value}</dd></div>`)}</dl>
    ${note ? `<small>${note}</small>` : ''}
  </section>`;

const leading = (title, reading, order) => `
  <section class="card leading">
    ${cardTitle(title)}
    ${many(order, id => `<p>${appIcon(id)}<span>${nameOf(id)}</span><small>${read(`processes:${id}`)}</small><b>${read(`${reading}:${id}`)}</b></p>`)}
  </section>`;

const glanceRow = (id, title, value, series) => `<p>${badge(id)}<b>${title}</b><span>${value}</span>${spark(series)}</p>`;

const project = ({ name, servers }) => `
  <section class="card project-glance">
    <p>${glyph('projects')}<b>${name}</b><small>${memoryOf(servers)} MB</small></p>
    ${many(servers, server => `<div><p>${server.name}<span class="port">:${server.port}</span><small>up ${server.up}</small></p><span class="pill">Stop…</span></div>`)}
  </section>`;

const POPOVERS = {
  overview: `
    <section class="card verdict-card">${verdict('busy', 'claude is working hard.', 'Your Mac can handle it.')}</section>
    <section class="card glance-rows">
      ${glanceRow('cpu', 'CPU', read('cpu'), 'cpu')}
      ${glanceRow('memory', 'Memory', `${read('memoryNumber')} of ${mac.memory} GB`, 'memory')}
      ${glanceRow('disk', 'Disk', `${read('free')} GB free`, 'disk')}
      ${glanceRow('network', 'Network', `↓ ${read('down')}`, 'down')}
      ${glanceRow('gpu', 'GPU', read('gpu'), 'gpu')}
      ${glanceRow('energy', 'Battery', `${read('charge')} plugged in`, 'power')}
      ${glanceRow('sensors', 'CPU temperature', read('heat'), 'heat')}
    </section>
    ${leading('Busiest right now, in % of one core', 'cpu', ['claude', 'macos', 't3'])}`,
  cpu: glance({
    figure: read('cpu'),
    remark: read('cpuRemark'),
    context: `${mac.chip}, ${mac.cores} cores`,
    series: 'cpu',
    facts: [['Your apps', read('user')], ['System', read('system')], ['Load', read('load')], ['Average', `${mac.averageLoad}%`]],
    note: `Average: since ${mac.countingSince}`,
  }) + leading('Working hardest, in % of one core', 'cpu', ['claude', 'macos', 't3', 'grokBot', 'firstmate']),
  memory: glance({
    figure: read('memory'),
    remark: 'Enough to go around.',
    context: `of ${mac.memory} GB, pressure normal`,
    series: 'memory',
    facts: [['Apps', read('kind:apps')], ['Wired', read('kind:wired')], ['Compressed', read('kind:compressed')], ['Swap', `${mac.swap} GB`]],
  }) + leading('Holding the most', 'memory', ['macos', 'claude', 'chrome', 't3', 'claudeApp']),
  network: glance({
    figure: `↓ ${read('down')}`,
    remark: 'Light traffic.',
    context: `↑ ${read('up')}, Wi-Fi`,
    series: 'down up',
    facts: [['Received', read('received')], ['Sent', read('sent')], ['Fastest ↓', mac.fastestDownload]],
    note: `Since ${mac.countingSince}`,
  }) + leading('Moving the most', 'traffic', ['claude', 't3', 'macos']),
  energy: glance({
    figure: read('charge'),
    remark: `Plugged in, with the battery at ${mac.batteryCharge}%.`,
    context: 'Plugged in',
    chartTitle: 'Power draw',
    series: 'power',
    facts: [['Power', read('watts')], ['Health', `${mac.batteryHealth}%`], ['Cycles', mac.chargeCycles], ['Temperature', read('heat:battery')]],
  }) + leading('Using the most power', 'power', ['claude', 'macos', 't3', 'grokBot', 'firstmate']),
  projects: many(projects, project),
};

const popovers = [...document.querySelectorAll('.popover')];
const buttons = [...document.querySelectorAll('.glance-tabs button')];

popovers.forEach(host => {
  const chosen = host.dataset.popover;
  host.innerHTML = `
    <div class="tabs">${many(TABS, id => `<span${id === chosen ? ' class="chosen"' : ''}>${glyph(id)}</span>`)}</div>
    ${POPOVERS[chosen]}
    <div class="popover-end"><span>Open First Mate</span><span>${glyph('settings')}</span><span>Quit</span></div>`;
  keepLive(host);
});

const bringForward = chosen => {
  const count = popovers.length;
  buttons.forEach((button, i) => button.setAttribute('aria-pressed', i === chosen));
  popovers.forEach((popover, i) => {
    // 0 is in front, 1 and -1 peek out beside it, the rest are out of sight.
    const place = (i - chosen + count + 2) % count - 2;
    popover.dataset.place = place;
    popover.setAttribute('aria-hidden', place !== 0);
  });
};

buttons.forEach((button, i) => button.addEventListener('click', () => {
  bringForward(i);
  button.scrollIntoView({ block: 'nearest', inline: 'center', behavior: isMotionReduced() ? 'auto' : 'smooth' });
}));
popovers.forEach((popover, i) => popover.addEventListener('click', () => bringForward(i)));
bringForward(0);
