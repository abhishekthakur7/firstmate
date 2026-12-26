// The Sound page, drawn. The sliders move and mute their own meters; nothing plays.
import { many } from './drawn-parts.js';
import { animate } from './motion.js';
import { soundApps } from './sample-mac.js';

// The bar heights, the beat in milliseconds and the -60 dB floor are those of the app's own loudness meter.
const BARS = [.45, .8, 1, .6, .85, .4], METER_BEAT = 80, FLOOR = 60;
const SHORTEST_BAR = .16;

const ICONS = {
  music: '<path d="M9 17.5V6.8l9-1.9v10.6"/><circle cx="6.8" cy="17.5" r="2.2"/><circle cx="15.8" cy="15.5" r="2.2"/>',
  film: '<rect x="3.5" y="6" width="17" height="12" rx="2.6"/><path d="m10.4 9.6 4 2.4-4 2.4z"/>',
  game: '<rect x="3" y="7.5" width="18" height="9.5" rx="4.75"/><path d="M8 10.5v3.5M6.25 12.25h3.5"/><circle cx="15.8" cy="12.25" r=".9"/>',
};
const SPEAKER = '<svg viewBox="0 0 24 24" aria-hidden="true"><path class="cone" d="M4 9.5h3.4L12 5.6v12.8l-4.6-3.9H4z"/><path class="waves" d="M15 9.2a4 4 0 0 1 0 5.6M17.6 6.8a7.4 7.4 0 0 1 0 10.4"/><path class="slash" d="M5 4.5l14 15"/></svg>';

// How loud each kind of sound is after `t` seconds, from 0 to 1: music keeps pulsing, speech comes and goes.
const LOUDNESS = {
  music: t => .62 + .22 * Math.sin(t * 7.6) + .14 * Math.sin(t * 17.3 + 1),
  film: t => Math.max(0, Math.sin(t * 1.3 + 2)) ** .4 * (.7 + .25 * Math.sin(t * 11 + 3)),
};

const mixer = document.querySelector('.mixer'), reset = mixer.querySelector('.mixer-reset');

const meter = `<span class="meter" aria-hidden="true">${'<i></i>'.repeat(BARS.length)}</span>`;

mixer.querySelector('ul').innerHTML = many(soundApps, ({ name, kind, hue, isPlaying, volume }) => `
  <li class="channel">
    <span class="channel-icon" data-hue="${hue}"><svg viewBox="0 0 24 24" aria-hidden="true">${ICONS[kind]}</svg></span>
    <span class="channel-name">${name}<small>${isPlaying ? meter : ''}<span class="channel-status"></span></small></span>
    <button type="button" class="mute" aria-label="Mute ${name}">${SPEAKER}</button>
    <input type="range" min="0" max="100" step="5" value="${volume}" aria-label="Volume of ${name}">
    <output></output>
  </li>`);

const channels = [...mixer.querySelectorAll('.channel')].map((element, index) => ({
  ...soundApps[index],
  isMuted: false,
  element,
  slider: element.querySelector('input'),
  mute: element.querySelector('.mute'),
  percent: element.querySelector('output'),
  status: element.querySelector('.channel-status'),
  bars: element.querySelectorAll('.meter i'),
}));

const show = ({ element, slider, mute, percent, status, isPlaying, isMuted }) => {
  slider.style.setProperty('--level', slider.value / 100);
  percent.textContent = `${slider.value}%`;
  element.classList.toggle('muted', isMuted);
  mute.setAttribute('aria-pressed', isMuted);
  status.textContent = isMuted ? 'Muted' : isPlaying ? 'Playing' : 'Quiet';
  reset.disabled = channels.every(channel => channel.slider.value === '100' && !channel.isMuted);
};

const moveMeters = seconds => channels.filter(({ isPlaying }) => isPlaying).forEach(({ kind, slider, bars }) => {
  const decibels = 20 * Math.log10(slider.value / 100);
  const level = Math.max(0, 1 + decibels / FLOOR) * LOUDNESS[kind](seconds);
  bars.forEach((bar, i) => { bar.style.height = `${Math.max(SHORTEST_BAR, BARS[i] * level) * 100}%`; });
});

channels.forEach(channel => {
  channel.slider.addEventListener('input', () => {
    channel.isMuted = false;
    show(channel);
  });
  channel.mute.addEventListener('click', () => {
    channel.isMuted = !channel.isMuted;
    show(channel);
  });
  show(channel);
});
reset.addEventListener('click', () => channels.forEach(channel => {
  channel.slider.value = 100;
  channel.isMuted = false;
  show(channel);
}));

let lastBeat;
animate(mixer, now => {
  const beat = Math.floor(now / METER_BEAT);
  if (beat === lastBeat) return;
  moveMeters(beat * METER_BEAT / 1000);
  lastBeat = beat;
});
