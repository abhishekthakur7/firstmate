const ACRONYMS = { cpu: 'CPU', gpu: 'GPU' };
// The app's sidebar takes this much of a screenshot, in either theme.
const SIDEBAR = .14;
// Just over the .55s in which the style sheet fades a new screenshot in.
const FADE = 600;

const picker = document.querySelector('.picker'), frame = document.querySelector('.themes-window');
const note = document.querySelector('.themes-note [aria-live]');
const chosen = { page: 'overview', theme: 'native', look: 'dark' };
let latest = frame.querySelector('img');

const nameOf = key => ACRONYMS[key] ?? key[0].toUpperCase() + key.slice(1);

const screenshotOf = ({ page, theme, look }) => {
  const screenshot = latest.cloneNode(), file = `assets/screenshots/${page}-${theme}-${look}`;
  screenshot.className = 'fading-in';
  screenshot.loading = 'eager';
  screenshot.srcset = `${file}-1600.webp 1600w, ${file}.webp 2400w`;
  screenshot.src = `${file}.webp`;
  screenshot.alt = `${nameOf(page)} page, ${nameOf(theme)} theme, ${look}.`;
  return screenshot;
};

const showChoice = () => {
  picker.querySelectorAll('button').forEach(button => {
    const [[kind, value]] = Object.entries(button.dataset);
    button.setAttribute('aria-pressed', chosen[kind] === value);
  });
  note.textContent = `${nameOf(chosen.page)} in ${nameOf(chosen.theme)}, ${chosen.look}`;
};

const showScreenshot = async () => {
  const screenshot = screenshotOf(chosen);
  latest = screenshot;
  // A picture that fails to load is shown all the same, for its description.
  await screenshot.decode().catch(() => {});
  if (screenshot !== latest) return;

  const outgoing = [...frame.children];
  frame.append(screenshot);
  // Measuring makes the browser take in the transparent state, without which there is nothing to fade from.
  screenshot.getBoundingClientRect();
  screenshot.classList.remove('fading-in');
  setTimeout(() => outgoing.forEach(image => image.remove()), FADE);
};

picker.addEventListener('click', event => {
  const button = event.target.closest('button');
  if (!button || button.getAttribute('aria-pressed') === 'true') return;
  Object.assign(chosen, button.dataset);
  showChoice();
  showScreenshot();
});

// Where the picture is wider than its frame it starts at the page itself, with the app's sidebar slid out of view.
new ResizeObserver(() => {
  const isWider = frame.scrollWidth > frame.clientWidth;
  if (isWider) frame.tabIndex = 0;
  else frame.removeAttribute('tabindex');
  frame.scrollLeft = frame.scrollWidth * SIDEBAR;
}).observe(frame);
