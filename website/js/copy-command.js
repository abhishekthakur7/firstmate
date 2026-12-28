for (const button of document.querySelectorAll('.copy')) {
  const command = button.previousElementSibling;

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
}
