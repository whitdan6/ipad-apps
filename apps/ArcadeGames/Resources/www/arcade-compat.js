/* iOS 9.3.5 WebKit ES5 compatibility & performance shim for Arcade Games */
(function () {
  'use strict';

  /* --- 1. ES5/ES6/ES7 Polyfills --- */
  if (!Object.values) {
    Object.values = function (obj) {
      var res = [];
      if (obj == null) { throw new TypeError('Cannot convert undefined or null to object'); }
      var keys = Object.keys(obj);
      for (var i = 0; i < keys.length; i++) {
        res.push(obj[keys[i]]);
      }
      return res;
    };
  }
  if (!Object.entries) {
    Object.entries = function (obj) {
      var res = [];
      if (obj == null) { throw new TypeError('Cannot convert undefined or null to object'); }
      var keys = Object.keys(obj);
      for (var i = 0; i < keys.length; i++) {
        res.push([keys[i], obj[keys[i]]]);
      }
      return res;
    };
  }
  if (!Object.assign) {
    Object.assign = function (target) {
      if (target == null) { throw new TypeError('Cannot convert undefined or null to object'); }
      var to = Object(target);
      for (var i = 1; i < arguments.length; i++) {
        var next = arguments[i];
        if (next != null) {
          for (var key in next) {
            if (Object.prototype.hasOwnProperty.call(next, key)) {
              to[key] = next[key];
            }
          }
        }
      }
      return to;
    };
  }
  if (!Array.prototype.includes) {
    Array.prototype.includes = function (search, fromIndex) {
      var len = this.length >>> 0;
      if (len === 0) { return false; }
      var n = fromIndex | 0;
      var k = Math.max(n >= 0 ? n : len - Math.abs(n), 0);
      while (k < len) {
        if (this[k] === search || (this[k] !== this[k] && search !== search)) { return true; }
        k++;
      }
      return false;
    };
  }
  if (!Array.prototype.find) {
    Array.prototype.find = function (predicate, thisArg) {
      for (var i = 0; i < this.length; i++) {
        if (predicate.call(thisArg, this[i], i, this)) { return this[i]; }
      }
      return undefined;
    };
  }
  if (!Array.prototype.findIndex) {
    Array.prototype.findIndex = function (predicate, thisArg) {
      for (var i = 0; i < this.length; i++) {
        if (predicate.call(thisArg, this[i], i, this)) { return i; }
      }
      return -1;
    };
  }
  if (!Array.prototype.fill) {
    Array.prototype.fill = function (value, start, end) {
      var len = this.length >>> 0;
      var s = start >> 0;
      var k = s < 0 ? Math.max(len + s, 0) : Math.min(s, len);
      var e = end === undefined ? len : end >> 0;
      var fin = e < 0 ? Math.max(len + e, 0) : Math.min(e, len);
      while (k < fin) { this[k++] = value; }
      return this;
    };
  }
  if (!Array.from) {
    Array.from = function (items, mapFn, thisArg) {
      var res = [];
      if (items == null) { return res; }
      if (typeof items.forEach === 'function' && typeof items.length !== 'number') {
        var idx = 0;
        items.forEach(function (v) {
          res.push(mapFn ? mapFn.call(thisArg, v, idx++) : v);
        });
        return res;
      }
      for (var i = 0; i < items.length; i++) {
        res.push(mapFn ? mapFn.call(thisArg, items[i], i) : items[i]);
      }
      return res;
    };
  }
  if (!String.prototype.includes) {
    String.prototype.includes = function (s, pos) {
      return this.indexOf(s, pos || 0) !== -1;
    };
  }
  if (!String.prototype.startsWith) {
    String.prototype.startsWith = function (s, pos) {
      pos = pos || 0;
      return this.substr(pos, s.length) === s;
    };
  }
  if (!String.prototype.endsWith) {
    String.prototype.endsWith = function (s, len) {
      if (len === undefined || len > this.length) { len = this.length; }
      return this.substring(len - s.length, len) === s;
    };
  }
  if (!String.prototype.padStart) {
    String.prototype.padStart = function (targetLen, padStr) {
      var str = String(this);
      targetLen = targetLen >> 0;
      padStr = String(padStr === undefined ? ' ' : padStr);
      if (str.length >= targetLen || padStr.length === 0) { return str; }
      targetLen = targetLen - str.length;
      while (padStr.length < targetLen) { padStr += padStr; }
      return padStr.slice(0, targetLen) + str;
    };
  }
  if (!String.prototype.padEnd) {
    String.prototype.padEnd = function (targetLen, padStr) {
      var str = String(this);
      targetLen = targetLen >> 0;
      padStr = String(padStr === undefined ? ' ' : padStr);
      if (str.length >= targetLen || padStr.length === 0) { return str; }
      targetLen = targetLen - str.length;
      while (padStr.length < targetLen) { padStr += padStr; }
      return str + padStr.slice(0, targetLen);
    };
  }
  if (!Math.hypot) {
    Math.hypot = function () {
      var sum = 0;
      for (var i = 0; i < arguments.length; i++) {
        var v = Number(arguments[i]);
        sum += v * v;
      }
      return Math.sqrt(sum);
    };
  }
  if (!Math.sign) {
    Math.sign = function (x) {
      x = +x;
      if (x === 0 || isNaN(x)) { return x; }
      return x > 0 ? 1 : -1;
    };
  }
  if (!Math.trunc) {
    Math.trunc = function (x) {
      return x < 0 ? Math.ceil(x) : Math.floor(x);
    };
  }
  if (!Number.isFinite) {
    Number.isFinite = function (v) { return typeof v === 'number' && isFinite(v); };
  }
  if (!Number.isNaN) {
    Number.isNaN = function (v) { return typeof v === 'number' && v !== v; };
  }
  if (!window.performance) {
    window.performance = {};
  }
  if (!window.performance.now) {
    var _start = Date.now();
    window.performance.now = function () { return Date.now() - _start; };
  }
  if (!window.requestAnimationFrame) {
    window.requestAnimationFrame = window.webkitRequestAnimationFrame || function (cb) {
      return setTimeout(function () { cb(window.performance.now()); }, 16);
    };
  }

  /* --- 2. Safe storage helper --- */
  window.__arcadeStoreGet = function (k, fallback) {
    try {
      var v = window.localStorage.getItem(k);
      return v === null ? fallback : v;
    } catch (e) {
      return fallback;
    }
  };
  window.__arcadeStoreSet = function (k, v) {
    try { window.localStorage.setItem(k, String(v)); } catch (e) {}
  };

  /* --- 3. Normalize addEventListener({ once, passive, capture }) for iOS 9 --- */
  function patchAddEventListener(proto) {
    if (!proto || !proto.addEventListener || proto.__arcadePatchedAEL) { return; }
    var origAdd = proto.addEventListener;
    proto.addEventListener = function (type, listener, options) {
      if (options && typeof options === 'object') {
        var capture = !!options.capture;
        if (options.once && typeof listener === 'function') {
          var self = this;
          var wrapped = function () {
            try { self.removeEventListener(type, wrapped, capture); } catch (e) {}
            return listener.apply(this, arguments);
          };
          return origAdd.call(this, type, wrapped, capture);
        }
        return origAdd.call(this, type, listener, capture);
      }
      return origAdd.call(this, type, listener, !!options);
    };
    proto.__arcadePatchedAEL = true;
  }
  try {
    patchAddEventListener(window.EventTarget && window.EventTarget.prototype);
    patchAddEventListener(window.Node && window.Node.prototype);
    patchAddEventListener(window.Window && window.Window.prototype);
    patchAddEventListener(window);
  } catch (e) {}

  /* --- 4. Web Audio touch-unlock, rock-solid gain mute & iOS 9 context cleanup --- */
  window.__arcadeAudioCtxs = [];
  window.__arcadeMuted = window.__arcadeStoreGet('arcade_muted', '0') === '1';
  window.__arcadeSystemMuted = false;

  function isEffectivelyMuted() {
    return !!(window.__arcadeMuted || window.__arcadeSystemMuted);
  }

  var origConnect = null;
  function patchConnect(proto) {
    if (!proto || typeof proto.connect !== 'function' || proto.__arcadePatchedConnect) { return; }
    var fn = proto.connect;
    if (!origConnect) { origConnect = fn; }
    proto.connect = function (dest) {
      try {
        var ctx = this.context;
        if (ctx && ctx.__arcadeMuteGain && dest === ctx.destination && this !== ctx.__arcadeMuteGain) {
          var args = Array.prototype.slice.call(arguments, 0);
          args[0] = ctx.__arcadeMuteGain;
          return fn.apply(this, args);
        }
      } catch (e) {}
      return fn.apply(this, arguments);
    };
    proto.__arcadePatchedConnect = true;
  }

  try {
    patchConnect(window.AudioNode && window.AudioNode.prototype);
    patchConnect(window.GainNode && window.GainNode.prototype);
    patchConnect(window.OscillatorNode && window.OscillatorNode.prototype);
    patchConnect(window.AudioBufferSourceNode && window.AudioBufferSourceNode.prototype);
    patchConnect(window.BiquadFilterNode && window.BiquadFilterNode.prototype);
    patchConnect(window.DynamicsCompressorNode && window.DynamicsCompressorNode.prototype);
  } catch (e) {}

  function applyMuteToCtx(ctx) {
    if (!ctx) { return; }
    var muted = isEffectivelyMuted();
    try {
      if (ctx.__arcadeMuteGain && ctx.__arcadeMuteGain.gain) {
        var g = ctx.__arcadeMuteGain.gain;
        var val = muted ? 0 : 1;
        if (typeof g.cancelScheduledValues === 'function') {
          try { g.cancelScheduledValues(ctx.currentTime || 0); } catch (e) {}
        }
        g.value = val;
        if (typeof g.setValueAtTime === 'function') {
          try { g.setValueAtTime(val, ctx.currentTime || 0); } catch (e) {}
        }
      }
    } catch (e) {}
    try {
      if (muted) {
        if (typeof ctx.__arcadeOrigSuspend === 'function') {
          ctx.__arcadeOrigSuspend.call(ctx);
        } else if (typeof ctx.suspend === 'function') {
          ctx.suspend();
        }
      } else {
        if (ctx.state === 'suspended') {
          if (typeof ctx.__arcadeOrigResume === 'function') {
            ctx.__arcadeOrigResume.call(ctx);
          } else if (typeof ctx.resume === 'function') {
            ctx.resume();
          }
        }
      }
    } catch (e) {}
  }

  var OrigAC = window.AudioContext || window.webkitAudioContext;
  if (OrigAC) {
    var WrappedAC = function () {
      var ctx = new OrigAC();
      ctx.__arcadeUnlocked = false;
      /* Ensure connect is patched on the actual prototype chain in iOS 9 */
      try {
        var mg = ctx.createGain ? ctx.createGain() : (ctx.createGainNode ? ctx.createGainNode() : null);
        if (mg) {
          patchConnect(Object.getPrototypeOf ? Object.getPrototypeOf(mg) : null);
          patchConnect(window.AudioNode && window.AudioNode.prototype);
          mg.gain.value = isEffectivelyMuted() ? 0 : 1;
          ctx.__arcadeMuteGain = mg;
          if (origConnect) {
            origConnect.call(mg, ctx.destination);
          } else {
            mg.connect(ctx.destination);
          }
        }
      } catch (e) {}

      /* Guard resume() so a game cannot unmute itself while muted */
      try {
        if (typeof ctx.resume === 'function') {
          ctx.__arcadeOrigResume = ctx.resume;
          ctx.resume = function () {
            if (isEffectivelyMuted()) { return undefined; }
            return ctx.__arcadeOrigResume.apply(this, arguments);
          };
        }
        if (typeof ctx.suspend === 'function') {
          ctx.__arcadeOrigSuspend = ctx.suspend;
        }
      } catch (e) {}

      window.__arcadeAudioCtxs.push(ctx);
      applyMuteToCtx(ctx);
      return ctx;
    };
    WrappedAC.prototype = OrigAC.prototype;
    try {
      window.AudioContext = WrappedAC;
      window.webkitAudioContext = WrappedAC;
    } catch (e) {}

    /* Guard AudioParam ramps against iOS 9 range errors */
    try {
      var ap = window.AudioParam && window.AudioParam.prototype;
      if (ap && ap.exponentialRampToValueAtTime) {
        var origExp = ap.exponentialRampToValueAtTime;
        ap.exponentialRampToValueAtTime = function (val, endTime) {
          try {
            return origExp.call(this, val <= 0 ? 0.0001 : val, endTime);
          } catch (e) {
            return this;
          }
        };
      }
      if (ap && ap.linearRampToValueAtTime) {
        var origLin = ap.linearRampToValueAtTime;
        ap.linearRampToValueAtTime = function (val, endTime) {
          try {
            return origLin.call(this, val, endTime);
          } catch (e) {
            return this;
          }
        };
      }
    } catch (e) {}
  }

  function unlockOne(ctx) {
    if (!ctx || isEffectivelyMuted()) { return; }
    try {
      if (ctx.state === 'suspended') {
        if (typeof ctx.__arcadeOrigResume === 'function') {
          ctx.__arcadeOrigResume.call(ctx);
        } else if (typeof ctx.resume === 'function') {
          ctx.resume();
        }
      }
      if (!ctx.__arcadeUnlocked && typeof ctx.createBuffer === 'function') {
        var buf = ctx.createBuffer(1, 1, 22050);
        var src = ctx.createBufferSource();
        src.buffer = buf;
        src.connect(ctx.destination);
        if (src.start) { src.start(0); } else if (src.noteOn) { src.noteOn(0); }
        ctx.__arcadeUnlocked = true;
      }
    } catch (e) {}
  }

  window.__arcadeUnlockAudio = function () {
    /* Re-read mute flag in case another page changed it */
    window.__arcadeMuted = window.__arcadeStoreGet('arcade_muted', '0') === '1';
    var list = window.__arcadeAudioCtxs;
    for (var i = 0; i < list.length; i++) {
      applyMuteToCtx(list[i]);
      if (!isEffectivelyMuted()) {
        unlockOne(list[i]);
      }
    }
  };

  window.__arcadeSetMuted = function (muted) {
    window.__arcadeMuted = !!muted;
    window.__arcadeStoreSet('arcade_muted', window.__arcadeMuted ? '1' : '0');
    var list = window.__arcadeAudioCtxs;
    for (var i = 0; i < list.length; i++) {
      applyMuteToCtx(list[i]);
      if (!isEffectivelyMuted()) {
        unlockOne(list[i]);
      }
    }
  };

  window.__arcadeSetSystemMuted = function (muted) {
    window.__arcadeSystemMuted = !!muted;
    var list = window.__arcadeAudioCtxs;
    for (var i = 0; i < list.length; i++) {
      applyMuteToCtx(list[i]);
    }
  };

  /* Close/silence all contexts when leaving a game (iOS 9 limits concurrent AudioContexts) */
  window.__arcadeCloseAudio = function () {
    var list = window.__arcadeAudioCtxs;
    for (var i = 0; i < list.length; i++) {
      var ctx = list[i];
      try {
        if (ctx.__arcadeMuteGain && ctx.__arcadeMuteGain.gain) {
          ctx.__arcadeMuteGain.gain.value = 0;
        }
        if (typeof ctx.close === 'function') {
          ctx.close();
        } else if (typeof ctx.__arcadeOrigSuspend === 'function') {
          ctx.__arcadeOrigSuspend.call(ctx);
        }
      } catch (e) {}
    }
    window.__arcadeAudioCtxs = [];
  };
  try {
    window.addEventListener('pagehide', window.__arcadeCloseAudio, false);
    window.addEventListener('beforeunload', window.__arcadeCloseAudio, false);
  } catch (e) {}

  /* --- 5. Canvas shadowBlur performance guard & pixel smoothing mirror --- */
  window.__arcadeGlowEnabled = window.__arcadeStoreGet('arcade_glow', '0') === '1';
  try {
    var c2d = window.CanvasRenderingContext2D && window.CanvasRenderingContext2D.prototype;
    if (c2d) {
      var sbDesc = Object.getOwnPropertyDescriptor(c2d, 'shadowBlur');
      if (sbDesc && sbDesc.set && sbDesc.configurable) {
        Object.defineProperty(c2d, 'shadowBlur', {
          configurable: true,
          enumerable: true,
          get: function () { return sbDesc.get ? sbDesc.get.call(this) : 0; },
          set: function (v) { sbDesc.set.call(this, window.__arcadeGlowEnabled ? v : 0); }
        });
      }
      if ('webkitImageSmoothingEnabled' in c2d && !('imageSmoothingEnabled' in c2d)) {
        Object.defineProperty(c2d, 'imageSmoothingEnabled', {
          configurable: true,
          get: function () { return this.webkitImageSmoothingEnabled; },
          set: function (v) { this.webkitImageSmoothingEnabled = v; }
        });
      }
    }
  } catch (e) {}

  /* --- 6. Visible error banner for on-device debugging --- */
  window.onerror = function (msg, url, line) {
    try {
      var el = document.getElementById('arcade-err');
      if (!el) {
        el = document.createElement('div');
        el.id = 'arcade-err';
        el.style.cssText = 'position:fixed;left:8px;right:8px;top:46px;z-index:9999;background:rgba(153,27,27,0.95);color:#fff;font:12px/1.35 monospace;padding:8px 10px;border-radius:6px;border:1px solid #f87171;word-break:break-word;';
        el.onclick = function () { el.parentNode && el.parentNode.removeChild(el); };
        (document.body || document.documentElement).appendChild(el);
      }
      var shortUrl = url ? String(url).split('/').pop() : '';
      el.textContent = 'ERR ' + shortUrl + ':' + (line || 0) + ' — ' + msg + ' (tap to dismiss)';
    } catch (e) {}
    return false;
  };
})();
