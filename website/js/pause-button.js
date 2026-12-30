import { pauseMotion } from './motion.js';

const button = document.querySelector('.pause-button');
let isPaused = false;

button.addEventListener('click', () => {
  isPaused = !isPaused;
  pauseMotion(isPaused);
  button.textContent = isPaused ? 'Play motion' : 'Pause motion';
});
