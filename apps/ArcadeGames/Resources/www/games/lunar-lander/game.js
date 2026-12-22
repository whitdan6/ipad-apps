'use strict';
function _callSpread(a, e, l) { return a.apply(e, l); }
function _toConsumableArray(t) { var m = _iterableToArray(t); return m === t ? _arrayLikeToArray(t) : m || _unsupportedIterableToArray(t) || _nonIterableSpread(); }
function _nonIterableSpread() { throw new TypeError("Invalid attempt to spread non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); }
function _iterableToArray(r) { var e = "undefined" != typeof Symbol && r[Symbol.iterator] || r["@@iterator"]; if (Array.isArray(r) && (null == e || e === ("undefined" != typeof Symbol && [][Symbol.iterator]) || e === []["@@iterator"])) return r; if (null != e) { for (var t, o = [], a = e.call(r); !(t = a.next()).done;) o.push(t.value); return o; } }
function _createForOfIteratorHelper(e, t) { var _n = "undefined" != typeof Symbol && e[Symbol.iterator] || e["@@iterator"]; if (!_n) { if (Array.isArray(e) || (_n = _unsupportedIterableToArray(e)) || t && e && "number" == typeof e.length) { _n && (e = _n); var o = 0, F = function F() {}; return { s: F, n: function n() { return o >= e.length ? { done: !0 } : { done: !1, value: e[o++] }; }, e: function e(r) { throw r; }, f: F }; } throw new TypeError("Invalid attempt to iterate non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); } var a, i, u = !0; return { s: function s() { _n = _n.call(e); }, n: function n() { u = !0; var r = _n.next(); return r.done ? { done: !0 } : { value: r.value, done: u = !1 }; }, e: function e(r) { a = !0, i = r; }, f: function f() { try { if (!u) { var r = _n["return"]; if (null != r && (r = r.call(_n), Object(r) !== r)) throw TypeError("iterator result is not an object"); } } finally { if (a) throw i; } } }; }
function _slicedToArray(e, i) { return _iterableToArrayLimit(e, i) || _unsupportedIterableToArray(e, i) || _nonIterableRest(); }
function _nonIterableRest() { throw new TypeError("Invalid attempt to destructure non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); }
function _unsupportedIterableToArray(t, e) { if (t) { if ("string" == typeof t) return _arrayLikeToArray(t, e); var o = {}.toString.call(t).slice(8, -1); return "Object" === o && t.constructor && (o = t.constructor.name), "Map" === o || "Set" === o ? Array.from(t) : "Arguments" === o || /^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(o) ? _arrayLikeToArray(t, e) : void 0; } }
function _arrayLikeToArray(r, a) { (null == a || a > r.length) && (a = r.length); for (var e = 0, n = Array(a); e < a; e++) n[e] = r[e]; return n; }
function _iterableToArrayLimit(r, l) { var t = null == r ? null : "undefined" != typeof Symbol && r[Symbol.iterator] || r["@@iterator"]; if (Array.isArray(r) && (null == t || t === ("undefined" != typeof Symbol && [][Symbol.iterator]) || t === []["@@iterator"])) return r; if (null != t) { var e, n, i, a, o = [], u = !0, f = !1; try { if (i = (t = t.call(r)).next, 0 === l) { if (Object(t) !== t) return; u = !1; } else for (; !(u = (e = i.call(t)).done) && (o.push(e.value), o.length !== l); u = !0); } catch (r) { f = !0, n = r; } finally { try { if (!u && null != (a = t["return"]) && (a = a.call(t), Object(a) !== a)) return; } finally { if (f) throw n; } } return o; } }
function _typeof(o) { "@babel/helpers - typeof"; return _typeof = "function" == typeof Symbol && "symbol" == typeof Symbol.iterator ? function (o) { return typeof o; } : function (o) { return o && "function" == typeof Symbol && o.constructor === Symbol && o !== Symbol.prototype ? "symbol" : typeof o; }, _typeof(o); }
function _classCallCheck(a, o) { if (!{}.isPrototypeOf.call(o.prototype, a)) throw new TypeError("Cannot call a class as a function"); }
function _defineProperties(r, t) { for (var o = 0; o < t.length; o++) { var i = t[o]; i.enumerable = i.enumerable || !1, i.configurable = !0, "value" in i && (i.writable = !0), Object.defineProperty(r, _toPropertyKey(i.key), i); } }
function _createClass(e, r, t) { return r && _defineProperties(e.prototype, r), t && _defineProperties(e, t), Object.defineProperty(e, "prototype", { writable: !1 }), e; }
function _toPropertyKey(r) { var o = _toPrimitive(r, "string"); return "symbol" == _typeof(o) ? o : o + ""; }
function _toPrimitive(t, e) { if ("object" != _typeof(t) && "function" != typeof t || !t) return t; for (var i, o, r = _toPrimitive.call, n = "undefined" != typeof Symbol && null != (i = t[Symbol.toPrimitive]), f = n ? 1 : 2; f--;) if ((n || "function" == typeof (i = "string" === e == !f ? t.valueOf : t.toString)) && ("object" != _typeof(o = n ? r.call(i, t, e || "default") : r.call(i, t)) && "function" != typeof o || !o)) return o; throw new TypeError(n ? "@@toPrimitive must return a primitive value." : "Cannot convert object to primitive value"); }
var CONFIG = Object.freeze({
  WIDTH: 1024,
  HEIGHT: 768,
  WORLD_WIDTH: 8192,
  WORLD_HEIGHT: 4096,
  TERRAIN_POINTS: 256,
  ZOOM_MIN: 0.18,
  ZOOM_MAX: 1.5,
  ZOOM_ALT_HIGH: 600,
  ZOOM_ALT_LOW: 100,
  ZOOM_LERP_SPEED: 0.03,
  LANDER_ROTATION_SPEED: 3,
  LANDER_THRUST_POWER: 0.04,
  LANDER_MAX_SPEED: 8,
  LANDER_RADIUS: 12,
  GRAVITY_TRAINING: 0.01,
  GRAVITY_CADET: 0.02,
  GRAVITY_PRIME: 0.035,
  GRAVITY_COMMAND: 0.02,
  FRICTION: 0.998,
  FUEL_MAX: 750,
  FUEL_BURN_RATE: 0.5,
  FUEL_LOW_THRESHOLD: 100,
  FUEL_ABORT_COST: 150,
  FUEL_GOOD_LANDING_BONUS: 50,
  CRASH_VERT_SPEED: 2.5,
  CRASH_HORIZ_SPEED: 5.0,
  HARD_VERT_SPEED: 0.8,
  LANDING_ANGLE_TOLERANCE: 15,
  PAD_WIDTH_1X: 200,
  PAD_WIDTH_2X: 120,
  PAD_WIDTH_5X: 60,
  SCORE_GOOD_LANDING: 50,
  SCORE_HARD_LANDING: 15,
  SCORE_CRASH: 5,
  PAD_MULTIPLIERS: [1, 2, 5, 2, 1],
  MISSION_NAMES: ['TRAINING', 'CADET', 'PRIME', 'COMMAND'],
  ABORT_ROTATION_SPEED: 8,
  EXPLOSION_PARTICLE_COUNT: 30,
  EXPLOSION_PARTICLE_SPEED: 4,
  LANDING_PARTICLE_COUNT: 8,
  LANDING_PARTICLE_SPEED: 1.5,
  FLAG_HEIGHT: 15,
  RESPAWN_DELAY: 2000,
  GAME_OVER_DURATION: 4000,
  MISSION_SELECT_BLINK_RATE: 500,
  GLOW_COLOR: 'rgba(200, 255, 255, 1)',
  DIM_GLOW_COLOR: 'rgba(200, 255, 255, 0.7)',
  STROKE_COLOR: '#ffffff',
  TERRAIN_COLOR: '#88ccff',
  PAD_COLOR: '#88ccff',
  HUD_COLOR: '#88ccff',
  PHOSPHOR_ALPHA: 0.15,
  VIGNETTE_STRENGTH: 0.4,
  LOW_FUEL_BEEP_INTERVAL: 500,
  FPS: 60,
  FRAME_TIME: 1000 / 60,
  MAX_DELTA: 200
});
var MathUtils = {
  degToRad: function degToRad(deg) {
    return deg * Math.PI / 180;
  },
  clamp: function clamp(val, min, max) {
    return val < min ? min : val > max ? max : val;
  },
  lerp: function lerp(a, b, t) {
    return a + (b - a) * t;
  },
  inverseLerp: function inverseLerp(a, b, val) {
    if (a === b) return 0;
    return MathUtils.clamp((val - a) / (b - a), 0, 1);
  },
  smoothstep: function smoothstep(a, b, t) {
    var x = MathUtils.clamp((t - a) / (b - a), 0, 1);
    return x * x * (3 - 2 * x);
  },
  lineSegmentIntersection: function lineSegmentIntersection(x1, y1, x2, y2, x3, y3, x4, y4) {
    var denom = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4);
    if (Math.abs(denom) < 1e-10) return null;
    var t = ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / denom;
    var u = -((x1 - x2) * (y1 - y3) - (y1 - y2) * (x1 - x3)) / denom;
    if (t >= 0 && t <= 1 && u >= 0 && u <= 1) {
      return {
        x: x1 + t * (x2 - x1),
        y: y1 + t * (y2 - y1)
      };
    }
    return null;
  },
  rotatePoint: function rotatePoint(x, y, angle) {
    var cos = Math.cos(angle);
    var sin = Math.sin(angle);
    return [x * cos - y * sin, x * sin + y * cos];
  },
  randomRange: function randomRange(min, max) {
    return min + Math.random() * (max - min);
  },
  randomInt: function randomInt(min, max) {
    return Math.floor(MathUtils.randomRange(min, max + 1));
  }
};
var SHAPES = {
  LANDER_BODY: [[0, -12], [-2, -10], [-2, -8], [-5, -6], [-6, -3], [-7, 2], [-6, 6], [6, 6], [7, 2], [6, -3], [5, -6], [2, -8], [2, -10]],
  LANDER_LEG_LEFT: [[-6, 5], [-10, 10], [-12, 10]],
  LANDER_LEG_RIGHT: [[6, 5], [10, 10], [12, 10]],
  LANDER_FLAME: [[-3, 6], [0, 14], [3, 6]],
  LANDER_WINDOW: [[-2, -5], [0, -7], [2, -5]],
  DEBRIS: [[[-3, -2], [3, 2]], [[-2, -3], [2, 1]], [[1, -2], [-1, 3]], [[-1, -1], [2, -3]], [[0, 2], [-3, 0]]],
  FLAG: {
    pole: [[0, 0], [0, -15]],
    pennant: [[0, -15], [8, -12], [0, -9]]
  },
  FONT: {
    'A': [[[0, 7], [0, 2], [1, 0], [4, 0], [5, 2], [5, 7]], [[0, 4], [5, 4]]],
    'B': [[[0, 7], [0, 0], [4, 0], [5, 1], [5, 3], [4, 3.5], [5, 4], [5, 6], [4, 7], [0, 7]], [[0, 3.5], [4, 3.5]]],
    'C': [[[5, 1], [4, 0], [1, 0], [0, 1], [0, 6], [1, 7], [4, 7], [5, 6]]],
    'D': [[[0, 0], [0, 7], [3, 7], [5, 5], [5, 2], [3, 0], [0, 0]]],
    'E': [[[5, 0], [0, 0], [0, 7], [5, 7]], [[0, 3.5], [3, 3.5]]],
    'F': [[[5, 0], [0, 0], [0, 7]], [[0, 3.5], [3, 3.5]]],
    'G': [[[5, 1], [4, 0], [1, 0], [0, 1], [0, 6], [1, 7], [4, 7], [5, 6], [5, 3.5], [3, 3.5]]],
    'H': [[[0, 0], [0, 7]], [[5, 0], [5, 7]], [[0, 3.5], [5, 3.5]]],
    'I': [[[1, 0], [4, 0]], [[2.5, 0], [2.5, 7]], [[1, 7], [4, 7]]],
    'J': [[[1, 0], [5, 0]], [[3.5, 0], [3.5, 6], [2.5, 7], [1, 7], [0, 6]]],
    'K': [[[0, 0], [0, 7]], [[5, 0], [0, 3.5], [5, 7]]],
    'L': [[[0, 0], [0, 7], [5, 7]]],
    'M': [[[0, 7], [0, 0], [2.5, 3], [5, 0], [5, 7]]],
    'N': [[[0, 7], [0, 0], [5, 7], [5, 0]]],
    'O': [[[1, 0], [4, 0], [5, 1], [5, 6], [4, 7], [1, 7], [0, 6], [0, 1], [1, 0]]],
    'P': [[[0, 7], [0, 0], [4, 0], [5, 1], [5, 3], [4, 4], [0, 4]]],
    'Q': [[[1, 0], [4, 0], [5, 1], [5, 6], [4, 7], [1, 7], [0, 6], [0, 1], [1, 0]], [[3, 5], [5, 7]]],
    'R': [[[0, 7], [0, 0], [4, 0], [5, 1], [5, 3], [4, 4], [0, 4]], [[3, 4], [5, 7]]],
    'S': [[[5, 1], [4, 0], [1, 0], [0, 1], [0, 3], [1, 3.5], [4, 3.5], [5, 4], [5, 6], [4, 7], [1, 7], [0, 6]]],
    'T': [[[0, 0], [5, 0]], [[2.5, 0], [2.5, 7]]],
    'U': [[[0, 0], [0, 6], [1, 7], [4, 7], [5, 6], [5, 0]]],
    'V': [[[0, 0], [2.5, 7], [5, 0]]],
    'W': [[[0, 0], [1, 7], [2.5, 4], [4, 7], [5, 0]]],
    'X': [[[0, 0], [5, 7]], [[5, 0], [0, 7]]],
    'Y': [[[0, 0], [2.5, 3.5], [5, 0]], [[2.5, 3.5], [2.5, 7]]],
    'Z': [[[0, 0], [5, 0], [0, 7], [5, 7]]],
    '0': [[[1, 0], [4, 0], [5, 1], [5, 6], [4, 7], [1, 7], [0, 6], [0, 1], [1, 0]], [[0, 6], [5, 1]]],
    '1': [[[1.5, 1], [2.5, 0], [2.5, 7]], [[1, 7], [4, 7]]],
    '2': [[[0, 1], [1, 0], [4, 0], [5, 1], [5, 3], [0, 7], [5, 7]]],
    '3': [[[0, 1], [1, 0], [4, 0], [5, 1], [5, 3], [4, 3.5], [5, 4], [5, 6], [4, 7], [1, 7], [0, 6]], [[2, 3.5], [4, 3.5]]],
    '4': [[[0, 0], [0, 3.5], [5, 3.5]], [[5, 0], [5, 7]]],
    '5': [[[5, 0], [0, 0], [0, 3], [4, 3], [5, 4], [5, 6], [4, 7], [1, 7], [0, 6]]],
    '6': [[[4, 0], [1, 0], [0, 1], [0, 6], [1, 7], [4, 7], [5, 6], [5, 4], [4, 3], [0, 3]]],
    '7': [[[0, 0], [5, 0], [2, 7]]],
    '8': [[[1, 0], [4, 0], [5, 1], [5, 3], [4, 3.5], [1, 3.5], [0, 4], [0, 6], [1, 7], [4, 7], [5, 6], [5, 4], [4, 3.5]], [[1, 3.5], [0, 3], [0, 1], [1, 0]]],
    '9': [[[5, 3.5], [1, 3.5], [0, 3], [0, 1], [1, 0], [4, 0], [5, 1], [5, 6], [4, 7], [1, 7]]],
    ' ': [],
    '-': [[[1, 3.5], [4, 3.5]]],
    '.': [[[2, 6.5], [3, 6.5], [3, 7], [2, 7], [2, 6.5]]],
    ',': [[[2.5, 6], [3, 6.5], [2, 7.5]]],
    '!': [[[2.5, 0], [2.5, 4.5]], [[2.5, 6], [2.5, 7]]],
    '?': [[[0, 1], [1, 0], [4, 0], [5, 1], [5, 2.5], [3, 4], [2.5, 4.5]], [[2.5, 6], [2.5, 7]]],
    ':': [[[2.5, 2], [2.5, 2.5]], [[2.5, 5], [2.5, 5.5]]],
    '/': [[[5, 0], [0, 7]]],
    "\xA9": [[[1, 0], [4, 0], [5, 1], [5, 6], [4, 7], [1, 7], [0, 6], [0, 1], [1, 0]], [[3.5, 2.5], [2.5, 2], [2, 2.5], [2, 4.5], [2.5, 5], [3.5, 4.5]]],
    '\'': [[[2.5, 0], [2.5, 2]]],
    '"': [[[1.5, 0], [1.5, 2]], [[3.5, 0], [3.5, 2]]],
    '*': [[[2.5, 1], [2.5, 5]], [[0.5, 2], [4.5, 4]], [[4.5, 2], [0.5, 4]]],
    '(': [[[3, 0], [2, 1], [2, 6], [3, 7]]],
    ')': [[[2, 0], [3, 1], [3, 6], [2, 7]]],
    '<': [[[4, 1], [1, 3.5], [4, 6]]],
    '>': [[[1, 1], [4, 3.5], [1, 6]]]
  }
};
function generateTerrain() {
  var points = [];
  var pads = [];
  var numPoints = CONFIG.TERRAIN_POINTS;
  var step = CONFIG.WORLD_WIDTH / numPoints;
  var baseHeight = CONFIG.WORLD_HEIGHT * 0.75;
  var padWidths = [CONFIG.PAD_WIDTH_1X, CONFIG.PAD_WIDTH_2X, CONFIG.PAD_WIDTH_5X, CONFIG.PAD_WIDTH_2X, CONFIG.PAD_WIDTH_1X];
  var padMultipliers = CONFIG.PAD_MULTIPLIERS;
  var padCount = 5;
  for (var i = 0; i <= numPoints; i++) {
    var x = i * step;
    var nx = x / CONFIG.WORLD_WIDTH;
    var y = baseHeight;
    y += Math.sin(nx * Math.PI * 2 * 3) * 180;
    y += Math.sin(nx * Math.PI * 2 * 7) * 120;
    y += Math.sin(nx * Math.PI * 2 * 13) * 60;
    y += Math.sin(nx * Math.PI * 2 * 23) * 30;
    y += Math.sin(nx * Math.PI * 2 * 37) * 15;
    y += Math.sin(nx * Math.PI * 2 * 59) * 8;
    points.push({
      x: x,
      y: y
    });
  }
  var sectionWidth = CONFIG.WORLD_WIDTH / padCount;
  for (var p = 0; p < padCount; p++) {
    var sectionStart = p * sectionWidth;
    var sectionCenter = sectionStart + sectionWidth * 0.5;
    var padWidth = padWidths[p];
    var halfPad = padWidth / 2;
    var bestIdx = -1;
    var bestY = -Infinity;
    var searchStart = Math.max(1, Math.floor((sectionCenter - sectionWidth * 0.35) / step));
    var searchEnd = Math.min(numPoints - 1, Math.ceil((sectionCenter + sectionWidth * 0.35) / step));
    for (var _i = searchStart; _i <= searchEnd; _i++) {
      if (points[_i].y > bestY) {
        bestY = points[_i].y;
        bestIdx = _i;
      }
    }
    var padCenterX = points[bestIdx].x;
    var padY = bestY;
    var padLeft = padCenterX - halfPad;
    var padRight = padCenterX + halfPad;
    for (var _i2 = 0; _i2 <= numPoints; _i2++) {
      if (points[_i2].x >= padLeft && points[_i2].x <= padRight) {
        points[_i2].y = padY;
      }
    }
    pads.push({
      x: padCenterX - halfPad,
      y: padY,
      width: padWidth,
      multiplier: padMultipliers[p]
    });
  }
  return {
    points: points,
    pads: pads
  };
}
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this.keysDown = new Set();
    this.keysJustPressed = new Set();
    this._onKeyDown = function (e) {
      if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', ' '].includes(e.key)) {
        e.preventDefault();
      }
      if (!_this.keysDown.has(e.key)) {
        _this.keysJustPressed.add(e.key);
      }
      _this.keysDown.add(e.key);
    };
    this._onKeyUp = function (e) {
      _this.keysDown["delete"](e.key);
    };
    document.addEventListener('keydown', this._onKeyDown);
    document.addEventListener('keyup', this._onKeyUp);
  }
  return _createClass(InputHandler, [{
    key: "isDown",
    value: function isDown(key) {
      return this.keysDown.has(key);
    }
  }, {
    key: "isLeft",
    value: function isLeft() {
      return this.isDown('ArrowLeft') || this.isDown('a') || this.isDown('A');
    }
  }, {
    key: "isRight",
    value: function isRight() {
      return this.isDown('ArrowRight') || this.isDown('d') || this.isDown('D');
    }
  }, {
    key: "isThrust",
    value: function isThrust() {
      return this.isDown('ArrowUp') || this.isDown('w') || this.isDown('W');
    }
  }, {
    key: "isAbort",
    value: function isAbort() {
      return this.justPressed(' ');
    }
  }, {
    key: "isStart",
    value: function isStart() {
      return this.justPressed('Enter');
    }
  }, {
    key: "isUp",
    value: function isUp() {
      return this.justPressed('ArrowUp') || this.justPressed('w') || this.justPressed('W');
    }
  }, {
    key: "isDown2",
    value: function isDown2() {
      return this.justPressed('ArrowDown') || this.justPressed('s') || this.justPressed('S');
    }
  }, {
    key: "justPressed",
    value: function justPressed(key) {
      return this.keysJustPressed.has(key);
    }
  }, {
    key: "anyKey",
    value: function anyKey() {
      return this.keysJustPressed.size > 0;
    }
  }, {
    key: "update",
    value: function update() {
      this.keysJustPressed.clear();
    }
  }]);
}();
var SoundEngine = function () {
  function SoundEngine() {
    _classCallCheck(this, SoundEngine);
    this.ctx = null;
    this.initialized = false;
    this.masterGain = null;
    this.noiseBuffer = null;
    this.thrustNode = null;
    this.thrustGain = null;
    this.thrustFilter = null;
  }
  return _createClass(SoundEngine, [{
    key: "init",
    value: function init() {
      if (this.initialized) return;
      this.ctx = new (window.AudioContext || window.webkitAudioContext)();
      this.masterGain = this.ctx.createGain();
      this.masterGain.gain.value = 0.5;
      this.masterGain.connect(this.ctx.destination);
      var sampleRate = this.ctx.sampleRate;
      var length = sampleRate * 2;
      this.noiseBuffer = this.ctx.createBuffer(1, length, sampleRate);
      var data = this.noiseBuffer.getChannelData(0);
      for (var i = 0; i < length; i++) {
        data[i] = Math.random() * 2 - 1;
      }
      this.initialized = true;
    }
  }, {
    key: "playNoise",
    value: function playNoise(duration, filterFreq, gain) {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var src = this.ctx.createBufferSource();
      src.buffer = this.noiseBuffer;
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.value = filterFreq;
      filter.Q.value = 1;
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(gain, t);
      gn.gain.linearRampToValueAtTime(0, t + duration);
      src.connect(filter);
      filter.connect(gn);
      gn.connect(this.masterGain);
      src.start(t);
      src.stop(t + duration);
    }
  }, {
    key: "thrustOn",
    value: function thrustOn() {
      if (!this.initialized) return;
      if (this.thrustNode) return;
      var src = this.ctx.createBufferSource();
      src.buffer = this.noiseBuffer;
      src.loop = true;
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.value = 80;
      filter.Q.value = 1;
      var gn = this.ctx.createGain();
      gn.gain.value = 0.3;
      src.connect(filter);
      filter.connect(gn);
      gn.connect(this.masterGain);
      src.start();
      this.thrustNode = src;
      this.thrustGain = gn;
      this.thrustFilter = filter;
    }
  }, {
    key: "thrustOff",
    value: function thrustOff() {
      if (!this.initialized) return;
      if (!this.thrustNode) return;
      this.thrustNode.stop();
      this.thrustNode.disconnect();
      this.thrustGain.disconnect();
      this.thrustFilter.disconnect();
      this.thrustNode = null;
      this.thrustGain = null;
      this.thrustFilter = null;
    }
  }, {
    key: "crash",
    value: function crash() {
      if (!this.initialized) return;
      this.playNoise(0.5, 100, 0.5);
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(200, t);
      osc.frequency.linearRampToValueAtTime(40, t + 0.5);
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.4, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.5);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.5);
    }
  }, {
    key: "hardLanding",
    value: function hardLanding() {
      if (!this.initialized) return;
      this.playNoise(0.2, 200, 0.3);
    }
  }, {
    key: "goodLanding",
    value: function goodLanding() {
      var _this2 = this;
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var notes = [523, 659, 784, 1047];
      notes.forEach(function (freq, i) {
        var osc = _this2.ctx.createOscillator();
        osc.type = 'sine';
        osc.frequency.value = freq;
        var gn = _this2.ctx.createGain();
        var start = t + i * 0.08;
        gn.gain.setValueAtTime(0, start);
        gn.gain.linearRampToValueAtTime(0.2, start + 0.01);
        gn.gain.linearRampToValueAtTime(0, start + 0.08);
        osc.connect(gn);
        gn.connect(_this2.masterGain);
        osc.start(start);
        osc.stop(start + 0.08);
      });
    }
  }, {
    key: "lowFuelBeep",
    value: function lowFuelBeep() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'square';
      osc.frequency.value = 440;
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.2, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.08);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.08);
    }
  }, {
    key: "abortWarning",
    value: function abortWarning() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var osc1 = this.ctx.createOscillator();
      osc1.type = 'square';
      osc1.frequency.value = 800;
      var gn1 = this.ctx.createGain();
      gn1.gain.setValueAtTime(0.25, t);
      gn1.gain.linearRampToValueAtTime(0, t + 0.15);
      osc1.connect(gn1);
      gn1.connect(this.masterGain);
      osc1.start(t);
      osc1.stop(t + 0.15);
      var osc2 = this.ctx.createOscillator();
      osc2.type = 'square';
      osc2.frequency.value = 400;
      var gn2 = this.ctx.createGain();
      gn2.gain.setValueAtTime(0.25, t + 0.15);
      gn2.gain.linearRampToValueAtTime(0, t + 0.3);
      osc2.connect(gn2);
      gn2.connect(this.masterGain);
      osc2.start(t + 0.15);
      osc2.stop(t + 0.3);
    }
  }, {
    key: "missionSelect",
    value: function missionSelect() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.value = 880;
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.2, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.05);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.05);
    }
  }]);
}();
var Lander = function () {
  function Lander(x, y) {
    _classCallCheck(this, Lander);
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
    this.angle = 0;
    this.angularVel = 0;
    this.fuel = CONFIG.FUEL_MAX;
    this.thrusting = false;
    this.thrustLevel = 0;
    this.alive = true;
    this.landed = false;
    this.aborting = false;
    this.abortTimer = 0;
  }
  return _createClass(Lander, [{
    key: "update",
    value: function update(gravity, hasFriction, momentumRotation) {
      if (!this.alive || this.landed) return;
      if (this.aborting) {
        this.abortTimer -= CONFIG.FRAME_TIME;
        if (this.abortTimer <= 0) {
          this.aborting = false;
        }
        if (Math.abs(this.angle) > 2) {
          var dir = this.angle > 0 ? -1 : 1;
          this.angle += dir * CONFIG.ABORT_ROTATION_SPEED;
          if (Math.abs(this.angle) < CONFIG.ABORT_ROTATION_SPEED) {
            this.angle = 0;
          }
        }
        this.thrusting = true;
        if (momentumRotation) {
          this.angularVel = 0;
        }
      }
      if (momentumRotation && !this.aborting) {
        this.angle += this.angularVel;
        this.angularVel *= 0.98;
      }
      while (this.angle > 180) this.angle -= 360;
      while (this.angle < -180) this.angle += 360;
      this.vy += gravity;
      if (this.thrusting && this.fuel > 0) {
        var angleRad = MathUtils.degToRad(this.angle);
        var thrustX = Math.sin(angleRad) * CONFIG.LANDER_THRUST_POWER;
        var thrustY = -Math.cos(angleRad) * CONFIG.LANDER_THRUST_POWER;
        this.vx += thrustX;
        this.vy += thrustY;
        this.fuel -= CONFIG.FUEL_BURN_RATE;
        if (this.fuel < 0) this.fuel = 0;
        this.thrustLevel = 0.6 + Math.random() * 0.4;
      } else {
        this.thrustLevel = 0;
      }
      if (hasFriction) {
        this.vx *= CONFIG.FRICTION;
        this.vy *= CONFIG.FRICTION;
      }
      var speed = Math.sqrt(this.vx * this.vx + this.vy * this.vy);
      if (speed > CONFIG.LANDER_MAX_SPEED) {
        this.vx = this.vx / speed * CONFIG.LANDER_MAX_SPEED;
        this.vy = this.vy / speed * CONFIG.LANDER_MAX_SPEED;
      }
      this.x += this.vx;
      this.y += this.vy;
    }
  }, {
    key: "startAbort",
    value: function startAbort() {
      if (this.aborting || !this.alive || this.fuel < CONFIG.FUEL_ABORT_COST) return false;
      this.aborting = true;
      this.abortTimer = 2000;
      this.fuel -= CONFIG.FUEL_ABORT_COST;
      return true;
    }
  }, {
    key: "getAltitude",
    value: function getAltitude(terrainY) {
      return terrainY - (this.y + 10);
    }
  }, {
    key: "getVertices",
    value: function getVertices() {
      var _this3 = this;
      var angleRad = MathUtils.degToRad(this.angle);
      return SHAPES.LANDER_BODY.map(function (v) {
        var _MathUtils$rotatePoin = MathUtils.rotatePoint(v[0], v[1], angleRad),
          _MathUtils$rotatePoin2 = _slicedToArray(_MathUtils$rotatePoin, 2),
          rx = _MathUtils$rotatePoin2[0],
          ry = _MathUtils$rotatePoin2[1];
        return [_this3.x + rx, _this3.y + ry];
      });
    }
  }, {
    key: "getLegVertices",
    value: function getLegVertices() {
      var _this4 = this;
      var angleRad = MathUtils.degToRad(this.angle);
      var transformLeg = function transformLeg(leg) {
        return leg.map(function (v) {
          var _MathUtils$rotatePoin3 = MathUtils.rotatePoint(v[0], v[1], angleRad),
            _MathUtils$rotatePoin4 = _slicedToArray(_MathUtils$rotatePoin3, 2),
            rx = _MathUtils$rotatePoin4[0],
            ry = _MathUtils$rotatePoin4[1];
          return [_this4.x + rx, _this4.y + ry];
        });
      };
      return {
        left: transformLeg(SHAPES.LANDER_LEG_LEFT),
        right: transformLeg(SHAPES.LANDER_LEG_RIGHT)
      };
    }
  }, {
    key: "getFlameVertices",
    value: function getFlameVertices() {
      var _this5 = this;
      if (!this.thrusting || this.fuel <= 0) return null;
      var angleRad = MathUtils.degToRad(this.angle);
      var flicker = this.thrustLevel;
      return SHAPES.LANDER_FLAME.map(function (v) {
        var scaled = [v[0], v[1] * flicker];
        var _MathUtils$rotatePoin5 = MathUtils.rotatePoint(scaled[0], scaled[1], angleRad),
          _MathUtils$rotatePoin6 = _slicedToArray(_MathUtils$rotatePoin5, 2),
          rx = _MathUtils$rotatePoin6[0],
          ry = _MathUtils$rotatePoin6[1];
        return [_this5.x + rx, _this5.y + ry];
      });
    }
  }, {
    key: "getBottomPoints",
    value: function getBottomPoints() {
      var angleRad = MathUtils.degToRad(this.angle);
      var leftFoot = SHAPES.LANDER_LEG_LEFT[2];
      var rightFoot = SHAPES.LANDER_LEG_RIGHT[2];
      var _MathUtils$rotatePoin7 = MathUtils.rotatePoint(leftFoot[0], leftFoot[1], angleRad),
        _MathUtils$rotatePoin8 = _slicedToArray(_MathUtils$rotatePoin7, 2),
        lx = _MathUtils$rotatePoin8[0],
        ly = _MathUtils$rotatePoin8[1];
      var _MathUtils$rotatePoin9 = MathUtils.rotatePoint(rightFoot[0], rightFoot[1], angleRad),
        _MathUtils$rotatePoin0 = _slicedToArray(_MathUtils$rotatePoin9, 2),
        rx = _MathUtils$rotatePoin0[0],
        ry = _MathUtils$rotatePoin0[1];
      return [[this.x + lx, this.y + ly], [this.x + rx, this.y + ry]];
    }
  }, {
    key: "getWindowVertices",
    value: function getWindowVertices() {
      var _this6 = this;
      var angleRad = MathUtils.degToRad(this.angle);
      return SHAPES.LANDER_WINDOW.map(function (v) {
        var _MathUtils$rotatePoin1 = MathUtils.rotatePoint(v[0], v[1], angleRad),
          _MathUtils$rotatePoin10 = _slicedToArray(_MathUtils$rotatePoin1, 2),
          rx = _MathUtils$rotatePoin10[0],
          ry = _MathUtils$rotatePoin10[1];
        return [_this6.x + rx, _this6.y + ry];
      });
    }
  }]);
}();
var Terrain = function () {
  function Terrain() {
    _classCallCheck(this, Terrain);
    var data = generateTerrain();
    this.points = data.points;
    this.pads = data.pads;
    this.flags = [];
  }
  return _createClass(Terrain, [{
    key: "getHeightAt",
    value: function getHeightAt(worldX) {
      var step = CONFIG.WORLD_WIDTH / CONFIG.TERRAIN_POINTS;
      var idx = worldX / step;
      var i = Math.floor(idx);
      var frac = idx - i;
      var p1 = this.points[Math.min(i, this.points.length - 1)];
      var p2 = this.points[Math.min(i + 1, this.points.length - 1)];
      return p1.y + (p2.y - p1.y) * frac;
    }
  }, {
    key: "getSegmentsNear",
    value: function getSegmentsNear(worldX, range) {
      var segments = [];
      var step = CONFIG.WORLD_WIDTH / CONFIG.TERRAIN_POINTS;
      var startIdx = Math.max(0, Math.floor((worldX - range) / step));
      var endIdx = Math.min(this.points.length - 2, Math.ceil((worldX + range) / step));
      for (var i = startIdx; i <= endIdx; i++) {
        var p1 = this.points[i];
        var p2 = this.points[i + 1];
        segments.push([p1.x, p1.y, p2.x, p2.y]);
      }
      return segments;
    }
  }, {
    key: "getPadAt",
    value: function getPadAt(worldX) {
      var _iterator = _createForOfIteratorHelper(this.pads),
        _step;
      try {
        for (_iterator.s(); !(_step = _iterator.n()).done;) {
          var pad = _step.value;
          if (worldX >= pad.x && worldX <= pad.x + pad.width) {
            return pad;
          }
        }
      } catch (err) {
        _iterator.e(err);
      } finally {
        _iterator.f();
      }
      return null;
    }
  }, {
    key: "plantFlag",
    value: function plantFlag(x, y) {
      this.flags.push({
        x: x,
        y: y
      });
    }
  }, {
    key: "getVisiblePoints",
    value: function getVisiblePoints(cameraX, viewWidth) {
      var halfView = viewWidth / 2;
      var left = cameraX - halfView;
      var right = cameraX + halfView;
      return this.points.filter(function (p) {
        return p.x >= left && p.x <= right;
      });
    }
  }]);
}();
var Particle = function () {
  function Particle(x, y, vx, vy, lifetime, type) {
    _classCallCheck(this, Particle);
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.lifetime = lifetime;
    this.maxLifetime = lifetime;
    this.alive = true;
    this.type = type;
    this.alpha = 1;
    this.angle = Math.random() * Math.PI * 2;
    this.length = 2 + Math.random() * 4;
  }
  return _createClass(Particle, [{
    key: "update",
    value: function update(gravity) {
      this.x += this.vx;
      this.y += this.vy;
      if (this.type === 'explosion' || this.type === 'debris') {
        this.vy += gravity * 0.3;
      }
      this.lifetime -= CONFIG.FRAME_TIME;
      this.alpha = Math.max(0, this.lifetime / this.maxLifetime);
      if (this.lifetime <= 0) this.alive = false;
    }
  }], [{
    key: "createExplosion",
    value: function createExplosion(x, y, count, speed) {
      var particles = [];
      for (var i = 0; i < count; i++) {
        var angle = Math.random() * Math.PI * 2;
        var spd = speed * (0.3 + Math.random() * 0.7);
        particles.push(new Particle(x, y, Math.cos(angle) * spd, Math.sin(angle) * spd, 500 + Math.random() * 1000, 'explosion'));
      }
      for (var _i3 = 0; _i3 < 5; _i3++) {
        var _angle = Math.random() * Math.PI * 2;
        var _spd = speed * (0.5 + Math.random() * 0.5);
        particles.push(new Particle(x, y, Math.cos(_angle) * _spd, Math.sin(_angle) * _spd, 800 + Math.random() * 800, 'debris'));
      }
      return particles;
    }
  }, {
    key: "createDust",
    value: function createDust(x, y, count) {
      var particles = [];
      for (var i = 0; i < count; i++) {
        var angle = -Math.PI / 2 + (Math.random() - 0.5) * Math.PI;
        var spd = CONFIG.LANDING_PARTICLE_SPEED * (0.3 + Math.random() * 0.7);
        particles.push(new Particle(x + (Math.random() - 0.5) * 20, y, Math.cos(angle) * spd, Math.sin(angle) * spd, 300 + Math.random() * 500, 'dust'));
      }
      return particles;
    }
  }]);
}();
var CollisionSystem = {
  checkLanderTerrain: function checkLanderTerrain(lander, terrain) {
    if (!lander.alive || lander.landed) return {
      hit: false,
      result: 'none'
    };
    var bottomPoints = lander.getBottomPoints();
    var bodyVerts = lander.getVertices();
    var checkPoints = [].concat(_toConsumableArray(bottomPoints), _toConsumableArray(bodyVerts.slice(0, 4)));
    var _iterator2 = _createForOfIteratorHelper(checkPoints),
      _step2;
    try {
      for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
        var pt = _step2.value;
        var terrainY = terrain.getHeightAt(pt[0]);
        if (pt[1] >= terrainY) {
          var pad = terrain.getPadAt(lander.x);
          var vertSpeed = Math.abs(lander.vy);
          var horizSpeed = Math.abs(lander.vx);
          var angleDeg = Math.abs(lander.angle);
          if (vertSpeed > CONFIG.CRASH_VERT_SPEED || horizSpeed > CONFIG.CRASH_HORIZ_SPEED || angleDeg > CONFIG.LANDING_ANGLE_TOLERANCE) {
            return {
              hit: true,
              landed: false,
              pad: null,
              result: 'crash'
            };
          }
          if (!pad) {
            return {
              hit: true,
              landed: false,
              pad: null,
              result: 'crash'
            };
          }
          if (vertSpeed > CONFIG.HARD_VERT_SPEED) {
            return {
              hit: true,
              landed: true,
              pad: pad,
              result: 'hard'
            };
          }
          return {
            hit: true,
            landed: true,
            pad: pad,
            result: 'good'
          };
        }
      }
    } catch (err) {
      _iterator2.e(err);
    } finally {
      _iterator2.f();
    }
    return {
      hit: false,
      result: 'none'
    };
  }
};
var Renderer = function () {
  function Renderer(canvas) {
    _classCallCheck(this, Renderer);
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    this.canvas.width = CONFIG.WIDTH;
    this.canvas.height = CONFIG.HEIGHT;
    this.persistCanvas = document.createElement('canvas');
    this.persistCanvas.width = CONFIG.WIDTH;
    this.persistCanvas.height = CONFIG.HEIGHT;
    this.persistCtx = this.persistCanvas.getContext('2d');
    this.vignetteCanvas = document.createElement('canvas');
    this.vignetteCanvas.width = CONFIG.WIDTH;
    this.vignetteCanvas.height = CONFIG.HEIGHT;
    this.createVignette();
    this.frameCount = 0;
  }
  return _createClass(Renderer, [{
    key: "createVignette",
    value: function createVignette() {
      var ctx = this.vignetteCanvas.getContext('2d');
      var cx = CONFIG.WIDTH / 2;
      var cy = CONFIG.HEIGHT / 2;
      var outerRadius = Math.sqrt(cx * cx + cy * cy);
      var gradient = ctx.createRadialGradient(cx, cy, outerRadius * 0.35, cx, cy, outerRadius);
      gradient.addColorStop(0, 'rgba(0,0,0,0)');
      gradient.addColorStop(0.7, 'rgba(0,0,0,0)');
      gradient.addColorStop(1, "rgba(0,0,0,".concat(CONFIG.VIGNETTE_STRENGTH, ")"));
      ctx.fillStyle = gradient;
      ctx.fillRect(0, 0, CONFIG.WIDTH, CONFIG.HEIGHT);
    }
  }, {
    key: "worldToScreen",
    value: function worldToScreen(wx, wy, camX, camY, zoom) {
      var sx = (wx - camX) * zoom + CONFIG.WIDTH / 2;
      var sy = (wy - camY) * zoom + CONFIG.HEIGHT / 2;
      return [sx, sy];
    }
  }, {
    key: "render",
    value: function render(gameState) {
      this.frameCount++;
      var ctx = this.ctx;
      var pctx = this.persistCtx;
      pctx.globalCompositeOperation = 'source-over';
      pctx.fillStyle = "rgba(0,0,0,".concat(CONFIG.PHOSPHOR_ALPHA, ")");
      pctx.fillRect(0, 0, CONFIG.WIDTH, CONFIG.HEIGHT);
      ctx.fillStyle = '#000000';
      ctx.fillRect(0, 0, CONFIG.WIDTH, CONFIG.HEIGHT);
      this.drawWorld(ctx, gameState);
      pctx.globalCompositeOperation = 'screen';
      pctx.globalAlpha = 0.5;
      pctx.drawImage(this.canvas, 0, 0);
      pctx.globalAlpha = 1.0;
      pctx.globalCompositeOperation = 'source-over';
      ctx.globalCompositeOperation = 'lighter';
      ctx.globalAlpha = 0.35;
      ctx.drawImage(this.persistCanvas, 0, 0);
      ctx.globalAlpha = 1.0;
      ctx.globalCompositeOperation = 'source-over';
      this.drawWorld(ctx, gameState);
      ctx.drawImage(this.vignetteCanvas, 0, 0);
      if (gameState.state === 'attract' || gameState.state === 'missionSelect') {
        this.drawAttractScreen(ctx, gameState);
      } else if (gameState.state === 'gameOver') {
        this.drawHUD(ctx, gameState);
        this.drawGameOver(ctx, gameState);
      } else {
        this.drawHUD(ctx, gameState);
        if (gameState.landingResult) {
          this.drawLandingResult(ctx, gameState);
        }
      }
    }
  }, {
    key: "drawWorld",
    value: function drawWorld(ctx, gameState) {
      var cam = gameState.camera;
      if (!cam) return;
      this.drawStars(ctx, cam);
      if (gameState.terrain) {
        this.drawTerrain(ctx, gameState.terrain, cam);
        this.drawPads(ctx, gameState.terrain, cam);
        this.drawFlags(ctx, gameState.terrain, cam);
      }
      if (gameState.lander && gameState.lander.alive) {
        this.drawLander(ctx, gameState.lander, cam);
      }
      if (gameState.particles) {
        this.drawParticles(ctx, gameState.particles, cam);
      }
    }
  }, {
    key: "drawStars",
    value: function drawStars(ctx, cam) {
      ctx.save();
      ctx.fillStyle = CONFIG.STROKE_COLOR;
      var parallax = 0.02;
      for (var i = 0; i < 80; i++) {
        var baseX = (i * 7919 + 1000) % CONFIG.WIDTH;
        var baseY = (i * 6271 + 500) % (CONFIG.HEIGHT * 0.85);
        var sx = baseX - cam.x * parallax % CONFIG.WIDTH;
        var sy = baseY - cam.y * parallax % CONFIG.HEIGHT;
        var wrappedX = (sx % CONFIG.WIDTH + CONFIG.WIDTH) % CONFIG.WIDTH;
        var wrappedY = (sy % CONFIG.HEIGHT + CONFIG.HEIGHT) % CONFIG.HEIGHT;
        var brightness = 0.3 + i * 3571 % 7 / 10;
        ctx.globalAlpha = brightness;
        var size = i * 2731 % 3 === 0 ? 2 : 1;
        ctx.fillRect(wrappedX, wrappedY, size, size);
      }
      ctx.restore();
    }
  }, {
    key: "drawTerrain",
    value: function drawTerrain(ctx, terrain, cam) {
      ctx.save();
      ctx.strokeStyle = CONFIG.TERRAIN_COLOR;
      ctx.lineWidth = 1.5;
      ctx.shadowBlur = 6;
      ctx.shadowColor = CONFIG.TERRAIN_COLOR;
      ctx.lineJoin = 'round';
      ctx.beginPath();
      var started = false;
      var _iterator3 = _createForOfIteratorHelper(terrain.points),
        _step3;
      try {
        for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
          var pt = _step3.value;
          var _this$worldToScreen = this.worldToScreen(pt.x, pt.y, cam.x, cam.y, cam.zoom),
            _this$worldToScreen2 = _slicedToArray(_this$worldToScreen, 2),
            sx = _this$worldToScreen2[0],
            sy = _this$worldToScreen2[1];
          if (sx >= -50 && sx <= CONFIG.WIDTH + 50) {
            if (!started) {
              ctx.moveTo(sx, sy);
              started = true;
            } else {
              ctx.lineTo(sx, sy);
            }
          } else if (started) {
            ctx.lineTo(sx, sy);
          }
        }
      } catch (err) {
        _iterator3.e(err);
      } finally {
        _iterator3.f();
      }
      ctx.stroke();
      ctx.restore();
    }
  }, {
    key: "drawPads",
    value: function drawPads(ctx, terrain, cam) {
      var _iterator4 = _createForOfIteratorHelper(terrain.pads),
        _step4;
      try {
        for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
          var pad = _step4.value;
          var padCenterX = pad.x + pad.width / 2;
          var _this$worldToScreen3 = this.worldToScreen(padCenterX, pad.y, cam.x, cam.y, cam.zoom),
            _this$worldToScreen4 = _slicedToArray(_this$worldToScreen3, 2),
            sx = _this$worldToScreen4[0],
            sy = _this$worldToScreen4[1];
          var halfW = pad.width / 2 * cam.zoom;
          ctx.save();
          ctx.strokeStyle = CONFIG.PAD_COLOR;
          ctx.lineWidth = 2;
          ctx.shadowBlur = 8;
          ctx.shadowColor = CONFIG.PAD_COLOR;
          ctx.beginPath();
          ctx.moveTo(sx - halfW, sy);
          ctx.lineTo(sx + halfW, sy);
          ctx.stroke();
          ctx.restore();
          var blink = Math.floor(this.frameCount / 20) % 2 === 0;
          if (blink) {
            var label = pad.multiplier + 'X';
            var labelScale = MathUtils.clamp(cam.zoom * 8, 1, 3);
            var labelW = this.measureText(label, labelScale);
            this.drawText(ctx, label, sx - labelW / 2, sy + 10 + labelScale * 8, labelScale, CONFIG.PAD_COLOR);
          }
        }
      } catch (err) {
        _iterator4.e(err);
      } finally {
        _iterator4.f();
      }
    }
  }, {
    key: "drawFlags",
    value: function drawFlags(ctx, terrain, cam) {
      var _iterator5 = _createForOfIteratorHelper(terrain.flags),
        _step5;
      try {
        for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
          var flag = _step5.value;
          var _this$worldToScreen5 = this.worldToScreen(flag.x, flag.y, cam.x, cam.y, cam.zoom),
            _this$worldToScreen6 = _slicedToArray(_this$worldToScreen5, 2),
            sx = _this$worldToScreen6[0],
            sy = _this$worldToScreen6[1];
          var scale = cam.zoom;
          ctx.save();
          ctx.strokeStyle = CONFIG.STROKE_COLOR;
          ctx.lineWidth = 1;
          ctx.shadowBlur = 4;
          ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
          ctx.beginPath();
          ctx.moveTo(sx, sy);
          ctx.lineTo(sx, sy - CONFIG.FLAG_HEIGHT * scale);
          ctx.stroke();
          ctx.beginPath();
          ctx.moveTo(sx, sy - CONFIG.FLAG_HEIGHT * scale);
          ctx.lineTo(sx + 8 * scale, sy - (CONFIG.FLAG_HEIGHT - 3) * scale);
          ctx.lineTo(sx, sy - (CONFIG.FLAG_HEIGHT - 6) * scale);
          ctx.stroke();
          ctx.restore();
        }
      } catch (err) {
        _iterator5.e(err);
      } finally {
        _iterator5.f();
      }
    }
  }, {
    key: "drawLander",
    value: function drawLander(ctx, lander, cam) {
      var _this7 = this;
      var bodyVerts = lander.getVertices();
      var screenBody = bodyVerts.map(function (v) {
        return _this7.worldToScreen(v[0], v[1], cam.x, cam.y, cam.zoom);
      });
      this.drawPolygon(ctx, screenBody, true);
      var legs = lander.getLegVertices();
      var screenLeftLeg = legs.left.map(function (v) {
        return _this7.worldToScreen(v[0], v[1], cam.x, cam.y, cam.zoom);
      });
      var screenRightLeg = legs.right.map(function (v) {
        return _this7.worldToScreen(v[0], v[1], cam.x, cam.y, cam.zoom);
      });
      this.drawPolyline(ctx, screenLeftLeg);
      this.drawPolyline(ctx, screenRightLeg);
      var windowVerts = lander.getWindowVertices();
      var screenWindow = windowVerts.map(function (v) {
        return _this7.worldToScreen(v[0], v[1], cam.x, cam.y, cam.zoom);
      });
      this.drawPolygon(ctx, screenWindow, true);
      var flameVerts = lander.getFlameVertices();
      if (flameVerts && Math.random() > 0.2) {
        var screenFlame = flameVerts.map(function (v) {
          return _this7.worldToScreen(v[0], v[1], cam.x, cam.y, cam.zoom);
        });
        ctx.save();
        ctx.strokeStyle = CONFIG.GLOW_COLOR;
        ctx.lineWidth = 1.5;
        ctx.shadowBlur = 12;
        ctx.shadowColor = CONFIG.GLOW_COLOR;
        ctx.beginPath();
        ctx.moveTo(screenFlame[0][0], screenFlame[0][1]);
        for (var i = 1; i < screenFlame.length; i++) {
          ctx.lineTo(screenFlame[i][0], screenFlame[i][1]);
        }
        ctx.closePath();
        ctx.stroke();
        ctx.restore();
      }
    }
  }, {
    key: "drawPolygon",
    value: function drawPolygon(ctx, vertices, close) {
      if (!vertices || vertices.length < 2) return;
      ctx.save();
      ctx.strokeStyle = CONFIG.STROKE_COLOR;
      ctx.lineWidth = 1.5;
      ctx.lineJoin = 'round';
      ctx.lineCap = 'round';
      ctx.shadowBlur = 8;
      ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
      ctx.beginPath();
      ctx.moveTo(vertices[0][0], vertices[0][1]);
      for (var i = 1; i < vertices.length; i++) {
        ctx.lineTo(vertices[i][0], vertices[i][1]);
      }
      if (close) ctx.closePath();
      ctx.stroke();
      ctx.restore();
    }
  }, {
    key: "drawPolyline",
    value: function drawPolyline(ctx, vertices) {
      this.drawPolygon(ctx, vertices, false);
    }
  }, {
    key: "drawParticles",
    value: function drawParticles(ctx, particles, cam) {
      ctx.save();
      var _iterator6 = _createForOfIteratorHelper(particles),
        _step6;
      try {
        for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
          var p = _step6.value;
          if (!p.alive || p.alpha <= 0) continue;
          var _this$worldToScreen7 = this.worldToScreen(p.x, p.y, cam.x, cam.y, cam.zoom),
            _this$worldToScreen8 = _slicedToArray(_this$worldToScreen7, 2),
            sx = _this$worldToScreen8[0],
            sy = _this$worldToScreen8[1];
          if (sx < -10 || sx > CONFIG.WIDTH + 10 || sy < -10 || sy > CONFIG.HEIGHT + 10) continue;
          ctx.globalAlpha = p.alpha;
          if (p.type === 'debris') {
            var debrisIdx = Math.floor(p.angle / (Math.PI * 2) * SHAPES.DEBRIS.length) % SHAPES.DEBRIS.length;
            var debris = SHAPES.DEBRIS[Math.abs(debrisIdx)];
            var s = cam.zoom;
            ctx.strokeStyle = CONFIG.STROKE_COLOR;
            ctx.lineWidth = 1;
            ctx.shadowBlur = 4;
            ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
            ctx.beginPath();
            ctx.moveTo(sx + debris[0][0] * s, sy + debris[0][1] * s);
            ctx.lineTo(sx + debris[1][0] * s, sy + debris[1][1] * s);
            ctx.stroke();
          } else {
            ctx.fillStyle = CONFIG.STROKE_COLOR;
            ctx.shadowBlur = 4;
            ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
            ctx.beginPath();
            ctx.arc(sx, sy, Math.max(1, 1.5 * cam.zoom), 0, Math.PI * 2);
            ctx.fill();
          }
        }
      } catch (err) {
        _iterator6.e(err);
      } finally {
        _iterator6.f();
      }
      ctx.globalAlpha = 1;
      ctx.restore();
    }
  }, {
    key: "drawText",
    value: function drawText(ctx, text, x, y, scale, color) {
      scale = scale || 1;
      color = color || CONFIG.STROKE_COLOR;
      var str = text.toUpperCase();
      var charWidth = 5;
      var spacing = 1;
      var cursorX = x;
      ctx.save();
      ctx.strokeStyle = color;
      ctx.lineWidth = Math.min(1.2 * scale, 3);
      ctx.lineJoin = 'round';
      ctx.lineCap = 'round';
      ctx.shadowBlur = 6;
      ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
      for (var i = 0; i < str.length; i++) {
        var glyph = SHAPES.FONT[str[i]];
        if (glyph) {
          var _iterator7 = _createForOfIteratorHelper(glyph),
            _step7;
          try {
            for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
              var stroke = _step7.value;
              if (stroke.length < 2) continue;
              ctx.beginPath();
              ctx.moveTo(cursorX + stroke[0][0] * scale, y + stroke[0][1] * scale);
              for (var p = 1; p < stroke.length; p++) {
                ctx.lineTo(cursorX + stroke[p][0] * scale, y + stroke[p][1] * scale);
              }
              ctx.stroke();
            }
          } catch (err) {
            _iterator7.e(err);
          } finally {
            _iterator7.f();
          }
        }
        cursorX += (charWidth + spacing) * scale;
      }
      ctx.restore();
    }
  }, {
    key: "measureText",
    value: function measureText(text, scale) {
      scale = scale || 1;
      return text.length * 6 * scale - scale;
    }
  }, {
    key: "drawCenteredText",
    value: function drawCenteredText(ctx, text, y, scale, color) {
      var w = this.measureText(text, scale);
      this.drawText(ctx, text, (CONFIG.WIDTH - w) / 2, y, scale, color);
    }
  }, {
    key: "drawRightText",
    value: function drawRightText(ctx, text, x, y, scale, color) {
      var w = this.measureText(text, scale);
      this.drawText(ctx, text, x - w, y, scale, color);
    }
  }, {
    key: "drawHUD",
    value: function drawHUD(ctx, gameState) {
      var s = gameState;
      var hudColor = CONFIG.HUD_COLOR;
      this.drawText(ctx, 'SCORE ' + String(s.score || 0).padStart(6, '0'), 20, 20, 2, hudColor);
      var mins = Math.floor((s.time || 0) / 60);
      var secs = Math.floor((s.time || 0) % 60);
      var timeStr = String(mins).padStart(2, '0') + ':' + String(secs).padStart(2, '0');
      this.drawCenteredText(ctx, 'TIME ' + timeStr, 20, 2, hudColor);
      this.drawRightText(ctx, 'FUEL', CONFIG.WIDTH - 30, 20, 2, hudColor);
      var fuelPct = (s.fuel || 0) / CONFIG.FUEL_MAX;
      var barWidth = 150;
      var barHeight = 10;
      var barX = CONFIG.WIDTH - 30 - barWidth;
      var barY = 42;
      ctx.save();
      ctx.strokeStyle = hudColor;
      ctx.lineWidth = 1;
      ctx.shadowBlur = 4;
      ctx.shadowColor = hudColor;
      ctx.strokeRect(barX, barY, barWidth, barHeight);
      var fillColor = fuelPct < 0.2 ? '#ff4444' : hudColor;
      ctx.fillStyle = fillColor;
      ctx.shadowColor = fillColor;
      ctx.fillRect(barX + 1, barY + 1, (barWidth - 2) * fuelPct, barHeight - 2);
      ctx.restore();
      var alt = Math.max(0, Math.floor(s.altitude || 0));
      this.drawText(ctx, 'ALTITUDE ' + String(alt), 20, CONFIG.HEIGHT - 80, 1.5, hudColor);
      var hSpd = Math.abs(s.horizontalSpeed || 0).toFixed(1);
      var hDir = (s.horizontalSpeed || 0) >= 0 ? '>' : '<';
      this.drawText(ctx, 'HORIZONTAL SPEED ' + hDir + hSpd, 20, CONFIG.HEIGHT - 55, 1.5, hudColor);
      var vSpd = Math.abs(s.verticalSpeed || 0).toFixed(1);
      var vDir = (s.verticalSpeed || 0) >= 0 ? 'V' : ' ';
      this.drawText(ctx, 'VERTICAL SPEED ' + vDir + vSpd, 20, CONFIG.HEIGHT - 30, 1.5, hudColor);
      this.drawCenteredText(ctx, s.missionName || '', 50, 1.5, hudColor);
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen(ctx, gameState) {
      this.drawCenteredText(ctx, 'LUNAR LANDER', 120, 6);
      this.drawCenteredText(ctx, '1979 ATARI', 195, 2);
      if (gameState.state === 'missionSelect') {
        this.drawCenteredText(ctx, 'SELECT MISSION', 280, 2.5);
        var missions = CONFIG.MISSION_NAMES;
        for (var i = 0; i < missions.length; i++) {
          var isSelected = i === (gameState.selectedMission || 0);
          var y = 340 + i * 50;
          var color = isSelected ? CONFIG.STROKE_COLOR : CONFIG.DIM_GLOW_COLOR;
          if (isSelected && Math.floor(this.frameCount / 15) % 2 === 0) {
            this.drawCenteredText(ctx, '> ' + missions[i] + ' <', y, 2.5, color);
          } else {
            this.drawCenteredText(ctx, missions[i], y, isSelected ? 2.5 : 2, color);
          }
        }
        this.drawCenteredText(ctx, 'PRESS ENTER TO BEGIN', 570, 2);
      } else {
        this.drawCenteredText(ctx, 'ARROWS  ROTATE', 340, 1.5);
        this.drawCenteredText(ctx, 'UP  THRUST', 365, 1.5);
        this.drawCenteredText(ctx, 'SPACE  ABORT', 390, 1.5);
        this.drawCenteredText(ctx, 'ENTER  START', 415, 1.5);
        if (Math.floor(this.frameCount / 30) % 2 === 0) {
          this.drawCenteredText(ctx, 'INSERT COIN', 490, 3);
        }
        this.drawCenteredText(ctx, 'PUSH START', 560, 2);
      }
    }
  }, {
    key: "drawLandingResult",
    value: function drawLandingResult(ctx, gameState) {
      var result = gameState.landingResult;
      if (!result) return;
      var text = '';
      var color = CONFIG.STROKE_COLOR;
      if (result === 'good') {
        text = 'GOOD LANDING!';
        color = CONFIG.TERRAIN_COLOR;
      } else if (result === 'hard') {
        text = 'HARD LANDING';
        color = '#ffaa44';
      }
      if (text) {
        this.drawCenteredText(ctx, text, CONFIG.HEIGHT / 2 - 30, 4, color);
        if (gameState.landingScore) {
          this.drawCenteredText(ctx, String(gameState.landingScore) + ' POINTS', CONFIG.HEIGHT / 2 + 30, 2.5, color);
        }
      }
    }
  }, {
    key: "drawGameOver",
    value: function drawGameOver(ctx, gameState) {
      this.drawCenteredText(ctx, 'GAME OVER', CONFIG.HEIGHT / 2 - 50, 5);
      this.drawCenteredText(ctx, 'FINAL SCORE ' + String(gameState.score || 0), CONFIG.HEIGHT / 2 + 20, 2.5);
    }
  }]);
}();
var Game = function () {
  function Game(canvas) {
    _classCallCheck(this, Game);
    this.renderer = new Renderer(canvas);
    this.input = new InputHandler();
    this.sound = new SoundEngine();
    this.state = 'attract';
    this.lander = null;
    this.terrain = null;
    this.particles = [];
    this.camera = {
      x: 0,
      y: 0,
      zoom: CONFIG.ZOOM_MIN,
      targetZoom: CONFIG.ZOOM_MIN
    };
    this.score = 0;
    this.highScore = parseInt(localStorage.getItem('lunarlander_highscore')) || 0;
    this.fuel = CONFIG.FUEL_MAX;
    this.mission = 0;
    this.selectedMission = 0;
    this.time = 0;
    this.landingResult = null;
    this.landingScore = 0;
    this.resultTimer = 0;
    this.gameOverTimer = 0;
    this.respawnTimer = 0;
    this.lowFuelTimer = 0;
    this.attractCameraX = 0;
    this.attractTerrain = new Terrain();
  }
  return _createClass(Game, [{
    key: "getMissionGravity",
    value: function getMissionGravity() {
      switch (this.mission) {
        case 0:
          return CONFIG.GRAVITY_TRAINING;
        case 1:
          return CONFIG.GRAVITY_CADET;
        case 2:
          return CONFIG.GRAVITY_PRIME;
        case 3:
          return CONFIG.GRAVITY_COMMAND;
        default:
          return CONFIG.GRAVITY_CADET;
      }
    }
  }, {
    key: "getMissionHasFriction",
    value: function getMissionHasFriction() {
      return this.mission === 0;
    }
  }, {
    key: "getMissionMomentumRotation",
    value: function getMissionMomentumRotation() {
      return this.mission === 3;
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.mission = this.selectedMission;
      this.terrain = new Terrain();
      this.score = 0;
      this.fuel = CONFIG.FUEL_MAX;
      this.time = 0;
      this.particles = [];
      this.landingResult = null;
      this.spawnLander();
      this.state = 'playing';
    }
  }, {
    key: "spawnLander",
    value: function spawnLander() {
      this.lander = new Lander(CONFIG.WORLD_WIDTH / 2, 200);
      this.lander.fuel = this.fuel;
      this.lander.vx = (Math.random() - 0.5) * 2;
      this.camera.x = this.lander.x;
      var terrainY = this.terrain.getHeightAt(this.lander.x);
      this.camera.y = (this.lander.y + terrainY) / 2;
      this.camera.zoom = CONFIG.ZOOM_MIN;
      this.camera.targetZoom = CONFIG.ZOOM_MIN;
    }
  }, {
    key: "update",
    value: function update() {
      switch (this.state) {
        case 'attract':
          this.updateAttract();
          break;
        case 'missionSelect':
          this.updateMissionSelect();
          break;
        case 'playing':
          this.updatePlaying();
          break;
        case 'landing':
          this.updateLanding();
          break;
        case 'crash':
          this.updateCrash();
          break;
        case 'gameOver':
          this.updateGameOver();
          break;
      }
      this.input.update();
    }
  }, {
    key: "updateAttract",
    value: function updateAttract() {
      this.attractCameraX += 0.5;
      if (this.attractCameraX > CONFIG.WORLD_WIDTH) this.attractCameraX = 0;
      if (this.input.isStart()) {
        this.sound.init();
        this.state = 'missionSelect';
      }
    }
  }, {
    key: "updateMissionSelect",
    value: function updateMissionSelect() {
      if (this.input.justPressed('ArrowUp') || this.input.justPressed('w') || this.input.justPressed('W')) {
        this.selectedMission = (this.selectedMission - 1 + 4) % 4;
        this.sound.missionSelect();
      }
      if (this.input.justPressed('ArrowDown') || this.input.justPressed('s') || this.input.justPressed('S')) {
        this.selectedMission = (this.selectedMission + 1) % 4;
        this.sound.missionSelect();
      }
      if (this.input.isStart()) {
        this.startGame();
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying() {
      var lander = this.lander;
      if (!lander || !lander.alive) return;
      if (!lander.aborting) {
        if (this.input.isLeft()) {
          lander.angle -= CONFIG.LANDER_ROTATION_SPEED;
        }
        if (this.input.isRight()) {
          lander.angle += CONFIG.LANDER_ROTATION_SPEED;
        }
        lander.thrusting = this.input.isThrust();
        if (this.input.isAbort()) {
          if (lander.startAbort()) {
            this.sound.abortWarning();
          }
        }
      }
      if (lander.thrusting && lander.fuel > 0) {
        this.sound.thrustOn();
      } else {
        this.sound.thrustOff();
      }
      var gravity = this.getMissionGravity();
      lander.update(gravity, this.getMissionHasFriction(), this.getMissionMomentumRotation());
      this.fuel = lander.fuel;
      this.updateParticles(gravity);
      this.time += CONFIG.FRAME_TIME / 1000;
      if (lander.fuel > 0 && lander.fuel < CONFIG.FUEL_LOW_THRESHOLD) {
        this.lowFuelTimer -= CONFIG.FRAME_TIME;
        if (this.lowFuelTimer <= 0) {
          this.sound.lowFuelBeep();
          this.lowFuelTimer = CONFIG.LOW_FUEL_BEEP_INTERVAL;
        }
      }
      var collision = CollisionSystem.checkLanderTerrain(lander, this.terrain);
      if (collision.hit) {
        this.sound.thrustOff();
        if (collision.result === 'crash') {
          this.handleCrash();
        } else if (collision.result === 'good' || collision.result === 'hard') {
          this.handleLanding(collision);
        }
      }
      this.updateCamera();
      if (lander.y > CONFIG.WORLD_HEIGHT + 500) {
        this.handleCrash();
      }
    }
  }, {
    key: "handleLanding",
    value: function handleLanding(collision) {
      var _this$particles;
      var lander = this.lander;
      lander.landed = true;
      lander.thrusting = false;
      lander.vx = 0;
      lander.vy = 0;
      var baseScore = collision.result === 'good' ? CONFIG.SCORE_GOOD_LANDING : CONFIG.SCORE_HARD_LANDING;
      var multiplier = collision.pad ? collision.pad.multiplier : 1;
      var points = baseScore * multiplier;
      this.score += points;
      this.landingResult = collision.result;
      this.landingScore = points;
      this.resultTimer = CONFIG.RESPAWN_DELAY;
      this.state = 'landing';
      if (collision.result === 'good') {
        this.sound.goodLanding();
        this.fuel = Math.min(lander.fuel + CONFIG.FUEL_GOOD_LANDING_BONUS, CONFIG.FUEL_MAX);
        this.terrain.plantFlag(lander.x, this.terrain.getHeightAt(lander.x));
      } else {
        this.sound.hardLanding();
      }
      _callSpread((_this$particles = this.particles).push, _this$particles, _toConsumableArray(Particle.createDust(lander.x, lander.y + 10, CONFIG.LANDING_PARTICLE_COUNT)));
    }
  }, {
    key: "handleCrash",
    value: function handleCrash() {
      var _this$particles2;
      var lander = this.lander;
      lander.alive = false;
      lander.thrusting = false;
      this.score += CONFIG.SCORE_CRASH;
      this.landingResult = 'crash';
      this.landingScore = CONFIG.SCORE_CRASH;
      this.state = 'crash';
      this.resultTimer = CONFIG.RESPAWN_DELAY;
      _callSpread((_this$particles2 = this.particles).push, _this$particles2, _toConsumableArray(Particle.createExplosion(lander.x, lander.y, CONFIG.EXPLOSION_PARTICLE_COUNT, CONFIG.EXPLOSION_PARTICLE_SPEED)));
      this.sound.crash();
    }
  }, {
    key: "updateLanding",
    value: function updateLanding() {
      this.resultTimer -= CONFIG.FRAME_TIME;
      this.updateParticles(this.getMissionGravity());
      if (this.resultTimer <= 0) {
        this.landingResult = null;
        if (this.fuel <= 0) {
          this.state = 'gameOver';
          this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
          if (this.score > this.highScore) {
            this.highScore = this.score;
            localStorage.setItem('lunarlander_highscore', this.highScore);
          }
        } else {
          this.spawnLander();
          this.state = 'playing';
        }
      }
    }
  }, {
    key: "updateCrash",
    value: function updateCrash() {
      this.resultTimer -= CONFIG.FRAME_TIME;
      this.updateParticles(this.getMissionGravity());
      if (this.resultTimer <= 0) {
        this.landingResult = null;
        if (this.fuel <= 0) {
          this.state = 'gameOver';
          this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
          if (this.score > this.highScore) {
            this.highScore = this.score;
            localStorage.setItem('lunarlander_highscore', this.highScore);
          }
        } else {
          this.spawnLander();
          this.state = 'playing';
        }
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver() {
      this.gameOverTimer -= CONFIG.FRAME_TIME;
      this.updateParticles(this.getMissionGravity());
      if (this.gameOverTimer <= 0) {
        this.state = 'attract';
        this.attractTerrain = new Terrain();
      }
    }
  }, {
    key: "updateParticles",
    value: function updateParticles(gravity) {
      var _iterator8 = _createForOfIteratorHelper(this.particles),
        _step8;
      try {
        for (_iterator8.s(); !(_step8 = _iterator8.n()).done;) {
          var p = _step8.value;
          p.update(gravity);
        }
      } catch (err) {
        _iterator8.e(err);
      } finally {
        _iterator8.f();
      }
      this.particles = this.particles.filter(function (p) {
        return p.alive;
      });
    }
  }, {
    key: "updateCamera",
    value: function updateCamera() {
      if (!this.lander) return;
      var targetX = this.lander.x;
      var altitude = this.lander.getAltitude(this.terrain.getHeightAt(this.lander.x));
      var t = MathUtils.clamp(MathUtils.inverseLerp(CONFIG.ZOOM_ALT_HIGH, CONFIG.ZOOM_ALT_LOW, altitude), 0, 1);
      var smoothT = MathUtils.smoothstep(0, 1, t);
      this.camera.targetZoom = MathUtils.lerp(CONFIG.ZOOM_MIN, CONFIG.ZOOM_MAX, smoothT);
      var terrainY = this.terrain.getHeightAt(this.lander.x);
      var midpointY = (this.lander.y + terrainY) / 2;
      var targetY = MathUtils.lerp(midpointY, this.lander.y, smoothT);
      this.camera.x += (targetX - this.camera.x) * 0.08;
      this.camera.y += (targetY - this.camera.y) * 0.08;
      this.camera.zoom += (this.camera.targetZoom - this.camera.zoom) * CONFIG.ZOOM_LERP_SPEED;
    }
  }, {
    key: "getState",
    value: function getState() {
      if (this.state === 'attract' || this.state === 'missionSelect') {
        return {
          state: this.state,
          terrain: this.attractTerrain,
          lander: null,
          particles: [],
          camera: {
            x: this.attractCameraX,
            y: CONFIG.WORLD_HEIGHT * 0.65,
            zoom: CONFIG.ZOOM_MIN * 1.5
          },
          score: this.highScore,
          highScore: this.highScore,
          selectedMission: this.selectedMission,
          fuel: CONFIG.FUEL_MAX,
          time: 0,
          altitude: 0,
          horizontalSpeed: 0,
          verticalSpeed: 0,
          missionName: CONFIG.MISSION_NAMES[this.selectedMission],
          landingResult: null,
          landingScore: 0
        };
      }
      return {
        state: this.state,
        lander: this.lander,
        terrain: this.terrain,
        particles: this.particles,
        camera: this.camera,
        score: this.score,
        highScore: this.highScore,
        fuel: this.fuel,
        fuelMax: CONFIG.FUEL_MAX,
        mission: this.mission,
        missionName: CONFIG.MISSION_NAMES[this.mission],
        time: this.time,
        altitude: this.lander ? this.lander.getAltitude(this.terrain.getHeightAt(this.lander.x)) : 0,
        horizontalSpeed: this.lander ? this.lander.vx : 0,
        verticalSpeed: this.lander ? this.lander.vy : 0,
        landingResult: this.landingResult,
        landingScore: this.landingScore
      };
    }
  }, {
    key: "render",
    value: function render() {
      this.renderer.render(this.getState());
    }
  }]);
}();
var canvas = document.getElementById('gameCanvas');
var game = new Game(canvas);
var lastTime = performance.now();
var accumulator = 0;
function gameLoop(timestamp) {
  var delta = timestamp - lastTime;
  lastTime = timestamp;
  if (delta > CONFIG.MAX_DELTA) delta = CONFIG.MAX_DELTA;
  accumulator += delta;
  while (accumulator >= CONFIG.FRAME_TIME) {
    game.update();
    accumulator -= CONFIG.FRAME_TIME;
  }
  game.render();
  requestAnimationFrame(gameLoop);
}
requestAnimationFrame(gameLoop);
