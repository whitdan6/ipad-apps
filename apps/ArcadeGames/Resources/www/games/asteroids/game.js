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
function _classCallCheck(a, o) { if (!{}.isPrototypeOf.call(o.prototype, a)) throw new TypeError("Cannot call a class as a function"); }
function _defineProperties(r, t) { for (var o = 0; o < t.length; o++) { var i = t[o]; i.enumerable = i.enumerable || !1, i.configurable = !0, "value" in i && (i.writable = !0), Object.defineProperty(r, _toPropertyKey(i.key), i); } }
function _createClass(e, r, t) { return r && _defineProperties(e.prototype, r), t && _defineProperties(e, t), Object.defineProperty(e, "prototype", { writable: !1 }), e; }
function _toPropertyKey(r) { var o = _toPrimitive(r, "string"); return "symbol" == _typeof(o) ? o : o + ""; }
function _toPrimitive(t, e) { if ("object" != _typeof(t) && "function" != typeof t || !t) return t; for (var i, o, r = _toPrimitive.call, n = "undefined" != typeof Symbol && null != (i = t[Symbol.toPrimitive]), f = n ? 1 : 2; f--;) if ((n || "function" == typeof (i = "string" === e == !f ? t.valueOf : t.toString)) && ("object" != _typeof(o = n ? r.call(i, t, e || "default") : r.call(i, t)) && "function" != typeof o || !o)) return o; throw new TypeError(n ? "@@toPrimitive must return a primitive value." : "Cannot convert object to primitive value"); }
var CONFIG = Object.freeze({
  WIDTH: 1024,
  HEIGHT: 768,
  SHIP_ROTATION_SPEED: 5,
  SHIP_THRUST: 0.1,
  SHIP_MAX_SPEED: 8,
  SHIP_DRAG: 0.99,
  SHIP_RADIUS: 12,
  SHIP_INVULN_TIME: 3000,
  SHIP_BLINK_RATE: 100,
  BULLET_SPEED: 10,
  BULLET_LIFETIME: 45,
  MAX_BULLETS: 4,
  BULLET_RADIUS: 2,
  ASTEROID_SPEEDS: [1, 2, 3],
  ASTEROID_RADII: [40, 20, 10],
  ASTEROID_SCORES: [20, 50, 100],
  INITIAL_ASTEROIDS: 4,
  ASTEROIDS_PER_WAVE: 2,
  MAX_INITIAL_ASTEROIDS: 11,
  MAX_ASTEROIDS: 26,
  ASTEROID_SPLIT_SPEED_MULT: 1.5,
  UFO_SCORE_LARGE: 200,
  UFO_SCORE_SMALL: 1000,
  UFO_SPEED: 2,
  UFO_FIRE_INTERVAL_LARGE: 2000,
  UFO_FIRE_INTERVAL_SMALL: 1500,
  UFO_DIRECTION_CHANGE: 1500,
  UFO_SPAWN_INTERVAL: 15000,
  UFO_SPAWN_MIN_INTERVAL: 7000,
  UFO_SMALL_THRESHOLD: 10000,
  UFO_RADIUS_LARGE: 20,
  UFO_RADIUS_SMALL: 10,
  HYPERSPACE_EXPLODE_CHANCE: 0.28,
  STARTING_LIVES: 3,
  EXTRA_LIFE_SCORE: 10000,
  WAVE_DELAY: 2000,
  RESPAWN_DELAY: 2000,
  SAFE_ZONE_RADIUS: 120,
  GAME_OVER_DURATION: 3000,
  GLOW_COLOR: 'rgba(200, 255, 255, 1)',
  DIM_GLOW_COLOR: 'rgba(200, 255, 255, 0.7)',
  STROKE_COLOR: '#ffffff',
  PHOSPHOR_ALPHA: 0.15,
  VIGNETTE_STRENGTH: 0.4,
  HEARTBEAT_MAX_INTERVAL: 1200,
  HEARTBEAT_MIN_INTERVAL: 200,
  FPS: 60,
  FRAME_TIME: 1000 / 60,
  MAX_DELTA: 200
});
var MathUtils = {
  degToRad: function degToRad(deg) {
    return deg * Math.PI / 180;
  },
  wrapPosition: function wrapPosition(x, y) {
    var w = CONFIG.WIDTH;
    var h = CONFIG.HEIGHT;
    return [(x % w + w) % w, (y % h + h) % h];
  },
  randomRange: function randomRange(min, max) {
    return Math.random() * (max - min) + min;
  },
  randomInt: function randomInt(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
  },
  distanceSq: function distanceSq(x1, y1, x2, y2) {
    var dx = x1 - x2;
    var dy = y1 - y2;
    return dx * dx + dy * dy;
  },
  toroidalDistanceSq: function toroidalDistanceSq(x1, y1, x2, y2) {
    var w = CONFIG.WIDTH;
    var h = CONFIG.HEIGHT;
    var dx = Math.abs(x1 - x2);
    var dy = Math.abs(y1 - y2);
    if (dx > w / 2) dx = w - dx;
    if (dy > h / 2) dy = h - dy;
    return dx * dx + dy * dy;
  },
  circlesOverlap: function circlesOverlap(x1, y1, r1, x2, y2, r2) {
    var radSum = r1 + r2;
    return this.toroidalDistanceSq(x1, y1, x2, y2) < radSum * radSum;
  },
  pointInPolygon: function pointInPolygon(px, py, vertices) {
    var inside = false;
    var n = vertices.length;
    for (var i = 0, j = n - 1; i < n; j = i++) {
      var xi = vertices[i][0],
        yi = vertices[i][1];
      var xj = vertices[j][0],
        yj = vertices[j][1];
      if (yi > py !== yj > py && px < (xj - xi) * (py - yi) / (yj - yi) + xi) {
        inside = !inside;
      }
    }
    return inside;
  },
  rotatePoint: function rotatePoint(x, y, angle) {
    var cos = Math.cos(angle);
    var sin = Math.sin(angle);
    return [x * cos - y * sin, x * sin + y * cos];
  },
  randomDirection: function randomDirection() {
    return Math.random() * Math.PI * 2;
  }
};
var SHAPES = {
  SHIP: [[0, -15], [10, 10], [4, 7], [-4, 7], [-10, 10]],
  THRUST_FLAME: [[4, 7], [0, 14], [-4, 7]],
  ASTEROID_SHAPES: [[[0.0, -1.0], [0.4, -0.75], [0.85, -0.55], [1.0, -0.1], [0.7, 0.25], [0.95, 0.6], [0.5, 1.0], [0.1, 0.75], [-0.4, 0.95], [-0.8, 0.55], [-1.0, 0.1], [-0.65, -0.6]], [[-0.15, -1.0], [0.35, -0.85], [0.8, -0.65], [1.0, -0.2], [0.85, 0.3], [0.55, 0.75], [0.2, 1.0], [-0.3, 0.85], [-0.7, 0.65], [-1.0, 0.15], [-0.85, -0.35], [-0.5, -0.8]], [[0.1, -1.0], [0.55, -0.7], [0.9, -0.45], [1.0, 0.1], [0.75, 0.55], [0.35, 0.95], [-0.2, 1.0], [-0.65, 0.7], [-0.95, 0.25], [-1.0, -0.3], [-0.6, -0.75]], [[0.0, -1.0], [0.5, -0.85], [0.75, -0.5], [1.0, -0.15], [0.85, 0.35], [0.6, 0.7], [0.2, 1.0], [-0.25, 0.8], [-0.65, 0.9], [-0.9, 0.45], [-1.0, -0.1], [-0.7, -0.65]]],
  UFO: [[-1, 0], [-0.6, 0.3], [0.6, 0.3], [1, 0], [0.6, -0.15], [-0.6, -0.15], [-1, 0]],
  UFO_DOME: [[-0.4, -0.15], [-0.25, -0.4], [0.25, -0.4], [0.4, -0.15]],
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
var SoundEngine = function () {
  function SoundEngine() {
    _classCallCheck(this, SoundEngine);
    this.ctx = null;
    this.initialized = false;
    this.masterGain = null;
    this.noiseBuffer = null;
    this.thrustNode = null;
    this.thrustGain = null;
    this.saucerNode = null;
    this.heartbeatTimer = 0;
    this.heartbeatToggle = false;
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
    key: "fire",
    value: function fire() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(1200, t);
      osc.frequency.linearRampToValueAtTime(200, t + 0.06);
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.3, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.06);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.06);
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
    }
  }, {
    key: "thrustOff",
    value: function thrustOff() {
      if (!this.initialized) return;
      if (!this.thrustNode) return;
      this.thrustNode.stop();
      this.thrustNode.disconnect();
      this.thrustGain.disconnect();
      this.thrustNode = null;
      this.thrustGain = null;
    }
  }, {
    key: "explosionSmall",
    value: function explosionSmall() {
      this.playNoise(0.1, 400, 0.3);
    }
  }, {
    key: "explosionMedium",
    value: function explosionMedium() {
      this.playNoise(0.2, 200, 0.4);
    }
  }, {
    key: "explosionLarge",
    value: function explosionLarge() {
      this.playNoise(0.4, 100, 0.5);
    }
  }, {
    key: "shipExplosion",
    value: function shipExplosion() {
      if (!this.initialized) return;
      this.playNoise(0.6, 100, 0.5);
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(200, t);
      osc.frequency.linearRampToValueAtTime(60, t + 0.6);
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.4, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.6);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.6);
    }
  }, {
    key: "heartbeat",
    value: function heartbeat(tempo) {
      if (!this.initialized) return;
      this.heartbeatTimer -= CONFIG.FRAME_TIME;
      if (this.heartbeatTimer > 0) return;
      this.heartbeatTimer = tempo;
      var t = this.ctx.currentTime;
      var freq = this.heartbeatToggle ? 50 : 60;
      this.heartbeatToggle = !this.heartbeatToggle;
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.value = freq;
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.4, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.08);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.08);
    }
  }, {
    key: "saucerStart",
    value: function saucerStart(isSmall) {
      if (!this.initialized) return;
      if (this.saucerNode) this.saucerStop();
      var baseFreq = isSmall ? 900 : 400;
      var osc1 = this.ctx.createOscillator();
      osc1.type = 'square';
      osc1.frequency.value = baseFreq;
      var osc2 = this.ctx.createOscillator();
      osc2.type = 'square';
      osc2.frequency.value = baseFreq * 1.02;
      var lfo = this.ctx.createOscillator();
      lfo.type = 'sine';
      lfo.frequency.value = isSmall ? 8 : 4;
      var lfoGain = this.ctx.createGain();
      lfoGain.gain.value = baseFreq * 0.1;
      lfo.connect(lfoGain);
      lfoGain.connect(osc1.frequency);
      lfoGain.connect(osc2.frequency);
      var gn = this.ctx.createGain();
      gn.gain.value = 0.15;
      osc1.connect(gn);
      osc2.connect(gn);
      gn.connect(this.masterGain);
      osc1.start();
      osc2.start();
      lfo.start();
      this.saucerNode = {
        osc1: osc1,
        osc2: osc2,
        lfo: lfo,
        lfoGain: lfoGain,
        gain: gn
      };
    }
  }, {
    key: "saucerStop",
    value: function saucerStop() {
      if (!this.initialized || !this.saucerNode) return;
      var s = this.saucerNode;
      s.osc1.stop();
      s.osc2.stop();
      s.lfo.stop();
      s.osc1.disconnect();
      s.osc2.disconnect();
      s.lfo.disconnect();
      s.lfoGain.disconnect();
      s.gain.disconnect();
      this.saucerNode = null;
    }
  }, {
    key: "saucerFire",
    value: function saucerFire() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'triangle';
      osc.frequency.setValueAtTime(600, t);
      osc.frequency.linearRampToValueAtTime(400, t + 0.08);
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.25, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.08);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.08);
    }
  }, {
    key: "extraLife",
    value: function extraLife() {
      var _this = this;
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var notes = [523, 659, 784, 1047];
      notes.forEach(function (freq, i) {
        var osc = _this.ctx.createOscillator();
        osc.type = 'sine';
        osc.frequency.value = freq;
        var gn = _this.ctx.createGain();
        var start = t + i * 0.08;
        gn.gain.setValueAtTime(0, start);
        gn.gain.linearRampToValueAtTime(0.2, start + 0.01);
        gn.gain.linearRampToValueAtTime(0, start + 0.08);
        osc.connect(gn);
        gn.connect(_this.masterGain);
        osc.start(start);
        osc.stop(start + 0.08);
      });
    }
  }, {
    key: "hyperspace",
    value: function hyperspace() {
      if (!this.initialized) return;
      this.playNoise(0.15, 300, 0.3);
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(400, t);
      osc.frequency.linearRampToValueAtTime(80, t + 0.2);
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.3, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.2);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.2);
    }
  }, {
    key: "coinInsert",
    value: function coinInsert() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.value = 880;
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.3, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.12);
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.12);
    }
  }]);
}();
var InputHandler = function () {
  function InputHandler() {
    var _this2 = this;
    _classCallCheck(this, InputHandler);
    this.keysDown = new Set();
    this.keysJustPressed = new Set();
    this._onKeyDown = function (e) {
      if (['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', ' '].includes(e.key)) {
        e.preventDefault();
      }
      if (!_this2.keysDown.has(e.key)) {
        _this2.keysJustPressed.add(e.key);
      }
      _this2.keysDown.add(e.key);
    };
    this._onKeyUp = function (e) {
      _this2.keysDown["delete"](e.key);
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
    key: "isFire",
    value: function isFire() {
      return this.justPressed(' ');
    }
  }, {
    key: "isHyperspace",
    value: function isHyperspace() {
      return this.justPressed('Shift');
    }
  }, {
    key: "isStart",
    value: function isStart() {
      return this.justPressed('Enter');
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
      var _this3 = this;
      var angle = overrideAngle !== undefined ? overrideAngle : this.angle;
      var cos = Math.cos(angle);
      var sin = Math.sin(angle);
      var s = scale || 1;
      return shape.map(function (v) {
        return [_this3.x + (v[0] * cos - v[1] * sin) * s, _this3.y + (v[0] * sin + v[1] * cos) * s];
      });
    }
  }]);
}();
var Ship = function (_Entity) {
  function Ship() {
    var _this4;
    _classCallCheck(this, Ship);
    _this4 = _callSuper(this, Ship, [CONFIG.WIDTH / 2, CONFIG.HEIGHT / 2, CONFIG.SHIP_RADIUS]);
    _this4.rotatingLeft = false;
    _this4.rotatingRight = false;
    _this4.thrusting = false;
    _this4.invulnerable = false;
    _this4.invulnTimer = 0;
    return _this4;
  }
  _inherits(Ship, _Entity);
  return _createClass(Ship, [{
    key: "update",
    value: function update() {
      var rotSpeed = MathUtils.degToRad(CONFIG.SHIP_ROTATION_SPEED);
      if (this.rotatingLeft) this.angle -= rotSpeed;
      if (this.rotatingRight) this.angle += rotSpeed;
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
        this.invulnTimer -= CONFIG.FRAME_TIME;
        if (this.invulnTimer <= 0) {
          this.invulnerable = false;
        }
      }
    }
  }, {
    key: "fire",
    value: function fire() {
      var noseX = this.x + Math.sin(this.angle) * CONFIG.SHIP_RADIUS;
      var noseY = this.y - Math.cos(this.angle) * CONFIG.SHIP_RADIUS;
      return new Bullet(noseX, noseY, this.angle, true);
    }
  }, {
    key: "hyperspace",
    value: function hyperspace() {
      if (Math.random() < CONFIG.HYPERSPACE_EXPLODE_CHANCE) {
        return false;
      }
      this.x = Math.random() * CONFIG.WIDTH;
      this.y = Math.random() * CONFIG.HEIGHT;
      this.vx = 0;
      this.vy = 0;
      return true;
    }
  }, {
    key: "respawn",
    value: function respawn() {
      this.x = CONFIG.WIDTH / 2;
      this.y = CONFIG.HEIGHT / 2;
      this.vx = 0;
      this.vy = 0;
      this.angle = 0;
      this.rotatingLeft = false;
      this.rotatingRight = false;
      this.thrusting = false;
      this.invulnerable = true;
      this.invulnTimer = CONFIG.SHIP_INVULN_TIME;
      this.alive = true;
    }
  }, {
    key: "getVertices",
    value: function getVertices() {
      return this.getTransformedVertices(SHAPES.SHIP);
    }
  }, {
    key: "getFlameVertices",
    value: function getFlameVertices() {
      if (!this.thrusting) return null;
      var flicker = 0.6 + Math.random() * 0.6;
      return this.getTransformedVertices(SHAPES.THRUST_FLAME, flicker);
    }
  }]);
}(Entity);
var Asteroid = function (_Entity2) {
  function Asteroid(x, y, size) {
    var _this5;
    _classCallCheck(this, Asteroid);
    var radius = CONFIG.ASTEROID_RADII[size];
    _this5 = _callSuper(this, Asteroid, [x, y, radius]);
    _this5.size = size;
    _this5.shapeVariant = Math.floor(Math.random() * SHAPES.ASTEROID_SHAPES.length);
    var angle = MathUtils.randomDirection();
    var baseSpeed = CONFIG.ASTEROID_SPEEDS[size];
    var speed = baseSpeed * (0.5 + Math.random());
    _this5.vx = Math.cos(angle) * speed;
    _this5.vy = Math.sin(angle) * speed;
    _this5.spinRate = (Math.random() - 0.5) * 0.04;
    _this5.spinAngle = Math.random() * Math.PI * 2;
    return _this5;
  }
  _inherits(Asteroid, _Entity2);
  return _createClass(Asteroid, [{
    key: "update",
    value: function update() {
      this.spinAngle += this.spinRate;
      _superPropGet(Asteroid, "update", this, 3)([]);
    }
  }, {
    key: "split",
    value: function split() {
      if (this.size >= 2) return [];
      var newSize = this.size + 1;
      var children = [];
      for (var i = 0; i < 2; i++) {
        var child = new Asteroid(this.x, this.y, newSize);
        var offsetAngle = (i === 0 ? -1 : 1) * (Math.PI / 4 + Math.random() * Math.PI / 4);
        var parentSpeed = Math.sqrt(this.vx * this.vx + this.vy * this.vy);
        var parentAngle = Math.atan2(this.vy, this.vx);
        var newAngle = parentAngle + offsetAngle;
        var newSpeed = parentSpeed * CONFIG.ASTEROID_SPLIT_SPEED_MULT;
        child.vx = Math.cos(newAngle) * newSpeed;
        child.vy = Math.sin(newAngle) * newSpeed;
        children.push(child);
      }
      return children;
    }
  }, {
    key: "getVertices",
    value: function getVertices() {
      return this.getTransformedVertices(SHAPES.ASTEROID_SHAPES[this.shapeVariant], this.radius, this.spinAngle);
    }
  }]);
}(Entity);
var Bullet = function (_Entity3) {
  function Bullet(x, y, angle, isPlayerBullet) {
    var _this6;
    _classCallCheck(this, Bullet);
    _this6 = _callSuper(this, Bullet, [x, y, CONFIG.BULLET_RADIUS]);
    _this6.vx = Math.sin(angle) * CONFIG.BULLET_SPEED;
    _this6.vy = -Math.cos(angle) * CONFIG.BULLET_SPEED;
    _this6.lifetime = CONFIG.BULLET_LIFETIME;
    _this6.isPlayerBullet = isPlayerBullet;
    return _this6;
  }
  _inherits(Bullet, _Entity3);
  return _createClass(Bullet, [{
    key: "update",
    value: function update() {
      this.lifetime--;
      if (this.lifetime <= 0) {
        this.alive = false;
        return;
      }
      _superPropGet(Bullet, "update", this, 3)([]);
    }
  }]);
}(Entity);
var UFO = function (_Entity4) {
  function UFO(isSmall) {
    var _this7;
    _classCallCheck(this, UFO);
    var radius = isSmall ? CONFIG.UFO_RADIUS_SMALL : CONFIG.UFO_RADIUS_LARGE;
    var fromLeft = Math.random() < 0.5;
    var x = fromLeft ? -radius : CONFIG.WIDTH + radius;
    var y = Math.random() * CONFIG.HEIGHT;
    _this7 = _callSuper(this, UFO, [x, y, radius]);
    _this7.isSmall = isSmall;
    _this7.direction = fromLeft ? 1 : -1;
    _this7.dirChangeTimer = CONFIG.UFO_DIRECTION_CHANGE + Math.random() * CONFIG.UFO_DIRECTION_CHANGE;
    var fireInterval = isSmall ? CONFIG.UFO_FIRE_INTERVAL_SMALL : CONFIG.UFO_FIRE_INTERVAL_LARGE;
    _this7.fireTimer = fireInterval * (0.5 + Math.random() * 0.5);
    _this7.fireInterval = fireInterval;
    _this7.vx = CONFIG.UFO_SPEED * _this7.direction;
    _this7.vy = 0;
    return _this7;
  }
  _inherits(UFO, _Entity4);
  return _createClass(UFO, [{
    key: "update",
    value: function update() {
      this.dirChangeTimer -= CONFIG.FRAME_TIME;
      if (this.dirChangeTimer <= 0) {
        this.dirChangeTimer = CONFIG.UFO_DIRECTION_CHANGE + Math.random() * CONFIG.UFO_DIRECTION_CHANGE;
        this.vy = (Math.random() - 0.5) * CONFIG.UFO_SPEED * 1.5;
      }
      this.fireTimer -= CONFIG.FRAME_TIME;
      this.x += this.vx;
      this.y += this.vy;
      if (this.y < 0) this.y += CONFIG.HEIGHT;
      if (this.y > CONFIG.HEIGHT) this.y -= CONFIG.HEIGHT;
      if (this.direction > 0 && this.x > CONFIG.WIDTH + this.radius * 2) {
        this.alive = false;
      } else if (this.direction < 0 && this.x < -this.radius * 2) {
        this.alive = false;
      }
    }
  }, {
    key: "shouldFire",
    value: function shouldFire() {
      if (this.fireTimer <= 0) {
        this.fireTimer = this.fireInterval * (0.5 + Math.random() * 0.5);
        return true;
      }
      return false;
    }
  }, {
    key: "fire",
    value: function fire(shipX, shipY, playerScore) {
      var angle;
      if (this.isSmall) {
        var aimAngle = Math.atan2(shipX - this.x, -(shipY - this.y));
        var maxInaccuracy = MathUtils.degToRad(30);
        var minInaccuracy = MathUtils.degToRad(5);
        var difficulty = Math.min(1, (playerScore || 0) / 40000);
        var inaccuracy = maxInaccuracy - (maxInaccuracy - minInaccuracy) * difficulty;
        angle = aimAngle + (Math.random() - 0.5) * 2 * inaccuracy;
      } else {
        angle = MathUtils.randomDirection();
      }
      return new Bullet(this.x, this.y, angle, false);
    }
  }, {
    key: "getVertices",
    value: function getVertices() {
      var scale = this.isSmall ? CONFIG.UFO_RADIUS_SMALL : CONFIG.UFO_RADIUS_LARGE;
      return this.getTransformedVertices(SHAPES.UFO, scale, 0);
    }
  }, {
    key: "getDomeVertices",
    value: function getDomeVertices() {
      var scale = this.isSmall ? CONFIG.UFO_RADIUS_SMALL : CONFIG.UFO_RADIUS_LARGE;
      return this.getTransformedVertices(SHAPES.UFO_DOME, scale, 0);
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
      this.vx *= 0.99;
      this.vy *= 0.99;
    }
  }], [{
    key: "createExplosion",
    value: function createExplosion(x, y, count, speed) {
      var particles = [];
      for (var i = 0; i < count; i++) {
        var angle = MathUtils.randomDirection();
        var spd = speed * (0.3 + Math.random() * 0.7);
        var lifetime = 20 + Math.floor(Math.random() * 30);
        particles.push(new Particle(x, y, Math.cos(angle) * spd, Math.sin(angle) * spd, lifetime));
      }
      return particles;
    }
  }]);
}();
var CollisionSystem = {
  _toroidalDist: function _toroidalDist(x1, y1, x2, y2) {
    var dx = Math.abs(x1 - x2);
    var dy = Math.abs(y1 - y2);
    if (dx > CONFIG.WIDTH / 2) dx = CONFIG.WIDTH - dx;
    if (dy > CONFIG.HEIGHT / 2) dy = CONFIG.HEIGHT - dy;
    return Math.sqrt(dx * dx + dy * dy);
  },
  _circlesOverlap: function _circlesOverlap(e1, e2) {
    var dist = this._toroidalDist(e1.x, e1.y, e2.x, e2.y);
    return dist < e1.radius + e2.radius;
  },
  _pointInPolygon: function _pointInPolygon(px, py, vertices) {
    var inside = false;
    for (var i = 0, j = vertices.length - 1; i < vertices.length; j = i++) {
      var xi = vertices[i][0],
        yi = vertices[i][1];
      var xj = vertices[j][0],
        yj = vertices[j][1];
      if (yi > py !== yj > py && px < (xj - xi) * (py - yi) / (yj - yi) + xi) {
        inside = !inside;
      }
    }
    return inside;
  },
  _polygonsOverlap: function _polygonsOverlap(vertsA, vertsB) {
    var _iterator = _createForOfIteratorHelper(vertsA),
      _step;
    try {
      for (_iterator.s(); !(_step = _iterator.n()).done;) {
        var v = _step.value;
        if (this._pointInPolygon(v[0], v[1], vertsB)) return true;
      }
    } catch (err) {
      _iterator.e(err);
    } finally {
      _iterator.f();
    }
    var _iterator2 = _createForOfIteratorHelper(vertsB),
      _step2;
    try {
      for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
        var _v = _step2.value;
        if (this._pointInPolygon(_v[0], _v[1], vertsA)) return true;
      }
    } catch (err) {
      _iterator2.e(err);
    } finally {
      _iterator2.f();
    }
    return false;
  },
  _bulletHitsPolygon: function _bulletHitsPolygon(bullet, entity, entityVerts) {
    if (!this._circlesOverlap(bullet, entity)) return false;
    return this._pointInPolygon(bullet.x, bullet.y, entityVerts);
  },
  _entitiesCollide: function _entitiesCollide(e1, verts1, e2, verts2) {
    if (!this._circlesOverlap(e1, e2)) return false;
    return this._polygonsOverlap(verts1, verts2);
  },
  checkCollisions: function checkCollisions(gameState) {
    var ship = gameState.ship,
      asteroids = gameState.asteroids,
      bullets = gameState.bullets,
      ufo = gameState.ufo;
    var result = {
      shipHit: false,
      asteroidHits: [],
      ufoHit: null,
      ufoShipHit: false
    };
    var playerBullets = bullets.filter(function (b) {
      return b.alive && b.isPlayerBullet;
    });
    var ufoBullets = bullets.filter(function (b) {
      return b.alive && !b.isPlayerBullet;
    });
    var asteroidVerts = asteroids.filter(function (a) {
      return a.alive;
    }).map(function (a) {
      return {
        asteroid: a,
        verts: a.getVertices()
      };
    });
    var _iterator3 = _createForOfIteratorHelper(playerBullets),
      _step3;
    try {
      for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
        var _bullet2 = _step3.value;
        if (!_bullet2.alive) continue;
        var _iterator8 = _createForOfIteratorHelper(asteroidVerts),
          _step8;
        try {
          for (_iterator8.s(); !(_step8 = _iterator8.n()).done;) {
            var _step8$value = _step8.value,
              _asteroid = _step8$value.asteroid,
              _verts = _step8$value.verts;
            if (!_asteroid.alive) continue;
            if (this._bulletHitsPolygon(_bullet2, _asteroid, _verts)) {
              _bullet2.alive = false;
              _asteroid.alive = false;
              result.asteroidHits.push({
                asteroid: _asteroid,
                bullet: _bullet2
              });
              break;
            }
          }
        } catch (err) {
          _iterator8.e(err);
        } finally {
          _iterator8.f();
        }
      }
    } catch (err) {
      _iterator3.e(err);
    } finally {
      _iterator3.f();
    }
    if (ufo && ufo.alive) {
      var ufoVerts = ufo.getVertices();
      var _iterator4 = _createForOfIteratorHelper(playerBullets),
        _step4;
      try {
        for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
          var bullet = _step4.value;
          if (!bullet.alive) continue;
          if (this._bulletHitsPolygon(bullet, ufo, ufoVerts)) {
            bullet.alive = false;
            ufo.alive = false;
            result.ufoHit = {
              ufo: ufo,
              bullet: bullet
            };
            break;
          }
        }
      } catch (err) {
        _iterator4.e(err);
      } finally {
        _iterator4.f();
      }
      if (ship && ship.alive && !ship.invulnerable && ufo.alive) {
        var shipVerts = ship.getVertices();
        if (this._entitiesCollide(ship, shipVerts, ufo, ufoVerts)) {
          result.shipHit = true;
          result.ufoShipHit = true;
          ufo.alive = false;
        }
      }
    }
    if (ship && ship.alive && !ship.invulnerable) {
      var _shipVerts = ship.getVertices();
      var _iterator5 = _createForOfIteratorHelper(asteroidVerts),
        _step5;
      try {
        for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
          var _step5$value = _step5.value,
            asteroid = _step5$value.asteroid,
            verts = _step5$value.verts;
          if (!asteroid.alive) continue;
          if (this._entitiesCollide(ship, _shipVerts, asteroid, verts)) {
            result.shipHit = true;
            asteroid.alive = false;
            result.asteroidHits.push({
              asteroid: asteroid,
              bullet: null
            });
            break;
          }
        }
      } catch (err) {
        _iterator5.e(err);
      } finally {
        _iterator5.f();
      }
    }
    if (ship && ship.alive && !ship.invulnerable) {
      var _shipVerts2 = ship.getVertices();
      var _iterator6 = _createForOfIteratorHelper(ufoBullets),
        _step6;
      try {
        for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
          var _bullet = _step6.value;
          if (!_bullet.alive) continue;
          if (this._bulletHitsPolygon(_bullet, ship, _shipVerts2)) {
            _bullet.alive = false;
            result.shipHit = true;
            break;
          }
        }
      } catch (err) {
        _iterator6.e(err);
      } finally {
        _iterator6.f();
      }
    }
    var _iterator7 = _createForOfIteratorHelper(ufoBullets),
      _step7;
    try {
      for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
        var _bullet3 = _step7.value;
        if (!_bullet3.alive) continue;
        var _iterator9 = _createForOfIteratorHelper(asteroidVerts),
          _step9;
        try {
          for (_iterator9.s(); !(_step9 = _iterator9.n()).done;) {
            var _step9$value = _step9.value,
              _asteroid2 = _step9$value.asteroid,
              _verts2 = _step9$value.verts;
            if (!_asteroid2.alive) continue;
            if (this._bulletHitsPolygon(_bullet3, _asteroid2, _verts2)) {
              _bullet3.alive = false;
              _asteroid2.alive = false;
              result.asteroidHits.push({
                asteroid: _asteroid2,
                bullet: _bullet3
              });
              break;
            }
          }
        } catch (err) {
          _iterator9.e(err);
        } finally {
          _iterator9.f();
        }
      }
    } catch (err) {
      _iterator7.e(err);
    } finally {
      _iterator7.f();
    }
    return result;
  },
  isSafeToRespawn: function isSafeToRespawn(asteroids, ufo) {
    var cx = CONFIG.WIDTH / 2;
    var cy = CONFIG.HEIGHT / 2;
    var safe = CONFIG.SAFE_ZONE_RADIUS;
    var _iterator0 = _createForOfIteratorHelper(asteroids),
      _step0;
    try {
      for (_iterator0.s(); !(_step0 = _iterator0.n()).done;) {
        var a = _step0.value;
        if (!a.alive) continue;
        if (this._toroidalDist(cx, cy, a.x, a.y) < safe + a.radius) return false;
      }
    } catch (err) {
      _iterator0.e(err);
    } finally {
      _iterator0.f();
    }
    if (ufo && ufo.alive) {
      if (this._toroidalDist(cx, cy, ufo.x, ufo.y) < safe + ufo.radius) return false;
    }
    return true;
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
      ctx.drawImage(this.vignetteCanvas, 0, 0);
      if (gameState.state === 'attract') {
        this.drawAttractScreen(ctx, gameState);
      } else {
        this.drawHUD(ctx, gameState);
        if (gameState.state === 'gameOver') {
          this.drawGameOver(ctx);
        }
      }
    }
  }, {
    key: "drawEntities",
    value: function drawEntities(ctx, gameState) {
      if (gameState.asteroids) {
        var _iterator1 = _createForOfIteratorHelper(gameState.asteroids),
          _step1;
        try {
          for (_iterator1.s(); !(_step1 = _iterator1.n()).done;) {
            var a = _step1.value;
            if (a.alive) this.drawWithWrap(ctx, a, this.drawAsteroid.bind(this));
          }
        } catch (err) {
          _iterator1.e(err);
        } finally {
          _iterator1.f();
        }
      }
      if (gameState.ship && gameState.ship.alive) {
        this.drawWithWrap(ctx, gameState.ship, this.drawShip.bind(this));
      }
      if (gameState.ufo && gameState.ufo.alive) {
        this.drawWithWrap(ctx, gameState.ufo, this.drawUFO.bind(this));
      }
      if (gameState.bullets) {
        var _iterator10 = _createForOfIteratorHelper(gameState.bullets),
          _step10;
        try {
          for (_iterator10.s(); !(_step10 = _iterator10.n()).done;) {
            var b = _step10.value;
            if (b.alive) this.drawBullet(ctx, b);
          }
        } catch (err) {
          _iterator10.e(err);
        } finally {
          _iterator10.f();
        }
      }
      if (gameState.particles) {
        this.drawParticles(ctx, gameState.particles);
      }
    }
  }, {
    key: "drawWithWrap",
    value: function drawWithWrap(ctx, entity, drawFn) {
      drawFn(ctx, entity);
      var r = entity.radius || 30;
      var ox = entity.x;
      var oy = entity.y;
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
        var blinkPhase = Math.floor(Date.now() / CONFIG.SHIP_BLINK_RATE) % 2;
        if (blinkPhase === 0) return;
      }
      var verts = ship.getVertices();
      this.drawPolygon(ctx, verts, true);
      if (ship.thrusting && Math.random() > 0.3) {
        var flameVerts = ship.getFlameVertices();
        if (flameVerts) {
          ctx.save();
          ctx.strokeStyle = CONFIG.STROKE_COLOR;
          ctx.lineWidth = 1.2;
          ctx.shadowBlur = 10;
          ctx.shadowColor = CONFIG.GLOW_COLOR;
          ctx.beginPath();
          ctx.moveTo(flameVerts[0][0], flameVerts[0][1]);
          for (var i = 1; i < flameVerts.length; i++) {
            ctx.lineTo(flameVerts[i][0], flameVerts[i][1]);
          }
          ctx.closePath();
          ctx.stroke();
          ctx.restore();
        }
      }
    }
  }, {
    key: "drawAsteroid",
    value: function drawAsteroid(ctx, asteroid) {
      this.drawPolygon(ctx, asteroid.getVertices(), true);
    }
  }, {
    key: "drawBullet",
    value: function drawBullet(ctx, bullet) {
      ctx.save();
      ctx.fillStyle = CONFIG.STROKE_COLOR;
      ctx.shadowBlur = 6;
      ctx.shadowColor = CONFIG.GLOW_COLOR;
      ctx.beginPath();
      ctx.arc(bullet.x, bullet.y, CONFIG.BULLET_RADIUS, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
    }
  }, {
    key: "drawUFO",
    value: function drawUFO(ctx, ufo) {
      var bodyVerts = ufo.getVertices();
      this.drawPolygon(ctx, bodyVerts, true);
      var domeVerts = ufo.getDomeVertices();
      this.drawPolygon(ctx, domeVerts, false);
    }
  }, {
    key: "drawParticles",
    value: function drawParticles(ctx, particles) {
      ctx.save();
      var _iterator11 = _createForOfIteratorHelper(particles),
        _step11;
      try {
        for (_iterator11.s(); !(_step11 = _iterator11.n()).done;) {
          var p = _step11.value;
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
        _iterator11.e(err);
      } finally {
        _iterator11.f();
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
          var _iterator12 = _createForOfIteratorHelper(glyph),
            _step12;
          try {
            for (_iterator12.s(); !(_step12 = _iterator12.n()).done;) {
              var stroke = _step12.value;
              if (stroke.length < 2) continue;
              ctx.beginPath();
              ctx.moveTo(cursorX + stroke[0][0] * scale, y + stroke[0][1] * scale);
              for (var p = 1; p < stroke.length; p++) {
                ctx.lineTo(cursorX + stroke[p][0] * scale, y + stroke[p][1] * scale);
              }
              ctx.stroke();
            }
          } catch (err) {
            _iterator12.e(err);
          } finally {
            _iterator12.f();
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
      var scoreStr = String(gameState.score || 0).padStart(2, '0');
      this.drawText(ctx, scoreStr, 30, 30, 3);
      var hiStr = String(gameState.highScore || 0).padStart(2, '0');
      this.drawCenteredText(ctx, hiStr, 30, 2);
      var livesToDraw = Math.min(gameState.lives || 0, 5);
      for (var i = 0; i < livesToDraw; i++) {
        this.drawShipIcon(ctx, 45 + i * 22, 80, 10);
      }
    }
  }, {
    key: "drawShipIcon",
    value: function drawShipIcon(ctx, x, y, size) {
      var scale = size / 15;
      var verts = SHAPES.SHIP;
      ctx.save();
      ctx.strokeStyle = CONFIG.STROKE_COLOR;
      ctx.lineWidth = 1.2;
      ctx.shadowBlur = 4;
      ctx.shadowColor = CONFIG.DIM_GLOW_COLOR;
      ctx.beginPath();
      ctx.moveTo(x + verts[0][0] * scale, y + verts[0][1] * scale);
      for (var i = 1; i < verts.length; i++) {
        ctx.lineTo(x + verts[i][0] * scale, y + verts[i][1] * scale);
      }
      ctx.closePath();
      ctx.stroke();
      ctx.restore();
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen(ctx, gameState) {
      this.drawCenteredText(ctx, 'ASTEROIDS', 180, 7);
      this.drawCenteredText(ctx, 'HIGH SCORE', 310, 2);
      this.drawCenteredText(ctx, String(gameState.highScore || 0), 345, 2.5);
      this.drawCenteredText(ctx, 'ARROWS  MOVE', 395, 1.5);
      this.drawCenteredText(ctx, 'SPACE  FIRE', 415, 1.5);
      this.drawCenteredText(ctx, 'SHIFT  HYPERSPACE', 435, 1.5);
      this.drawCenteredText(ctx, 'ENTER  START', 455, 1.5);
      if (Math.floor(this.frameCount / 30) % 2 === 0) {
        this.drawCenteredText(ctx, 'INSERT COIN', 480, 3);
      }
      this.drawCenteredText(ctx, 'PUSH START', 540, 2);
      this.drawCenteredText(ctx, '1979 ATARI', CONFIG.HEIGHT - 50, 1.5);
    }
  }, {
    key: "drawGameOver",
    value: function drawGameOver(ctx) {
      this.drawCenteredText(ctx, 'GAME OVER', CONFIG.HEIGHT / 2 - 20, 5);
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
    this.ship = null;
    this.asteroids = [];
    this.bullets = [];
    this.particles = [];
    this.ufo = null;
    this.score = 0;
    this.highScore = parseInt(localStorage.getItem('asteroids_highscore')) || 0;
    this.lives = 0;
    this.wave = 0;
    this.nextExtraLife = CONFIG.EXTRA_LIFE_SCORE;
    this.waveTimer = 0;
    this.respawnTimer = 0;
    this.gameOverTimer = 0;
    this.ufoTimer = 0;
    this.spawnAttractAsteroids();
  }
  return _createClass(Game, [{
    key: "spawnAttractAsteroids",
    value: function spawnAttractAsteroids() {
      this.asteroids = [];
      for (var i = 0; i < 6; i++) {
        this.asteroids.push(new Asteroid(Math.random() * CONFIG.WIDTH, Math.random() * CONFIG.HEIGHT, 0));
      }
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.sound.init();
      this.sound.coinInsert();
      this.state = 'playing';
      this.score = 0;
      this.lives = CONFIG.STARTING_LIVES;
      this.wave = 0;
      this.nextExtraLife = CONFIG.EXTRA_LIFE_SCORE;
      this.bullets = [];
      this.particles = [];
      this.ufo = null;
      this.ufoTimer = CONFIG.UFO_SPAWN_INTERVAL;
      this.ship = new Ship();
      this.ship.invulnerable = true;
      this.ship.invulnTimer = CONFIG.SHIP_INVULN_TIME;
      this.startWave();
    }
  }, {
    key: "startWave",
    value: function startWave() {
      this.wave++;
      var count = Math.min(CONFIG.INITIAL_ASTEROIDS + (this.wave - 1) * CONFIG.ASTEROIDS_PER_WAVE, CONFIG.MAX_INITIAL_ASTEROIDS);
      this.asteroids = [];
      for (var i = 0; i < count; i++) {
        var x = void 0,
          y = void 0;
        do {
          x = Math.random() * CONFIG.WIDTH;
          y = Math.random() * CONFIG.HEIGHT;
        } while (MathUtils.distanceSq(x, y, CONFIG.WIDTH / 2, CONFIG.HEIGHT / 2) < CONFIG.SAFE_ZONE_RADIUS * CONFIG.SAFE_ZONE_RADIUS);
        this.asteroids.push(new Asteroid(x, y, 0));
      }
      this.waveTimer = 0;
    }
  }, {
    key: "addScore",
    value: function addScore(points) {
      this.score += points;
      if (this.score >= this.nextExtraLife) {
        this.lives++;
        this.nextExtraLife += CONFIG.EXTRA_LIFE_SCORE;
        this.sound.extraLife();
      }
      if (this.score > this.highScore) {
        this.highScore = this.score;
      }
    }
  }, {
    key: "destroyShip",
    value: function destroyShip() {
      var _this$particles;
      if (!this.ship) return;
      this.ship.alive = false;
      this.sound.shipExplosion();
      this.sound.thrustOff();
      _callSpread((_this$particles = this.particles).push, _this$particles, _toConsumableArray(Particle.createExplosion(this.ship.x, this.ship.y, 20, 3)));
      this.lives--;
      if (this.lives <= 0) {
        this.state = 'gameOver';
        this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
      } else {
        this.state = 'respawning';
        this.respawnTimer = CONFIG.RESPAWN_DELAY;
      }
    }
  }, {
    key: "destroyAsteroid",
    value: function destroyAsteroid(asteroid) {
      var _this$particles2;
      this.addScore(CONFIG.ASTEROID_SCORES[asteroid.size]);
      var explosionSizes = [{
        count: 12,
        speed: 2,
        sound: 'explosionLarge'
      }, {
        count: 8,
        speed: 2.5,
        sound: 'explosionMedium'
      }, {
        count: 5,
        speed: 3,
        sound: 'explosionSmall'
      }];
      var fx = explosionSizes[asteroid.size];
      _callSpread((_this$particles2 = this.particles).push, _this$particles2, _toConsumableArray(Particle.createExplosion(asteroid.x, asteroid.y, fx.count, fx.speed)));
      this.sound[fx.sound]();
      var children = asteroid.split();
      var _iterator13 = _createForOfIteratorHelper(children),
        _step13;
      try {
        for (_iterator13.s(); !(_step13 = _iterator13.n()).done;) {
          var child = _step13.value;
          if (this.asteroids.length < CONFIG.MAX_ASTEROIDS) {
            this.asteroids.push(child);
          }
        }
      } catch (err) {
        _iterator13.e(err);
      } finally {
        _iterator13.f();
      }
    }
  }, {
    key: "destroyUFO",
    value: function destroyUFO(ufo) {
      var _this$particles3;
      this.addScore(ufo.isSmall ? CONFIG.UFO_SCORE_SMALL : CONFIG.UFO_SCORE_LARGE);
      _callSpread((_this$particles3 = this.particles).push, _this$particles3, _toConsumableArray(Particle.createExplosion(ufo.x, ufo.y, 15, 2.5)));
      this.sound.explosionLarge();
      this.sound.saucerStop();
      this.ufo = null;
    }
  }, {
    key: "spawnUFO",
    value: function spawnUFO() {
      var isSmall = this.score >= CONFIG.UFO_SMALL_THRESHOLD && Math.random() < 0.5;
      this.ufo = new UFO(isSmall);
      this.sound.saucerStart(isSmall);
    }
  }, {
    key: "getHeartbeatTempo",
    value: function getHeartbeatTempo() {
      var liveAsteroids = this.asteroids.filter(function (a) {
        return a.alive;
      }).length;
      var totalPossible = Math.min(CONFIG.INITIAL_ASTEROIDS + (this.wave - 1) * CONFIG.ASTEROIDS_PER_WAVE, CONFIG.MAX_INITIAL_ASTEROIDS) * 7;
      var ratio = liveAsteroids / Math.max(totalPossible, 1);
      return CONFIG.HEARTBEAT_MIN_INTERVAL + ratio * (CONFIG.HEARTBEAT_MAX_INTERVAL - CONFIG.HEARTBEAT_MIN_INTERVAL);
    }
  }, {
    key: "update",
    value: function update() {
      var dt = CONFIG.FRAME_TIME;
      if (this.state === 'attract') {
        var _iterator14 = _createForOfIteratorHelper(this.asteroids),
          _step14;
        try {
          for (_iterator14.s(); !(_step14 = _iterator14.n()).done;) {
            var a = _step14.value;
            a.update();
          }
        } catch (err) {
          _iterator14.e(err);
        } finally {
          _iterator14.f();
        }
        if (this.input.anyKey()) {
          this.sound.init();
        }
        if (this.input.isStart()) {
          this.startGame();
        }
        this.input.update();
        return;
      }
      if (this.state === 'gameOver') {
        this.gameOverTimer -= dt;
        var _iterator15 = _createForOfIteratorHelper(this.asteroids),
          _step15;
        try {
          for (_iterator15.s(); !(_step15 = _iterator15.n()).done;) {
            var _a = _step15.value;
            if (_a.alive) _a.update();
          }
        } catch (err) {
          _iterator15.e(err);
        } finally {
          _iterator15.f();
        }
        var _iterator16 = _createForOfIteratorHelper(this.particles),
          _step16;
        try {
          for (_iterator16.s(); !(_step16 = _iterator16.n()).done;) {
            var p = _step16.value;
            p.update();
          }
        } catch (err) {
          _iterator16.e(err);
        } finally {
          _iterator16.f();
        }
        this.particles = this.particles.filter(function (p) {
          return p.alive;
        });
        if (this.ufo && this.ufo.alive) this.ufo.update();
        if (this.gameOverTimer <= 0) {
          localStorage.setItem('asteroids_highscore', this.highScore.toString());
          this.state = 'attract';
          this.spawnAttractAsteroids();
          this.ship = null;
          this.ufo = null;
          this.sound.saucerStop();
        }
        this.input.update();
        return;
      }
      if (this.ship && this.ship.alive) {
        this.ship.rotatingLeft = this.input.isLeft();
        this.ship.rotatingRight = this.input.isRight();
        var wasThrusting = this.ship.thrusting;
        this.ship.thrusting = this.input.isThrust();
        if (this.ship.thrusting && !wasThrusting) this.sound.thrustOn();
        if (!this.ship.thrusting && wasThrusting) this.sound.thrustOff();
        if (this.input.isFire()) {
          var playerBullets = this.bullets.filter(function (b) {
            return b.alive && b.isPlayerBullet;
          });
          if (playerBullets.length < CONFIG.MAX_BULLETS) {
            this.bullets.push(this.ship.fire());
            this.sound.fire();
          }
        }
        if (this.input.isHyperspace()) {
          this.sound.hyperspace();
          var survived = this.ship.hyperspace();
          if (!survived) {
            this.destroyShip();
          }
        }
      }
      if (this.state === 'respawning') {
        this.respawnTimer -= dt;
        if (this.respawnTimer <= 0 && CollisionSystem.isSafeToRespawn(this.asteroids, this.ufo)) {
          this.ship.respawn();
          this.state = 'playing';
        }
      }
      if (this.ship && this.ship.alive) this.ship.update();
      var _iterator17 = _createForOfIteratorHelper(this.asteroids),
        _step17;
      try {
        for (_iterator17.s(); !(_step17 = _iterator17.n()).done;) {
          var _a2 = _step17.value;
          if (_a2.alive) _a2.update();
        }
      } catch (err) {
        _iterator17.e(err);
      } finally {
        _iterator17.f();
      }
      var _iterator18 = _createForOfIteratorHelper(this.bullets),
        _step18;
      try {
        for (_iterator18.s(); !(_step18 = _iterator18.n()).done;) {
          var b = _step18.value;
          if (b.alive) b.update();
        }
      } catch (err) {
        _iterator18.e(err);
      } finally {
        _iterator18.f();
      }
      var _iterator19 = _createForOfIteratorHelper(this.particles),
        _step19;
      try {
        for (_iterator19.s(); !(_step19 = _iterator19.n()).done;) {
          var _p = _step19.value;
          _p.update();
        }
      } catch (err) {
        _iterator19.e(err);
      } finally {
        _iterator19.f();
      }
      if (this.ufo && this.ufo.alive) {
        this.ufo.update();
        if (!this.ufo.alive) {
          this.sound.saucerStop();
          this.ufo = null;
        } else if (this.ufo.shouldFire()) {
          var sx = this.ship ? this.ship.x : CONFIG.WIDTH / 2;
          var sy = this.ship ? this.ship.y : CONFIG.HEIGHT / 2;
          this.bullets.push(this.ufo.fire(sx, sy, this.score));
          this.sound.saucerFire();
        }
      }
      if (!this.ufo && this.state === 'playing') {
        this.ufoTimer -= dt;
        if (this.ufoTimer <= 0) {
          this.spawnUFO();
          var interval = Math.max(CONFIG.UFO_SPAWN_MIN_INTERVAL, CONFIG.UFO_SPAWN_INTERVAL - this.wave * 1000);
          this.ufoTimer = interval;
        }
      }
      if (this.state === 'playing' || this.state === 'respawning') {
        var result = CollisionSystem.checkCollisions({
          ship: this.ship,
          asteroids: this.asteroids,
          bullets: this.bullets,
          ufo: this.ufo
        });
        var _iterator20 = _createForOfIteratorHelper(result.asteroidHits),
          _step20;
        try {
          for (_iterator20.s(); !(_step20 = _iterator20.n()).done;) {
            var asteroid = _step20.value.asteroid;
            this.destroyAsteroid(asteroid);
          }
        } catch (err) {
          _iterator20.e(err);
        } finally {
          _iterator20.f();
        }
        if (result.ufoHit) {
          this.destroyUFO(result.ufoHit.ufo);
        }
        if (result.shipHit && this.ship && this.ship.alive) {
          this.destroyShip();
        }
        if (result.ufoShipHit && this.ufo) {
          var _this$particles4;
          _callSpread((_this$particles4 = this.particles).push, _this$particles4, _toConsumableArray(Particle.createExplosion(this.ufo.x, this.ufo.y, 15, 2.5)));
          this.sound.saucerStop();
          this.ufo = null;
        }
      }
      this.asteroids = this.asteroids.filter(function (a) {
        return a.alive;
      });
      this.bullets = this.bullets.filter(function (b) {
        return b.alive;
      });
      this.particles = this.particles.filter(function (p) {
        return p.alive;
      });
      if (this.asteroids.length === 0 && !this.ufo && this.state === 'playing') {
        this.waveTimer += dt;
        if (this.waveTimer >= CONFIG.WAVE_DELAY) {
          this.startWave();
        }
      }
      if (this.state === 'playing' || this.state === 'respawning') {
        this.sound.heartbeat(this.getHeartbeatTempo());
      }
      this.input.update();
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        ship: this.ship,
        asteroids: this.asteroids,
        bullets: this.bullets,
        ufo: this.ufo,
        particles: this.particles,
        score: this.score,
        highScore: this.highScore,
        lives: this.lives,
        wave: this.wave
      };
    }
  }]);
}();
document.addEventListener('DOMContentLoaded', function () {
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
    game.renderer.render(game.getState());
    requestAnimationFrame(gameLoop);
  }
  requestAnimationFrame(gameLoop);
});
