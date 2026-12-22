'use strict';
function _createForOfIteratorHelper(e, t) { var _n = "undefined" != typeof Symbol && e[Symbol.iterator] || e["@@iterator"]; if (!_n) { if (Array.isArray(e) || (_n = _unsupportedIterableToArray(e)) || t && e && "number" == typeof e.length) { _n && (e = _n); var o = 0, F = function F() {}; return { s: F, n: function n() { return o >= e.length ? { done: !0 } : { done: !1, value: e[o++] }; }, e: function e(r) { throw r; }, f: F }; } throw new TypeError("Invalid attempt to iterate non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); } var a, i, u = !0; return { s: function s() { _n = _n.call(e); }, n: function n() { u = !0; var r = _n.next(); return r.done ? { done: !0 } : { value: r.value, done: u = !1 }; }, e: function e(r) { a = !0, i = r; }, f: function f() { try { if (!u) { var r = _n["return"]; if (null != r && (r = r.call(_n), Object(r) !== r)) throw TypeError("iterator result is not an object"); } } finally { if (a) throw i; } } }; }
function _toConsumableArray(t) { var m = _iterableToArray(t); return m === t ? _arrayLikeToArray(t) : m || _unsupportedIterableToArray(t) || _nonIterableSpread(); }
function _nonIterableSpread() { throw new TypeError("Invalid attempt to spread non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); }
function _unsupportedIterableToArray(t, e) { if (t) { if ("string" == typeof t) return _arrayLikeToArray(t, e); var o = {}.toString.call(t).slice(8, -1); return "Object" === o && t.constructor && (o = t.constructor.name), "Map" === o || "Set" === o ? Array.from(t) : "Arguments" === o || /^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(o) ? _arrayLikeToArray(t, e) : void 0; } }
function _iterableToArray(r) { var e = "undefined" != typeof Symbol && r[Symbol.iterator] || r["@@iterator"]; if (Array.isArray(r) && (null == e || e === ("undefined" != typeof Symbol && [][Symbol.iterator]) || e === []["@@iterator"])) return r; if (null != e) { for (var t, o = [], a = e.call(r); !(t = a.next()).done;) o.push(t.value); return o; } }
function _arrayLikeToArray(r, a) { (null == a || a > r.length) && (a = r.length); for (var e = 0, n = Array(a); e < a; e++) n[e] = r[e]; return n; }
function _typeof(o) { "@babel/helpers - typeof"; return _typeof = "function" == typeof Symbol && "symbol" == typeof Symbol.iterator ? function (o) { return typeof o; } : function (o) { return o && "function" == typeof Symbol && o.constructor === Symbol && o !== Symbol.prototype ? "symbol" : typeof o; }, _typeof(o); }
function _classCallCheck(a, o) { if (!{}.isPrototypeOf.call(o.prototype, a)) throw new TypeError("Cannot call a class as a function"); }
function _defineProperties(r, t) { for (var o = 0; o < t.length; o++) { var i = t[o]; i.enumerable = i.enumerable || !1, i.configurable = !0, "value" in i && (i.writable = !0), Object.defineProperty(r, _toPropertyKey(i.key), i); } }
function _createClass(e, r, t) { return r && _defineProperties(e.prototype, r), t && _defineProperties(e, t), Object.defineProperty(e, "prototype", { writable: !1 }), e; }
function _toPropertyKey(r) { var o = _toPrimitive(r, "string"); return "symbol" == _typeof(o) ? o : o + ""; }
function _toPrimitive(t, e) { if ("object" != _typeof(t) && "function" != typeof t || !t) return t; for (var i, o, r = _toPrimitive.call, n = "undefined" != typeof Symbol && null != (i = t[Symbol.toPrimitive]), f = n ? 1 : 2; f--;) if ((n || "function" == typeof (i = "string" === e == !f ? t.valueOf : t.toString)) && ("object" != _typeof(o = n ? r.call(i, t, e || "default") : r.call(i, t)) && "function" != typeof o || !o)) return o; throw new TypeError(n ? "@@toPrimitive must return a primitive value." : "Cannot convert object to primitive value"); }
var CONFIG = Object.freeze({
  LOGICAL_WIDTH: 224,
  LOGICAL_HEIGHT: 256,
  SCALE: 3,
  WIDTH: 672,
  HEIGHT: 768,
  PLAYER_SPEED: 1,
  PLAYER_Y: 216,
  PLAYER_WIDTH: 13,
  PLAYER_DEATH_DURATION: 2000,
  BULLET_SPEED: 4,
  BULLET_WIDTH: 1,
  BULLET_HEIGHT: 4,
  ALIEN_ROWS: 5,
  ALIEN_COLS: 11,
  ALIEN_SPACING_X: 16,
  ALIEN_SPACING_Y: 16,
  ALIEN_START_X: 26,
  ALIEN_START_Y: 64,
  ALIEN_STEP_X: 2,
  ALIEN_DROP_Y: 8,
  ALIEN_SCORES: [30, 20, 20, 10, 10],
  BOMB_SPEED: 1,
  MAX_ALIEN_BOMBS: 3,
  ALIEN_FIRE_BASE_INTERVAL: 1200,
  ALIEN_FIRE_MIN_INTERVAL: 300,
  BOMB_ANIM_SPEED: 4,
  MYSTERY_Y: 26,
  MYSTERY_SPEED: 1,
  MYSTERY_SPAWN_INTERVAL: 25000,
  MYSTERY_MIN_ALIENS: 8,
  MYSTERY_SCORE_TABLE: [100, 50, 50, 100, 150, 100, 100, 50, 300, 100, 100, 100, 50, 150, 100, 50],
  SHIELD_COUNT: 4,
  SHIELD_Y: 192,
  SHIELD_WIDTH: 22,
  SHIELD_HEIGHT: 16,
  STARTING_LIVES: 3,
  EXTRA_LIFE_SCORE: 1500,
  WAVE_START_DELAY: 2000,
  GAME_OVER_DURATION: 3000,
  RESPAWN_DELAY: 2000,
  COLOR_PHOSPHOR: '#ffffff',
  COLOR_WHITE: '#ffffff',
  COLOR_GREEN: '#ffffff',
  COLOR_RED: '#ffffff',
  OVERLAY_RED: '#ff3333',
  OVERLAY_GREEN: '#33ff33',
  OVERLAY_RED_Y: 33,
  OVERLAY_GREEN_Y: 184,
  FPS: 60,
  FRAME_TIME: 1000 / 60,
  MAX_DELTA: 200,
  WAVE_Y_OFFSET: 8,
  MAX_WAVE_OFFSET: 48
});
var MathUtils = {
  clamp: function clamp(val, min, max) {
    return Math.max(min, Math.min(max, val));
  },
  randomInt: function randomInt(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
  },
  rectsOverlap: function rectsOverlap(ax, ay, aw, ah, bx, by, bw, bh) {
    return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
  },
  pointInRect: function pointInRect(px, py, rx, ry, rw, rh) {
    return px >= rx && px < rx + rw && py >= ry && py < ry + rh;
  }
};
var SPRITES = {
  SQUID: [[0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 0, 1, 1, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 1, 1, 0, 1, 0], [1, 0, 1, 0, 0, 1, 0, 1]],
  SQUID_ALT: [[0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 0, 1, 1, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 0, 0, 0, 0, 1, 0], [1, 0, 0, 1, 1, 0, 0, 1], [0, 1, 0, 0, 0, 0, 1, 0]],
  CRAB: [[0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1], [1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 1], [0, 0, 0, 1, 1, 0, 1, 1, 0, 0, 0]],
  CRAB_ALT: [[0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0], [1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1], [1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1], [1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0], [0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0]],
  OCTOPUS: [[0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0], [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1]],
  OCTOPUS_ALT: [[0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 1, 1, 1, 0, 0, 1, 1, 1, 0, 0], [0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0], [0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0]],
  PLAYER: [[0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]],
  PLAYER_EXPLODE_1: [[0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0], [0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 0, 1, 0, 0, 1, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0]],
  PLAYER_EXPLODE_2: [[0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0], [0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0], [1, 0, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]],
  ALIEN_EXPLODE: [[0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0], [0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0], [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0], [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0], [0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0]],
  MYSTERY: [[0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0]],
  SHIELD: [[0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1]],
  BOMB_ROLLING: [[[0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0]], [[0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0]], [[0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0]], [[0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0]]],
  BOMB_PLUNGER: [[[0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0]], [[1, 0, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [1, 0, 0]], [[0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0]], [[0, 0, 1], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 0, 1]]],
  BOMB_SQUIGGLY: [[[0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0]], [[0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0]], [[0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0]], [[1, 0, 0], [0, 1, 0], [0, 0, 1], [0, 1, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]]],
  BOMB_EXPLODE: [[0, 0, 0, 1, 0, 0], [1, 0, 0, 0, 0, 1], [0, 1, 0, 0, 1, 0], [0, 0, 1, 1, 0, 0], [0, 0, 1, 1, 0, 0], [0, 1, 0, 0, 1, 0], [1, 0, 0, 0, 0, 1], [0, 0, 0, 1, 0, 0]],
  Y_FLIPPED: [[0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 0, 1, 0], [1, 0, 0, 0, 1]],
  FONT: {
    'A': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'B': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
    'C': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'D': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
    'E': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
    'F': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
    'G': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'H': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'I': [[0, 1, 1, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 1, 1, 0]],
    'J': [[0, 0, 1, 1, 1], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0], [1, 0, 0, 1, 0], [0, 1, 1, 0, 0]],
    'K': [[1, 0, 0, 0, 1], [1, 0, 0, 1, 0], [1, 0, 1, 0, 0], [1, 1, 0, 0, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
    'L': [[1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
    'M': [[1, 0, 0, 0, 1], [1, 1, 0, 1, 1], [1, 0, 1, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'N': [[1, 0, 0, 0, 1], [1, 1, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'O': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'P': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
    'Q': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 0], [0, 1, 1, 0, 1]],
    'R': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
    'S': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [0, 1, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'T': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
    'U': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'V': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0]],
    'W': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 1, 0, 1, 1], [1, 0, 0, 0, 1]],
    'X': [[1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 0, 1, 0], [1, 0, 0, 0, 1]],
    'Y': [[1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
    'Z': [[1, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
    '0': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 1, 1], [1, 0, 1, 0, 1], [1, 1, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '1': [[0, 0, 1, 0, 0], [0, 1, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 1, 1, 0]],
    '2': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 1, 1, 1, 1]],
    '3': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '4': [[0, 0, 0, 1, 0], [0, 0, 1, 1, 0], [0, 1, 0, 1, 0], [1, 0, 0, 1, 0], [1, 1, 1, 1, 1], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0]],
    '5': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '6': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '7': [[1, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
    '8': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '9': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    ' ': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
    '<': [[0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0], [0, 1, 0, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 1, 0]],
    '>': [[0, 1, 0, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 1, 0], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0]],
    '-': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
    '=': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
    '?': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0]],
    '*': [[0, 0, 0, 0, 0], [0, 0, 1, 0, 0], [1, 0, 1, 0, 1], [0, 1, 1, 1, 0], [1, 0, 1, 0, 1], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0]],
    '.': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0]]
  }
};
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this.keysDown = new Set();
    this.keysJustPressed = new Set();
    this._onKeyDown = function (e) {
      if (['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', ' '].includes(e.key)) {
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
    window.addEventListener('keydown', this._onKeyDown);
    window.addEventListener('keyup', this._onKeyUp);
  }
  return _createClass(InputHandler, [{
    key: "isDown",
    value: function isDown(key) {
      return this.keysDown.has(key);
    }
  }, {
    key: "justPressed",
    value: function justPressed(key) {
      return this.keysJustPressed.has(key);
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
    this.mysteryNodes = null;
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
    key: "marchNote",
    value: function marchNote(noteIndex) {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var frequencies = [65.41, 61.74, 58.27, 55.00];
      var freq = frequencies[noteIndex % 4];
      var osc = this.ctx.createOscillator();
      osc.type = 'triangle';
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
    key: "playerFire",
    value: function playerFire() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(1500, t);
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
    key: "alienExplode",
    value: function alienExplode() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var src = this.ctx.createBufferSource();
      src.buffer = this.noiseBuffer;
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.value = 800;
      filter.Q.value = 1;
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.3, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.1);
      src.connect(filter);
      filter.connect(gn);
      gn.connect(this.masterGain);
      src.start(t);
      src.stop(t + 0.1);
    }
  }, {
    key: "invaderKilled",
    value: function invaderKilled() {
      this.alienExplode();
    }
  }, {
    key: "playerExplode",
    value: function playerExplode() {
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var src = this.ctx.createBufferSource();
      src.buffer = this.noiseBuffer;
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.value = 100;
      filter.Q.value = 1;
      var gn = this.ctx.createGain();
      gn.gain.setValueAtTime(0.5, t);
      gn.gain.linearRampToValueAtTime(0, t + 0.5);
      src.connect(filter);
      filter.connect(gn);
      gn.connect(this.masterGain);
      src.start(t);
      src.stop(t + 0.5);
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(200, t);
      osc.frequency.linearRampToValueAtTime(40, t + 0.5);
      var oscGn = this.ctx.createGain();
      oscGn.gain.setValueAtTime(0.4, t);
      oscGn.gain.linearRampToValueAtTime(0, t + 0.5);
      osc.connect(oscGn);
      oscGn.connect(this.masterGain);
      osc.start(t);
      osc.stop(t + 0.5);
    }
  }, {
    key: "mysteryStart",
    value: function mysteryStart() {
      if (!this.initialized) return;
      if (this.mysteryNodes) this.mysteryStop();
      var osc = this.ctx.createOscillator();
      osc.type = 'sawtooth';
      osc.frequency.value = 400;
      var lfo = this.ctx.createOscillator();
      lfo.type = 'sine';
      lfo.frequency.value = 6;
      var lfoGain = this.ctx.createGain();
      lfoGain.gain.value = 200;
      lfo.connect(lfoGain);
      lfoGain.connect(osc.frequency);
      var gn = this.ctx.createGain();
      gn.gain.value = 0.15;
      osc.connect(gn);
      gn.connect(this.masterGain);
      osc.start();
      lfo.start();
      this.mysteryNodes = {
        osc: osc,
        lfo: lfo,
        lfoGain: lfoGain,
        gain: gn
      };
    }
  }, {
    key: "mysteryStop",
    value: function mysteryStop() {
      if (!this.initialized || !this.mysteryNodes) return;
      var m = this.mysteryNodes;
      m.osc.stop();
      m.lfo.stop();
      m.osc.disconnect();
      m.lfo.disconnect();
      m.lfoGain.disconnect();
      m.gain.disconnect();
      this.mysteryNodes = null;
    }
  }, {
    key: "extraLife",
    value: function extraLife() {
      var _this2 = this;
      if (!this.initialized) return;
      var t = this.ctx.currentTime;
      var notes = [500, 600, 700, 800];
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
  }]);
}();
var Player = function () {
  function Player() {
    _classCallCheck(this, Player);
    this.x = Math.floor(CONFIG.LOGICAL_WIDTH / 2) - Math.floor(CONFIG.PLAYER_WIDTH / 2);
    this.alive = true;
    this.exploding = false;
    this.explodeFrame = 0;
    this.explodeTimer = 0;
  }
  return _createClass(Player, [{
    key: "moveLeft",
    value: function moveLeft() {
      this.x -= CONFIG.PLAYER_SPEED;
      if (this.x < 0) this.x = 0;
    }
  }, {
    key: "moveRight",
    value: function moveRight() {
      this.x += CONFIG.PLAYER_SPEED;
      if (this.x > CONFIG.LOGICAL_WIDTH - CONFIG.PLAYER_WIDTH) {
        this.x = CONFIG.LOGICAL_WIDTH - CONFIG.PLAYER_WIDTH;
      }
    }
  }, {
    key: "startExplode",
    value: function startExplode() {
      this.alive = false;
      this.exploding = true;
      this.explodeFrame = 0;
      this.explodeTimer = CONFIG.PLAYER_DEATH_DURATION;
    }
  }, {
    key: "update",
    value: function update(dt) {
      if (this.exploding) {
        this.explodeTimer -= dt;
        this.explodeFrame = Math.floor((CONFIG.PLAYER_DEATH_DURATION - this.explodeTimer) / 200) % 2;
        if (this.explodeTimer <= 0) {
          this.exploding = false;
        }
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: CONFIG.PLAYER_Y,
        w: CONFIG.PLAYER_WIDTH,
        h: 8
      };
    }
  }]);
}();
var Alien = _createClass(function Alien(type, row, col) {
  _classCallCheck(this, Alien);
  this.type = type;
  this.row = row;
  this.col = col;
  this.alive = true;
  this.exploding = false;
  this.explodeTimer = 0;
});
var AlienFormation = function () {
  function AlienFormation(waveOffset) {
    _classCallCheck(this, AlienFormation);
    this.x = CONFIG.ALIEN_START_X;
    this.y = CONFIG.ALIEN_START_Y + (waveOffset || 0);
    this.direction = 1;
    this.animFrame = 0;
    this.stepTimer = 0;
    this.marchNoteIndex = 0;
    this.aliens = [];
    for (var row = 0; row < CONFIG.ALIEN_ROWS; row++) {
      this.aliens[row] = [];
      var type = row === 0 ? 0 : row <= 2 ? 1 : 2;
      for (var col = 0; col < CONFIG.ALIEN_COLS; col++) {
        this.aliens[row][col] = new Alien(type, row, col);
      }
    }
    this.stepTimer = this.getStepInterval();
  }
  return _createClass(AlienFormation, [{
    key: "countAlive",
    value: function countAlive() {
      var count = 0;
      for (var r = 0; r < CONFIG.ALIEN_ROWS; r++) for (var c = 0; c < CONFIG.ALIEN_COLS; c++) if (this.aliens[r][c].alive) count++;
      return count;
    }
  }, {
    key: "getStepInterval",
    value: function getStepInterval() {
      var alive = this.countAlive();
      if (alive <= 1) return 16;
      if (alive <= 2) return 33;
      if (alive <= 5) return 66;
      if (alive <= 10) return 100;
      if (alive <= 20) return 150;
      if (alive <= 30) return 250;
      if (alive <= 40) return 350;
      return 500;
    }
  }, {
    key: "getBounds",
    value: function getBounds() {
      var left = Infinity,
        right = -Infinity,
        top = Infinity,
        bottom = -Infinity;
      for (var r = 0; r < CONFIG.ALIEN_ROWS; r++) {
        for (var c = 0; c < CONFIG.ALIEN_COLS; c++) {
          if (this.aliens[r][c].alive) {
            var pos = this.getAlienPos(r, c);
            var w = this.getAlienWidth(r);
            if (pos.x < left) left = pos.x;
            if (pos.x + w > right) right = pos.x + w;
            if (pos.y < top) top = pos.y;
            if (pos.y + 8 > bottom) bottom = pos.y + 8;
          }
        }
      }
      return {
        left: left,
        right: right,
        top: top,
        bottom: bottom
      };
    }
  }, {
    key: "getAlienPos",
    value: function getAlienPos(row, col) {
      return {
        x: this.x + col * CONFIG.ALIEN_SPACING_X,
        y: this.y + row * CONFIG.ALIEN_SPACING_Y
      };
    }
  }, {
    key: "getAlienWidth",
    value: function getAlienWidth(row) {
      var type = row === 0 ? 0 : row <= 2 ? 1 : 2;
      return type === 0 ? 8 : type === 1 ? 11 : 12;
    }
  }, {
    key: "getAlienRect",
    value: function getAlienRect(row, col) {
      var pos = this.getAlienPos(row, col);
      var w = this.getAlienWidth(row);
      return {
        x: pos.x,
        y: pos.y,
        w: w,
        h: 8
      };
    }
  }, {
    key: "step",
    value: function step() {
      this.animFrame = 1 - this.animFrame;
      var bounds = this.getBounds();
      if (this.direction > 0 && bounds.right + CONFIG.ALIEN_STEP_X >= CONFIG.LOGICAL_WIDTH) {
        this.y += CONFIG.ALIEN_DROP_Y;
        this.direction = -1;
      } else if (this.direction < 0 && bounds.left - CONFIG.ALIEN_STEP_X <= 0) {
        this.y += CONFIG.ALIEN_DROP_Y;
        this.direction = 1;
      } else {
        this.x += CONFIG.ALIEN_STEP_X * this.direction;
      }
      this.marchNoteIndex = (this.marchNoteIndex + 1) % 4;
    }
  }, {
    key: "update",
    value: function update(dt) {
      for (var r = 0; r < CONFIG.ALIEN_ROWS; r++) {
        for (var c = 0; c < CONFIG.ALIEN_COLS; c++) {
          var alien = this.aliens[r][c];
          if (alien.exploding) {
            alien.explodeTimer -= dt;
            if (alien.explodeTimer <= 0) {
              alien.exploding = false;
            }
          }
        }
      }
      this.stepTimer -= dt;
      if (this.stepTimer <= 0) {
        this.step();
        this.stepTimer = this.getStepInterval();
        return this.marchNoteIndex;
      }
      return -1;
    }
  }, {
    key: "getShooterCandidates",
    value: function getShooterCandidates() {
      var candidates = [];
      for (var col = 0; col < CONFIG.ALIEN_COLS; col++) {
        for (var row = CONFIG.ALIEN_ROWS - 1; row >= 0; row--) {
          if (this.aliens[row][col].alive && !this.aliens[row][col].exploding) {
            candidates.push(this.aliens[row][col]);
            break;
          }
        }
      }
      return candidates;
    }
  }, {
    key: "aliensReachedBottom",
    value: function aliensReachedBottom() {
      var bounds = this.getBounds();
      return bounds.bottom >= CONFIG.PLAYER_Y;
    }
  }]);
}();
var PlayerBullet = function () {
  function PlayerBullet(x, y) {
    _classCallCheck(this, PlayerBullet);
    this.x = x;
    this.y = y;
    this.alive = true;
    this.width = CONFIG.BULLET_WIDTH;
    this.height = CONFIG.BULLET_HEIGHT;
  }
  return _createClass(PlayerBullet, [{
    key: "update",
    value: function update() {
      this.y -= CONFIG.BULLET_SPEED;
      if (this.y < 0) this.alive = false;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: this.width,
        h: this.height
      };
    }
  }]);
}();
var AlienBomb = function () {
  function AlienBomb(x, y, type) {
    _classCallCheck(this, AlienBomb);
    this.x = x;
    this.y = y;
    this.type = type;
    this.animFrame = 0;
    this.animTimer = 0;
    this.alive = true;
  }
  return _createClass(AlienBomb, [{
    key: "update",
    value: function update(dt) {
      this.y += CONFIG.BOMB_SPEED;
      this.animTimer++;
      if (this.animTimer >= CONFIG.BOMB_ANIM_SPEED) {
        this.animTimer = 0;
        this.animFrame = (this.animFrame + 1) % 4;
      }
      if (this.y >= CONFIG.LOGICAL_HEIGHT - 16) {
        this.alive = false;
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 3,
        h: 7
      };
    }
  }]);
}();
var MysteryShip = function () {
  function MysteryShip(direction) {
    _classCallCheck(this, MysteryShip);
    this.direction = direction;
    this.x = direction > 0 ? -16 : CONFIG.LOGICAL_WIDTH;
    this.y = CONFIG.MYSTERY_Y;
    this.alive = true;
    this.width = 16;
  }
  return _createClass(MysteryShip, [{
    key: "update",
    value: function update() {
      this.x += this.direction * CONFIG.MYSTERY_SPEED;
      if (this.direction > 0 && this.x > CONFIG.LOGICAL_WIDTH + 16 || this.direction < 0 && this.x < -16) {
        this.alive = false;
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: this.width,
        h: 7
      };
    }
  }]);
}();
var Shield = function () {
  function Shield(x, y) {
    _classCallCheck(this, Shield);
    this.x = x;
    this.y = y;
    this.width = CONFIG.SHIELD_WIDTH;
    this.height = CONFIG.SHIELD_HEIGHT;
    this.pixels = SPRITES.SHIELD.map(function (row) {
      return _toConsumableArray(row);
    });
  }
  return _createClass(Shield, [{
    key: "hasPixelAt",
    value: function hasPixelAt(localX, localY) {
      if (localX < 0 || localX >= this.width || localY < 0 || localY >= this.height) return false;
      return this.pixels[localY][localX] === 1;
    }
  }, {
    key: "erodeFrom",
    value: function erodeFrom(localX, localY, fromBelow) {
      var pattern = fromBelow ? [[0, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1]] : [[1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 0]];
      var startX = localX - Math.floor(pattern[0].length / 2);
      var startY = fromBelow ? localY - pattern.length + 1 : localY;
      for (var py = 0; py < pattern.length; py++) {
        for (var px = 0; px < pattern[py].length; px++) {
          if (pattern[py][px]) {
            var sx = startX + px;
            var sy = startY + py;
            if (sx >= 0 && sx < this.width && sy >= 0 && sy < this.height) {
              this.pixels[sy][sx] = 0;
            }
          }
        }
      }
    }
  }, {
    key: "erodeRect",
    value: function erodeRect(localX, localY, w, h) {
      for (var py = localY; py < localY + h; py++) {
        for (var px = localX; px < localX + w; px++) {
          if (px >= 0 && px < this.width && py >= 0 && py < this.height) {
            this.pixels[py][px] = 0;
          }
        }
      }
    }
  }, {
    key: "isEmpty",
    value: function isEmpty() {
      for (var r = 0; r < this.height; r++) for (var c = 0; c < this.width; c++) if (this.pixels[r][c]) return false;
      return true;
    }
  }]);
}();
var ScorePopup = function () {
  function ScorePopup(x, y, score) {
    _classCallCheck(this, ScorePopup);
    this.x = x;
    this.y = y;
    this.text = String(score);
    this.timer = 1000;
    this.alive = true;
  }
  return _createClass(ScorePopup, [{
    key: "update",
    value: function update(dt) {
      this.timer -= dt;
      if (this.timer <= 0) this.alive = false;
    }
  }]);
}();
var CollisionSystem = {
  checkBulletAlien: function checkBulletAlien(bullet, formation) {
    var bRect = bullet.getRect();
    for (var r = 0; r < CONFIG.ALIEN_ROWS; r++) {
      for (var c = 0; c < CONFIG.ALIEN_COLS; c++) {
        var alien = formation.aliens[r][c];
        if (!alien.alive || alien.exploding) continue;
        var aRect = formation.getAlienRect(r, c);
        if (MathUtils.rectsOverlap(bRect.x, bRect.y, bRect.w, bRect.h, aRect.x, aRect.y, aRect.w, aRect.h)) {
          alien.alive = false;
          alien.exploding = true;
          alien.explodeTimer = 300;
          return {
            hit: true,
            alien: alien,
            row: r,
            col: c
          };
        }
      }
    }
    return {
      hit: false,
      alien: null,
      row: -1,
      col: -1
    };
  },
  checkBulletMystery: function checkBulletMystery(bullet, mystery) {
    if (!mystery || !mystery.alive) return false;
    var bRect = bullet.getRect();
    var mRect = mystery.getRect();
    return MathUtils.rectsOverlap(bRect.x, bRect.y, bRect.w, bRect.h, mRect.x, mRect.y, mRect.w, mRect.h);
  },
  checkBulletShields: function checkBulletShields(bullet, shields) {
    var bRect = bullet.getRect();
    var _iterator = _createForOfIteratorHelper(shields),
      _step;
    try {
      for (_iterator.s(); !(_step = _iterator.n()).done;) {
        var shield = _step.value;
        if (shield.isEmpty()) continue;
        if (!MathUtils.rectsOverlap(bRect.x, bRect.y, bRect.w, bRect.h, shield.x, shield.y, shield.width, shield.height)) continue;
        var localX = Math.floor(bRect.x - shield.x);
        var localY = Math.floor(bRect.y - shield.y);
        for (var py = 0; py < bRect.h; py++) {
          for (var px = 0; px < bRect.w; px++) {
            var lx = localX + px;
            var ly = localY + py;
            if (shield.hasPixelAt(lx, ly)) {
              shield.erodeFrom(lx, ly, true);
              return true;
            }
          }
        }
      }
    } catch (err) {
      _iterator.e(err);
    } finally {
      _iterator.f();
    }
    return false;
  },
  checkBombPlayer: function checkBombPlayer(bomb, player) {
    if (!player.alive) return false;
    var bombRect = bomb.getRect();
    var pRect = player.getRect();
    return MathUtils.rectsOverlap(bombRect.x, bombRect.y, bombRect.w, bombRect.h, pRect.x, pRect.y, pRect.w, pRect.h);
  },
  checkBombShields: function checkBombShields(bomb, shields) {
    var bombRect = bomb.getRect();
    var _iterator2 = _createForOfIteratorHelper(shields),
      _step2;
    try {
      for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
        var shield = _step2.value;
        if (shield.isEmpty()) continue;
        if (!MathUtils.rectsOverlap(bombRect.x, bombRect.y, bombRect.w, bombRect.h, shield.x, shield.y, shield.width, shield.height)) continue;
        var localX = Math.floor(bombRect.x - shield.x);
        var localY = Math.floor(bombRect.y - shield.y);
        for (var py = 0; py < bombRect.h; py++) {
          for (var px = 0; px < bombRect.w; px++) {
            var lx = localX + px;
            var ly = localY + py;
            if (shield.hasPixelAt(lx, ly)) {
              shield.erodeFrom(lx, ly, false);
              return true;
            }
          }
        }
      }
    } catch (err) {
      _iterator2.e(err);
    } finally {
      _iterator2.f();
    }
    return false;
  },
  erodeShieldsFromAliens: function erodeShieldsFromAliens(formation, shields) {
    for (var r = 0; r < CONFIG.ALIEN_ROWS; r++) {
      for (var c = 0; c < CONFIG.ALIEN_COLS; c++) {
        var alien = formation.aliens[r][c];
        if (!alien.alive) continue;
        var aRect = formation.getAlienRect(r, c);
        var _iterator3 = _createForOfIteratorHelper(shields),
          _step3;
        try {
          for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
            var shield = _step3.value;
            if (shield.isEmpty()) continue;
            if (!MathUtils.rectsOverlap(aRect.x, aRect.y, aRect.w, aRect.h, shield.x, shield.y, shield.width, shield.height)) continue;
            var lx = Math.floor(aRect.x - shield.x);
            var ly = Math.floor(aRect.y - shield.y);
            shield.erodeRect(lx, ly, aRect.w, aRect.h);
          }
        } catch (err) {
          _iterator3.e(err);
        } finally {
          _iterator3.f();
        }
      }
    }
  }
};
var Renderer = function () {
  function Renderer(canvas) {
    _classCallCheck(this, Renderer);
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    this.canvas.width = CONFIG.WIDTH;
    this.canvas.height = CONFIG.HEIGHT;
    this.ctx.imageSmoothingEnabled = false;
    this.frameCount = 0;
  }
  return _createClass(Renderer, [{
    key: "render",
    value: function render(state) {
      var ctx = this.ctx;
      ctx.save();
      ctx.setTransform(CONFIG.SCALE, 0, 0, CONFIG.SCALE, 0, 0);
      ctx.fillStyle = '#000000';
      ctx.fillRect(0, 0, CONFIG.LOGICAL_WIDTH, CONFIG.LOGICAL_HEIGHT);
      if (state.state === 'attract') {
        this.drawAttractScreen(ctx, state);
      } else {
        this.drawShields(ctx, state);
        this.drawAliens(ctx, state);
        this.drawPlayer(ctx, state);
        this.drawPlayerBullet(ctx, state);
        this.drawAlienBombs(ctx, state);
        this.drawMystery(ctx, state);
        this.drawScorePopups(ctx, state);
      }
      this.drawHUD(ctx, state);
      this.drawGroundLine(ctx);
      if (state.state === 'gameOver') {
        this.drawGameOver(ctx);
      }
      this.applyCellophaneOverlay(ctx);
      ctx.restore();
      this.frameCount++;
    }
  }, {
    key: "applyCellophaneOverlay",
    value: function applyCellophaneOverlay(ctx) {
      ctx.save();
      ctx.globalCompositeOperation = 'multiply';
      ctx.fillStyle = CONFIG.OVERLAY_RED;
      ctx.fillRect(0, 0, CONFIG.LOGICAL_WIDTH, CONFIG.OVERLAY_RED_Y);
      ctx.fillStyle = CONFIG.OVERLAY_GREEN;
      ctx.fillRect(0, CONFIG.OVERLAY_GREEN_Y, CONFIG.LOGICAL_WIDTH, CONFIG.LOGICAL_HEIGHT - CONFIG.OVERLAY_GREEN_Y);
      ctx.restore();
    }
  }, {
    key: "drawSprite",
    value: function drawSprite(ctx, sprite, x, y, color) {
      ctx.fillStyle = color;
      for (var r = 0; r < sprite.length; r++) {
        for (var c = 0; c < sprite[r].length; c++) {
          if (sprite[r][c]) {
            ctx.fillRect(x + c, y + r, 1, 1);
          }
        }
      }
    }
  }, {
    key: "drawText",
    value: function drawText(ctx, text, x, y, color) {
      var str = text.toUpperCase();
      ctx.fillStyle = color || CONFIG.COLOR_WHITE;
      var cursorX = x;
      for (var i = 0; i < str.length; i++) {
        var ch = str[i];
        if (ch === ' ') {
          cursorX += 8;
          continue;
        }
        var glyph = SPRITES.FONT[ch];
        if (glyph) {
          this.drawSprite(ctx, glyph, cursorX, y, ctx.fillStyle);
          cursorX += glyph[0].length + 3;
        } else {
          cursorX += 8;
        }
      }
    }
  }, {
    key: "measureText",
    value: function measureText(text) {
      var str = text.toUpperCase();
      var w = 0;
      for (var i = 0; i < str.length; i++) {
        var ch = str[i];
        if (ch === ' ') {
          w += 8;
        } else {
          var glyph = SPRITES.FONT[ch];
          w += glyph ? glyph[0].length + 3 : 8;
        }
      }
      return w > 0 ? w - 3 : 0;
    }
  }, {
    key: "drawCenteredText",
    value: function drawCenteredText(ctx, text, y, color) {
      var w = this.measureText(text);
      this.drawText(ctx, text, Math.floor((CONFIG.LOGICAL_WIDTH - w) / 2), y, color);
    }
  }, {
    key: "drawAliens",
    value: function drawAliens(ctx, state) {
      if (!state.formation) return;
      var f = state.formation;
      for (var r = 0; r < CONFIG.ALIEN_ROWS; r++) {
        for (var c = 0; c < CONFIG.ALIEN_COLS; c++) {
          var alien = f.aliens[r][c];
          if (alien.exploding) {
            var pos = f.getAlienPos(r, c);
            this.drawSprite(ctx, SPRITES.ALIEN_EXPLODE, pos.x, pos.y, CONFIG.COLOR_WHITE);
          } else if (alien.alive) {
            var _pos = f.getAlienPos(r, c);
            var sprite = void 0;
            switch (alien.type) {
              case 0:
                sprite = f.animFrame === 0 ? SPRITES.SQUID : SPRITES.SQUID_ALT;
                break;
              case 1:
                sprite = f.animFrame === 0 ? SPRITES.CRAB : SPRITES.CRAB_ALT;
                break;
              case 2:
                sprite = f.animFrame === 0 ? SPRITES.OCTOPUS : SPRITES.OCTOPUS_ALT;
                break;
            }
            this.drawSprite(ctx, sprite, _pos.x, _pos.y, CONFIG.COLOR_WHITE);
          }
        }
      }
    }
  }, {
    key: "drawPlayer",
    value: function drawPlayer(ctx, state) {
      if (!state.player) return;
      var p = state.player;
      if (p.exploding) {
        var sprite = p.explodeFrame === 0 ? SPRITES.PLAYER_EXPLODE_1 : SPRITES.PLAYER_EXPLODE_2;
        var offsetX = Math.floor((CONFIG.PLAYER_WIDTH - sprite[0].length) / 2);
        this.drawSprite(ctx, sprite, p.x + offsetX, CONFIG.PLAYER_Y, CONFIG.COLOR_GREEN);
      } else if (p.alive) {
        this.drawSprite(ctx, SPRITES.PLAYER, p.x, CONFIG.PLAYER_Y, CONFIG.COLOR_GREEN);
      }
    }
  }, {
    key: "drawShields",
    value: function drawShields(ctx, state) {
      if (!state.shields) return;
      ctx.fillStyle = CONFIG.COLOR_GREEN;
      var _iterator4 = _createForOfIteratorHelper(state.shields),
        _step4;
      try {
        for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
          var shield = _step4.value;
          for (var r = 0; r < shield.height; r++) {
            for (var c = 0; c < shield.width; c++) {
              if (shield.pixels[r][c]) {
                ctx.fillRect(shield.x + c, shield.y + r, 1, 1);
              }
            }
          }
        }
      } catch (err) {
        _iterator4.e(err);
      } finally {
        _iterator4.f();
      }
    }
  }, {
    key: "drawPlayerBullet",
    value: function drawPlayerBullet(ctx, state) {
      if (!state.playerBullet || !state.playerBullet.alive) return;
      var b = state.playerBullet;
      ctx.fillStyle = CONFIG.COLOR_WHITE;
      ctx.fillRect(b.x, b.y, b.width, b.height);
    }
  }, {
    key: "drawAlienBombs",
    value: function drawAlienBombs(ctx, state) {
      if (!state.alienBombs) return;
      var _iterator5 = _createForOfIteratorHelper(state.alienBombs),
        _step5;
      try {
        for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
          var bomb = _step5.value;
          if (!bomb.alive) continue;
          var sprite = void 0;
          switch (bomb.type) {
            case 0:
              sprite = SPRITES.BOMB_ROLLING[bomb.animFrame];
              break;
            case 1:
              sprite = SPRITES.BOMB_PLUNGER[bomb.animFrame];
              break;
            case 2:
              sprite = SPRITES.BOMB_SQUIGGLY[bomb.animFrame];
              break;
          }
          if (sprite) {
            this.drawSprite(ctx, sprite, bomb.x, bomb.y, CONFIG.COLOR_WHITE);
          }
        }
      } catch (err) {
        _iterator5.e(err);
      } finally {
        _iterator5.f();
      }
    }
  }, {
    key: "drawMystery",
    value: function drawMystery(ctx, state) {
      if (!state.mysteryShip || !state.mysteryShip.alive) return;
      var m = state.mysteryShip;
      this.drawSprite(ctx, SPRITES.MYSTERY, m.x, m.y, CONFIG.COLOR_RED);
    }
  }, {
    key: "drawScorePopups",
    value: function drawScorePopups(ctx, state) {
      if (!state.scorePopups) return;
      var _iterator6 = _createForOfIteratorHelper(state.scorePopups),
        _step6;
      try {
        for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
          var popup = _step6.value;
          if (!popup.alive) continue;
          this.drawText(ctx, popup.text, popup.x, popup.y, CONFIG.COLOR_WHITE);
        }
      } catch (err) {
        _iterator6.e(err);
      } finally {
        _iterator6.f();
      }
    }
  }, {
    key: "drawHUD",
    value: function drawHUD(ctx, state) {
      this.drawText(ctx, 'SCORE<1>', 8, 0, CONFIG.COLOR_WHITE);
      this.drawText(ctx, 'HI-SCORE', 72, 0, CONFIG.COLOR_WHITE);
      var scoreStr = String(state.score || 0).padStart(4, '0');
      this.drawText(ctx, scoreStr, 16, 10, CONFIG.COLOR_WHITE);
      var hiStr = String(state.highScore || 0).padStart(4, '0');
      this.drawText(ctx, hiStr, 80, 10, CONFIG.COLOR_WHITE);
      if (state.state !== 'attract') {
        var livesStr = String(state.lives || 0);
        this.drawText(ctx, livesStr, 8, 240, CONFIG.COLOR_WHITE);
        var displayLives = Math.max(0, (state.lives || 0) - 1);
        for (var i = 0; i < displayLives; i++) {
          this.drawSprite(ctx, SPRITES.PLAYER, 20 + i * 16, 240, CONFIG.COLOR_GREEN);
        }
      }
      this.drawText(ctx, 'CREDIT 00', 136, 248, CONFIG.COLOR_WHITE);
    }
  }, {
    key: "drawGroundLine",
    value: function drawGroundLine(ctx) {
      ctx.fillStyle = CONFIG.COLOR_GREEN;
      ctx.fillRect(0, 239, CONFIG.LOGICAL_WIDTH, 1);
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen(ctx, state) {
      var anim = state.attractAnim;
      if (anim === 'play_y') {
        this.drawAttractPlayTitle(ctx, state);
      } else {
        this.drawCenteredText(ctx, 'PLAY', 48, CONFIG.COLOR_WHITE);
      }
      this.drawCenteredText(ctx, 'SPACE  INVADERS', 64, CONFIG.COLOR_WHITE);
      var tableX = 56;
      var tableY = 100;
      this.drawCenteredText(ctx, '*SCORE ADVANCE TABLE*', 88, CONFIG.COLOR_WHITE);
      this.drawSprite(ctx, SPRITES.MYSTERY, tableX, tableY, CONFIG.COLOR_RED);
      this.drawText(ctx, '=? MYSTERY', tableX + 20, tableY, CONFIG.COLOR_WHITE);
      tableY += 18;
      this.drawSprite(ctx, SPRITES.SQUID, tableX + 4, tableY, CONFIG.COLOR_WHITE);
      this.drawText(ctx, '=30 POINTS', tableX + 20, tableY, CONFIG.COLOR_WHITE);
      tableY += 18;
      this.drawSprite(ctx, SPRITES.CRAB, tableX + 2, tableY, CONFIG.COLOR_WHITE);
      this.drawText(ctx, '=20 POINTS', tableX + 20, tableY, CONFIG.COLOR_WHITE);
      tableY += 18;
      this.drawSprite(ctx, SPRITES.OCTOPUS, tableX + 2, tableY, CONFIG.COLOR_WHITE);
      this.drawText(ctx, '=10 POINTS', tableX + 20, tableY, CONFIG.COLOR_WHITE);
      if (anim === 'ccoin') {
        this.drawCCoinAnim(ctx, state);
      } else {
        if (Math.floor(this.frameCount / 30) % 2 === 0) {
          this.drawCenteredText(ctx, 'PRESS ENTER', 200, CONFIG.COLOR_WHITE);
        }
      }
    }
  }, {
    key: "drawCCoinAnim",
    value: function drawCCoinAnim(ctx, state) {
      var textY = 225;
      if (state.attractCCorrected) {
        this.drawCenteredText(ctx, 'INSERT  COIN', textY, CONFIG.COLOR_WHITE);
      } else {
        this.drawCenteredText(ctx, 'INSERT  CCOIN', textY, CONFIG.COLOR_WHITE);
      }
      if (state.attractAnimPhase === 3) {
        var textW = this.measureText('INSERT  CCOIN');
        var textStartX = Math.floor((CONFIG.LOGICAL_WIDTH - textW) / 2);
        var prefixW = this.measureText('INSERT  ');
        var cX = textStartX + prefixW;
        this.drawSprite(ctx, SPRITES.BOMB_EXPLODE, cX - 1, textY - 1, CONFIG.COLOR_WHITE);
      }
      if (state.attractAlienX > -16 && state.attractAlienX < CONFIG.LOGICAL_WIDTH + 16) {
        var alienSprite = state.attractAlienFrame === 0 ? SPRITES.SQUID : SPRITES.SQUID_ALT;
        this.drawSprite(ctx, alienSprite, Math.floor(state.attractAlienX), Math.floor(state.attractAlienY), CONFIG.COLOR_WHITE);
      }
      if (state.attractBombAlive) {
        ctx.fillStyle = CONFIG.COLOR_WHITE;
        ctx.fillRect(Math.floor(state.attractAlienX) + 4, Math.floor(state.attractBombY), 1, 4);
      }
    }
  }, {
    key: "drawAttractPlayTitle",
    value: function drawAttractPlayTitle(ctx, state) {
      var playW = this.measureText('PLAY');
      var playStartX = Math.floor((CONFIG.LOGICAL_WIDTH - playW) / 2);
      this.drawText(ctx, 'PLA', playStartX, 48, CONFIG.COLOR_WHITE);
      var phase = state.attractAnimPhase;
      if (phase <= 2 && !state.attractYCorrected) {
        var lx = Math.floor(state.attractLetterX);
        var ly = Math.floor(state.attractLetterY);
        if (lx > -8 && lx < CONFIG.LOGICAL_WIDTH + 8) {
          this.drawSprite(ctx, SPRITES.Y_FLIPPED, lx, ly, CONFIG.COLOR_WHITE);
        }
      } else if (phase === 3) {
        var _lx = Math.floor(state.attractLetterX);
        if (_lx > -8 && _lx < CONFIG.LOGICAL_WIDTH + 8) {
          this.drawSprite(ctx, SPRITES.FONT['Y'], _lx, 48, CONFIG.COLOR_WHITE);
        }
      } else if (phase >= 4) {
        var plaPreW = this.measureText('PLA');
        var finalX = playStartX + plaPreW + 3;
        this.drawSprite(ctx, SPRITES.FONT['Y'], finalX, 48, CONFIG.COLOR_WHITE);
      }
      if (state.attractAlienX > -16 && state.attractAlienX < CONFIG.LOGICAL_WIDTH + 16) {
        var alienSprite = state.attractAlienFrame === 0 ? SPRITES.SQUID : SPRITES.SQUID_ALT;
        this.drawSprite(ctx, alienSprite, Math.floor(state.attractAlienX), Math.floor(state.attractAlienY), CONFIG.COLOR_WHITE);
      }
    }
  }, {
    key: "drawGameOver",
    value: function drawGameOver(ctx) {
      this.drawCenteredText(ctx, 'GAME OVER', 120, CONFIG.COLOR_RED);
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
    this.player = null;
    this.formation = null;
    this.shields = [];
    this.playerBullet = null;
    this.alienBombs = [];
    this.mysteryShip = null;
    this.scorePopups = [];
    this.score = 0;
    this.highScore = parseInt(localStorage.getItem('spaceinvaders_highscore')) || 0;
    this.lives = 0;
    this.wave = 0;
    this.shotCount = 0;
    this.mysteryTimer = 0;
    this.deathTimer = 0;
    this.waveTimer = 0;
    this.gameOverTimer = 0;
    this.alienFireTimer = 0;
    this.extraLifeAwarded = false;
    this.attractPassCount = 0;
    this.attractTimer = 0;
    this.attractAnim = 'idle';
    this.attractAnimPhase = 0;
    this.attractAnimTimer = 0;
    this.attractAlienX = 0;
    this.attractAlienY = 0;
    this.attractAlienFrame = 0;
    this.attractBombY = 0;
    this.attractBombAlive = false;
    this.attractLetterX = 0;
    this.attractLetterY = 0;
    this.attractCCorrected = false;
    this.attractYCorrected = false;
  }
  return _createClass(Game, [{
    key: "startGame",
    value: function startGame() {
      this.state = 'playing';
      this.score = 0;
      this.lives = CONFIG.STARTING_LIVES;
      this.wave = 0;
      this.shotCount = 0;
      this.extraLifeAwarded = false;
      this.player = new Player();
      this.alienBombs = [];
      this.playerBullet = null;
      this.mysteryShip = null;
      this.scorePopups = [];
      this.startWave();
      this.sound.init();
    }
  }, {
    key: "startWave",
    value: function startWave() {
      var waveOffset = Math.min(this.wave * CONFIG.WAVE_Y_OFFSET, CONFIG.MAX_WAVE_OFFSET);
      this.formation = new AlienFormation(waveOffset);
      if (this.wave === 0) {
        this.createShields();
      }
      this.alienBombs = [];
      this.playerBullet = null;
      this.mysteryShip = null;
      this.mysteryTimer = CONFIG.MYSTERY_SPAWN_INTERVAL;
      this.alienFireTimer = CONFIG.ALIEN_FIRE_BASE_INTERVAL;
    }
  }, {
    key: "createShields",
    value: function createShields() {
      this.shields = [];
      var spacing = CONFIG.LOGICAL_WIDTH / (CONFIG.SHIELD_COUNT + 1);
      for (var i = 0; i < CONFIG.SHIELD_COUNT; i++) {
        var x = Math.floor(spacing * (i + 1) - CONFIG.SHIELD_WIDTH / 2);
        this.shields.push(new Shield(x, CONFIG.SHIELD_Y));
      }
    }
  }, {
    key: "update",
    value: function update() {
      var dt = CONFIG.FRAME_TIME;
      switch (this.state) {
        case 'attract':
          this.updateAttract();
          break;
        case 'playing':
          this.updatePlaying(dt);
          break;
        case 'playerDeath':
          this.updatePlayerDeath(dt);
          break;
        case 'waveComplete':
          this.updateWaveComplete(dt);
          break;
        case 'gameOver':
          this.updateGameOver(dt);
          break;
      }
      this.input.update();
    }
  }, {
    key: "updateAttract",
    value: function updateAttract() {
      if (this.input.anyKey()) {
        this.sound.init();
      }
      if (this.input.isStart()) {
        this.attractPassCount = 0;
        this.attractAnim = 'idle';
        this.startGame();
        return;
      }
      this.attractTimer++;
      if (this.attractTimer % 16 === 0) {
        this.attractAlienFrame = 1 - this.attractAlienFrame;
      }
      if (this.attractAnim === 'idle') {
        if (this.attractTimer >= 600) {
          this.attractTimer = 0;
          this.attractPassCount++;
          if (this.attractPassCount >= 1) {
            if (this.attractPassCount % 2 === 1) {
              this.startCCoinAnim();
            } else {
              this.startPlayYAnim();
            }
          }
        }
      } else if (this.attractAnim === 'ccoin') {
        this.updateCCoinAnim();
      } else if (this.attractAnim === 'play_y') {
        this.updatePlayYAnim();
      }
    }
  }, {
    key: "startCCoinAnim",
    value: function startCCoinAnim() {
      this.attractAnim = 'ccoin';
      this.attractAnimPhase = 0;
      this.attractAnimTimer = 0;
      this.attractCCorrected = false;
      this.attractAlienX = CONFIG.LOGICAL_WIDTH + 8;
      this.attractAlienY = 210;
    }
  }, {
    key: "updateCCoinAnim",
    value: function updateCCoinAnim() {
      this.attractAnimTimer++;
      var textW = this.renderer.measureText('INSERT  CCOIN');
      var textStartX = Math.floor((CONFIG.LOGICAL_WIDTH - textW) / 2);
      var prefixW = this.renderer.measureText('INSERT  ');
      var targetCX = textStartX + prefixW;
      switch (this.attractAnimPhase) {
        case 0:
          if (this.attractAnimTimer >= 60) {
            this.attractAnimPhase = 1;
            this.attractAnimTimer = 0;
          }
          break;
        case 1:
          this.attractAlienX -= 1.5;
          if (this.attractAlienX <= targetCX) {
            this.attractAlienX = targetCX;
            this.attractAnimPhase = 2;
            this.attractAnimTimer = 0;
            this.attractBombAlive = true;
            this.attractBombY = this.attractAlienY + 8;
          }
          break;
        case 2:
          this.attractBombY += 2;
          if (this.attractBombY >= 225) {
            this.attractBombAlive = false;
            this.attractCCorrected = true;
            this.attractAnimPhase = 3;
            this.attractAnimTimer = 0;
          }
          break;
        case 3:
          if (this.attractAnimTimer >= 30) {
            this.attractAnimPhase = 4;
            this.attractAnimTimer = 0;
          }
          break;
        case 4:
          this.attractAlienX -= 2;
          if (this.attractAlienX < -16) {
            if (this.attractAnimTimer >= 120) {
              this.attractAnim = 'idle';
              this.attractTimer = 0;
            }
          }
          break;
      }
    }
  }, {
    key: "startPlayYAnim",
    value: function startPlayYAnim() {
      this.attractAnim = 'play_y';
      this.attractAnimPhase = 0;
      this.attractAnimTimer = 0;
      this.attractYCorrected = false;
      this.attractAlienX = -16;
      this.attractAlienY = 48;
      var playW = this.renderer.measureText('PLAY');
      var playStartX = Math.floor((CONFIG.LOGICAL_WIDTH - playW) / 2);
      var plaPreW = this.renderer.measureText('PLA');
      this.attractLetterX = playStartX + plaPreW + 3;
      this.attractLetterY = 48;
    }
  }, {
    key: "updatePlayYAnim",
    value: function updatePlayYAnim() {
      this.attractAnimTimer++;
      var targetX = this.attractLetterX;
      switch (this.attractAnimPhase) {
        case 0:
          if (this.attractAnimTimer >= 60) {
            this.attractAnimPhase = 1;
            this.attractAnimTimer = 0;
          }
          break;
        case 1:
          this.attractAlienX += 1.5;
          if (this.attractAlienX >= targetX - 8) {
            this.attractAlienX = targetX - 8;
            this.attractAnimPhase = 2;
            this.attractAnimTimer = 0;
          }
          break;
        case 2:
          this.attractAlienX -= 2;
          this.attractLetterX = this.attractAlienX + 8;
          if (this.attractAlienX < -16) {
            this.attractAnimPhase = 3;
            this.attractAnimTimer = 0;
            this.attractYCorrected = true;
            var playW = this.renderer.measureText('PLAY');
            var playStartX = Math.floor((CONFIG.LOGICAL_WIDTH - playW) / 2);
            var plaPreW = this.renderer.measureText('PLA');
            this.attractLetterX = playStartX + plaPreW + 3;
          }
          break;
        case 3:
          {
            if (this.attractAnimTimer === 1) {
              this.attractAlienX = CONFIG.LOGICAL_WIDTH + 8;
            }
            this.attractAlienX -= 1.5;
            this.attractLetterX = this.attractAlienX + 8;
            var playW3 = this.renderer.measureText('PLAY');
            var playStartX3 = Math.floor((CONFIG.LOGICAL_WIDTH - playW3) / 2);
            var plaPreW3 = this.renderer.measureText('PLA');
            var finalX3 = playStartX3 + plaPreW3 + 3;
            if (this.attractLetterX <= finalX3) {
              this.attractLetterX = finalX3;
              this.attractAnimPhase = 4;
              this.attractAnimTimer = 0;
            }
            break;
          }
        case 4:
          this.attractAlienX += 2;
          if (this.attractAlienX > CONFIG.LOGICAL_WIDTH + 16 && this.attractAnimTimer >= 120) {
            this.attractAnim = 'idle';
            this.attractTimer = 0;
          }
          break;
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying(dt) {
      if (this.input.isLeft()) this.player.moveLeft();
      if (this.input.isRight()) this.player.moveRight();
      if (this.input.isFire() && (!this.playerBullet || !this.playerBullet.alive)) {
        var bulletX = this.player.x + Math.floor(CONFIG.PLAYER_WIDTH / 2);
        var bulletY = CONFIG.PLAYER_Y - CONFIG.BULLET_HEIGHT;
        this.playerBullet = new PlayerBullet(bulletX, bulletY);
        this.shotCount++;
        this.sound.playerFire();
      }
      if (this.playerBullet && this.playerBullet.alive) {
        this.playerBullet.update();
      }
      var marchNote = this.formation.update(dt);
      if (marchNote >= 0) {
        this.sound.marchNote(marchNote);
        CollisionSystem.erodeShieldsFromAliens(this.formation, this.shields);
      }
      this.updateAlienFiring(dt);
      var _iterator7 = _createForOfIteratorHelper(this.alienBombs),
        _step7;
      try {
        for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
          var bomb = _step7.value;
          if (bomb.alive) bomb.update(dt);
        }
      } catch (err) {
        _iterator7.e(err);
      } finally {
        _iterator7.f();
      }
      this.alienBombs = this.alienBombs.filter(function (b) {
        return b.alive;
      });
      this.updateMystery(dt);
      var _iterator8 = _createForOfIteratorHelper(this.scorePopups),
        _step8;
      try {
        for (_iterator8.s(); !(_step8 = _iterator8.n()).done;) {
          var popup = _step8.value;
          popup.update(dt);
        }
      } catch (err) {
        _iterator8.e(err);
      } finally {
        _iterator8.f();
      }
      this.scorePopups = this.scorePopups.filter(function (p) {
        return p.alive;
      });
      this.checkCollisions();
      if (this.formation.countAlive() === 0) {
        this.state = 'waveComplete';
        this.waveTimer = CONFIG.WAVE_START_DELAY;
        this.alienBombs = [];
        if (this.mysteryShip) {
          this.sound.mysteryStop();
          this.mysteryShip = null;
        }
      }
      if (this.formation.aliensReachedBottom()) {
        this.player.alive = false;
        this.lives = 0;
        this.state = 'gameOver';
        this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
        if (this.score > this.highScore) {
          this.highScore = this.score;
          localStorage.setItem('spaceinvaders_highscore', this.highScore.toString());
        }
      }
    }
  }, {
    key: "updateAlienFiring",
    value: function updateAlienFiring(dt) {
      this.alienFireTimer -= dt;
      if (this.alienFireTimer <= 0 && this.alienBombs.length < CONFIG.MAX_ALIEN_BOMBS) {
        var candidates = this.formation.getShooterCandidates();
        if (candidates.length > 0) {
          var shooter = candidates[MathUtils.randomInt(0, candidates.length - 1)];
          var pos = this.formation.getAlienPos(shooter.row, shooter.col);
          var bombType = MathUtils.randomInt(0, 2);
          var w = this.formation.getAlienWidth(shooter.row);
          this.alienBombs.push(new AlienBomb(pos.x + Math.floor(w / 2), pos.y + 8, bombType));
        }
        var alive = this.formation.countAlive();
        var ratio = alive / (CONFIG.ALIEN_ROWS * CONFIG.ALIEN_COLS);
        this.alienFireTimer = CONFIG.ALIEN_FIRE_MIN_INTERVAL + (CONFIG.ALIEN_FIRE_BASE_INTERVAL - CONFIG.ALIEN_FIRE_MIN_INTERVAL) * ratio;
      }
    }
  }, {
    key: "updateMystery",
    value: function updateMystery(dt) {
      if (this.mysteryShip) {
        this.mysteryShip.update();
        if (!this.mysteryShip.alive) {
          this.sound.mysteryStop();
          this.mysteryShip = null;
        }
      } else {
        this.mysteryTimer -= dt;
        if (this.mysteryTimer <= 0 && this.formation.countAlive() >= CONFIG.MYSTERY_MIN_ALIENS) {
          var dir = Math.random() < 0.5 ? 1 : -1;
          this.mysteryShip = new MysteryShip(dir);
          this.sound.mysteryStart();
          this.mysteryTimer = CONFIG.MYSTERY_SPAWN_INTERVAL;
        }
      }
    }
  }, {
    key: "checkCollisions",
    value: function checkCollisions() {
      if (this.playerBullet && this.playerBullet.alive) {
        var result = CollisionSystem.checkBulletAlien(this.playerBullet, this.formation);
        if (result.hit) {
          this.playerBullet.alive = false;
          this.addScore(CONFIG.ALIEN_SCORES[result.row]);
          this.sound.invaderKilled();
        }
        if (this.playerBullet.alive && this.mysteryShip && this.mysteryShip.alive) {
          if (CollisionSystem.checkBulletMystery(this.playerBullet, this.mysteryShip)) {
            this.playerBullet.alive = false;
            var mysteryScore = CONFIG.MYSTERY_SCORE_TABLE[(this.shotCount - 1) % CONFIG.MYSTERY_SCORE_TABLE.length];
            this.addScore(mysteryScore);
            this.scorePopups.push(new ScorePopup(this.mysteryShip.x, this.mysteryShip.y, mysteryScore));
            this.mysteryShip.alive = false;
            this.sound.mysteryStop();
            this.sound.invaderKilled();
          }
        }
        if (this.playerBullet.alive) {
          if (CollisionSystem.checkBulletShields(this.playerBullet, this.shields)) {
            this.playerBullet.alive = false;
          }
        }
      }
      var _iterator9 = _createForOfIteratorHelper(this.alienBombs),
        _step9;
      try {
        for (_iterator9.s(); !(_step9 = _iterator9.n()).done;) {
          var bomb = _step9.value;
          if (bomb.alive && this.player.alive) {
            if (CollisionSystem.checkBombPlayer(bomb, this.player)) {
              bomb.alive = false;
              this.killPlayer();
            }
          }
          if (bomb.alive) {
            if (CollisionSystem.checkBombShields(bomb, this.shields)) {
              bomb.alive = false;
            }
          }
        }
      } catch (err) {
        _iterator9.e(err);
      } finally {
        _iterator9.f();
      }
    }
  }, {
    key: "killPlayer",
    value: function killPlayer() {
      if (!this.player.alive) return;
      this.player.startExplode();
      this.sound.playerExplode();
      this.state = 'playerDeath';
      this.deathTimer = CONFIG.PLAYER_DEATH_DURATION;
      this.alienBombs = [];
      this.playerBullet = null;
      if (this.mysteryShip) {
        this.sound.mysteryStop();
        this.mysteryShip = null;
      }
    }
  }, {
    key: "updatePlayerDeath",
    value: function updatePlayerDeath(dt) {
      this.player.update(dt);
      this.deathTimer -= dt;
      var _iterator0 = _createForOfIteratorHelper(this.scorePopups),
        _step0;
      try {
        for (_iterator0.s(); !(_step0 = _iterator0.n()).done;) {
          var popup = _step0.value;
          popup.update(dt);
        }
      } catch (err) {
        _iterator0.e(err);
      } finally {
        _iterator0.f();
      }
      this.scorePopups = this.scorePopups.filter(function (p) {
        return p.alive;
      });
      if (this.deathTimer <= 0) {
        this.lives--;
        if (this.lives <= 0) {
          this.state = 'gameOver';
          this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
          if (this.score > this.highScore) {
            this.highScore = this.score;
            localStorage.setItem('spaceinvaders_highscore', this.highScore.toString());
          }
        } else {
          this.player = new Player();
          this.state = 'playing';
          this.mysteryTimer = CONFIG.MYSTERY_SPAWN_INTERVAL;
        }
      }
    }
  }, {
    key: "updateWaveComplete",
    value: function updateWaveComplete(dt) {
      this.waveTimer -= dt;
      if (this.waveTimer <= 0) {
        this.wave++;
        this.startWave();
        this.state = 'playing';
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver(dt) {
      this.gameOverTimer -= dt;
      if (this.gameOverTimer <= 0) {
        this.state = 'attract';
        this.attractPassCount = 0;
        this.attractTimer = 0;
        this.attractAnim = 'idle';
      }
    }
  }, {
    key: "addScore",
    value: function addScore(points) {
      this.score += points;
      if (this.score > this.highScore) {
        this.highScore = this.score;
      }
      if (!this.extraLifeAwarded && this.score >= CONFIG.EXTRA_LIFE_SCORE) {
        this.extraLifeAwarded = true;
        this.lives++;
        this.sound.extraLife();
      }
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        player: this.player,
        formation: this.formation,
        playerBullet: this.playerBullet,
        alienBombs: this.alienBombs,
        mysteryShip: this.mysteryShip,
        shields: this.shields,
        scorePopups: this.scorePopups,
        score: this.score,
        highScore: this.highScore,
        lives: this.lives,
        wave: this.wave,
        attractAnim: this.attractAnim,
        attractAnimPhase: this.attractAnimPhase,
        attractAlienX: this.attractAlienX,
        attractAlienY: this.attractAlienY,
        attractAlienFrame: this.attractAlienFrame,
        attractBombY: this.attractBombY,
        attractBombAlive: this.attractBombAlive,
        attractLetterX: this.attractLetterX,
        attractLetterY: this.attractLetterY,
        attractCCorrected: this.attractCCorrected,
        attractYCorrected: this.attractYCorrected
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
