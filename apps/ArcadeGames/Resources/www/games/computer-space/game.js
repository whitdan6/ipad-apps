'use strict';
function _callSpread(a, e, l) { return a.apply(e, l); }
function _toConsumableArray(t) { var m = _iterableToArray(t); return m === t ? _arrayLikeToArray(t) : m || _unsupportedIterableToArray(t) || _nonIterableSpread(); }
function _nonIterableSpread() { throw new TypeError("Invalid attempt to spread non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); }
function _iterableToArray(r) { var e = "undefined" != typeof Symbol && r[Symbol.iterator] || r["@@iterator"]; if (Array.isArray(r) && (null == e || e === ("undefined" != typeof Symbol && [][Symbol.iterator]) || e === []["@@iterator"])) return r; if (null != e) { for (var t, o = [], a = e.call(r); !(t = a.next()).done;) o.push(t.value); return o; } }
function _createForOfIteratorHelper(e, t) { var _n = "undefined" != typeof Symbol && e[Symbol.iterator] || e["@@iterator"]; if (!_n) { if (Array.isArray(e) || (_n = _unsupportedIterableToArray(e)) || t && e && "number" == typeof e.length) { _n && (e = _n); var o = 0, F = function F() {}; return { s: F, n: function n() { return o >= e.length ? { done: !0 } : { done: !1, value: e[o++] }; }, e: function e(r) { throw r; }, f: F }; } throw new TypeError("Invalid attempt to iterate non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); } var a, i, u = !0; return { s: function s() { _n = _n.call(e); }, n: function n() { u = !0; var r = _n.next(); return r.done ? { done: !0 } : { value: r.value, done: u = !1 }; }, e: function e(r) { a = !0, i = r; }, f: function f() { try { if (!u) { var r = _n["return"]; if (null != r && (r = r.call(_n), Object(r) !== r)) throw TypeError("iterator result is not an object"); } } finally { if (a) throw i; } } }; }
function _unsupportedIterableToArray(t, e) { if (t) { if ("string" == typeof t) return _arrayLikeToArray(t, e); var o = {}.toString.call(t).slice(8, -1); return "Object" === o && t.constructor && (o = t.constructor.name), "Map" === o || "Set" === o ? Array.from(t) : "Arguments" === o || /^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(o) ? _arrayLikeToArray(t, e) : void 0; } }
function _arrayLikeToArray(r, a) { (null == a || a > r.length) && (a = r.length); for (var e = 0, n = Array(a); e < a; e++) n[e] = r[e]; return n; }
function _inherits(t, r) { if ("function" != typeof r && null !== r) throw new TypeError("Super expression must either be null or a function"); t.prototype = Object.create(r && r.prototype, { constructor: { value: t, writable: !0, configurable: !0 } }), Object.defineProperty(t, "prototype", { writable: !1 }), r && _setPrototypeOf(t, r); }
function _setPrototypeOf(t, e) { return _setPrototypeOf = Object.setPrototypeOf ? Object.setPrototypeOf.bind() : function (t, e) { return t.__proto__ = e, t; }, _setPrototypeOf(t, e); }
function _callSuper(e, c, p) { return c = _getPrototypeOf(c), _possibleConstructorReturn(e, _isNativeReflectConstruct() ? Reflect.construct(c, p || [], _getPrototypeOf(e).constructor) : c.apply(e, p)); }
function _possibleConstructorReturn(t, e) { if (e && ("object" == _typeof(e) || "function" == typeof e)) return e; if (void 0 !== e) throw new TypeError("Derived constructors may only return object or undefined"); return _assertThisInitialized(t); }
function _assertThisInitialized(e) { if (void 0 === e) throw new ReferenceError("this hasn't been initialised - super() hasn't been called"); return e; }
function _isNativeReflectConstruct() { try { var t = !Boolean.prototype.valueOf.call(Reflect.construct(Boolean, [], function () {})); } catch (t) {} return (_isNativeReflectConstruct = function _isNativeReflectConstruct() { return !!t; })(); }
function _superPropGet(r, e, p, f) { var n = _get(_getPrototypeOf(1 & f ? r.prototype : r), e, p); return 2 & f && "function" == typeof n ? function (t) { return n.apply(p, t); } : n; }
function _get() { return _get = "undefined" != typeof Reflect && Reflect.get ? Reflect.get.bind() : function (t, r, n) { var l = _superPropBase(t, r); if (l) { var f = Object.getOwnPropertyDescriptor(l, r); return f.get ? f.get.call(arguments.length < 3 ? t : n) : f.value; } }, _get.apply(null, arguments); }
function _superPropBase(o, t) { for (; !{}.hasOwnProperty.call(o, t) && null !== (o = _getPrototypeOf(o));); return o; }
function _getPrototypeOf(t) { return _getPrototypeOf = Object.setPrototypeOf ? Object.getPrototypeOf.bind() : function (t) { return t.__proto__ || Object.getPrototypeOf(t); }, _getPrototypeOf(t); }
function _typeof(o) { "@babel/helpers - typeof"; return _typeof = "function" == typeof Symbol && "symbol" == typeof Symbol.iterator ? function (o) { return typeof o; } : function (o) { return o && "function" == typeof Symbol && o.constructor === Symbol && o !== Symbol.prototype ? "symbol" : typeof o; }, _typeof(o); }
function ownKeys(e, r) { var t = Object.keys(e); if (Object.getOwnPropertySymbols) { var o = Object.getOwnPropertySymbols(e); r && (o = o.filter(function (r) { return Object.getOwnPropertyDescriptor(e, r).enumerable; })), t.push.apply(t, o); } return t; }
function _objectSpread(r) { for (var t = 1; t < arguments.length; t++) { var o = null != arguments[t] ? arguments[t] : {}; t % 2 ? ownKeys(Object(o), !0).forEach(function (t) { _defineProperty(r, t, o[t]); }) : Object.getOwnPropertyDescriptors ? Object.defineProperties(r, Object.getOwnPropertyDescriptors(o)) : ownKeys(Object(o)).forEach(function (e) { Object.defineProperty(r, e, Object.getOwnPropertyDescriptor(o, e)); }); } return r; }
function _defineProperty(r, t, o) { return (t = _toPropertyKey(t)) in r ? Object.defineProperty(r, t, { value: o, enumerable: !0, configurable: !0, writable: !0 }) : r[t] = o, r; }
function _classCallCheck(a, o) { if (!{}.isPrototypeOf.call(o.prototype, a)) throw new TypeError("Cannot call a class as a function"); }
function _defineProperties(r, t) { for (var o = 0; o < t.length; o++) { var i = t[o]; i.enumerable = i.enumerable || !1, i.configurable = !0, "value" in i && (i.writable = !0), Object.defineProperty(r, _toPropertyKey(i.key), i); } }
function _createClass(e, r, t) { return r && _defineProperties(e.prototype, r), t && _defineProperties(e, t), Object.defineProperty(e, "prototype", { writable: !1 }), e; }
function _toPropertyKey(r) { var o = _toPrimitive(r, "string"); return "symbol" == _typeof(o) ? o : o + ""; }
function _toPrimitive(t, e) { if ("object" != _typeof(t) && "function" != typeof t || !t) return t; for (var i, o, r = _toPrimitive.call, n = "undefined" != typeof Symbol && null != (i = t[Symbol.toPrimitive]), f = n ? 1 : 2; f--;) if ((n || "function" == typeof (i = "string" === e == !f ? t.valueOf : t.toString)) && ("object" != _typeof(o = n ? r.call(i, t, e || "default") : r.call(i, t)) && "function" != typeof o || !o)) return o; throw new TypeError(n ? "@@toPrimitive must return a primitive value." : "Cannot convert object to primitive value"); }
var CONFIG = Object.freeze({
  WIDTH: 960,
  HEIGHT: 720,
  FPS: 60,
  FRAME_TIME: 1000 / 60,
  MAX_DELTA: 200,
  SHIP_ROTATION_STEP: 22.5,
  SHIP_ROTATION_RATE: 150,
  SHIP_THRUST: 0.08,
  SHIP_MAX_SPEED: 4,
  SHIP_DRAG: 0.998,
  SHIP_RADIUS: 18,
  SHIP_MISSILE_SPEED: 4,
  SHIP_MISSILE_LIFETIME: 250,
  SHIP_MISSILE_TURN_RATE: 0.015,
  MAX_SHIP_MISSILES: 1,
  SHIP_FIRE_COOLDOWN: 10,
  SAUCER_RADIUS: 16,
  SAUCER_SPEED: 1.5,
  SAUCER_LEG_MIN_TIME: 1500,
  SAUCER_LEG_MAX_TIME: 3000,
  SAUCER_VERTICAL_OFFSET: 0.45,
  SAUCER_MISSILE_SPEED: 3,
  SAUCER_MISSILE_LIFETIME: 220,
  SAUCER_FIRE_COOLDOWN: 10,
  SAUCER_INITIAL_FIRE_DELAY: 100,
  SAUCER_AIM_SPREAD: 0.4,
  MAX_SAUCER_MISSILES: 1,
  HIT_SAUCER_SCORE: 1,
  HIT_PLAYER_SCORE: 1,
  ROUND_DURATION: 99,
  ROUND_START_DELAY: 2000,
  PLAYER_RESPAWN_DELAY: 1500,
  SAUCER_RESPAWN_DELAY: 1500,
  PLAYER_INVULN_TIME: 2000,
  PLAYER_BLINK_RATE: 100,
  STAR_COUNT: 60,
  EXPLOSION_PARTICLE_COUNT: 12,
  EXPLOSION_PARTICLE_SPEED: 2.5,
  EXPLOSION_DURATION: 30,
  STROKE_COLOR: '#ffffff',
  GLOW_COLOR: 'rgba(220,220,255,1)',
  DIM_GLOW_COLOR: 'rgba(220,220,255,0.6)',
  SCANLINE_ALPHA: 0.08,
  PHOSPHOR_ALPHA: 0.12,
  VIGNETTE_STRENGTH: 0.35,
  GAME_OVER_DURATION: 4000,
  ATTRACT_SPIN_SPEED: 0.03
});
var MathUtils = {
  TAU: Math.PI * 2,
  degToRad: function degToRad(deg) {
    return deg * Math.PI / 180;
  },
  wrapPosition: function wrapPosition(x, y) {
    var w = CONFIG.WIDTH,
      h = CONFIG.HEIGHT;
    return [(x % w + w) % w, (y % h + h) % h];
  },
  randomRange: function randomRange(min, max) {
    return Math.random() * (max - min) + min;
  },
  randomInt: function randomInt(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
  },
  distanceSq: function distanceSq(x1, y1, x2, y2) {
    var dx = x1 - x2,
      dy = y1 - y2;
    return dx * dx + dy * dy;
  },
  toroidalDistanceSq: function toroidalDistanceSq(x1, y1, x2, y2) {
    var w = CONFIG.WIDTH,
      h = CONFIG.HEIGHT;
    var dx = Math.abs(x1 - x2),
      dy = Math.abs(y1 - y2);
    if (dx > w / 2) dx = w - dx;
    if (dy > h / 2) dy = h - dy;
    return dx * dx + dy * dy;
  },
  circlesOverlap: function circlesOverlap(x1, y1, r1, x2, y2, r2) {
    var radSum = r1 + r2;
    return this.toroidalDistanceSq(x1, y1, x2, y2) < radSum * radSum;
  },
  getQuadrant: function getQuadrant(x, y) {
    var cx = CONFIG.WIDTH / 2,
      cy = CONFIG.HEIGHT / 2;
    return (x >= cx ? 1 : 0) + (y >= cy ? 2 : 0);
  },
  angleDiff: function angleDiff(a, b) {
    var d = b - a;
    while (d > Math.PI) d -= this.TAU;
    while (d < -Math.PI) d += this.TAU;
    return d;
  },
  rotatePoint: function rotatePoint(x, y, angle) {
    var cos = Math.cos(angle),
      sin = Math.sin(angle);
    return [x * cos - y * sin, x * sin + y * cos];
  },
  randomDirection: function randomDirection() {
    return Math.random() * Math.PI * 2;
  },
  clamp: function clamp(val, min, max) {
    return Math.max(min, Math.min(max, val));
  }
};
var SHAPES = {
  ROCKET: [[0, -18], [2, -14], [3, -10], [4, -6], [5, -2], [5, 2], [4, 6], [3, 8], [4, 10], [8, 13], [12, 16], [6, 15], [3, 14], [0, 15], [-3, 14], [-6, 15], [-12, 16], [-8, 13], [-4, 10], [-3, 8], [-4, 6], [-5, 2], [-5, -2], [-4, -6], [-3, -10], [-2, -14]],
  THRUST_FLAME: [[4, 16], [0, 24], [-4, 16]],
  SAUCER: [[-14, 4], [-10, 6], [10, 6], [14, 4], [10, 2], [6, 0], [4, -3], [2, -6], [-2, -6], [-4, -3], [-6, 0], [-10, 2]],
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
    '©': [[[1, 0], [4, 0], [5, 1], [5, 6], [4, 7], [1, 7], [0, 6], [0, 1], [1, 0]], [[3.5, 2.5], [2.5, 2], [2, 2.5], [2, 4.5], [2.5, 5], [3.5, 4.5]]],
    '\'': [[[2.5, 0], [2.5, 2]]],
    '"': [[[1.5, 0], [1.5, 2]], [[3.5, 0], [3.5, 2]]],
    '*': [[[2.5, 1], [2.5, 5]], [[0.5, 2], [4.5, 4]], [[4.5, 2], [0.5, 4]]],
    '(': [[[3, 0], [2, 1], [2, 6], [3, 7]]],
    ')': [[[2, 0], [3, 1], [3, 6], [2, 7]]]
  }
};
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this.keys = {};
    this.justPressedKeys = {};
    this._keyDownBuffer = {};
    window.addEventListener('keydown', function (e) {
      if (!e.repeat) _this._keyDownBuffer[e.key] = true;
      _this.keys[e.key] = true;
      if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', ' '].includes(e.key)) e.preventDefault();
    });
    window.addEventListener('keyup', function (e) {
      _this.keys[e.key] = false;
    });
  }
  return _createClass(InputHandler, [{
    key: "isDown",
    value: function isDown(key) {
      return !!this.keys[key];
    }
  }, {
    key: "justPressed",
    value: function justPressed(key) {
      return !!this.justPressedKeys[key];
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
    key: "isFire",
    value: function isFire() {
      return this.justPressed(' ');
    }
  }, {
    key: "isStart",
    value: function isStart() {
      return this.justPressed('Enter');
    }
  }, {
    key: "update",
    value: function update() {
      this.justPressedKeys = _objectSpread({}, this._keyDownBuffer);
      this._keyDownBuffer = {};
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
    this.saucerHumNode = null;
  }
  return _createClass(SoundEngine, [{
    key: "init",
    value: function init() {
      if (this.initialized) return;
      this.ctx = new (window.AudioContext || window.webkitAudioContext)();
      this.masterGain = this.ctx.createGain();
      this.masterGain.gain.value = 0.5;
      this.masterGain.connect(this.ctx.destination);
      var sr = this.ctx.sampleRate;
      var len = sr * 2;
      this.noiseBuffer = this.ctx.createBuffer(1, len, sr);
      var data = this.noiseBuffer.getChannelData(0);
      for (var i = 0; i < len; i++) data[i] = Math.random() * 2 - 1;
      this.initialized = true;
    }
  }, {
    key: "playNoise",
    value: function playNoise(duration, filterFreq, gain) {
      if (!this.initialized) return;
      var now = this.ctx.currentTime;
      var source = this.ctx.createBufferSource();
      source.buffer = this.noiseBuffer;
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.value = filterFreq;
      filter.Q.value = 1.0;
      var gainNode = this.ctx.createGain();
      gainNode.gain.setValueAtTime(gain, now);
      gainNode.gain.linearRampToValueAtTime(0, now + duration);
      source.connect(filter);
      filter.connect(gainNode);
      gainNode.connect(this.masterGain);
      source.start(now);
      source.stop(now + duration);
    }
  }, {
    key: "fire",
    value: function fire() {
      if (!this.initialized) return;
      var now = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'square';
      osc.frequency.setValueAtTime(800, now);
      osc.frequency.linearRampToValueAtTime(400, now + 0.04);
      var gainNode = this.ctx.createGain();
      gainNode.gain.setValueAtTime(0.25, now);
      gainNode.gain.linearRampToValueAtTime(0, now + 0.04);
      osc.connect(gainNode);
      gainNode.connect(this.masterGain);
      osc.start(now);
      osc.stop(now + 0.04);
    }
  }, {
    key: "playerHit",
    value: function playerHit() {
      if (!this.initialized) return;
      var now = this.ctx.currentTime;
      this.playNoise(0.3, 200, 0.4);
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(200, now);
      osc.frequency.linearRampToValueAtTime(60, now + 0.3);
      var gainNode = this.ctx.createGain();
      gainNode.gain.setValueAtTime(0.3, now);
      gainNode.gain.linearRampToValueAtTime(0, now + 0.3);
      osc.connect(gainNode);
      gainNode.connect(this.masterGain);
      osc.start(now);
      osc.stop(now + 0.3);
    }
  }, {
    key: "saucerHit",
    value: function saucerHit() {
      if (!this.initialized) return;
      this.playNoise(0.2, 400, 0.3);
    }
  }, {
    key: "thrust",
    value: function thrust() {
      if (!this.initialized) return;
      this.playNoise(0.03, 100, 0.2);
    }
  }, {
    key: "roundStart",
    value: function roundStart() {
      if (!this.initialized) return;
      var now = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'square';
      osc.frequency.setValueAtTime(200, now);
      osc.frequency.linearRampToValueAtTime(600, now + 0.3);
      var gainNode = this.ctx.createGain();
      gainNode.gain.setValueAtTime(0.2, now);
      gainNode.gain.linearRampToValueAtTime(0, now + 0.3);
      osc.connect(gainNode);
      gainNode.connect(this.masterGain);
      osc.start(now);
      osc.stop(now + 0.3);
    }
  }, {
    key: "roundEnd",
    value: function roundEnd() {
      if (!this.initialized) return;
      var now = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'square';
      osc.frequency.setValueAtTime(600, now);
      osc.frequency.linearRampToValueAtTime(200, now + 0.3);
      var gainNode = this.ctx.createGain();
      gainNode.gain.setValueAtTime(0.2, now);
      gainNode.gain.linearRampToValueAtTime(0, now + 0.3);
      osc.connect(gainNode);
      gainNode.connect(this.masterGain);
      osc.start(now);
      osc.stop(now + 0.3);
    }
  }, {
    key: "bonusRound",
    value: function bonusRound() {
      if (!this.initialized) return;
      var now = this.ctx.currentTime;
      var notes = [400, 500, 600];
      for (var i = 0; i < notes.length; i++) {
        var t = now + i * 0.1;
        var osc = this.ctx.createOscillator();
        osc.type = 'square';
        osc.frequency.setValueAtTime(notes[i], t);
        var gainNode = this.ctx.createGain();
        gainNode.gain.setValueAtTime(0.2, t);
        gainNode.gain.linearRampToValueAtTime(0, t + 0.1);
        osc.connect(gainNode);
        gainNode.connect(this.masterGain);
        osc.start(t);
        osc.stop(t + 0.1);
      }
    }
  }, {
    key: "gameOver",
    value: function gameOver() {
      if (!this.initialized) return;
      var now = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(80, now);
      var gainNode = this.ctx.createGain();
      gainNode.gain.setValueAtTime(0.3, now);
      gainNode.gain.linearRampToValueAtTime(0, now + 0.5);
      osc.connect(gainNode);
      gainNode.connect(this.masterGain);
      osc.start(now);
      osc.stop(now + 0.5);
    }
  }, {
    key: "saucerHumStart",
    value: function saucerHumStart() {
      if (!this.initialized) return;
      if (this.saucerHumNode) return;
      var now = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'square';
      osc.frequency.setValueAtTime(120, now);
      var lfo = this.ctx.createOscillator();
      lfo.type = 'sine';
      lfo.frequency.setValueAtTime(3, now);
      var lfoGain = this.ctx.createGain();
      lfoGain.gain.setValueAtTime(10, now);
      lfo.connect(lfoGain);
      lfoGain.connect(osc.frequency);
      var gainNode = this.ctx.createGain();
      gainNode.gain.setValueAtTime(0.08, now);
      osc.connect(gainNode);
      gainNode.connect(this.masterGain);
      osc.start(now);
      lfo.start(now);
      this.saucerHumNode = {
        osc: osc,
        lfo: lfo,
        lfoGain: lfoGain,
        gainNode: gainNode
      };
    }
  }, {
    key: "saucerHumStop",
    value: function saucerHumStop() {
      if (!this.saucerHumNode) return;
      var _this$saucerHumNode = this.saucerHumNode,
        osc = _this$saucerHumNode.osc,
        lfo = _this$saucerHumNode.lfo,
        lfoGain = _this$saucerHumNode.lfoGain,
        gainNode = _this$saucerHumNode.gainNode;
      try {
        osc.stop();
        lfo.stop();
      } catch (e) {}
      osc.disconnect();
      lfo.disconnect();
      lfoGain.disconnect();
      gainNode.disconnect();
      this.saucerHumNode = null;
    }
  }]);
}();
var Entity = function () {
  function Entity(x, y, radius) {
    _classCallCheck(this, Entity);
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
    this.angle = 0;
    this.radius = radius;
    this.alive = true;
  }
  return _createClass(Entity, [{
    key: "update",
    value: function update() {
      this.x += this.vx;
      this.y += this.vy;
      var pos = MathUtils.wrapPosition(this.x, this.y);
      this.x = pos[0];
      this.y = pos[1];
    }
  }, {
    key: "getTransformedVertices",
    value: function getTransformedVertices(shape, scale, overrideAngle) {
      var _this2 = this;
      var angle = overrideAngle !== undefined ? overrideAngle : this.angle;
      var cos = Math.cos(angle);
      var sin = Math.sin(angle);
      var s = scale || 1;
      return shape.map(function (v) {
        return [_this2.x + (v[0] * cos - v[1] * sin) * s, _this2.y + (v[0] * sin + v[1] * cos) * s];
      });
    }
  }]);
}();
var Ship = function (_Entity) {
  function Ship() {
    var _this3;
    _classCallCheck(this, Ship);
    _this3 = _callSuper(this, Ship, [CONFIG.WIDTH / 2, CONFIG.HEIGHT / 2, CONFIG.SHIP_RADIUS]);
    _this3.rotationAngleIndex = 0;
    _this3.rotationCooldown = 0;
    _this3.thrusting = false;
    _this3.invulnerable = false;
    _this3.invulnTimer = 0;
    _this3.fireCooldown = 0;
    return _this3;
  }
  _inherits(Ship, _Entity);
  return _createClass(Ship, [{
    key: "update",
    value: function update(dt) {
      this.angle = this.rotationAngleIndex * (MathUtils.TAU / 16);
      if (this.rotationCooldown > 0) this.rotationCooldown -= dt;
      if (this.thrusting) {
        this.vx += Math.sin(this.angle) * CONFIG.SHIP_THRUST;
        this.vy -= Math.cos(this.angle) * CONFIG.SHIP_THRUST;
      }
      this.vx *= CONFIG.SHIP_DRAG;
      this.vy *= CONFIG.SHIP_DRAG;
      var speed = Math.sqrt(this.vx * this.vx + this.vy * this.vy);
      if (speed > CONFIG.SHIP_MAX_SPEED) {
        this.vx = this.vx / speed * CONFIG.SHIP_MAX_SPEED;
        this.vy = this.vy / speed * CONFIG.SHIP_MAX_SPEED;
      }
      _superPropGet(Ship, "update", this, 3)([]);
      if (this.invulnerable) {
        this.invulnTimer -= dt;
        if (this.invulnTimer <= 0) this.invulnerable = false;
      }
      if (this.fireCooldown > 0) this.fireCooldown--;
    }
  }, {
    key: "rotateLeft",
    value: function rotateLeft() {
      if (this.rotationCooldown > 0) return;
      this.rotationAngleIndex = (this.rotationAngleIndex - 1 + 16) % 16;
      this.rotationCooldown = CONFIG.SHIP_ROTATION_RATE;
    }
  }, {
    key: "rotateRight",
    value: function rotateRight() {
      if (this.rotationCooldown > 0) return;
      this.rotationAngleIndex = (this.rotationAngleIndex + 1) % 16;
      this.rotationCooldown = CONFIG.SHIP_ROTATION_RATE;
    }
  }, {
    key: "fire",
    value: function fire() {
      if (this.fireCooldown > 0) return null;
      this.fireCooldown = CONFIG.SHIP_FIRE_COOLDOWN;
      var noseX = this.x + Math.sin(this.angle) * this.radius;
      var noseY = this.y - Math.cos(this.angle) * this.radius;
      return new Missile(noseX, noseY, this.angle, true);
    }
  }, {
    key: "respawn",
    value: function respawn() {
      this.x = CONFIG.WIDTH / 2;
      this.y = CONFIG.HEIGHT / 2;
      this.vx = 0;
      this.vy = 0;
      this.rotationAngleIndex = 0;
      this.angle = 0;
      this.thrusting = false;
      this.invulnerable = true;
      this.invulnTimer = CONFIG.PLAYER_INVULN_TIME;
      this.fireCooldown = 0;
      this.alive = true;
    }
  }, {
    key: "getVertices",
    value: function getVertices() {
      return this.getTransformedVertices(SHAPES.ROCKET);
    }
  }, {
    key: "getFlameVertices",
    value: function getFlameVertices() {
      if (!this.thrusting) return null;
      var flicker = 0.7 + Math.random() * 0.5;
      return this.getTransformedVertices(SHAPES.THRUST_FLAME, flicker);
    }
  }]);
}(Entity);
var Saucer = function (_Entity2) {
  function Saucer(saucerIndex) {
    var _this4;
    _classCallCheck(this, Saucer);
    var fromLeft = Math.random() < 0.5;
    var x = fromLeft ? -20 : CONFIG.WIDTH + 20;
    var baseY = saucerIndex === 0 ? CONFIG.HEIGHT * (0.5 - CONFIG.SAUCER_VERTICAL_OFFSET) : CONFIG.HEIGHT * (0.5 + CONFIG.SAUCER_VERTICAL_OFFSET);
    var y = baseY + MathUtils.randomRange(-50, 50);
    _this4 = _callSuper(this, Saucer, [x, y, CONFIG.SAUCER_RADIUS]);
    _this4.saucerIndex = saucerIndex;
    _this4.fireCooldown = CONFIG.SAUCER_INITIAL_FIRE_DELAY;
    _this4.legTimer = 0;
    _this4.pickNewLeg();
    return _this4;
  }
  _inherits(Saucer, _Entity2);
  return _createClass(Saucer, [{
    key: "pickNewLeg",
    value: function pickNewLeg() {
      var dir = MathUtils.randomInt(0, 7);
      var angle = dir * (MathUtils.TAU / 8);
      this.vx = Math.cos(angle) * CONFIG.SAUCER_SPEED;
      this.vy = Math.sin(angle) * CONFIG.SAUCER_SPEED;
      this.legTimer = MathUtils.randomRange(CONFIG.SAUCER_LEG_MIN_TIME, CONFIG.SAUCER_LEG_MAX_TIME);
    }
  }, {
    key: "update",
    value: function update(dt) {
      this.legTimer -= dt;
      if (this.legTimer <= 0) this.pickNewLeg();
      if (this.fireCooldown > 0) this.fireCooldown--;
      _superPropGet(Saucer, "update", this, 3)([]);
    }
  }, {
    key: "shouldFire",
    value: function shouldFire() {
      return this.fireCooldown <= 0;
    }
  }, {
    key: "fire",
    value: function fire(playerX, playerY) {
      this.fireCooldown = CONFIG.SAUCER_FIRE_COOLDOWN;
      var aimAngle = Math.atan2(playerX - this.x, -(playerY - this.y));
      var spread = MathUtils.randomRange(-CONFIG.SAUCER_AIM_SPREAD, CONFIG.SAUCER_AIM_SPREAD);
      return new Missile(this.x, this.y, aimAngle + spread, false);
    }
  }, {
    key: "respawn",
    value: function respawn() {
      var fromLeft = Math.random() < 0.5;
      this.x = fromLeft ? -20 : CONFIG.WIDTH + 20;
      var baseY = this.saucerIndex === 0 ? CONFIG.HEIGHT * (0.5 - CONFIG.SAUCER_VERTICAL_OFFSET) : CONFIG.HEIGHT * (0.5 + CONFIG.SAUCER_VERTICAL_OFFSET);
      this.y = baseY + MathUtils.randomRange(-50, 50);
      this.vx = 0;
      this.vy = 0;
      this.fireCooldown = CONFIG.SAUCER_INITIAL_FIRE_DELAY;
      this.alive = true;
      this.pickNewLeg();
    }
  }, {
    key: "getVertices",
    value: function getVertices() {
      return this.getTransformedVertices(SHAPES.SAUCER, 1, 0);
    }
  }]);
}(Entity);
var Missile = function (_Entity3) {
  function Missile(x, y, angle, isPlayerMissile) {
    var _this5;
    _classCallCheck(this, Missile);
    _this5 = _callSuper(this, Missile, [x, y, 2]);
    _this5.isPlayerMissile = isPlayerMissile;
    _this5.heading = angle;
    _this5.ownerAngle = angle;
    var speed = isPlayerMissile ? CONFIG.SHIP_MISSILE_SPEED : CONFIG.SAUCER_MISSILE_SPEED;
    _this5.speed = speed;
    _this5.vx = Math.sin(angle) * speed;
    _this5.vy = -Math.cos(angle) * speed;
    _this5.lifetime = isPlayerMissile ? CONFIG.SHIP_MISSILE_LIFETIME : CONFIG.SAUCER_MISSILE_LIFETIME;
    return _this5;
  }
  _inherits(Missile, _Entity3);
  return _createClass(Missile, [{
    key: "update",
    value: function update() {
      if (this.isPlayerMissile) {
        var diff = MathUtils.angleDiff(this.heading, this.ownerAngle);
        var turn = MathUtils.clamp(diff, -CONFIG.SHIP_MISSILE_TURN_RATE, CONFIG.SHIP_MISSILE_TURN_RATE);
        this.heading += turn;
        this.vx = Math.sin(this.heading) * this.speed;
        this.vy = -Math.cos(this.heading) * this.speed;
      }
      this.lifetime--;
      if (this.lifetime <= 0) {
        this.alive = false;
        return;
      }
      _superPropGet(Missile, "update", this, 3)([]);
    }
  }]);
}(Entity);
var Particle = function () {
  function Particle(x, y, vx, vy, lifetime) {
    _classCallCheck(this, Particle);
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.lifetime = lifetime;
    this.maxLifetime = lifetime;
    this.alpha = 1;
    this.alive = true;
  }
  return _createClass(Particle, [{
    key: "update",
    value: function update() {
      this.x += this.vx;
      this.y += this.vy;
      this.lifetime--;
      this.alpha = Math.max(0, this.lifetime / this.maxLifetime);
      this.alive = this.lifetime > 0;
      this.vx *= 0.98;
      this.vy *= 0.98;
    }
  }], [{
    key: "createExplosion",
    value: function createExplosion(x, y, count, speed) {
      var particles = [];
      for (var i = 0; i < count; i++) {
        var angle = MathUtils.randomDirection();
        var spd = speed * (0.3 + Math.random() * 0.7);
        var lifetime = 15 + Math.floor(Math.random() * 20);
        particles.push(new Particle(x, y, Math.cos(angle) * spd, Math.sin(angle) * spd, lifetime));
      }
      return particles;
    }
  }]);
}();
var CollisionSystem = {
  checkCollisions: function checkCollisions(gameState) {
    var ship = gameState.ship,
      saucers = gameState.saucers,
      playerMissiles = gameState.playerMissiles,
      saucerMissiles = gameState.saucerMissiles;
    var result = {
      playerHit: false,
      saucerHits: [],
      shipBodyHits: []
    };
    var _iterator = _createForOfIteratorHelper(playerMissiles),
      _step;
    try {
      for (_iterator.s(); !(_step = _iterator.n()).done;) {
        var _missile = _step.value;
        if (!_missile.alive) continue;
        var _iterator4 = _createForOfIteratorHelper(saucers),
          _step4;
        try {
          for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
            var _saucer = _step4.value;
            if (!_saucer.alive) continue;
            if (MathUtils.circlesOverlap(_missile.x, _missile.y, _missile.radius, _saucer.x, _saucer.y, _saucer.radius)) {
              _missile.alive = false;
              _saucer.alive = false;
              result.saucerHits.push({
                saucerIndex: _saucer.saucerIndex,
                missile: _missile
              });
              break;
            }
          }
        } catch (err) {
          _iterator4.e(err);
        } finally {
          _iterator4.f();
        }
      }
    } catch (err) {
      _iterator.e(err);
    } finally {
      _iterator.f();
    }
    if (ship && ship.alive && !ship.invulnerable) {
      var _iterator2 = _createForOfIteratorHelper(saucerMissiles),
        _step2;
      try {
        for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
          var missile = _step2.value;
          if (!missile.alive) continue;
          if (MathUtils.circlesOverlap(missile.x, missile.y, missile.radius, ship.x, ship.y, ship.radius)) {
            missile.alive = false;
            result.playerHit = true;
            break;
          }
        }
      } catch (err) {
        _iterator2.e(err);
      } finally {
        _iterator2.f();
      }
    }
    if (ship && ship.alive && !ship.invulnerable) {
      var _iterator3 = _createForOfIteratorHelper(saucers),
        _step3;
      try {
        for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
          var saucer = _step3.value;
          if (!saucer.alive) continue;
          if (MathUtils.circlesOverlap(ship.x, ship.y, ship.radius, saucer.x, saucer.y, saucer.radius)) {
            result.playerHit = true;
            saucer.alive = false;
            result.shipBodyHits.push({
              saucerIndex: saucer.saucerIndex
            });
            break;
          }
        }
      } catch (err) {
        _iterator3.e(err);
      } finally {
        _iterator3.f();
      }
    }
    return result;
  }
};
var Renderer = function () {
  function Renderer(canvas) {
    _classCallCheck(this, Renderer);
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    canvas.width = CONFIG.WIDTH;
    canvas.height = CONFIG.HEIGHT;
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
      var cx = CONFIG.WIDTH / 2,
        cy = CONFIG.HEIGHT / 2;
      var outerRadius = Math.sqrt(cx * cx + cy * cy);
      var gradient = ctx.createRadialGradient(cx, cy, outerRadius * 0.35, cx, cy, outerRadius);
      gradient.addColorStop(0, 'rgba(0,0,0,0)');
      gradient.addColorStop(0.7, 'rgba(0,0,0,0)');
      gradient.addColorStop(1, "rgba(0,0,0,".concat(CONFIG.VIGNETTE_STRENGTH, ")"));
      ctx.fillStyle = gradient;
      ctx.fillRect(0, 0, CONFIG.WIDTH, CONFIG.HEIGHT);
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
      this.drawEntities(ctx, gameState);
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
      this.drawEntities(ctx, gameState);
      this.drawScanlines(ctx);
      ctx.drawImage(this.vignetteCanvas, 0, 0);
      if (gameState.state === 'attract') {
        this.drawAttractScreen(ctx, gameState);
      } else if (gameState.state === 'roundResult' || gameState.state === 'gameOver') {
        this.drawHUD(ctx, gameState);
        this.drawRoundResult(ctx, gameState);
      } else {
        this.drawHUD(ctx, gameState);
      }
    }
  }, {
    key: "drawScanlines",
    value: function drawScanlines(ctx) {
      ctx.fillStyle = "rgba(0,0,0,".concat(CONFIG.SCANLINE_ALPHA, ")");
      for (var y = 0; y < CONFIG.HEIGHT; y += 3) {
        ctx.fillRect(0, y, CONFIG.WIDTH, 1);
      }
    }
  }, {
    key: "drawEntities",
    value: function drawEntities(ctx, gameState) {
      if (gameState.stars) this.drawStars(ctx, gameState.stars);
      if (gameState.ship && gameState.ship.alive) {
        this.drawWithWrap(ctx, gameState.ship, this.drawShip.bind(this));
      }
      if (gameState.saucers) {
        var _iterator5 = _createForOfIteratorHelper(gameState.saucers),
          _step5;
        try {
          for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
            var s = _step5.value;
            if (s.alive) this.drawWithWrap(ctx, s, this.drawSaucer.bind(this));
          }
        } catch (err) {
          _iterator5.e(err);
        } finally {
          _iterator5.f();
        }
      }
      if (gameState.playerMissiles) {
        var _iterator6 = _createForOfIteratorHelper(gameState.playerMissiles),
          _step6;
        try {
          for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
            var m = _step6.value;
            if (m.alive) this.drawMissile(ctx, m);
          }
        } catch (err) {
          _iterator6.e(err);
        } finally {
          _iterator6.f();
        }
      }
      if (gameState.saucerMissiles) {
        var _iterator7 = _createForOfIteratorHelper(gameState.saucerMissiles),
          _step7;
        try {
          for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
            var _m = _step7.value;
            if (_m.alive) this.drawMissile(ctx, _m);
          }
        } catch (err) {
          _iterator7.e(err);
        } finally {
          _iterator7.f();
        }
      }
      if (gameState.particles) this.drawParticles(ctx, gameState.particles);
    }
  }, {
    key: "drawWithWrap",
    value: function drawWithWrap(ctx, entity, drawFn) {
      drawFn(ctx, entity);
      var r = entity.radius || 20;
      var ox = entity.x,
        oy = entity.y;
      var nearL = ox < r,
        nearR = ox > CONFIG.WIDTH - r;
      var nearT = oy < r,
        nearB = oy > CONFIG.HEIGHT - r;
      if (nearL) {
        entity.x = ox + CONFIG.WIDTH;
        drawFn(ctx, entity);
        entity.x = ox;
      } else if (nearR) {
        entity.x = ox - CONFIG.WIDTH;
        drawFn(ctx, entity);
        entity.x = ox;
      }
      if (nearT) {
        entity.y = oy + CONFIG.HEIGHT;
        drawFn(ctx, entity);
        entity.y = oy;
      } else if (nearB) {
        entity.y = oy - CONFIG.HEIGHT;
        drawFn(ctx, entity);
        entity.y = oy;
      }
      if ((nearL || nearR) && (nearT || nearB)) {
        entity.x = nearL ? ox + CONFIG.WIDTH : ox - CONFIG.WIDTH;
        entity.y = nearT ? oy + CONFIG.HEIGHT : oy - CONFIG.HEIGHT;
        drawFn(ctx, entity);
        entity.x = ox;
        entity.y = oy;
      }
    }
  }, {
    key: "drawPolygon",
    value: function drawPolygon(ctx, vertices, close) {
      if (!vertices || vertices.length < 2) return;
      if (close === undefined) close = true;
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
    key: "drawShip",
    value: function drawShip(ctx, ship) {
      if (ship.invulnerable) {
        var blinkPhase = Math.floor(Date.now() / CONFIG.PLAYER_BLINK_RATE) % 2;
        if (blinkPhase === 0) return;
      }
      var verts = ship.getVertices();
      this.drawPolygon(ctx, verts, true);
      if (ship.thrusting && Math.random() > 0.3) {
        var flame = ship.getFlameVertices();
        if (flame) {
          ctx.save();
          ctx.strokeStyle = CONFIG.STROKE_COLOR;
          ctx.lineWidth = 1.2;
          ctx.shadowBlur = 10;
          ctx.shadowColor = CONFIG.GLOW_COLOR;
          ctx.beginPath();
          ctx.moveTo(flame[0][0], flame[0][1]);
          for (var i = 1; i < flame.length; i++) ctx.lineTo(flame[i][0], flame[i][1]);
          ctx.closePath();
          ctx.stroke();
          ctx.restore();
        }
      }
    }
  }, {
    key: "drawSaucer",
    value: function drawSaucer(ctx, saucer) {
      var verts = saucer.getVertices();
      this.drawPolygon(ctx, verts, true);
    }
  }, {
    key: "drawMissile",
    value: function drawMissile(ctx, missile) {
      ctx.save();
      ctx.fillStyle = CONFIG.STROKE_COLOR;
      ctx.shadowBlur = 6;
      ctx.shadowColor = CONFIG.GLOW_COLOR;
      ctx.beginPath();
      ctx.arc(missile.x, missile.y, 2, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
    }
  }, {
    key: "drawStars",
    value: function drawStars(ctx, stars) {
      ctx.save();
      ctx.fillStyle = CONFIG.STROKE_COLOR;
      var _iterator8 = _createForOfIteratorHelper(stars),
        _step8;
      try {
        for (_iterator8.s(); !(_step8 = _iterator8.n()).done;) {
          var star = _step8.value;
          ctx.globalAlpha = star.brightness;
          ctx.fillRect(star.x, star.y, 1, 1);
        }
      } catch (err) {
        _iterator8.e(err);
      } finally {
        _iterator8.f();
      }
      ctx.globalAlpha = 1;
      ctx.restore();
    }
  }, {
    key: "drawParticles",
    value: function drawParticles(ctx, particles) {
      ctx.save();
      var _iterator9 = _createForOfIteratorHelper(particles),
        _step9;
      try {
        for (_iterator9.s(); !(_step9 = _iterator9.n()).done;) {
          var p = _step9.value;
          if (!p.alive || p.alpha <= 0) continue;
          ctx.globalAlpha = p.alpha;
          ctx.fillStyle = CONFIG.STROKE_COLOR;
          ctx.shadowBlur = 4;
          ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
          ctx.beginPath();
          ctx.arc(p.x, p.y, 1.2, 0, Math.PI * 2);
          ctx.fill();
        }
      } catch (err) {
        _iterator9.e(err);
      } finally {
        _iterator9.f();
      }
      ctx.globalAlpha = 1;
      ctx.restore();
    }
  }, {
    key: "drawText",
    value: function drawText(ctx, text, x, y, scale) {
      scale = scale || 1;
      var str = text.toUpperCase();
      var charWidth = 5;
      var spacing = 1;
      var cursorX = x;
      ctx.save();
      ctx.strokeStyle = CONFIG.STROKE_COLOR;
      ctx.lineWidth = Math.min(1.2 * scale, 3);
      ctx.lineJoin = 'round';
      ctx.lineCap = 'round';
      ctx.shadowBlur = 6;
      ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
      for (var i = 0; i < str.length; i++) {
        var glyph = SHAPES.FONT[str[i]];
        if (glyph) {
          var _iterator0 = _createForOfIteratorHelper(glyph),
            _step0;
          try {
            for (_iterator0.s(); !(_step0 = _iterator0.n()).done;) {
              var stroke = _step0.value;
              if (stroke.length < 2) continue;
              ctx.beginPath();
              ctx.moveTo(cursorX + stroke[0][0] * scale, y + stroke[0][1] * scale);
              for (var p = 1; p < stroke.length; p++) {
                ctx.lineTo(cursorX + stroke[p][0] * scale, y + stroke[p][1] * scale);
              }
              ctx.stroke();
            }
          } catch (err) {
            _iterator0.e(err);
          } finally {
            _iterator0.f();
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
    value: function drawCenteredText(ctx, text, y, scale) {
      var w = this.measureText(text, scale);
      this.drawText(ctx, text, (CONFIG.WIDTH - w) / 2, y, scale);
    }
  }, {
    key: "drawHUD",
    value: function drawHUD(ctx, gameState) {
      var timerStr = String(Math.ceil(gameState.roundTimer || 0)).padStart(2, '0');
      this.drawCenteredText(ctx, timerStr, 20, 3);
      var pScore = String(gameState.playerScore || 0);
      this.drawText(ctx, pScore, 30, 20, 2.5);
      var sScore = String(gameState.saucerScore || 0);
      var sWidth = this.measureText(sScore, 2.5);
      this.drawText(ctx, sScore, CONFIG.WIDTH - 30 - sWidth, 20, 2.5);
      if (gameState.roundNumber) {
        var roundStr = 'ROUND ' + gameState.roundNumber;
        this.drawCenteredText(ctx, roundStr, 55, 1.2);
      }
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen(ctx, gameState) {
      this.drawCenteredText(ctx, 'COMPUTER SPACE', 120, 5);
      if (gameState.attractSpinAngle !== undefined) {
        ctx.save();
        var cx = CONFIG.WIDTH / 2,
          cy = 310;
        var cos = Math.cos(gameState.attractSpinAngle);
        var sin = Math.sin(gameState.attractSpinAngle);
        var verts = SHAPES.ROCKET.map(function (v) {
          return [cx + (v[0] * cos - v[1] * sin), cy + (v[0] * sin + v[1] * cos)];
        });
        this.drawPolygon(ctx, verts, true);
        ctx.restore();
      }
      var t = this.frameCount * 0.01;
      var s1x = CONFIG.WIDTH * 0.3 + Math.sin(t) * 40;
      var s1y = 280 + Math.cos(t * 0.7) * 20;
      var s2x = CONFIG.WIDTH * 0.7 + Math.sin(t + 2) * 40;
      var s2y = 340 + Math.cos(t * 0.7 + 1) * 20;
      var saucerVerts1 = SHAPES.SAUCER.map(function (v) {
        return [s1x + v[0], s1y + v[1]];
      });
      var saucerVerts2 = SHAPES.SAUCER.map(function (v) {
        return [s2x + v[0], s2y + v[1]];
      });
      this.drawPolygon(ctx, saucerVerts1, true);
      this.drawPolygon(ctx, saucerVerts2, true);
      this.drawCenteredText(ctx, 'ARROWS/WASD  ROTATE AND THRUST', 440, 1.5);
      this.drawCenteredText(ctx, 'SPACE  FIRE', 465, 1.5);
      this.drawCenteredText(ctx, 'ENTER  START', 490, 1.5);
      if (Math.floor(this.frameCount / 30) % 2 === 0) {
        this.drawCenteredText(ctx, 'INSERT COIN', 550, 3);
      }
      this.drawCenteredText(ctx, '1971 NUTTING ASSOCIATES', CONFIG.HEIGHT - 40, 1.5);
    }
  }, {
    key: "drawRoundResult",
    value: function drawRoundResult(ctx, gameState) {
      var cy = CONFIG.HEIGHT / 2;
      if (gameState.state === 'gameOver') {
        this.drawCenteredText(ctx, 'GAME OVER', cy - 40, 5);
        var pStr = 'PLAYER ' + (gameState.playerScore || 0);
        var sStr = 'SAUCERS ' + (gameState.saucerScore || 0);
        this.drawCenteredText(ctx, pStr, cy + 30, 2);
        this.drawCenteredText(ctx, sStr, cy + 60, 2);
      } else if (gameState.state === 'roundResult') {
        if (gameState.isBonus) {
          this.drawCenteredText(ctx, 'BONUS ROUND!', cy - 20, 4);
        } else {
          this.drawCenteredText(ctx, 'GAME OVER', cy - 20, 4);
        }
      }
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
    this.stateTimer = 0;
    this.ship = null;
    this.saucers = [];
    this.playerMissiles = [];
    this.saucerMissiles = [];
    this.particles = [];
    this.stars = [];
    this.playerScore = 0;
    this.saucerScore = 0;
    this.roundTimer = 0;
    this.roundNumber = 0;
    this.highScore = parseInt(localStorage.getItem('cs_highscore')) || 0;
    this.attractSpinAngle = 0;
    this.isBonus = false;
    this.playerRespawnTimer = 0;
    this.saucerRespawnTimers = [0, 0];
    this.lastTime = 0;
    this.initStars();
  }
  return _createClass(Game, [{
    key: "initStars",
    value: function initStars() {
      this.stars = [];
      for (var i = 0; i < CONFIG.STAR_COUNT; i++) {
        this.stars.push({
          x: Math.random() * CONFIG.WIDTH,
          y: Math.random() * CONFIG.HEIGHT,
          brightness: 0.3 + Math.random() * 0.7
        });
      }
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.sound.init();
      this.playerScore = 0;
      this.saucerScore = 0;
      this.roundNumber = 1;
      this.isBonus = false;
      this.startRound();
    }
  }, {
    key: "startRound",
    value: function startRound() {
      this.state = 'roundStart';
      this.stateTimer = CONFIG.ROUND_START_DELAY;
      this.roundTimer = CONFIG.ROUND_DURATION;
      this.ship = new Ship();
      this.saucers = [new Saucer(0), new Saucer(1)];
      this.playerMissiles = [];
      this.saucerMissiles = [];
      this.particles = [];
      this.playerRespawnTimer = 0;
      this.saucerRespawnTimers = [0, 0];
      this.sound.saucerHumStart();
      this.sound.roundStart();
    }
  }, {
    key: "update",
    value: function update(dt) {
      this.input.update();
      switch (this.state) {
        case 'attract':
          this.updateAttract(dt);
          break;
        case 'roundStart':
          this.updateRoundStart(dt);
          break;
        case 'playing':
          this.updatePlaying(dt);
          break;
        case 'playerDeath':
          this.updatePlayerDeath(dt);
          break;
        case 'roundEnd':
          this.updateRoundEnd(dt);
          break;
        case 'roundResult':
          this.updateRoundResult(dt);
          break;
        case 'gameOver':
          this.updateGameOver(dt);
          break;
      }
    }
  }, {
    key: "updateAttract",
    value: function updateAttract(dt) {
      this.attractSpinAngle += CONFIG.ATTRACT_SPIN_SPEED;
      if (this.input.isStart()) {
        this.startGame();
      }
    }
  }, {
    key: "updateRoundStart",
    value: function updateRoundStart(dt) {
      this.stateTimer -= dt;
      if (this.stateTimer <= 0) {
        this.state = 'playing';
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying(dt) {
      this.roundTimer -= dt / 1000;
      if (this.roundTimer <= 0) {
        this.roundTimer = 0;
        this.endRound();
        return;
      }
      if (this.ship && this.ship.alive) {
        if (this.input.isLeft()) this.ship.rotateLeft();
        if (this.input.isRight()) this.ship.rotateRight();
        this.ship.thrusting = this.input.isThrust();
        if (this.ship.thrusting) this.sound.thrust();
        if (this.input.isFire() && this.playerMissiles.filter(function (m) {
          return m.alive;
        }).length < CONFIG.MAX_SHIP_MISSILES) {
          var missile = this.ship.fire();
          if (missile) {
            this.playerMissiles.push(missile);
            this.sound.fire();
          }
        }
      }
      if (this.ship) {
        if (this.ship.alive) {
          this.ship.update(dt);
        }
      }
      var _iterator1 = _createForOfIteratorHelper(this.saucers),
        _step1;
      try {
        for (_iterator1.s(); !(_step1 = _iterator1.n()).done;) {
          var saucer = _step1.value;
          if (saucer.alive) {
            saucer.update(dt);
            if (saucer.shouldFire() && this.ship && this.ship.alive) {
              if (this.saucerMissiles.filter(function (m) {
                return m.alive;
              }).length < CONFIG.MAX_SAUCER_MISSILES * 2) {
                var _missile2 = saucer.fire(this.ship.x, this.ship.y);
                this.saucerMissiles.push(_missile2);
              }
            }
          }
        }
      } catch (err) {
        _iterator1.e(err);
      } finally {
        _iterator1.f();
      }
      if (this.ship && this.ship.alive) {
        var _iterator10 = _createForOfIteratorHelper(this.playerMissiles),
          _step10;
        try {
          for (_iterator10.s(); !(_step10 = _iterator10.n()).done;) {
            var m = _step10.value;
            if (m.alive && m.isPlayerMissile) {
              m.ownerAngle = this.ship.angle;
            }
          }
        } catch (err) {
          _iterator10.e(err);
        } finally {
          _iterator10.f();
        }
      }
      var _iterator11 = _createForOfIteratorHelper(this.playerMissiles),
        _step11;
      try {
        for (_iterator11.s(); !(_step11 = _iterator11.n()).done;) {
          var _m2 = _step11.value;
          if (_m2.alive) _m2.update();
        }
      } catch (err) {
        _iterator11.e(err);
      } finally {
        _iterator11.f();
      }
      var _iterator12 = _createForOfIteratorHelper(this.saucerMissiles),
        _step12;
      try {
        for (_iterator12.s(); !(_step12 = _iterator12.n()).done;) {
          var _m3 = _step12.value;
          if (_m3.alive) _m3.update();
        }
      } catch (err) {
        _iterator12.e(err);
      } finally {
        _iterator12.f();
      }
      var _iterator13 = _createForOfIteratorHelper(this.particles),
        _step13;
      try {
        for (_iterator13.s(); !(_step13 = _iterator13.n()).done;) {
          var p = _step13.value;
          if (p.alive) p.update();
        }
      } catch (err) {
        _iterator13.e(err);
      } finally {
        _iterator13.f();
      }
      var collisionResult = CollisionSystem.checkCollisions(this.getState());
      var _iterator14 = _createForOfIteratorHelper(collisionResult.saucerHits),
        _step14;
      try {
        for (_iterator14.s(); !(_step14 = _iterator14.n()).done;) {
          var _this$particles2;
          var hit = _step14.value;
          this.playerScore += CONFIG.HIT_SAUCER_SCORE;
          _callSpread((_this$particles2 = this.particles).push, _this$particles2, _toConsumableArray(Particle.createExplosion(hit.missile.x, hit.missile.y, CONFIG.EXPLOSION_PARTICLE_COUNT, CONFIG.EXPLOSION_PARTICLE_SPEED)));
          this.sound.saucerHit();
          this.saucerRespawnTimers[hit.saucerIndex] = CONFIG.SAUCER_RESPAWN_DELAY;
        }
      } catch (err) {
        _iterator14.e(err);
      } finally {
        _iterator14.f();
      }
      if (collisionResult.playerHit && this.ship && this.ship.alive) {
        var _this$particles;
        this.saucerScore += CONFIG.HIT_PLAYER_SCORE;
        _callSpread((_this$particles = this.particles).push, _this$particles, _toConsumableArray(Particle.createExplosion(this.ship.x, this.ship.y, CONFIG.EXPLOSION_PARTICLE_COUNT * 2, CONFIG.EXPLOSION_PARTICLE_SPEED)));
        this.ship.alive = false;
        this.sound.playerHit();
        this.state = 'playerDeath';
        this.playerRespawnTimer = CONFIG.PLAYER_RESPAWN_DELAY;
      }
      var _iterator15 = _createForOfIteratorHelper(collisionResult.shipBodyHits),
        _step15;
      try {
        for (_iterator15.s(); !(_step15 = _iterator15.n()).done;) {
          var _hit = _step15.value;
          this.saucerRespawnTimers[_hit.saucerIndex] = CONFIG.SAUCER_RESPAWN_DELAY;
        }
      } catch (err) {
        _iterator15.e(err);
      } finally {
        _iterator15.f();
      }
      for (var i = 0; i < 2; i++) {
        if (this.saucerRespawnTimers[i] > 0) {
          this.saucerRespawnTimers[i] -= dt;
          if (this.saucerRespawnTimers[i] <= 0 && !this.saucers[i].alive) {
            this.saucers[i].respawn();
          }
        }
      }
      this.playerMissiles = this.playerMissiles.filter(function (m) {
        return m.alive;
      });
      this.saucerMissiles = this.saucerMissiles.filter(function (m) {
        return m.alive;
      });
      this.particles = this.particles.filter(function (p) {
        return p.alive;
      });
    }
  }, {
    key: "updatePlayerDeath",
    value: function updatePlayerDeath(dt) {
      var _iterator16 = _createForOfIteratorHelper(this.saucers),
        _step16;
      try {
        for (_iterator16.s(); !(_step16 = _iterator16.n()).done;) {
          var saucer = _step16.value;
          if (saucer.alive) saucer.update(dt);
        }
      } catch (err) {
        _iterator16.e(err);
      } finally {
        _iterator16.f();
      }
      var _iterator17 = _createForOfIteratorHelper(this.saucerMissiles),
        _step17;
      try {
        for (_iterator17.s(); !(_step17 = _iterator17.n()).done;) {
          var m = _step17.value;
          if (m.alive) m.update();
        }
      } catch (err) {
        _iterator17.e(err);
      } finally {
        _iterator17.f();
      }
      var _iterator18 = _createForOfIteratorHelper(this.particles),
        _step18;
      try {
        for (_iterator18.s(); !(_step18 = _iterator18.n()).done;) {
          var p = _step18.value;
          if (p.alive) p.update();
        }
      } catch (err) {
        _iterator18.e(err);
      } finally {
        _iterator18.f();
      }
      this.particles = this.particles.filter(function (p) {
        return p.alive;
      });
      this.saucerMissiles = this.saucerMissiles.filter(function (m) {
        return m.alive;
      });
      for (var i = 0; i < 2; i++) {
        if (this.saucerRespawnTimers[i] > 0) {
          this.saucerRespawnTimers[i] -= dt;
          if (this.saucerRespawnTimers[i] <= 0 && !this.saucers[i].alive) {
            this.saucers[i].respawn();
          }
        }
      }
      this.roundTimer -= dt / 1000;
      if (this.roundTimer <= 0) {
        this.roundTimer = 0;
        this.endRound();
        return;
      }
      this.playerRespawnTimer -= dt;
      if (this.playerRespawnTimer <= 0) {
        this.ship.respawn();
        this.state = 'playing';
      }
    }
  }, {
    key: "endRound",
    value: function endRound() {
      this.state = 'roundEnd';
      this.stateTimer = 1500;
      this.sound.saucerHumStop();
      this.sound.roundEnd();
    }
  }, {
    key: "updateRoundEnd",
    value: function updateRoundEnd(dt) {
      var _iterator19 = _createForOfIteratorHelper(this.particles),
        _step19;
      try {
        for (_iterator19.s(); !(_step19 = _iterator19.n()).done;) {
          var p = _step19.value;
          if (p.alive) p.update();
        }
      } catch (err) {
        _iterator19.e(err);
      } finally {
        _iterator19.f();
      }
      this.particles = this.particles.filter(function (p) {
        return p.alive;
      });
      this.stateTimer -= dt;
      if (this.stateTimer <= 0) {
        if (this.playerScore > this.saucerScore) {
          this.isBonus = true;
          this.state = 'roundResult';
          this.stateTimer = 3000;
          this.sound.bonusRound();
        } else {
          this.isBonus = false;
          this.state = 'gameOver';
          this.stateTimer = CONFIG.GAME_OVER_DURATION;
          this.sound.gameOver();
        }
      }
    }
  }, {
    key: "updateRoundResult",
    value: function updateRoundResult(dt) {
      this.stateTimer -= dt;
      if (this.stateTimer <= 0) {
        this.roundNumber++;
        this.startRound();
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver(dt) {
      this.stateTimer -= dt;
      var totalScore = this.playerScore;
      if (totalScore > this.highScore) {
        this.highScore = totalScore;
        localStorage.setItem('cs_highscore', String(this.highScore));
      }
      if (this.stateTimer <= 0) {
        this.state = 'attract';
      }
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        ship: this.ship,
        saucers: this.saucers,
        playerMissiles: this.playerMissiles,
        saucerMissiles: this.saucerMissiles,
        particles: this.particles,
        stars: this.stars,
        playerScore: this.playerScore,
        saucerScore: this.saucerScore,
        roundTimer: this.roundTimer,
        roundNumber: this.roundNumber,
        highScore: this.highScore,
        stateTimer: this.stateTimer,
        attractSpinAngle: this.attractSpinAngle,
        isBonus: this.isBonus
      };
    }
  }, {
    key: "renderFrame",
    value: function renderFrame(dt) {
      this.update(dt);
      this.renderer.render(this.getState());
    }
  }]);
}();
(function () {
  var canvas = document.getElementById('gameCanvas');
  var game = new Game(canvas);
  var lastTime = 0;
  function gameLoop(timestamp) {
    if (!lastTime) lastTime = timestamp;
    var dt = timestamp - lastTime;
    lastTime = timestamp;
    if (dt > CONFIG.MAX_DELTA) dt = CONFIG.FRAME_TIME;
    game.renderFrame(dt);
    requestAnimationFrame(gameLoop);
  }
  requestAnimationFrame(gameLoop);
})();
