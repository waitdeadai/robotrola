
(() => {
  const root = document.documentElement;
  const nav = document.querySelector('[data-site-nav]');
  const toggle = document.querySelector('[data-menu-toggle]');
  const buttons = [...document.querySelectorAll('[data-lang-toggle]')];
  const setLang = (lang) => {
    root.setAttribute('data-lang', lang);
    localStorage.setItem('robotrola-lang', lang);
    buttons.forEach(b => b.classList.toggle('is-active', b.dataset.langToggle === lang));
  };
  const saved = localStorage.getItem('robotrola-lang');
  if (saved) setLang(saved);
  buttons.forEach(btn => btn.addEventListener('click', () => setLang(btn.dataset.langToggle)));
  if (toggle && nav) {
    toggle.addEventListener('click', () => {
      const open = nav.classList.toggle('is-open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    nav.addEventListener('click', e => {
      if (e.target.closest('a')) { nav.classList.remove('is-open'); toggle.setAttribute('aria-expanded','false'); }
    });
  }
  const reveal = document.querySelectorAll('.reveal');
  if (!('IntersectionObserver' in window)) { reveal.forEach(el => el.classList.add('is-visible')); return; }
  const io = new IntersectionObserver((entries) => {
    entries.forEach(entry => { if (entry.isIntersecting) { entry.target.classList.add('is-visible'); io.unobserve(entry.target); } });
  }, { threshold: .08, rootMargin: '0px 0px -40px 0px' });
  reveal.forEach(el => io.observe(el));
})();
