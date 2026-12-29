/* Ninja Kingdom (Dojo Mojo) Preservation Archive - shared UI helpers & 8-language i18n */
(function () {
  var dict = window.NK_I18N || {};
  var supported = Object.keys(dict);
  if (!supported.length) supported = ['en'];

  function t(key) {
    var lang = document.documentElement.getAttribute('data-lang') || 'en';
    var pack = dict[lang] || dict.en || {};
    if (Object.prototype.hasOwnProperty.call(pack, key)) return pack[key];
    if (dict.en && Object.prototype.hasOwnProperty.call(dict.en, key)) return dict.en[key];
    return null;
  }

  function applyTranslations(lang) {
    var chosen = dict[lang] ? lang : 'en';
    document.documentElement.setAttribute('data-lang', chosen);
    document.documentElement.setAttribute('lang', chosen);
    try { localStorage.setItem('nk_lang', chosen); } catch (e) {}

    var sel = document.getElementById('langSelect');
    if (sel && sel.value !== chosen) sel.value = chosen;

    var textNodes = document.querySelectorAll('[data-i18n]');
    for (var i = 0; i < textNodes.length; i++) {
      var k = textNodes[i].getAttribute('data-i18n');
      var val = t(k);
      if (val !== null) textNodes[i].textContent = val;
    }

    var htmlNodes = document.querySelectorAll('[data-i18n-html]');
    for (var j = 0; j < htmlNodes.length; j++) {
      var kh = htmlNodes[j].getAttribute('data-i18n-html');
      var vh = t(kh);
      if (vh !== null) htmlNodes[j].innerHTML = vh;
    }

    var phNodes = document.querySelectorAll('[data-i18n-ph]');
    for (var p = 0; p < phNodes.length; p++) {
      var kp = phNodes[p].getAttribute('data-i18n-ph');
      var vp = t(kp);
      if (vp !== null) phNodes[p].setAttribute('placeholder', vp);
    }

    var cpBtns = document.querySelectorAll('.copy-btn[data-copy]');
    var cpWord = t('copy') || 'Copy';
    for (var c = 0; c < cpBtns.length; c++) {
      if (!cpBtns[c].classList.contains('copied')) cpBtns[c].textContent = cpWord;
    }
  }

  function detectInitialLang() {
    try {
      var q = (new URLSearchParams(window.location.search).get('lang') || '').toLowerCase().slice(0, 2);
      if (q && dict[q]) return q;
    } catch (e) {}
    try {
      var saved = (localStorage.getItem('nk_lang') || '').toLowerCase().slice(0, 2);
      if (saved && dict[saved]) return saved;
    } catch (e) {}
    try {
      var nav = ((navigator.language || navigator.userLanguage || '') + '').toLowerCase().slice(0, 2);
      if (nav && dict[nav]) return nav;
    } catch (e) {}
    return 'en';
  }

  function initLangSelect() {
    var sel = document.getElementById('langSelect');
    if (sel) {
      sel.innerHTML = '';
      supported.forEach(function (code) {
        var opt = document.createElement('option');
        opt.value = code;
        opt.textContent = code.toUpperCase() + ' - ' + ((dict[code] && dict[code]._label) || code.toUpperCase());
        sel.appendChild(opt);
      });
      sel.addEventListener('change', function () {
        applyTranslations(sel.value);
      });
    }
    applyTranslations(detectInitialLang());
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initLangSelect);
  } else {
    initLangSelect();
  }

  // Copy buttons
  document.addEventListener('click', function (e) {
    var cpBtn = e.target.closest && e.target.closest('.copy-btn[data-copy]');
    if (!cpBtn) return;
    var txt = cpBtn.getAttribute('data-copy');
    var done = function () {
      cpBtn.classList.add('copied');
      cpBtn.textContent = t('copied') || 'Copied';
      setTimeout(function () {
        cpBtn.classList.remove('copied');
        cpBtn.textContent = t('copy') || 'Copy';
      }, 1400);
    };
    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(txt).then(done).catch(function () {
        fallbackCopy(txt); done();
      });
    } else {
      fallbackCopy(txt); done();
    }
  });

  function fallbackCopy(text) {
    var ta = document.createElement('textarea');
    ta.value = text;
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    try { document.execCommand('copy'); } catch (e) {}
    document.body.removeChild(ta);
  }

  // Shared Lightbox
  var lbEl = null;
  var lbItems = [];
  var lbIdx = 0;

  function ensureLightbox() {
    if (lbEl) return lbEl;
    lbEl = document.createElement('div');
    lbEl.className = 'lightbox';
    lbEl.setAttribute('role', 'dialog');
    lbEl.setAttribute('aria-modal', 'true');
    lbEl.innerHTML =
      '<button class="lb-close" type="button" aria-label="Close">&times;</button>' +
      '<button class="lb-prev" type="button" aria-label="Previous">&#8249;</button>' +
      '<div class="lb-box">' +
        '<div class="lb-stage"><img src="" alt=""></div>' +
        '<div class="lb-caption"><div class="lb-title"></div><div class="lb-meta"></div></div>' +
      '</div>' +
      '<button class="lb-next" type="button" aria-label="Next">&#8250;</button>';
    document.body.appendChild(lbEl);

    lbEl.querySelector('.lb-close').addEventListener('click', closeLightbox);
    lbEl.querySelector('.lb-prev').addEventListener('click', function () { stepLightbox(-1); });
    lbEl.querySelector('.lb-next').addEventListener('click', function () { stepLightbox(1); });
    lbEl.addEventListener('click', function (e) {
      if (e.target === lbEl) closeLightbox();
    });
    document.addEventListener('keydown', function (e) {
      if (!lbEl || !lbEl.classList.contains('open')) return;
      if (e.key === 'Escape') closeLightbox();
      else if (e.key === 'ArrowLeft') stepLightbox(-1);
      else if (e.key === 'ArrowRight') stepLightbox(1);
    });
    return lbEl;
  }

  function renderLightbox() {
    if (!lbItems.length) return;
    var item = lbItems[lbIdx];
    var el = ensureLightbox();
    var stage = el.querySelector('.lb-stage');
    stage.classList.toggle('checker', !!item.checker);
    var img = stage.querySelector('img');
    img.src = item.src;
    img.alt = item.title || '';
    el.querySelector('.lb-title').textContent = item.title || '';
    var metaEl = el.querySelector('.lb-meta');
    metaEl.innerHTML = '';
    if (item.meta) {
      var span = document.createElement('span');
      span.textContent = item.meta;
      metaEl.appendChild(span);
    }
    if (item.link) {
      if (item.meta) metaEl.appendChild(document.createTextNode(' | '));
      var a = document.createElement('a');
      a.href = item.link;
      a.target = '_blank';
      a.rel = 'noopener';
      a.textContent = 'Source page';
      metaEl.appendChild(a);
    }
    var showNav = lbItems.length > 1;
    el.querySelector('.lb-prev').style.display = showNav ? 'flex' : 'none';
    el.querySelector('.lb-next').style.display = showNav ? 'flex' : 'none';
  }

  function openLightbox(items, index) {
    lbItems = items || [];
    lbIdx = Math.max(0, Math.min(index || 0, lbItems.length - 1));
    renderLightbox();
    ensureLightbox().classList.add('open');
  }

  function closeLightbox() {
    if (lbEl) lbEl.classList.remove('open');
  }

  function stepLightbox(delta) {
    if (lbItems.length < 2) return;
    lbIdx = (lbIdx + delta + lbItems.length) % lbItems.length;
    renderLightbox();
  }

  window.NK = { setLang: applyTranslations, openLightbox: openLightbox, t: t };

  document.addEventListener('click', function (e) {
    var img = e.target.closest && e.target.closest('[data-lb]');
    if (!img) return;
    var group = img.getAttribute('data-lb-group') || 'default';
    var nodes = document.querySelectorAll('[data-lb][data-lb-group="' + group + '"]');
    var items = [];
    var idx = 0;
    for (var i = 0; i < nodes.length; i++) {
      var n = nodes[i];
      if (n === img) idx = i;
      items.push({
        src: n.getAttribute('data-lb-src') || n.getAttribute('src'),
        title: n.getAttribute('data-lb-title') || n.getAttribute('alt') || '',
        meta: n.getAttribute('data-lb-meta') || '',
        link: n.getAttribute('data-lb-link') || '',
        checker: n.getAttribute('data-lb-checker') === '1'
      });
    }
    openLightbox(items, idx);
  });
})();
