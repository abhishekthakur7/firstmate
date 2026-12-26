const button = document.querySelector('.copy'), command = document.querySelector('.command code');

button.addEventListener('click', async () => {
  try {
    await navigator.clipboard.writeText(command.textContent);
    button.textContent = 'Copied';
    setTimeout(() => { button.textContent = 'Copy'; }, 1600);
  } catch {
    // The browser refused, so select the command for a copy by hand.
    getSelection().selectAllChildren(command);
  }
});
