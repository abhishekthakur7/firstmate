// Marks the step the reader has reached, and the ones its window has slid over.
const steps = [...document.querySelectorAll('.step')];
const follower = new IntersectionObserver(entries => entries.forEach(({ isIntersecting, target }) => {
  if (!isIntersecting) return;
  const current = steps.indexOf(target.closest('.step'));
  steps.forEach((step, i) => {
    // Beside their words the windows stick and slide over each other; above their words they do not.
    const canBeCovered = getComputedStyle(step.querySelector('.step-window')).position === 'sticky';
    step.classList.toggle('current', i === current);
    step.classList.toggle('covered', canBeCovered && i < current);
  });
}), { rootMargin: '-50% 0px -50%' });
// A step has no box of its own where its window and words sit in the grid, so the words stand in for it.
steps.forEach(step => [step, step.querySelector('.step-text')].forEach(element => follower.observe(element)));
