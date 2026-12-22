/* Multi-touch arcade controller & responsive canvas fitter for iOS 9.3.5 */
(function () {
  'use strict';

  var KEY_MAP = {
    ArrowLeft:  { key: 'ArrowLeft',  code: 'ArrowLeft',  keyCode: 37 },
    ArrowUp:    { key: 'ArrowUp',    code: 'ArrowUp',    keyCode: 38 },
    ArrowRight: { key: 'ArrowRight', code: 'ArrowRight', keyCode: 39 },
    ArrowDown:  { key: 'ArrowDown',  code: 'ArrowDown',  keyCode: 40 },
    Space:      { key: ' ',          code: 'Space',      keyCode: 32 },
    Enter:      { key: 'Enter',      code: 'Enter',      keyCode: 13 },
    Shift:      { key: 'Shift',      code: 'ShiftLeft',  keyCode: 16 },
    KeyD:       { key: 'd',          code: 'KeyD',       keyCode: 68 },
    KeyH:       { key: 'h',          code: 'KeyH',       keyCode: 72 },
    KeyZ:       { key: 'z',          code: 'KeyZ',       keyCode: 90 },
    Digit1:     { key: '1',          code: 'Digit1',     keyCode: 49 },
    Digit2:     { key: '2',          code: 'Digit2',     keyCode: 50 },
    Digit3:     { key: '3',          code: 'Digit3',     keyCode: 51 }
  };

  function dispatchKey(type, name, repeat) {
    var info = KEY_MAP[name];
    if (!info) { return; }
    var ev;
    try {
      ev = document.createEvent('Event');
      ev.initEvent(type, true, true);
      ev.key = info.key;
      ev.code = info.code;
      ev.keyCode = info.keyCode;
      ev.which = info.keyCode;
      ev.repeat = !!repeat;
    } catch (e) {
      return;
    }
    /* Dispatch on document so both document and window listeners receive it once */
    document.dispatchEvent(ev);
  }

  function dispatchMouse(canvas, type, clientX, clientY) {
    if (!canvas) { return; }
    try {
      var ev = document.createEvent('MouseEvents');
      ev.initMouseEvent(type, true, true, window, 1, 0, 0, clientX, clientY, false, false, false, false, 0, null);
      canvas.dispatchEvent(ev);
    } catch (e) {}
  }

  function pulseKey(name, holdMs) {
    dispatchKey('keydown', name, false);
    setTimeout(function () {
      dispatchKey('keyup', name, false);
    }, holdMs || 60);
  }

  /* Per-game control specs */
  var CONFIGS = {
    'computer-space': {
      title: 'COMPUTER SPACE', aspectW: 4, aspectH: 3, glow: true,
      layout: 'lr-action',
      right: [
        { label: 'THRUST', key: 'ArrowUp', cls: 'ac-btn-thrust' },
        { label: 'FIRE',   key: 'Space',   cls: 'ac-btn-fire', repeat: 180 }
      ]
    },
    'pong': {
      title: 'PONG', aspectW: 8, aspectH: 5, glow: false,
      layout: 'pong'
    },
    'breakout': {
      title: 'BREAKOUT', aspectW: 876, aspectH: 600, glow: false,
      layout: 'lr-action', wide: true,
      right: [
        { label: 'SERVE', key: 'Space', cls: 'ac-btn-thrust', pulse: true }
      ]
    },
    'space-invaders': {
      title: 'SPACE INVADERS', aspectW: 7, aspectH: 8, glow: false,
      layout: 'lr-action', wide: true,
      right: [
        { label: 'FIRE', key: 'Space', cls: 'ac-btn-fire', repeat: 140 }
      ]
    },
    'galaxian': {
      title: 'GALAXIAN', aspectW: 7, aspectH: 8, glow: false,
      layout: 'lr-action', wide: true,
      right: [
        { label: 'FIRE', key: 'Space', cls: 'ac-btn-fire', repeat: 140 }
      ]
    },
    'asteroids': {
      title: 'ASTEROIDS', aspectW: 4, aspectH: 3, glow: true,
      layout: 'lr-action',
      right: [
        { label: 'HYPER',  key: 'Shift',   cls: 'ac-btn-aux ac-btn-purple', pulse: true },
        { label: 'THRUST', key: 'ArrowUp', cls: 'ac-btn-thrust' },
        { label: 'FIRE',   key: 'Space',   cls: 'ac-btn-fire', repeat: 130 }
      ]
    },
    'lunar-lander': {
      title: 'LUNAR LANDER', aspectW: 4, aspectH: 3, glow: true,
      layout: 'lunar'
    },
    'pac-man': {
      title: 'PAC-MAN', aspectW: 7, aspectH: 9, glow: false,
      layout: 'pacman', swipe: true
    },
    'centipede': {
      title: 'CENTIPEDE', aspectW: 15, aspectH: 16, glow: false,
      layout: 'dpad-action',
      right: [
        { label: 'FIRE', key: 'Space', cls: 'ac-btn-fire', repeat: 110 }
      ]
    },
    'missile-command': {
      title: 'MISSILE COMMAND', aspectW: 256, aspectH: 231, glow: false,
      layout: 'missile', compact: true, directTouch: true
    },
    'defender': {
      title: 'DEFENDER', aspectW: 73, aspectH: 60, glow: false,
      layout: 'dpad-action',
      right: [
        { label: 'BOMB',  key: 'KeyD',  cls: 'ac-btn-aux', pulse: true },
        { label: 'HYPER', key: 'KeyH',  cls: 'ac-btn-aux ac-btn-purple', pulse: true },
        { label: 'FIRE',  key: 'Space', cls: 'ac-btn-fire' }
      ]
    }
  };

  /* Active key ref-counting so two buttons (or a slide) never cancel each other */
  var keyCounts = {};
  var repeatTimers = {};

  function pressKey(name, repeatMs) {
    if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
    var prev = keyCounts[name] || 0;
    keyCounts[name] = prev + 1;
    if (prev === 0) {
      dispatchKey('keydown', name, false);
      if (repeatMs) {
        repeatTimers[name] = setInterval(function () {
          dispatchKey('keyup', name, false);
          dispatchKey('keydown', name, false);
        }, repeatMs);
      }
    }
  }

  function releaseKey(name) {
    var prev = keyCounts[name] || 0;
    if (prev <= 1) {
      keyCounts[name] = 0;
      if (repeatTimers[name]) {
        clearInterval(repeatTimers[name]);
        repeatTimers[name] = null;
      }
      if (prev === 1) {
        dispatchKey('keyup', name, false);
      }
    } else {
      keyCounts[name] = prev - 1;
    }
  }

  function makeBtn(opts) {
    var el = document.createElement('div');
    el.className = 'ac-btn ' + (opts.cls || '');
    el.innerHTML = opts.label;
    el.setAttribute('data-key', opts.key);
    if (opts.repeat) { el.setAttribute('data-repeat', String(opts.repeat)); }
    if (opts.pulse) { el.setAttribute('data-pulse', '1'); }
    return el;
  }

  function makeDpad() {
    var wrap = document.createElement('div');
    wrap.className = 'dpad';
    wrap.appendChild(makeBtn({ label: '&#9650;', key: 'ArrowUp',    cls: 'dp-up' }));
    wrap.appendChild(makeBtn({ label: '&#9660;', key: 'ArrowDown',  cls: 'dp-down' }));
    wrap.appendChild(makeBtn({ label: '&#9664;', key: 'ArrowLeft',  cls: 'dp-left' }));
    wrap.appendChild(makeBtn({ label: '&#9654;', key: 'ArrowRight', cls: 'dp-right' }));
    var mid = document.createElement('div');
    mid.className = 'dpad-center';
    wrap.appendChild(mid);
    return wrap;
  }

  function initArcadeUI() {
    var slug = window.__ARCADE_GAME__;
    var cfg = CONFIGS[slug];
    if (!cfg) { return; }

    var canvas = document.getElementById('gameCanvas') || document.getElementById('game') || document.getElementsByTagName('canvas')[0];
    var stage = document.getElementById('arcade-stage');
    if (canvas && stage && canvas.parentNode !== stage) {
      stage.appendChild(canvas);
    }

    /* Top bar */
    var topbar = document.createElement('div');
    topbar.id = 'arcade-topbar';

    var leftGroup = document.createElement('div');
    leftGroup.className = 'tb-group';
    var backBtn = document.createElement('a');
    backBtn.className = 'tb-btn';
    backBtn.href = '../../index.html';
    backBtn.innerHTML = '&#9664; ARCADE';
    backBtn.addEventListener('click', function () {
      if (window.__arcadeCloseAudio) { window.__arcadeCloseAudio(); }
    }, false);
    leftGroup.appendChild(backBtn);
    topbar.appendChild(leftGroup);

    var titleEl = document.createElement('div');
    titleEl.className = 'tb-title';
    titleEl.textContent = cfg.title;
    topbar.appendChild(titleEl);

    var rightGroup = document.createElement('div');
    rightGroup.className = 'tb-group';

    if (cfg.glow) {
      var glowBtn = document.createElement('div');
      glowBtn.className = 'tb-btn' + (window.__arcadeGlowEnabled ? ' tb-btn-glow-on' : '');
      glowBtn.textContent = window.__arcadeGlowEnabled ? 'GLOW ON' : 'GLOW OFF';
      var toggleGlow = function (e) {
        if (e) { e.preventDefault(); }
        if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
        window.__arcadeGlowEnabled = !window.__arcadeGlowEnabled;
        window.__arcadeStoreSet('arcade_glow', window.__arcadeGlowEnabled ? '1' : '0');
        glowBtn.textContent = window.__arcadeGlowEnabled ? 'GLOW ON' : 'GLOW OFF';
        glowBtn.className = 'tb-btn' + (window.__arcadeGlowEnabled ? ' tb-btn-glow-on' : '');
      };
      glowBtn.addEventListener('touchstart', toggleGlow, false);
      glowBtn.addEventListener('mousedown', toggleGlow, false);
      rightGroup.appendChild(glowBtn);
    }

    var sfxBtn = document.createElement('div');
    sfxBtn.className = 'tb-btn' + (window.__arcadeMuted ? ' tb-btn-muted' : '');
    sfxBtn.textContent = window.__arcadeMuted ? 'SFX OFF' : 'SFX ON';
    var lastSfxToggle = 0;
    var toggleSfx = function (e) {
      if (e) { e.preventDefault(); }
      var now = Date.now();
      if (now - lastSfxToggle < 250) { return; }
      lastSfxToggle = now;
      window.__arcadeSetMuted(!window.__arcadeMuted);
      sfxBtn.textContent = window.__arcadeMuted ? 'SFX OFF' : 'SFX ON';
      sfxBtn.className = 'tb-btn' + (window.__arcadeMuted ? ' tb-btn-muted' : '');
    };
    sfxBtn.addEventListener('touchstart', toggleSfx, false);
    sfxBtn.addEventListener('mousedown', toggleSfx, false);
    rightGroup.appendChild(sfxBtn);

    var startBtn = document.createElement('div');
    startBtn.className = 'tb-btn tb-btn-start';
    startBtn.textContent = 'START';
    var doStart = function (e) {
      if (e) { e.preventDefault(); }
      if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
      pulseKey('Enter', 80);
    };
    startBtn.addEventListener('touchstart', doStart, false);
    startBtn.addEventListener('mousedown', doStart, false);
    rightGroup.appendChild(startBtn);

    topbar.appendChild(rightGroup);
    document.body.appendChild(topbar);

    /* Bottom control dock */
    var dock = document.createElement('div');
    dock.id = 'arcade-dock';
    if (cfg.compact) { dock.className = 'dock-compact'; }

    if (cfg.layout === 'lr-action') {
      var lc = document.createElement('div');
      lc.className = 'dock-cluster';
      var dCls = cfg.wide ? 'ac-btn-dir-wide' : 'ac-btn-dir';
      lc.appendChild(makeBtn({ label: '&#9664;', key: 'ArrowLeft',  cls: dCls }));
      lc.appendChild(makeBtn({ label: '&#9654;', key: 'ArrowRight', cls: dCls }));
      dock.appendChild(lc);

      var rc = document.createElement('div');
      rc.className = 'dock-cluster';
      for (var i = 0; i < cfg.right.length; i++) {
        rc.appendChild(makeBtn(cfg.right[i]));
      }
      dock.appendChild(rc);
    } else if (cfg.layout === 'pong') {
      var pl = document.createElement('div');
      pl.className = 'dock-col';
      pl.appendChild(makeBtn({ label: '&#9650;', key: 'ArrowUp',   cls: 'ac-btn-vert' }));
      pl.appendChild(makeBtn({ label: '&#9660;', key: 'ArrowDown', cls: 'ac-btn-vert' }));
      dock.appendChild(pl);

      var ph = document.createElement('div');
      ph.className = 'dock-hint';
      ph.textContent = 'TAP START TO PLAY';
      dock.appendChild(ph);

      var pr = document.createElement('div');
      pr.className = 'dock-col';
      pr.appendChild(makeBtn({ label: '&#9650;', key: 'ArrowUp',   cls: 'ac-btn-vert' }));
      pr.appendChild(makeBtn({ label: '&#9660;', key: 'ArrowDown', cls: 'ac-btn-vert' }));
      dock.appendChild(pr);
    } else if (cfg.layout === 'lunar') {
      var ll = document.createElement('div');
      ll.className = 'dock-cluster';
      ll.appendChild(makeBtn({ label: '&#9664;', key: 'ArrowLeft',  cls: 'ac-btn-dir' }));
      ll.appendChild(makeBtn({ label: '&#9654;', key: 'ArrowRight', cls: 'ac-btn-dir' }));
      dock.appendChild(ll);

      var lr = document.createElement('div');
      lr.className = 'dock-cluster';
      lr.appendChild(makeBtn({ label: 'MODE<br>&#9660;', key: 'ArrowDown', cls: 'ac-btn-aux', pulse: true }));
      lr.appendChild(makeBtn({ label: 'ABORT', key: 'Space', cls: 'ac-btn-aux ac-btn-purple', pulse: true }));
      lr.appendChild(makeBtn({ label: 'THRUST', key: 'ArrowUp', cls: 'ac-btn-thrust' }));
      dock.appendChild(lr);
    } else if (cfg.layout === 'pacman') {
      dock.className = 'dock-center';
      var pmLeft = document.createElement('div');
      pmLeft.className = 'dock-hint';
      pmLeft.innerHTML = 'SWIPE MAZE<br>OR USE D-PAD';
      pmLeft.style.marginRight = '32px';
      dock.appendChild(pmLeft);
      dock.appendChild(makeDpad());
      var pmRight = document.createElement('div');
      pmRight.className = 'dock-hint';
      pmRight.style.width = '110px';
      pmRight.style.marginLeft = '32px';
      dock.appendChild(pmRight);
    } else if (cfg.layout === 'dpad-action') {
      dock.appendChild(makeDpad());
      var dr = document.createElement('div');
      dr.className = 'dock-cluster';
      for (var j = 0; j < cfg.right.length; j++) {
        dr.appendChild(makeBtn(cfg.right[j]));
      }
      dock.appendChild(dr);
    } else if (cfg.layout === 'missile') {
      dock.appendChild(makeBtn({ label: 'SILO 1 (L)', key: 'Digit1', cls: 'ac-btn-silo', pulse: true }));
      dock.appendChild(makeBtn({ label: 'SILO 2 (M)', key: 'Digit2', cls: 'ac-btn-silo', pulse: true }));
      dock.appendChild(makeBtn({ label: 'SILO 3 (R)', key: 'Digit3', cls: 'ac-btn-silo', pulse: true }));
    }

    document.body.appendChild(dock);

    /* Multi-touch tracking with slide-between-buttons support */
    var touchButtons = {}; /* touchId -> btn element */
    var btnTouchCounts = []; /* parallel arrays for IE/ES5 safety */
    var btnTouchEls = [];

    function setBtnVisual(btn, delta) {
      var idx = btnTouchEls.indexOf(btn);
      if (idx === -1) {
        idx = btnTouchEls.length;
        btnTouchEls.push(btn);
        btnTouchCounts.push(0);
      }
      btnTouchCounts[idx] = Math.max(0, btnTouchCounts[idx] + delta);
      if (btnTouchCounts[idx] > 0) {
        if (btn.className.indexOf('pressed') === -1) { btn.className += ' pressed'; }
      } else {
        btn.className = btn.className.replace(/\bpressed\b/g, '').replace(/\s+/g, ' ').trim();
      }
    }

    function activateBtn(btn) {
      if (!btn) { return; }
      var key = btn.getAttribute('data-key');
      if (!key) { return; }
      var rep = parseInt(btn.getAttribute('data-repeat') || '0', 10) || 0;
      setBtnVisual(btn, 1);
      pressKey(key, rep);
    }

    function deactivateBtn(btn) {
      if (!btn) { return; }
      var key = btn.getAttribute('data-key');
      if (!key) { return; }
      setBtnVisual(btn, -1);
      releaseKey(key);
    }

    function findBtnAt(x, y) {
      var el = document.elementFromPoint(x, y);
      while (el && el !== dock && el !== document.body) {
        if (el.getAttribute && el.getAttribute('data-key')) { return el; }
        el = el.parentNode;
      }
      return null;
    }

    dock.addEventListener('touchstart', function (e) {
      e.preventDefault();
      if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
      var list = e.changedTouches;
      for (var k = 0; k < list.length; k++) {
        var t = list[k];
        var btn = findBtnAt(t.clientX, t.clientY);
        if (btn) {
          touchButtons[t.identifier] = btn;
          activateBtn(btn);
        }
      }
    }, false);

    dock.addEventListener('touchmove', function (e) {
      e.preventDefault();
      var list = e.changedTouches;
      for (var k = 0; k < list.length; k++) {
        var t = list[k];
        var prev = touchButtons[t.identifier] || null;
        var next = findBtnAt(t.clientX, t.clientY);
        if (prev !== next) {
          if (prev) { deactivateBtn(prev); }
          if (next) {
            touchButtons[t.identifier] = next;
            activateBtn(next);
          } else {
            delete touchButtons[t.identifier];
          }
        }
      }
    }, false);

    function endTouches(e) {
      e.preventDefault();
      var list = e.changedTouches;
      for (var k = 0; k < list.length; k++) {
        var t = list[k];
        var prev = touchButtons[t.identifier];
        if (prev) {
          deactivateBtn(prev);
          delete touchButtons[t.identifier];
        }
      }
    }
    dock.addEventListener('touchend', endTouches, false);
    dock.addEventListener('touchcancel', endTouches, false);

    /* Desktop mouse fallback for quick testing in browser */
    var mouseBtn = null;
    dock.addEventListener('mousedown', function (e) {
      e.preventDefault();
      if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
      var btn = findBtnAt(e.clientX, e.clientY);
      if (btn) {
        mouseBtn = btn;
        activateBtn(btn);
      }
    }, false);
    window.addEventListener('mouseup', function () {
      if (mouseBtn) {
        deactivateBtn(mouseBtn);
        mouseBtn = null;
      }
    }, false);

    /* Stage / canvas touch behavior */
    if (stage && canvas) {
      if (cfg.directTouch) {
        /* Missile Command: tap aims & fires nearest silo; drag aims */
        var mcStart = null;
        stage.addEventListener('touchstart', function (e) {
          e.preventDefault();
          if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
          var t = e.changedTouches[0];
          if (!t) { return; }
          mcStart = { x: t.clientX, y: t.clientY };
          dispatchMouse(canvas, 'mousemove', t.clientX, t.clientY);
          dispatchMouse(canvas, 'click', t.clientX, t.clientY);
        }, false);
        stage.addEventListener('touchmove', function (e) {
          e.preventDefault();
          var t = e.changedTouches[0];
          if (!t) { return; }
          dispatchMouse(canvas, 'mousemove', t.clientX, t.clientY);
        }, false);
        stage.addEventListener('touchend', function (e) {
          e.preventDefault();
          var t = e.changedTouches[0];
          if (!t || !mcStart) { return; }
          dispatchMouse(canvas, 'mousemove', t.clientX, t.clientY);
          var dx = t.clientX - mcStart.x;
          var dy = t.clientY - mcStart.y;
          mcStart = null;
          /* Fire on tap (or short move) */
          if (dx * dx + dy * dy < 30 * 30) {
            var rect = canvas.getBoundingClientRect();
            var rx = rect.width > 0 ? (t.clientX - rect.left) / rect.width : 0.5;
            var silo = rx < 0.333 ? 'Digit1' : (rx < 0.666 ? 'Digit2' : 'Digit3');
            pulseKey(silo, 50);
          }
        }, false);
      } else if (cfg.swipe) {
        /* Pac-Man: swipe anywhere on stage to steer; tap to start */
        var swStart = null;
        var swFired = false;
        stage.addEventListener('touchstart', function (e) {
          e.preventDefault();
          if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
          var t = e.changedTouches[0];
          if (!t) { return; }
          swStart = { x: t.clientX, y: t.clientY };
          swFired = false;
        }, false);
        stage.addEventListener('touchmove', function (e) {
          e.preventDefault();
          var t = e.changedTouches[0];
          if (!t || !swStart) { return; }
          var dx = t.clientX - swStart.x;
          var dy = t.clientY - swStart.y;
          if (Math.abs(dx) < 22 && Math.abs(dy) < 22) { return; }
          var dir = Math.abs(dx) > Math.abs(dy)
            ? (dx > 0 ? 'ArrowRight' : 'ArrowLeft')
            : (dy > 0 ? 'ArrowDown' : 'ArrowUp');
          pulseKey(dir, 140);
          swStart = { x: t.clientX, y: t.clientY };
          swFired = true;
        }, false);
        stage.addEventListener('touchend', function (e) {
          e.preventDefault();
          if (!swFired && swStart) {
            pulseKey('Enter', 80);
          }
          swStart = null;
        }, false);
      } else {
        /* All other games: tap canvas to start/restart on attract or game-over */
        stage.addEventListener('touchstart', function (e) {
          e.preventDefault();
          if (window.__arcadeUnlockAudio) { window.__arcadeUnlockAudio(); }
          pulseKey('Enter', 80);
        }, false);
      }
    }

    /* Responsive exact aspect-ratio canvas sizing (no CSS aspect-ratio in iOS 9) */
    function fitCanvas() {
      if (!stage || !canvas) { return; }
      var dockH = dock.offsetHeight || (cfg.compact ? 92 : 160);
      var topH = 44;
      stage.style.top = topH + 'px';
      stage.style.bottom = dockH + 'px';

      var sw = window.innerWidth || document.documentElement.clientWidth || 768;
      var sh = (window.innerHeight || document.documentElement.clientHeight || 1024) - topH - dockH;
      if (sw < 10) { sw = 10; }
      if (sh < 10) { sh = 10; }

      var targetRatio = cfg.aspectW / cfg.aspectH;
      var stageRatio = sw / sh;
      var cw, ch;
      if (stageRatio > targetRatio) {
        ch = sh;
        cw = Math.floor(sh * targetRatio);
      } else {
        cw = sw;
        ch = Math.floor(sw / targetRatio);
      }
      canvas.style.width = cw + 'px';
      canvas.style.height = ch + 'px';
      canvas.style.left = Math.floor((sw - cw) / 2) + 'px';
      canvas.style.top = Math.floor((sh - ch) / 2) + 'px';
    }

    fitCanvas();
    window.addEventListener('resize', fitCanvas, false);
    window.addEventListener('orientationchange', function () {
      setTimeout(fitCanvas, 60);
      setTimeout(fitCanvas, 260);
    }, false);
    setTimeout(fitCanvas, 120);
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initArcadeUI, false);
  } else {
    initArcadeUI();
  }
})();
