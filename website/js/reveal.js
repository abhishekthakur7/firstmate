import { onceSeen } from './motion.js';

const STAGGER = 70;

const elements = document.querySelectorAll('[data-reveal]');
const countInParent = new Map();
elements.forEach(element => {
  const place = countInParent.get(element.parentElement) ?? 0;
  countInParent.set(element.parentElement, place + 1);
  element.style.transitionDelay = `${place * STAGGER}ms`;
});
onceSeen(elements, { rootMargin: '0px 0px -8%' }, element => element.classList.add('revealed'));
