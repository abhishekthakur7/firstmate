// The Projects page, drawn. Stopping a server here only takes it off the drawing.
import { biscuit, glyph, many, memoryOf } from './drawn-parts.js';
import { projects } from './sample-mac.js';

const NUMBERS = ['One', 'Two', 'Three', 'Four'];

const page = document.querySelector('.servers-body'), status = document.querySelector('.servers [role="status"]');
let running = projects;

const countServers = list => list.reduce((sum, { servers }) => sum + servers.length, 0);

const summary = () => {
  const count = countServers(running);
  if (!count) return ['No dev servers running.', 'Start one from a terminal or your editor and it will show up here, sorted by project folder. Servers inside containers are not listed.'];
  const sentence = `${NUMBERS[count - 1]} dev ${count === 1 ? 'server is' : 'servers are'} running.`;
  if (running.length > 1) return [sentence, `They belong to ${running.length} projects.`];
  return [sentence, `${count === 1 ? 'It belongs' : 'They all belong'} to ${running[0].name}.`];
};

const serverRow = ({ kind, name, up, folder, port, memory }) => `
  <div class="server">
    <i class="kind kind-${kind}">${kind}</i>
    <strong>${name}</strong>
    <small>up ${up}${folder ? `, in ${folder}` : ''}</small>
    <span class="port">:${port}</span>
    <b>${memory} MB</b>
    <button type="button" data-stop="${port}" aria-label="Stop ${name} on port ${port}">Stop…</button>
  </div>`;

const projectCard = ({ name, servers }) => `
  <section class="project">
    <div class="project-head">
      ${glyph('projects')}
      <p><strong>${name}</strong>${servers.length} ${servers.length === 1 ? 'server' : 'servers'}<span> in ~/Projects/${name}</span></p>
      <b>${memoryOf(servers)} MB</b>
      <button type="button" class="stop-all" data-stop="${servers.map(({ port }) => port).join(' ')}" aria-label="Stop all servers of ${name}">Stop All…</button>
    </div>
    ${many(servers, serverRow)}
  </section>`;

const show = () => {
  const [sentence, detail] = summary(), hasStopped = countServers(running) < countServers(projects);
  page.innerHTML = `
    <div class="servers-head">
      ${biscuit(running.length ? 'steady' : 'asleep')}
      <p><strong>${sentence}</strong>${detail}</p>
      ${hasStopped ? '<button type="button" data-start-again>Start them again</button>' : ''}
    </div>
    ${many(running, projectCard)}`;
};

const runningWithout = ports => running
  .map(({ name, servers }) => ({ name, servers: servers.filter(({ port }) => !ports.includes(String(port))) }))
  .filter(({ servers }) => servers.length);

const stopButtons = () => [...page.querySelectorAll('.server button')];

page.addEventListener('click', event => {
  const button = event.target.closest('button');
  if (!button) return;
  const place = Math.max(0, stopButtons().indexOf(button));
  running = 'startAgain' in button.dataset ? projects : runningWithout(button.dataset.stop.split(' '));
  show();
  status.textContent = summary().join(' ');
  // Drawing the list again drops the focus, so it moves to the button that took this one's place.
  const buttons = stopButtons();
  const next = buttons[place] ?? buttons.at(-1) ?? page.querySelector('[data-start-again]');
  next.focus({ preventScroll: true });
});
show();
