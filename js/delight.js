(function () {
  'use strict';

  var doc = document;
  var mascotSrc = window.__REIMU_MASCOT_SRC__ || (doc.querySelector('.reimu-bg') || {}).src || 'images/reimu.png';
  var taichiSrc = window.__REIMU_TAICHI_SRC__ || mascotSrc.replace(/reimu\.png$/, 'taichi.png');
  var root = window.__REIMU_ROOT__ || '/';
  var STORE_KEY = 'reimu_mascot_dismissed';
  var READ_KEY = 'reimu_read_posts';
  var SEASON_KEY = 'reimu_season_v2';
  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var achievementData = window.__REIMU_ACHIEVEMENTS__ || { total: 0, paths: {}, tags: [] };

  var mascot = null;
  var bubble = null;
  var speechTimer = null;

  var lines = [
    '按 / 搜索…',
    '今天也要打 PWN 哦',
    'Zzz…',
    '别翻源码了，flag 不在那',
    '要一起打 CTF 吗？',
    '这个 bug 我好像见过',
    '记得休息一下'
  ];

  var peekLines = [
    '别戳啦～',
    '这里是神社',
    '要看看 writeup 吗？',
    '今天也要加油'
  ];

  function ready(fn) {
    if (doc.readyState === 'loading') {
      doc.addEventListener('DOMContentLoaded', fn);
    } else {
      fn();
    }
  }

  function normPath(path) {
    path = (path || '').split('?')[0].split('#')[0].replace(/index\.html$/, '');
    if (path.length > 1) path = path.replace(/\/+$/, '');
    return path;
  }

  function currentPath() {
    return normPath(location.pathname);
  }

  function is404Page() {
    var h1 = doc.querySelector('#header-title h1');
    return (h1 && /4\s*0\s*4/.test(h1.textContent || '')) ||
      /404\.html$/.test(location.pathname) ||
      /404/.test(doc.title || '');
  }

  function isPostPage() {
    return !!doc.querySelector('article.article[id^="post-"]');
  }

  function say(text) {
    if (!mascot || !bubble) return;
    bubble.textContent = text;
    mascot.classList.add('is-talking');
    clearTimeout(speechTimer);
    speechTimer = setTimeout(function () {
      mascot.classList.remove('is-talking');
    }, 2600);
  }

  function squish() {
    if (!mascot) return;
    var body = mascot.querySelector('.reimu-mascot-body');
    if (!body) return;
    body.classList.remove('is-squishing');
    void body.offsetWidth;
    body.classList.add('is-squishing');
    setTimeout(function () {
      body.classList.remove('is-squishing');
    }, 520);
  }

  function wave() {
    if (!mascot || reduce) return;
    mascot.classList.remove('is-waving');
    void mascot.offsetWidth;
    mascot.classList.add('is-waving');
    setTimeout(function () {
      mascot.classList.remove('is-waving');
    }, 1000);
  }

  function setDismissed(dismissed) {
    if (!mascot) return;
    var restore = doc.querySelector('.reimu-mascot-restore');
    mascot.classList.toggle('is-dismissed', dismissed);
    if (restore) restore.classList.toggle('is-visible', dismissed);
    doc.body.classList.toggle('has-reimu-mascot', !dismissed);
    try {
      localStorage.setItem(STORE_KEY, dismissed ? '1' : '0');
    } catch (e) {}
  }

  function buildMascot() {
    mascot = doc.createElement('div');
    mascot.className = 'reimu-mascot';
    mascot.innerHTML =
      '<span class="reimu-mascot-zzz" aria-hidden="true">Zzz</span>' +
      '<div class="reimu-mascot-bubble" role="status" aria-live="polite"></div>' +
      '<button type="button" class="reimu-mascot-body" aria-label="灵梦助手，点一下说话">' +
        '<img src="' + mascotSrc + '" alt="" loading="lazy" decoding="async">' +
      '</button>' +
      '<button type="button" class="reimu-mascot-close" aria-label="关闭灵梦助手">×</button>';
    doc.body.appendChild(mascot);
    bubble = mascot.querySelector('.reimu-mascot-bubble');

    var restore = doc.createElement('button');
    restore.type = 'button';
    restore.className = 'reimu-mascot-restore';
    restore.setAttribute('aria-label', '唤回灵梦助手');
    restore.textContent = '灵';
    doc.body.appendChild(restore);

    mascot.querySelector('.reimu-mascot-body').addEventListener('click', function () {
      squish();
      say(lines[Math.floor(Math.random() * lines.length)]);
    });

    mascot.querySelector('.reimu-mascot-close').addEventListener('click', function (event) {
      event.stopPropagation();
      setDismissed(true);
    });

    restore.addEventListener('click', function () {
      setDismissed(false);
      say('我回来啦');
      squish();
    });

    var dismissed = false;
    try {
      dismissed = localStorage.getItem(STORE_KEY) === '1';
    } catch (e) {}
    setDismissed(dismissed);
  }

  function build404() {
    var header = doc.querySelector('#header');
    if (!header) return;
    var link = doc.createElement('a');
    link.className = 'reimu-404';
    link.href = root;
    link.setAttribute('aria-label', '页面不存在，回到博客首页');
    link.innerHTML =
      '<span class="reimu-404-bubble">这个页面被灵梦藏起来了<br>点我回神社</span>' +
      '<img src="' + mascotSrc + '" alt="" loading="lazy" decoding="async">';
    header.appendChild(link);
  }

  /* ---------------------------------------------------------------- read marks */
  function getRead() {
    try {
      var list = JSON.parse(localStorage.getItem(READ_KEY) || '[]');
      return Array.isArray(list) ? list : [];
    } catch (e) {
      return [];
    }
  }

  function isRead(path) {
    var target = normPath(path);
    return getRead().some(function (item) {
      return normPath(item) === target;
    });
  }

  function markCards() {
    doc.querySelectorAll('.post-wrapper').forEach(function (wrap) {
      var link = wrap.querySelector('.post-link');
      if (!link) return;
      var path = new URL(link.href, location.href).pathname;
      if (isRead(path)) {
        wrap.setAttribute('data-reimu-read', '1');
      } else {
        wrap.removeAttribute('data-reimu-read');
      }
    });
  }

  function addReadStamp() {
    if (!isPostPage() || doc.querySelector('.reimu-read-stamp-wrap')) return;
    var entry = doc.querySelector('.article-entry');
    if (!entry) return;
    var wrap = doc.createElement('div');
    wrap.className = 'reimu-read-stamp-wrap';
    wrap.innerHTML = '<span class="reimu-read-stamp">灵梦已读</span>';
    entry.insertAdjacentElement('afterend', wrap);
  }

  function markCurrentRead() {
    if (!isPostPage()) return;
    var beforeIds = unlockedIds();
    var path = currentPath();
    var list = getRead().filter(function (item) {
      return normPath(item) !== path;
    });
    list.push(path);
    if (list.length > 300) list = list.slice(-300);
    try {
      localStorage.setItem(READ_KEY, JSON.stringify(list));
    } catch (e) {}
    addReadStamp();
    checkNewAchievements(beforeIds);
  }


  /* ---------------------------------------------------------------- omamori achievements */
  var LEVELS = [
    { pct: 10, name: '初学' },
    { pct: 30, name: '入门' },
    { pct: 50, name: '深入' },
    { pct: 80, name: '不懈' },
    { pct: 100, name: '出师' }
  ];

  function decodeSafe(text) {
    try { return decodeURIComponent(text); } catch (e) { return text; }
  }

  function relFromAbs(absPath) {
    var p = normPath(absPath);
    var base = normPath(new URL(root, location.href).pathname);
    if (base && p.indexOf(base) === 0) p = p.slice(base.length);
    p = p.replace(/^\/+/, '');
    return decodeSafe(p);
  }

  var categoryData = null;

  function getCategoryData() {
    if (categoryData) return categoryData;
    categoryData = (achievementData.categories || []).map(function (cat) {
      var set = {};
      (cat.paths || []).forEach(function (item) {
        set[normPath(decodeSafe(item))] = true;
      });
      return { key: cat.key, title: cat.title, total: cat.total || 0, set: set };
    });
    return categoryData;
  }

  function readRelSet() {
    var set = {};
    getRead().forEach(function (item) {
      set[relFromAbs(item)] = true;
    });
    return set;
  }

  function categoryProgress() {
    var readSet = readRelSet();
    return getCategoryData().map(function (cat) {
      var read = 0;
      Object.keys(cat.set).forEach(function (item) {
        if (readSet[item]) read += 1;
      });
      var rawPct = cat.total > 0 ? Math.min(100, read / cat.total * 100) : 0;
      var pct = Math.round(rawPct);
      var levels = LEVELS.map(function (level) {
        return { pct: level.pct, name: level.name, on: cat.total > 0 && rawPct >= level.pct };
      });
      return { key: cat.key, title: cat.title, total: cat.total, read: read, pct: pct, levels: levels };
    });
  }

  function getBadges() {
    var badges = [];
    categoryProgress().forEach(function (cat) {
      cat.levels.forEach(function (level) {
        badges.push({
          id: cat.key + '-' + level.pct,
          name: cat.title + ' · ' + level.name,
          on: level.on
        });
      });
    });
    return badges;
  }

  function unlockedIds() {
    return getBadges().filter(function (badge) { return badge.on; }).map(function (badge) { return badge.id; });
  }

  function esc(text) {
    return String(text).replace(/[&<>"']/g, function (ch) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[ch];
    });
  }

  function aboutPath() {
    return normPath(new URL('about/', new URL(root, location.href)).pathname);
  }

  function renderOmamoriPanel() {
    if (currentPath() !== aboutPath()) return;
    var entry = doc.querySelector('.article-entry');
    if (!entry) return;

    var panel = doc.querySelector('#omamori');
    if (!panel) {
      panel = doc.createElement('section');
      panel.id = 'omamori';
      panel.className = 'reimu-omamori';
      entry.insertAdjacentElement('afterend', panel);
    }

    var cats = categoryProgress();
    var totalLevels = cats.length * LEVELS.length;
    var unlocked = 0;
    cats.forEach(function (cat) {
      cat.levels.forEach(function (level) { if (level.on) unlocked += 1; });
    });

    panel.innerHTML =
      '<h2 class="reimu-omamori-title">灵梦的御守</h2>' +
      '<p class="reimu-omamori-sub">已读 ' + getRead().length + ' / ' + (achievementData.total || 0) + ' 篇 · 解锁 ' + unlocked + ' / ' + totalLevels + ' 级</p>' +
      '<div class="reimu-omamori-cats">' +
        cats.map(function (cat) {
          return '<div class="reimu-omamori-cat' + (cat.total ? '' : ' is-empty') + '">' +
            '<div class="reimu-omamori-cat-head">' +
              '<span class="reimu-omamori-cat-name">' + esc(cat.title) + '</span>' +
              '<span class="reimu-omamori-cat-pct">' + cat.pct + '%</span>' +
            '</div>' +
            '<div class="reimu-omamori-bar"><span style="width:' + cat.pct + '%"></span></div>' +
            '<div class="reimu-omamori-levels">' +
              cat.levels.map(function (level) {
                return '<span class="reimu-omamori-level' + (level.on ? ' is-on' : '') + '" title="' + level.pct + '%">' + level.name + '</span>';
              }).join('') +
            '</div>' +
            '<div class="reimu-omamori-cat-count">' + cat.read + ' / ' + cat.total + ' 篇' + (cat.total ? '' : ' · 暂无文章') + '</div>' +
          '</div>';
        }).join('') +
      '</div>';
  }

  function renderOmamoriMini() {
    var sidebar = doc.querySelector('#sidebar');
    if (!sidebar) return;

    var mini = doc.querySelector('.reimu-omamori-mini');
    if (!mini) {
      mini = doc.createElement('a');
      mini.className = 'reimu-omamori-mini';
      var state = sidebar.querySelector('.sidebar-state');
      if (state) {
        state.insertAdjacentElement('afterend', mini);
      } else {
        sidebar.appendChild(mini);
      }
    }

    var cats = categoryProgress();
    var totalLevels = cats.length * LEVELS.length;
    var unlocked = 0;
    cats.forEach(function (cat) {
      cat.levels.forEach(function (level) { if (level.on) unlocked += 1; });
    });

    mini.href = new URL('about/#omamori', new URL(root, location.href)).href;
    mini.setAttribute('aria-label', '查看灵梦的御守，已解锁 ' + unlocked + ' / ' + totalLevels + ' 级');
    mini.innerHTML = '<span class="reimu-omamori-mini-icon">御</span><span>御守 ' + unlocked + ' / ' + totalLevels + '</span>';
  }

  function renderAchievements() {
    renderOmamoriPanel();
    renderOmamoriMini();
  }

  function checkNewAchievements(beforeIds) {
    var after = getBadges();
    var newly = after.filter(function (badge) {
      return badge.on && beforeIds.indexOf(badge.id) === -1;
    });
    if (newly.length) {
      say('解锁御守：' + newly.map(function (badge) { return badge.name; }).join('、'));
    }
    renderAchievements();
  }

  function initAchievements() {
    renderAchievements();
  }

  /* ---------------------------------------------------------------- anchor copy + toast */
  var toastEl = null;
  var toastTimer = null;

  function toast(text) {
    if (!toastEl) {
      toastEl = doc.createElement('div');
      toastEl.className = 'reimu-toast';
      toastEl.setAttribute('role', 'status');
      toastEl.setAttribute('aria-live', 'polite');
      doc.body.appendChild(toastEl);
    }
    toastEl.textContent = text;
    toastEl.classList.add('is-visible');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () {
      toastEl.classList.remove('is-visible');
    }, 1800);
  }

  function execCopy(text) {
    return new Promise(function (resolve, reject) {
      var area = doc.createElement('textarea');
      area.value = text;
      area.setAttribute('readonly', '');
      area.style.position = 'fixed';
      area.style.top = '-1000px';
      doc.body.appendChild(area);
      area.select();
      try {
        var ok = doc.execCommand('copy');
        doc.body.removeChild(area);
        ok ? resolve() : reject(new Error('copy failed'));
      } catch (e) {
        doc.body.removeChild(area);
        reject(e);
      }
    });
  }

  function copyText(text) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      return navigator.clipboard.writeText(text).catch(function () {
        return execCopy(text);
      });
    }
    return execCopy(text);
  }

  function initAnchors() {
    doc.querySelectorAll('.article-entry .headerlink').forEach(function (link) {
      link.title = '复制小节链接';
    });

    doc.addEventListener('click', function (event) {
      var link = event.target.closest ? event.target.closest('.article-entry .headerlink') : null;
      if (!link) return;
      copyText(link.href).then(function () {
        toast('小节链接已复制');
      }).catch(function () {
        toast('复制失败，请手动复制');
      });
    });
  }

  /* ---------------------------------------------------------------- typing fallback */
  function initTypingFallback() {
    setTimeout(function () {
      var subtitle = doc.querySelector('#subtitle');
      if (!subtitle) return;
      if ((subtitle.textContent || '').trim() || window.Typed) return;
      var strings = (window.subtitleTypingConfig && window.subtitleTypingConfig.strings) || ['Pwn & Security'];
      var target = subtitle.querySelector('span') || subtitle;
      target.textContent = strings[0];
    }, 3000);
  }

  function initRead() {
    markCards();
    if (isPostPage() && isRead(currentPath())) addReadStamp();
  }

  /* ---------------------------------------------------------------- reading progress */
  function initProgress() {
    if (!doc.querySelector('.article-entry')) return;

    var bar = doc.createElement('div');
    bar.className = 'reading-progress is-active';
    bar.setAttribute('role', 'progressbar');
    bar.setAttribute('aria-label', '阅读进度');
    bar.setAttribute('aria-valuemin', '0');
    bar.setAttribute('aria-valuemax', '100');
    bar.setAttribute('aria-valuenow', '0');

    var fill = doc.createElement('div');
    fill.className = 'reading-progress-fill';

    var marker = doc.createElement('img');
    marker.className = 'reading-progress-marker';
    marker.src = taichiSrc;
    marker.alt = '';
    marker.setAttribute('aria-hidden', 'true');

    fill.appendChild(marker);
    bar.appendChild(fill);
    doc.body.appendChild(bar);

    var done = false;
    var ticking = false;

    function update() {
      ticking = false;
      var scrollTop = window.pageYOffset || doc.documentElement.scrollTop || doc.body.scrollTop || 0;
      var max = doc.documentElement.scrollHeight - window.innerHeight;
      var percent = max <= 8 ? 100 : Math.min(100, Math.max(0, scrollTop / max * 100));

      fill.style.width = percent + '%';
      bar.setAttribute('aria-valuenow', String(Math.round(percent)));

      if (percent >= 99.5 && !done) {
        done = true;
        bar.classList.add('is-complete');
        say('读完啦，厉害！');
        markCurrentRead();
      } else if (percent < 99) {
        done = false;
        bar.classList.remove('is-complete');
      }
    }

    function onScroll() {
      if (!ticking) {
        ticking = true;
        window.requestAnimationFrame(update);
      }
    }

    window.addEventListener('scroll', onScroll, { passive: true });
    window.addEventListener('resize', onScroll);
    update();
  }

  /* ---------------------------------------------------------------- pops */
  function pop(el) {
    if (!el) return;
    el.classList.remove('q-spin');
    void el.offsetWidth;
    el.classList.add('q-spin');
    setTimeout(function () {
      el.classList.remove('q-spin');
    }, 640);
  }

  function initPops() {
    var dark = doc.querySelector('#sub-nav .dark-mode-btn');
    if (dark) {
      dark.addEventListener('click', function () {
        pop(dark);
      });
    }

    var top = doc.querySelector('.sidebar-top');
    if (top) {
      top.addEventListener('click', function () {
        pop(top);
        wave();
        say('回到上面啦');
      });
    }
  }

  /* ---------------------------------------------------------------- nav active */
  function initNav() {
    var here = currentPath();
    var rootPath = normPath(new URL(root, location.href).pathname);

    doc.querySelectorAll('#main-nav .main-nav-link-wrap').forEach(function (link) {
      var target = normPath(new URL(link.getAttribute('href'), location.href).pathname);
      var active = target === here ||
        (target !== rootPath && here.indexOf(target + '/') === 0);
      link.classList.toggle('reimu-nav-active', active);
    });
  }

  /* ---------------------------------------------------------------- theme mood */
  function syncMascotTheme(isDark) {
    if (!mascot) return;
    mascot.classList.toggle('is-sleeping', !!isDark);
  }

  function initTheme() {
    syncMascotTheme(doc.documentElement.getAttribute('data-theme') === 'dark');

    doc.body.addEventListener('reimu:theme-set', function (event) {
      var dark = !!(event.detail && event.detail.isDark);
      syncMascotTheme(dark);
      if (dark) {
        say('晚安…');
      } else {
        wave();
        say('早安');
      }
      spinFavicon();
    });
  }

  /* ---------------------------------------------------------------- click the title / avatar */
  function initPeek() {
    if (is404Page()) return;

    var title = doc.querySelector('#header-title h1');
    if (title) {
      title.style.cursor = 'pointer';
      title.addEventListener('click', function () {
        squish();
        say(peekLines[Math.floor(Math.random() * peekLines.length)]);
      });
    }

    doc.querySelectorAll('.sidebar-author').forEach(function (author) {
      author.style.cursor = 'pointer';
      author.addEventListener('click', function () {
        squish();
        say('这里是神社～');
      });
    });
  }

  /* ---------------------------------------------------------------- tab title */
  function initTitle() {
    var original = doc.title;
    doc.addEventListener('visibilitychange', function () {
      doc.title = doc.hidden ? '灵梦在等你…' : original;
    });
  }

  /* ---------------------------------------------------------------- favicon spin */
  var favOriginal = null;
  var favImage = null;
  var favFrame = 0;

  function spinFavicon() {
    if (reduce) return;
    var link = doc.querySelector('link[rel~="icon"]');
    if (!link) return;

    if (favOriginal === null) favOriginal = link.getAttribute('href');

    if (!favImage) {
      favImage = new Image();
      favImage.onload = spinFavicon;
      favImage.src = taichiSrc;
      return;
    }
    if (!favImage.complete || !favImage.naturalWidth) return;

    var canvas = doc.createElement('canvas');
    canvas.width = 32;
    canvas.height = 32;
    var ctx = canvas.getContext('2d');
    var start = performance.now();

    cancelAnimationFrame(favFrame);

    function frame(now) {
      var progress = Math.min(1, (now - start) / 1100);
      ctx.clearRect(0, 0, 32, 32);
      ctx.save();
      ctx.translate(16, 16);
      ctx.rotate(progress * Math.PI * 2);
      ctx.drawImage(favImage, -15, -15, 30, 30);
      ctx.restore();
      link.href = canvas.toDataURL('image/png');

      if (progress < 1) {
        favFrame = requestAnimationFrame(frame);
      } else if (favOriginal) {
        link.setAttribute('href', favOriginal);
      }
    }

    favFrame = requestAnimationFrame(frame);
  }

  /* ---------------------------------------------------------------- seasonal particles */
  var seasonState = 'off';
  var seasonButton = null;
  var seasonCanvas = null;
  var seasonCtx = null;
  var seasonParticles = [];
  var seasonFrame = 0;

  function seasonLabel() {
    if (seasonState === 'snow') return '雪';
    if (seasonState === 'sakura') return '樱花';
    return '关';
  }

  function updateSeasonButton() {
    if (!seasonButton) return;
    seasonButton.textContent = seasonState === 'snow' ? '❄' : '❀';
    seasonButton.classList.toggle('is-off', seasonState === 'off');
    seasonButton.setAttribute('aria-label', '季节特效：' + seasonLabel() + '，点击切换');
    seasonButton.title = '季节特效：' + seasonLabel();
  }

  function makeParticle(initial) {
    var snow = seasonState === 'snow';
    return {
      x: Math.random() * window.innerWidth,
      y: initial ? Math.random() * window.innerHeight : -12,
      r: snow ? 1.4 + Math.random() * 1.8 : 3 + Math.random() * 3,
      vy: snow ? 0.35 + Math.random() * 0.75 : 0.45 + Math.random() * 0.9,
      sway: 0.35 + Math.random() * 0.8,
      phase: Math.random() * Math.PI * 2,
      rot: Math.random() * Math.PI * 2,
      vr: (Math.random() - 0.5) * 0.025,
      alpha: 0.32 + Math.random() * 0.42
    };
  }

  function resizeSeason() {
    if (!seasonCanvas || !seasonCtx) return;
    var dpr = Math.min(window.devicePixelRatio || 1, 2);
    seasonCanvas.width = window.innerWidth * dpr;
    seasonCanvas.height = window.innerHeight * dpr;
    seasonCtx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  function drawSeason() {
    if (!seasonCtx) return;
    if (doc.hidden) {
      seasonFrame = requestAnimationFrame(drawSeason);
      return;
    }
    seasonCtx.clearRect(0, 0, window.innerWidth, window.innerHeight);

    seasonParticles.forEach(function (p) {
      p.y += p.vy;
      p.phase += 0.018;
      p.x += Math.sin(p.phase) * p.sway;
      p.rot += p.vr;

      if (p.y > window.innerHeight + 12) {
        p.y = -12;
        p.x = Math.random() * window.innerWidth;
      }
      if (p.x < -12) p.x = window.innerWidth + 12;
      if (p.x > window.innerWidth + 12) p.x = -12;

      seasonCtx.save();
      seasonCtx.globalAlpha = p.alpha;
      if (seasonState === 'snow') {
        seasonCtx.beginPath();
        seasonCtx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
        seasonCtx.fillStyle = '#ffffff';
        seasonCtx.fill();
      } else {
        seasonCtx.translate(p.x, p.y);
        seasonCtx.rotate(p.rot);
        seasonCtx.beginPath();
        seasonCtx.ellipse(0, 0, p.r, p.r * 0.55, 0, 0, Math.PI * 2);
        seasonCtx.fillStyle = '#ff9aa2';
        seasonCtx.fill();
      }
      seasonCtx.restore();
    });

    seasonFrame = requestAnimationFrame(drawSeason);
  }

  function startSeason() {
    if (reduce || seasonCanvas) return;
    seasonCanvas = doc.createElement('canvas');
    seasonCanvas.className = 'reimu-season-canvas';
    seasonCanvas.setAttribute('aria-hidden', 'true');
    doc.body.appendChild(seasonCanvas);
    seasonCtx = seasonCanvas.getContext('2d');
    resizeSeason();

    seasonParticles = [];
    var count = window.innerWidth < 768 ? 10 : 18;
    for (var i = 0; i < count; i += 1) {
      seasonParticles.push(makeParticle(true));
    }

    window.addEventListener('resize', resizeSeason, { passive: true });
    drawSeason();
  }

  function stopSeason() {
    if (seasonFrame) cancelAnimationFrame(seasonFrame);
    seasonFrame = 0;
    window.removeEventListener('resize', resizeSeason);
    if (seasonCanvas && seasonCanvas.parentNode) seasonCanvas.parentNode.removeChild(seasonCanvas);
    seasonCanvas = null;
    seasonCtx = null;
    seasonParticles = [];
  }

  function initSeason() {
    try {
      seasonState = localStorage.getItem(SEASON_KEY) || 'snow';
    } catch (e) {}
    if (['off', 'sakura', 'snow'].indexOf(seasonState) === -1) seasonState = 'snow';

    var subNav = doc.querySelector('#sub-nav');
    if (!subNav) return;

    seasonButton = doc.createElement('button');
    seasonButton.type = 'button';
    seasonButton.className = 'nav-icon reimu-season-btn';
    subNav.appendChild(seasonButton);
    updateSeasonButton();

    seasonButton.addEventListener('click', function () {
      seasonState = seasonState === 'off' ? 'sakura' : seasonState === 'sakura' ? 'snow' : 'off';
      try {
        localStorage.setItem(SEASON_KEY, seasonState);
      } catch (e) {}
      updateSeasonButton();
      if (seasonState === 'off') {
        stopSeason();
      } else {
        stopSeason();
        startSeason();
      }
    });

    if (seasonState !== 'off') startSeason();
  }

  ready(function () {
    setTimeout(function () {
      if (is404Page()) {
        build404();
      } else {
        buildMascot();
      }
      initProgress();
      initPops();
      initNav();
      initRead();
      initAchievements();
      initAnchors();
      initTypingFallback();
      initTheme();
      initPeek();
      initTitle();
      initFavicon();
      initSeason();
    }, 0);
  });

  function initFavicon() {
    setTimeout(spinFavicon, 800);
  }
})();
