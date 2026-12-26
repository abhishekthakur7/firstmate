const header = document.querySelector('.site-header');
const showBackground = () => header.classList.toggle('scrolled', scrollY > 24);

addEventListener('scroll', showBackground, { passive: true });
showBackground();
