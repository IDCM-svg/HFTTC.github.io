(function () {
  'use strict';

  var canvas = document.getElementById('lua-game');
  var errorBox = document.getElementById('lua-game-error');
  if (!canvas) return;

  var ctx = canvas.getContext('2d');
  var W = 960;
  var H = 600;
  var dpr = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = W * dpr;
  canvas.height = H * dpr;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

  var keys = Object.create(null);
  var keyMap = {
    KeyA: 'left',
    ArrowLeft: 'left',
    KeyD: 'right',
    ArrowRight: 'right',
    KeyW: 'jump',
    ArrowUp: 'jump',
    Space: ['jump', 'start'],
    Enter: 'start',
    KeyE: 'switch',
    ShiftLeft: 'switch',
    ShiftRight: 'switch',
    KeyJ: 'attack',
    KeyK: 'attack',
    KeyF: 'attack',
    KeyR: 'restart',
    KeyP: 'pause',
    KeyN: 'next',
    Escape: 'menu',
    Digit1: 'level1', Digit2: 'level2', Digit3: 'level3', Digit4: 'level4',
    Digit5: 'level5', Digit6: 'level6', Digit7: 'level7', Digit8: 'level8',
    Numpad1: 'level1', Numpad2: 'level2', Numpad3: 'level3', Numpad4: 'level4',
    Numpad5: 'level5', Numpad6: 'level6', Numpad7: 'level7', Numpad8: 'level8'
  };

  function setKey(code, down) {
    var names = keyMap[code];
    if (!names) return false;
    if (!Array.isArray(names)) names = [names];
    names.forEach(function (name) { keys[name] = down; });
    return true;
  }

  window.addEventListener('keydown', function (event) {
    if (setKey(event.code, true)) {
      event.preventDefault();
      canvas.focus({ preventScroll: true });
    }
  });

  window.addEventListener('keyup', function (event) {
    if (setKey(event.code, false)) event.preventDefault();
  });

  window.addEventListener('blur', function () {
    keys = Object.create(null);
  });

  canvas.addEventListener('pointerdown', function () {
    canvas.focus({ preventScroll: true });
  });

  document.querySelectorAll('.lua-game-touch [data-key]').forEach(function (button) {
    var name = button.getAttribute('data-key');

    function press(event) {
      event.preventDefault();
      keys[name] = true;
      button.classList.add('is-down');
    }

    function release(event) {
      event.preventDefault();
      keys[name] = false;
      button.classList.remove('is-down');
    }

    button.addEventListener('pointerdown', press);
    button.addEventListener('pointerup', release);
    button.addEventListener('pointercancel', release);
    button.addEventListener('pointerleave', release);
  });

  function tap(name) {
    keys[name] = true;
    setTimeout(function () {
      keys[name] = false;
    }, 90);
  }

  var restartButton = document.getElementById('lua-restart');
  if (restartButton) restartButton.addEventListener('click', function () { tap('restart'); });

  var pauseButton = document.getElementById('lua-pause');
  if (pauseButton) pauseButton.addEventListener('click', function () { tap('pause'); });

  var startButton = document.getElementById('lua-start');
  if (startButton) startButton.addEventListener('click', function () { tap('start'); });

  var menuButton = document.getElementById('lua-menu');
  if (menuButton) menuButton.addEventListener('click', function () { tap('menu'); });

  /* ---------------------------------------------------------------- host drawing API */
  var camX = 0;
  var camY = 0;
  function screenX(x) {
    return x - camX;
  }
  function screenY(y) {
    return y - camY;
  }

  window.game_camera = function (x, y) {
    camX = x || 0;
    camY = y || 0;
  };

  window.game_bg = function (top, bottom) {
    var gradient = ctx.createLinearGradient(0, 0, 0, H);
    gradient.addColorStop(0, top);
    gradient.addColorStop(1, bottom);
    ctx.fillStyle = gradient;
    ctx.fillRect(0, 0, W, H);
  };

  window.game_clear = function (color) {
    ctx.fillStyle = color;
    ctx.fillRect(0, 0, W, H);
  };

  window.game_rect = function (x, y, w, h, color) {
    ctx.fillStyle = color;
    ctx.fillRect(screenX(x), screenY(y), w, h);
  };

  window.game_roundrect = function (x, y, w, h, radius, color) {
    x = screenX(x);
    y = screenY(y);
    var r = Math.min(radius, w / 2, h / 2);
    ctx.beginPath();
    if (ctx.roundRect) {
      ctx.roundRect(x, y, w, h, r);
    } else {
      ctx.moveTo(x + r, y);
      ctx.lineTo(x + w - r, y);
      ctx.quadraticCurveTo(x + w, y, x + w, y + r);
      ctx.lineTo(x + w, y + h - r);
      ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
      ctx.lineTo(x + r, y + h);
      ctx.quadraticCurveTo(x, y + h, x, y + h - r);
      ctx.lineTo(x, y + r);
      ctx.quadraticCurveTo(x, y, x + r, y);
      ctx.closePath();
    }
    ctx.fillStyle = color;
    ctx.fill();
  };

  window.game_circle = function (x, y, radius, color) {
    ctx.beginPath();
    ctx.arc(screenX(x), screenY(y), radius, 0, Math.PI * 2);
    ctx.fillStyle = color;
    ctx.fill();
  };

  window.game_ellipse = function (x, y, rx, ry, color) {
    ctx.beginPath();
    ctx.ellipse(screenX(x), screenY(y), Math.max(0.1, rx), Math.max(0.1, ry), 0, 0, Math.PI * 2);
    ctx.fillStyle = color;
    ctx.fill();
  };

  window.game_line = function (x1, y1, x2, y2, color, width) {
    ctx.beginPath();
    ctx.moveTo(screenX(x1), screenY(y1));
    ctx.lineTo(screenX(x2), screenY(y2));
    ctx.strokeStyle = color;
    ctx.lineWidth = width || 1;
    ctx.stroke();
  };

  window.game_diamond = function (x, y, radius, color) {
    x = screenX(x);
    y = screenY(y);
    ctx.beginPath();
    ctx.moveTo(x, y - radius);
    ctx.lineTo(x + radius, y);
    ctx.lineTo(x, y + radius);
    ctx.lineTo(x - radius, y);
    ctx.closePath();
    ctx.fillStyle = color;
    ctx.fill();
  };

  window.game_triangle = function (x1, y1, x2, y2, x3, y3, color) {
    x1 = screenX(x1);
    x2 = screenX(x2);
    x3 = screenX(x3);
    y1 = screenY(y1);
    y2 = screenY(y2);
    y3 = screenY(y3);
    ctx.beginPath();
    ctx.moveTo(x1, y1);
    ctx.lineTo(x2, y2);
    ctx.lineTo(x3, y3);
    ctx.closePath();
    ctx.fillStyle = color;
    ctx.fill();
  };

  window.game_text = function (text, x, y, size, color, align) {
    ctx.font = '700 ' + size + "px 'Mulish','Noto Sans SC','Microsoft YaHei',sans-serif";
    ctx.textAlign = align || 'left';
    ctx.textBaseline = 'middle';
    ctx.fillStyle = color;
    ctx.fillText(String(text), screenX(x), screenY(y));
  };

  window.game_input = function (name) {
    return !!keys[name];
  };

  /* ---------------------------------------------------------------- Lua boot + loop */
  var lastTime = 0;
  var running = false;

  function showError(message) {
    running = false;
    if (errorBox) {
      errorBox.hidden = false;
      errorBox.textContent = 'Lua error: ' + message;
    }
    if (window.console && console.error) console.error(message);
  }

  function callLuaStep(dt) {
    var L = window.fengari.L;
    window.fengari.lua.lua_getglobal(L, window.fengari.to_luastring('game_step'));
    if (!window.fengari.lua.lua_isfunction(L, -1)) {
      window.fengari.lua.lua_pop(L, 1);
      showError('game_step() is missing');
      return false;
    }
    window.fengari.lua.lua_pushnumber(L, dt);
    var status = window.fengari.lua.lua_pcall(L, 1, 0, 0);
    if (status !== 0) {
      var message = window.fengari.lua.lua_tojsstring(L, -1);
      window.fengari.lua.lua_pop(L, 1);
      showError(message);
      return false;
    }
    return true;
  }

  function frame(timestamp) {
    if (!running) return;
    if (!lastTime) lastTime = timestamp;
    var dt = Math.min(0.033, Math.max(0, (timestamp - lastTime) / 1000));
    lastTime = timestamp;
    if (!callLuaStep(dt)) return;
    requestAnimationFrame(frame);
  }

  document.addEventListener('visibilitychange', function () {
    lastTime = 0;
    keys = Object.create(null);
  });

  if (!window.fengari) {
    showError('Fengari did not load');
    return;
  }

  fetch('game.lua', { cache: 'no-cache' })
    .then(function (response) {
      if (!response.ok) throw new Error('game.lua: HTTP ' + response.status);
      return response.text();
    })
    .then(function (source) {
      window.fengari.load(source)();
      var L = window.fengari.L;
      window.fengari.lua.lua_getglobal(L, window.fengari.to_luastring('game_step'));
      if (!window.fengari.lua.lua_isfunction(L, -1)) {
        window.fengari.lua.lua_pop(L, 1);
        throw new Error('game_step() is missing');
      }
      window.fengari.lua.lua_pop(L, 1);
      running = true;
      requestAnimationFrame(frame);
    })
    .catch(function (error) {
      showError(error.message || String(error));
    });
})();
