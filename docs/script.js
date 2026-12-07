const header = document.querySelector('[data-header]');
const menuToggle = document.querySelector('.menu-toggle');
const navLinks = document.querySelector('#nav-links');
const themeToggle = document.querySelector('.theme-toggle');
const themeColor = document.querySelector('meta[name="theme-color"]');

function syncThemeToggle() {
  const isLight = document.documentElement.dataset.theme === 'light';
  if (themeToggle) {
    themeToggle.querySelector('span').textContent = isLight ? '☾' : '☀';
    themeToggle.setAttribute('aria-label', isLight ? 'Switch to dark appearance' : 'Switch to light appearance');
    themeToggle.title = isLight ? 'Switch to dark appearance' : 'Switch to light appearance';
  }
  if (themeColor) themeColor.content = isLight ? '#f5f5f7' : '#08090d';
}

syncThemeToggle();

themeToggle?.addEventListener('click', () => {
  const nextTheme = document.documentElement.dataset.theme === 'light' ? 'dark' : 'light';
  document.documentElement.dataset.theme = nextTheme;
  try {
    localStorage.setItem('snapfree-theme', nextTheme);
  } catch (_) {}
  syncThemeToggle();
});

function updateHeader() {
  header?.classList.toggle('is-scrolled', window.scrollY > 12);
}

function closeMenu() {
  if (!menuToggle || !navLinks) return;
  menuToggle.setAttribute('aria-expanded', 'false');
  menuToggle.setAttribute('aria-label', 'Open menu');
  navLinks.classList.remove('is-open');
  document.body.classList.remove('menu-open');
}

updateHeader();
window.addEventListener('scroll', updateHeader, { passive: true });

menuToggle?.addEventListener('click', () => {
  const isOpen = menuToggle.getAttribute('aria-expanded') === 'true';
  menuToggle.setAttribute('aria-expanded', String(!isOpen));
  menuToggle.setAttribute('aria-label', isOpen ? 'Open menu' : 'Close menu');
  navLinks?.classList.toggle('is-open', !isOpen);
  document.body.classList.toggle('menu-open', !isOpen);
});

navLinks?.querySelectorAll('a').forEach((link) => {
  link.addEventListener('click', closeMenu);
});

document.addEventListener('keydown', (event) => {
  if (event.key === 'Escape') closeMenu();
});

window.addEventListener('resize', () => {
  if (window.innerWidth > 680) closeMenu();
});

const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const revealItems = document.querySelectorAll('[data-reveal]');

if (!reduceMotion && 'IntersectionObserver' in window) {
  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add('is-visible');
        observer.unobserve(entry.target);
      }
    });
  }, {
    threshold: 0.12,
    rootMargin: '0px 0px -36px'
  });

  revealItems.forEach((item, index) => {
    item.style.transitionDelay = `${(index % 3) * 60}ms`;
    observer.observe(item);
  });
} else {
  revealItems.forEach((item) => item.classList.add('is-visible'));
}

const faqItems = document.querySelectorAll('.faq-list details');
faqItems.forEach((item) => {
  item.addEventListener('toggle', () => {
    if (!item.open) return;
    faqItems.forEach((other) => {
      if (other !== item) other.open = false;
    });
  });
});

document.querySelectorAll('[data-year]').forEach((year) => {
  year.textContent = new Date().getFullYear();
});

const heroVisual = document.querySelector('.hero-visual');
const appWindow = document.querySelector('.app-window');

if (heroVisual && appWindow && !reduceMotion && window.matchMedia('(pointer: fine)').matches) {
  heroVisual.addEventListener('pointermove', (event) => {
    if (window.innerWidth <= 820) return;
    const bounds = heroVisual.getBoundingClientRect();
    const x = (event.clientX - bounds.left) / bounds.width - 0.5;
    const y = (event.clientY - bounds.top) / bounds.height - 0.5;
    appWindow.style.transform = `perspective(1300px) rotateY(${x * 5 - 2}deg) rotateX(${-y * 4 + 1}deg)`;
  });

  heroVisual.addEventListener('pointerleave', () => {
    appWindow.style.transform = '';
  });
}
