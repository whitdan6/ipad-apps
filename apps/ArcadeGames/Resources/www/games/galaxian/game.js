'use strict';
function _defineProperty(r, t, o) { return (t = _toPropertyKey(t)) in r ? Object.defineProperty(r, t, { value: o, enumerable: !0, configurable: !0, writable: !0 }) : r[t] = o, r; }
function _createForOfIteratorHelper(e, t) { var _n = "undefined" != typeof Symbol && e[Symbol.iterator] || e["@@iterator"]; if (!_n) { if (Array.isArray(e) || (_n = _unsupportedIterableToArray(e)) || t && e && "number" == typeof e.length) { _n && (e = _n); var o = 0, F = function F() {}; return { s: F, n: function n() { return o >= e.length ? { done: !0 } : { done: !1, value: e[o++] }; }, e: function e(r) { throw r; }, f: F }; } throw new TypeError("Invalid attempt to iterate non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); } var a, i, u = !0; return { s: function s() { _n = _n.call(e); }, n: function n() { u = !0; var r = _n.next(); return r.done ? { done: !0 } : { value: r.value, done: u = !1 }; }, e: function e(r) { a = !0, i = r; }, f: function f() { try { if (!u) { var r = _n["return"]; if (null != r && (r = r.call(_n), Object(r) !== r)) throw TypeError("iterator result is not an object"); } } finally { if (a) throw i; } } }; }
function _unsupportedIterableToArray(t, e) { if (t) { if ("string" == typeof t) return _arrayLikeToArray(t, e); var o = {}.toString.call(t).slice(8, -1); return "Object" === o && t.constructor && (o = t.constructor.name), "Map" === o || "Set" === o ? Array.from(t) : "Arguments" === o || /^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(o) ? _arrayLikeToArray(t, e) : void 0; } }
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
  PLAYER_SPEED: 1.5,
  PLAYER_Y: 232,
  PLAYER_WIDTH: 16,
  PLAYER_HEIGHT: 16,
  PLAYER_FIRE_COOLDOWN: 0,
  BULLET_SPEED: 4,
  BULLET_WIDTH: 2,
  BULLET_HEIGHT: 6,
  FORMATION_ROWS: 6,
  FORMATION_COLS: 10,
  FORMATION_SPACING_X: 18,
  FORMATION_SPACING_Y: 18,
  FORMATION_START_X: 32,
  FORMATION_START_Y: 56,
  FORMATION_SWAY_SPEED: 0.3,
  FORMATION_SWAY_RANGE: 12,
  FLAGSHIP_ROW: 0,
  RED_ROW: 1,
  PURPLE_ROW: 2,
  BLUE_ROW_START: 3,
  BLUE_ROW_END: 5,
  TYPE_FLAGSHIP: 0,
  TYPE_RED: 1,
  TYPE_PURPLE: 2,
  TYPE_BLUE: 3,
  SCORE_IN_FORMATION: [60, 50, 40, 30],
  SCORE_DIVING: [300, 100, 80, 60],
  SCORE_FLAGSHIP_1ESCORT: 200,
  SCORE_FLAGSHIP_2ESCORT: 800,
  MAX_DIVERS: 4,
  DIVE_SPEED: 0.4,
  DIVE_INTERVAL_BASE: 2500,
  DIVE_INTERVAL_MIN: 800,
  CONVOY_INTERVAL: 5000,
  ALIEN_BULLET_SPEED: 2,
  MAX_ALIEN_BULLETS: 3,
  SWARM_THRESHOLD: 5,
  ALIEN_ANIM_INTERVAL: 500,
  ENEMY_BULLET_WIDTH: 2,
  ENEMY_BULLET_HEIGHT: 6,
  EXPLOSION_DURATION: 300,
  EXPLOSION_FRAMES: 3,
  RETURN_SPEED: 0.6,
  STAR_COUNT: 60,
  STAR_SCROLL_SPEED: 0.5,
  STARTING_LIVES: 3,
  EXTRA_LIFE_SCORE: 7000,
  WAVE_START_DELAY: 2000,
  GAME_OVER_DURATION: 3000,
  RESPAWN_DELAY: 1500,
  COLOR_BLUE_ALIEN: '#00CCFF',
  COLOR_BLUE_ALIEN_DARK: '#0066CC',
  COLOR_PURPLE_ALIEN: '#CC00CC',
  COLOR_PURPLE_ALIEN_DARK: '#660099',
  COLOR_RED_ALIEN: '#FF0000',
  COLOR_RED_ALIEN_DARK: '#CC0000',
  COLOR_FLAGSHIP: '#FFFF00',
  COLOR_FLAGSHIP_ACCENT: '#00CC00',
  COLOR_PLAYER: '#FFFFFF',
  COLOR_PLAYER_BLUE: '#00CCFF',
  COLOR_PLAYER_RED: '#FF0000',
  COLOR_BULLET: '#FFFFFF',
  COLOR_ENEMY_BULLET: '#FFFF00',
  COLOR_EXPLOSION_1: '#FFFFFF',
  COLOR_EXPLOSION_2: '#FFFF00',
  COLOR_EXPLOSION_3: '#FF0000',
  COLOR_TEXT: '#FFFFFF',
  COLOR_HUD_RED: '#FF0000',
  COLOR_HUD_YELLOW: '#FFFF00',
  COLOR_HUD_CYAN: '#00CCFF',
  FPS: 60,
  FRAME_TIME: 1000 / 60,
  MAX_DELTA: 200
});
var MathUtils = {
  clamp: function clamp(val, min, max) {
    return val < min ? min : val > max ? max : val;
  },
  randomInt: function randomInt(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
  },
  rectsOverlap: function rectsOverlap(ax, ay, aw, ah, bx, by, bw, bh) {
    return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
  },
  lerp: function lerp(a, b, t) {
    return a + (b - a) * t;
  },
  distance: function distance(x1, y1, x2, y2) {
    var dx = x2 - x1;
    var dy = y2 - y1;
    return Math.sqrt(dx * dx + dy * dy);
  },
  angleTo: function angleTo(x1, y1, x2, y2) {
    return Math.atan2(y2 - y1, x2 - x1);
  },
  bezierPoint: function bezierPoint(t, p0, p1, p2, p3) {
    var u = 1 - t;
    return u * u * u * p0 + 3 * u * u * t * p1 + 3 * u * t * t * p2 + t * t * t * p3;
  }
};
var SPRITES = {};
SPRITES.BLUE_0 = [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 2, 2, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 2, 1, 1, 2, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 2, 1, 1, 2, 2, 1, 1, 2, 1, 0, 0, 0], [0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 0, 0], [0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 1, 1, 0], [1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 2, 2, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.BLUE_1 = [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 2, 2, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 2, 1, 1, 2, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 2, 2, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0], [0, 0, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 0, 0], [0, 0, 0, 0, 0, 0, 1, 2, 2, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.PURPLE_0 = [[0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 2, 1, 1, 2, 2, 1, 1, 2, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 1, 0, 0], [0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 1, 0], [1, 1, 0, 0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 0, 1, 1], [1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.PURPLE_1 = [[0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 2, 2, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 0, 0, 0], [0, 0, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 0, 0], [0, 0, 1, 0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 1, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.RED_0 = [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 2, 1, 1, 2, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2, 1, 1, 0, 0], [0, 2, 1, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 2, 0], [2, 1, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 1, 2], [2, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 2], [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0], [0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.RED_1 = [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 2, 1, 1, 2, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 2, 1, 1, 1, 1, 1, 1, 2, 1, 0, 0, 0], [0, 0, 2, 1, 0, 1, 1, 1, 1, 1, 1, 0, 1, 2, 0, 0], [0, 0, 2, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 2, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.FLAGSHIP_0 = [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 2, 2, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 3, 1, 2, 1, 2, 1, 1, 2, 1, 2, 1, 3, 0, 0], [0, 3, 1, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 3, 0], [3, 1, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 1, 3], [3, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 3], [0, 0, 0, 0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0], [0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0], [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.FLAGSHIP_1 = [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 2, 2, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 3, 2, 1, 2, 1, 1, 2, 1, 2, 3, 0, 0, 0], [0, 0, 3, 1, 0, 1, 1, 1, 1, 1, 1, 0, 1, 3, 0, 0], [0, 0, 3, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 3, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0], [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.PLAYER = [[0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 3, 3, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 3, 3, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 3, 3, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 3, 3, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 2, 1, 1, 1, 1, 1, 1, 2, 1, 0, 0, 0], [0, 0, 0, 1, 2, 1, 1, 3, 3, 1, 1, 2, 1, 0, 0, 0], [0, 0, 1, 2, 2, 1, 1, 1, 1, 1, 1, 2, 2, 1, 0, 0], [0, 0, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 0, 0], [0, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 0], [0, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 1, 0], [1, 1, 2, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 2, 1, 1], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.PLAYER_EXPLODE_0 = [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 2, 1, 1, 2, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 3, 3, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 3, 1, 1, 3, 1, 0, 0, 0, 0, 0], [0, 0, 0, 1, 2, 3, 1, 2, 2, 1, 3, 2, 1, 0, 0, 0], [0, 0, 0, 0, 1, 1, 2, 1, 1, 2, 1, 1, 0, 0, 0, 0], [0, 0, 0, 1, 2, 3, 1, 2, 2, 1, 3, 2, 1, 0, 0, 0], [0, 0, 0, 0, 0, 1, 3, 1, 1, 3, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 3, 3, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 2, 1, 1, 2, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.PLAYER_EXPLODE_1 = [[0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 2, 0, 0, 1, 0, 0, 0, 0, 3, 0, 0], [0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 1, 0, 0, 3, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0], [0, 0, 0, 0, 2, 0, 0, 3, 3, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 3, 0, 0, 2, 0, 0, 1, 0, 0, 3, 0, 0, 0], [0, 3, 0, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 2, 0], [0, 0, 0, 0, 1, 0, 3, 0, 0, 3, 0, 2, 0, 0, 0, 0], [0, 0, 0, 2, 0, 0, 0, 2, 3, 0, 0, 0, 1, 0, 0, 0], [0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0], [0, 0, 1, 0, 0, 0, 0, 1, 0, 2, 0, 0, 0, 1, 0, 0], [0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 3, 0, 0, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.EXPLOSION_0 = [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 1, 1, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 0, 1, 2, 1, 1, 1, 1, 2, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 2, 1, 1, 2, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.EXPLOSION_1 = [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 2, 1, 1, 2, 0, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 2, 1, 1, 1, 1, 2, 0, 0, 0, 0, 0], [0, 0, 0, 1, 2, 1, 3, 1, 1, 3, 1, 2, 1, 0, 0, 0], [0, 0, 1, 0, 1, 3, 1, 2, 2, 1, 3, 1, 0, 1, 0, 0], [0, 0, 0, 2, 1, 1, 2, 1, 1, 2, 1, 1, 2, 0, 0, 0], [0, 0, 0, 2, 1, 1, 2, 1, 1, 2, 1, 1, 2, 0, 0, 0], [0, 0, 1, 0, 1, 3, 1, 2, 2, 1, 3, 1, 0, 1, 0, 0], [0, 0, 0, 1, 2, 1, 3, 1, 1, 3, 1, 2, 1, 0, 0, 0], [0, 0, 0, 0, 0, 2, 1, 1, 1, 1, 2, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 2, 1, 1, 2, 0, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.EXPLOSION_2 = [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 3, 2, 0, 0, 0, 0, 0, 0, 0], [0, 0, 2, 0, 0, 0, 3, 0, 0, 2, 0, 0, 0, 3, 0, 0], [0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0], [0, 3, 0, 0, 0, 0, 2, 0, 0, 3, 0, 0, 0, 0, 2, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 2, 0, 0, 0, 0, 3, 0, 0, 2, 0, 0, 0, 0, 3, 0], [0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0], [0, 0, 3, 0, 0, 0, 2, 0, 0, 3, 0, 0, 0, 2, 0, 0], [0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 3, 2, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.FLAG_ICON = [[1, 1, 1, 1, 1, 0, 0, 0], [1, 1, 1, 1, 0, 0, 0, 0], [1, 1, 1, 0, 0, 0, 0, 0], [1, 1, 1, 1, 0, 0, 0, 0], [1, 1, 1, 1, 1, 0, 0, 0], [1, 0, 0, 0, 0, 0, 0, 0], [1, 0, 0, 0, 0, 0, 0, 0], [1, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.FONT = {
  'A': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'B': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'C': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'D': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'E': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
  'F': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
  'G': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'H': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'I': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [1, 1, 1, 1, 1]],
  'J': [[0, 0, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'K': [[1, 0, 0, 0, 1], [1, 0, 0, 1, 0], [1, 0, 1, 0, 0], [1, 1, 0, 0, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
  'L': [[1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
  'M': [[1, 0, 0, 0, 1], [1, 1, 0, 1, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'N': [[1, 0, 0, 0, 1], [1, 1, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'O': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'P': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
  'Q': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 0], [0, 1, 1, 0, 1]],
  'R': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
  'S': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [0, 1, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'T': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  'U': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'V': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0]],
  'W': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 1, 0, 1, 1], [1, 0, 0, 0, 1]],
  'X': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'Y': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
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
  '-': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
  ':': [[0, 0, 0, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0]],
  '!': [[0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0]],
  '.': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0]],
  '/': [[0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
  ',': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0]]
};
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this._keys = {};
    this._keyDownBuffer = new Set();
    this._onKeyDown = function (e) {
      var key = e.key;
      _this._keys[key] = true;
      _this._keyDownBuffer.add(key);
      if (key === ' ' || key === 'ArrowLeft' || key === 'ArrowRight' || key === 'ArrowUp' || key === 'ArrowDown') {
        e.preventDefault();
      }
    };
    this._onKeyUp = function (e) {
      _this._keys[e.key] = false;
    };
    window.addEventListener('keydown', this._onKeyDown);
    window.addEventListener('keyup', this._onKeyUp);
  }
  return _createClass(InputHandler, [{
    key: "isLeft",
    value: function isLeft() {
      return !!(this._keys['ArrowLeft'] || this._keys['a'] || this._keys['A']);
    }
  }, {
    key: "isRight",
    value: function isRight() {
      return !!(this._keys['ArrowRight'] || this._keys['d'] || this._keys['D']);
    }
  }, {
    key: "isFire",
    value: function isFire() {
      return this._keyDownBuffer.has(' ');
    }
  }, {
    key: "isStart",
    value: function isStart() {
      return this._keyDownBuffer.has('Enter');
    }
  }, {
    key: "update",
    value: function update() {
      this._keyDownBuffer.clear();
    }
  }]);
}();
var SoundEngine = function () {
  function SoundEngine() {
    _classCallCheck(this, SoundEngine);
    this.ctx = null;
    this.droneOsc = null;
    this.droneOsc2 = null;
    this.droneLfo = null;
    this.droneGain = null;
    this.swoopOsc = null;
    this.swoopGain = null;
    this.initialized = false;
  }
  return _createClass(SoundEngine, [{
    key: "init",
    value: function init() {
      if (this.initialized) return;
      try {
        this.ctx = new (window.AudioContext || window.webkitAudioContext)();
        this.initialized = true;
      } catch (e) {}
    }
  }, {
    key: "_createNoiseBuffer",
    value: function _createNoiseBuffer(duration) {
      var sampleRate = this.ctx.sampleRate;
      var length = Math.floor(sampleRate * duration);
      var buffer = this.ctx.createBuffer(1, length, sampleRate);
      var data = buffer.getChannelData(0);
      for (var i = 0; i < length; i++) {
        data[i] = Math.random() * 2 - 1;
      }
      return buffer;
    }
  }, {
    key: "shoot",
    value: function shoot() {
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(1200, now);
      osc.frequency.exponentialRampToValueAtTime(400, now + 0.06);
      gain.gain.setValueAtTime(0.12, now);
      gain.gain.linearRampToValueAtTime(0, now + 0.06);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + 0.06);
    }
  }, {
    key: "enemyHit",
    value: function enemyHit() {
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var noise = this.ctx.createBufferSource();
      noise.buffer = this._createNoiseBuffer(0.15);
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.setValueAtTime(400, now);
      filter.frequency.linearRampToValueAtTime(150, now + 0.15);
      filter.Q.setValueAtTime(3, now);
      var noiseGain = this.ctx.createGain();
      noiseGain.gain.setValueAtTime(0.2, now);
      noiseGain.gain.linearRampToValueAtTime(0, now + 0.15);
      noise.connect(filter);
      filter.connect(noiseGain);
      noiseGain.connect(this.ctx.destination);
      noise.start(now);
      noise.stop(now + 0.15);
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(600, now);
      osc.frequency.exponentialRampToValueAtTime(100, now + 0.12);
      gain.gain.setValueAtTime(0.08, now);
      gain.gain.linearRampToValueAtTime(0, now + 0.12);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + 0.12);
    }
  }, {
    key: "flagshipHit",
    value: function flagshipHit() {
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var noise = this.ctx.createBufferSource();
      noise.buffer = this._createNoiseBuffer(0.35);
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.setValueAtTime(300, now);
      filter.frequency.linearRampToValueAtTime(60, now + 0.35);
      filter.Q.setValueAtTime(1.5, now);
      var noiseGain = this.ctx.createGain();
      noiseGain.gain.setValueAtTime(0.25, now);
      noiseGain.gain.linearRampToValueAtTime(0, now + 0.35);
      noise.connect(filter);
      filter.connect(noiseGain);
      noiseGain.connect(this.ctx.destination);
      noise.start(now);
      noise.stop(now + 0.35);
      var osc1 = this.ctx.createOscillator();
      var gain1 = this.ctx.createGain();
      osc1.type = 'sawtooth';
      osc1.frequency.setValueAtTime(400, now);
      osc1.frequency.exponentialRampToValueAtTime(40, now + 0.3);
      gain1.gain.setValueAtTime(0.12, now);
      gain1.gain.linearRampToValueAtTime(0, now + 0.3);
      osc1.connect(gain1);
      gain1.connect(this.ctx.destination);
      osc1.start(now);
      osc1.stop(now + 0.3);
      var osc2 = this.ctx.createOscillator();
      var gain2 = this.ctx.createGain();
      osc2.type = 'square';
      osc2.frequency.setValueAtTime(200, now + 0.05);
      osc2.frequency.exponentialRampToValueAtTime(30, now + 0.3);
      gain2.gain.setValueAtTime(0, now);
      gain2.gain.setValueAtTime(0.08, now + 0.05);
      gain2.gain.linearRampToValueAtTime(0, now + 0.3);
      osc2.connect(gain2);
      gain2.connect(this.ctx.destination);
      osc2.start(now);
      osc2.stop(now + 0.3);
    }
  }, {
    key: "playerDeath",
    value: function playerDeath() {
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var noise = this.ctx.createBufferSource();
      noise.buffer = this._createNoiseBuffer(0.6);
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.setValueAtTime(1000, now);
      filter.frequency.exponentialRampToValueAtTime(60, now + 0.6);
      filter.Q.setValueAtTime(2, now);
      var gain = this.ctx.createGain();
      gain.gain.setValueAtTime(0.3, now);
      gain.gain.linearRampToValueAtTime(0, now + 0.6);
      noise.connect(filter);
      filter.connect(gain);
      gain.connect(this.ctx.destination);
      noise.start(now);
      noise.stop(now + 0.6);
      var osc = this.ctx.createOscillator();
      var oscGain = this.ctx.createGain();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(500, now);
      osc.frequency.exponentialRampToValueAtTime(30, now + 0.5);
      oscGain.gain.setValueAtTime(0.1, now);
      oscGain.gain.linearRampToValueAtTime(0, now + 0.5);
      osc.connect(oscGain);
      oscGain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + 0.5);
    }
  }, {
    key: "diveSwoop",
    value: function diveSwoop(active) {
      var _this2 = this;
      if (!this.ctx) return;
      if (active) {
        if (this.swoopOsc) return;
        var now = this.ctx.currentTime;
        this.swoopOsc = this.ctx.createOscillator();
        this.swoopGain = this.ctx.createGain();
        this.swoopOsc.type = 'triangle';
        this.swoopOsc.frequency.setValueAtTime(500, now);
        this.swoopOsc.frequency.linearRampToValueAtTime(200, now + 0.4);
        this.swoopGain.gain.setValueAtTime(0.08, now);
        this.swoopOsc.connect(this.swoopGain);
        this.swoopGain.connect(this.ctx.destination);
        this.swoopOsc.start(now);
        var _scheduleSwoop = function scheduleSwoop() {
          if (!_this2.swoopOsc) return;
          var t = _this2.ctx.currentTime;
          _this2.swoopOsc.frequency.setValueAtTime(500, t);
          _this2.swoopOsc.frequency.linearRampToValueAtTime(200, t + 0.4);
          _this2._swoopInterval = setTimeout(_scheduleSwoop, 400);
        };
        this._swoopInterval = setTimeout(_scheduleSwoop, 400);
      } else {
        if (this.swoopOsc) {
          clearTimeout(this._swoopInterval);
          this.swoopOsc.stop();
          this.swoopOsc.disconnect();
          this.swoopGain.disconnect();
          this.swoopOsc = null;
          this.swoopGain = null;
        }
      }
    }
  }, {
    key: "extraLife",
    value: function extraLife() {
      var _this3 = this;
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var tones = [523, 659, 784, 1047];
      tones.forEach(function (freq, i) {
        var osc = _this3.ctx.createOscillator();
        var gain = _this3.ctx.createGain();
        osc.type = 'square';
        osc.frequency.setValueAtTime(freq, now);
        var start = now + i * 0.07;
        gain.gain.setValueAtTime(0, now);
        gain.gain.setValueAtTime(0.1, start);
        gain.gain.linearRampToValueAtTime(0, start + 0.1);
        osc.connect(gain);
        gain.connect(_this3.ctx.destination);
        osc.start(now);
        osc.stop(start + 0.1);
      });
    }
  }, {
    key: "startDrone",
    value: function startDrone() {
      if (!this.ctx || this.droneOsc) return;
      var now = this.ctx.currentTime;
      this.droneOsc = this.ctx.createOscillator();
      this.droneOsc.type = 'sawtooth';
      this.droneOsc.frequency.setValueAtTime(55, now);
      this.droneOsc2 = this.ctx.createOscillator();
      this.droneOsc2.type = 'sawtooth';
      this.droneOsc2.frequency.setValueAtTime(55.5, now);
      this.droneGain = this.ctx.createGain();
      this.droneGain.gain.setValueAtTime(0.06, now);
      this.droneLfo = this.ctx.createOscillator();
      this.droneLfo.type = 'sine';
      this.droneLfo.frequency.setValueAtTime(2, now);
      var lfoGain = this.ctx.createGain();
      lfoGain.gain.setValueAtTime(0.04, now);
      this.droneLfo.connect(lfoGain);
      lfoGain.connect(this.droneGain.gain);
      this._droneLfoGain = lfoGain;
      this._droneFilter = this.ctx.createBiquadFilter();
      this._droneFilter.type = 'lowpass';
      this._droneFilter.frequency.setValueAtTime(200, now);
      this.droneOsc.connect(this._droneFilter);
      this.droneOsc2.connect(this._droneFilter);
      this._droneFilter.connect(this.droneGain);
      this.droneGain.connect(this.ctx.destination);
      this.droneOsc.start(now);
      this.droneOsc2.start(now);
      this.droneLfo.start(now);
    }
  }, {
    key: "stopDrone",
    value: function stopDrone() {
      if (this.droneOsc) {
        this.droneOsc.stop();
        this.droneOsc.disconnect();
        this.droneOsc = null;
      }
      if (this.droneOsc2) {
        this.droneOsc2.stop();
        this.droneOsc2.disconnect();
        this.droneOsc2 = null;
      }
      if (this.droneLfo) {
        this.droneLfo.stop();
        this.droneLfo.disconnect();
        this.droneLfo = null;
      }
      if (this.droneGain) {
        this.droneGain.disconnect();
        this.droneGain = null;
      }
      if (this._droneLfoGain) {
        this._droneLfoGain.disconnect();
        this._droneLfoGain = null;
      }
      if (this._droneFilter) {
        this._droneFilter.disconnect();
        this._droneFilter = null;
      }
    }
  }, {
    key: "setDroneSpeed",
    value: function setDroneSpeed(level) {
      if (!this.droneOsc || !this.ctx) return;
      var baseFreq = 55 + level * 10;
      var lfoRate = 2 + level * 0.8;
      var filterFreq = 200 + level * 30;
      this.droneOsc.frequency.setValueAtTime(baseFreq, this.ctx.currentTime);
      if (this.droneOsc2) {
        this.droneOsc2.frequency.setValueAtTime(baseFreq + 0.5, this.ctx.currentTime);
      }
      if (this.droneLfo) {
        this.droneLfo.frequency.setValueAtTime(lfoRate, this.ctx.currentTime);
      }
      if (this._droneFilter) {
        this._droneFilter.frequency.setValueAtTime(filterFreq, this.ctx.currentTime);
      }
    }
  }]);
}();
var Player = function () {
  function Player(x, y) {
    _classCallCheck(this, Player);
    this.x = x;
    this.y = y;
    this.alive = true;
    this.exploding = false;
    this.explodeTimer = 0;
    this.explodeFrame = 0;
    this.respawnTimer = 0;
    this.lives = CONFIG.STARTING_LIVES;
  }
  return _createClass(Player, [{
    key: "update",
    value: function update(input, dt) {
      if (!this.alive || this.exploding) return;
      if (input.isLeft()) this.x -= CONFIG.PLAYER_SPEED;
      if (input.isRight()) this.x += CONFIG.PLAYER_SPEED;
      this.x = MathUtils.clamp(this.x, 0, CONFIG.LOGICAL_WIDTH - CONFIG.PLAYER_WIDTH);
    }
  }, {
    key: "fire",
    value: function fire() {
      if (!this.alive || this.exploding) return null;
      return new Bullet(this.x + CONFIG.PLAYER_WIDTH / 2 - CONFIG.BULLET_WIDTH / 2, this.y - CONFIG.BULLET_HEIGHT, -CONFIG.BULLET_SPEED);
    }
  }, {
    key: "die",
    value: function die() {
      this.alive = false;
      this.exploding = true;
      this.explodeTimer = 0;
      this.explodeFrame = 0;
    }
  }, {
    key: "reset",
    value: function reset() {
      this.x = CONFIG.LOGICAL_WIDTH / 2 - CONFIG.PLAYER_WIDTH / 2;
      this.y = CONFIG.PLAYER_Y;
      this.alive = true;
      this.exploding = false;
      this.explodeTimer = 0;
      this.explodeFrame = 0;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.PLAYER_WIDTH,
        h: CONFIG.PLAYER_HEIGHT
      };
    }
  }]);
}();
var Bullet = function () {
  function Bullet(x, y, dy) {
    _classCallCheck(this, Bullet);
    this.x = x;
    this.y = y;
    this.dy = dy;
    this.active = true;
  }
  return _createClass(Bullet, [{
    key: "update",
    value: function update() {
      this.y += this.dy;
      if (this.y < -CONFIG.BULLET_HEIGHT) {
        this.active = false;
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.BULLET_WIDTH,
        h: CONFIG.BULLET_HEIGHT
      };
    }
  }]);
}();
var Alien = function () {
  function Alien(type, row, col) {
    _classCallCheck(this, Alien);
    this.type = type;
    this.row = row;
    this.col = col;
    this.alive = true;
    this.state = 'formation';
    this.formationX = CONFIG.FORMATION_START_X + col * CONFIG.FORMATION_SPACING_X;
    this.formationY = CONFIG.FORMATION_START_Y + row * CONFIG.FORMATION_SPACING_Y;
    this.x = this.formationX;
    this.y = this.formationY;
    this.animFrame = 0;
    this.animTimer = 0;
    this.diveProgress = 0;
    this.divePath = null;
    this.fireTimer = 0;
    this.returningProgress = 0;
    this.returnStartX = 0;
    this.returnStartY = 0;
    this.escorting = null;
    this.escorts = [];
  }
  return _createClass(Alien, [{
    key: "update",
    value: function update(formationOffsetX, dt) {
      if (!this.alive) return;
      if (this.state === 'formation') {
        this.x = this.formationX + formationOffsetX;
        this.y = this.formationY;
        this.animTimer += dt;
        if (this.animTimer >= CONFIG.ALIEN_ANIM_INTERVAL) {
          this.animTimer -= CONFIG.ALIEN_ANIM_INTERVAL;
          this.animFrame = this.animFrame === 0 ? 1 : 0;
        }
      } else if (this.state === 'diving') {
        this.diveProgress += CONFIG.DIVE_SPEED * dt / 1000;
        if (this.divePath) {
          this.x = MathUtils.bezierPoint(this.diveProgress, this.divePath.x0, this.divePath.cx1, this.divePath.cx2, this.divePath.x3);
          this.y = MathUtils.bezierPoint(this.diveProgress, this.divePath.y0, this.divePath.cy1, this.divePath.cy2, this.divePath.y3);
        }
        this.animTimer += dt;
        if (this.animTimer >= CONFIG.ALIEN_ANIM_INTERVAL * 0.5) {
          this.animTimer -= CONFIG.ALIEN_ANIM_INTERVAL * 0.5;
          this.animFrame = this.animFrame === 0 ? 1 : 0;
        }
        this.fireTimer += dt;
        if (this.diveProgress >= 1) {
          if (this.y > CONFIG.LOGICAL_HEIGHT) {
            this.y = -16;
          }
          this.startReturn();
        }
      } else if (this.state === 'returning') {
        this.returningProgress += CONFIG.RETURN_SPEED * dt / 1000;
        if (this.returningProgress >= 1) {
          this.returningProgress = 1;
        }
        var targetX = this.formationX + formationOffsetX;
        var targetY = this.formationY;
        this.x = MathUtils.lerp(this.returnStartX, targetX, this.returningProgress);
        this.y = MathUtils.lerp(this.returnStartY, targetY, this.returningProgress);
        this.animTimer += dt;
        if (this.animTimer >= CONFIG.ALIEN_ANIM_INTERVAL) {
          this.animTimer -= CONFIG.ALIEN_ANIM_INTERVAL;
          this.animFrame = this.animFrame === 0 ? 1 : 0;
        }
        if (this.returningProgress >= 1) {
          this.x = targetX;
          this.y = targetY;
          this.state = 'formation';
          this.returningProgress = 0;
        }
      }
    }
  }, {
    key: "startDive",
    value: function startDive(path) {
      this.state = 'diving';
      this.diveProgress = 0;
      this.divePath = path;
      this.fireTimer = 0;
    }
  }, {
    key: "startReturn",
    value: function startReturn() {
      this.state = 'returning';
      this.returningProgress = 0;
      this.returnStartX = this.x;
      this.returnStartY = this.y;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 16,
        h: 16
      };
    }
  }]);
}();
var AlienBullet = function () {
  function AlienBullet(x, y, dx, dy) {
    _classCallCheck(this, AlienBullet);
    this.x = x;
    this.y = y;
    this.dx = dx;
    this.dy = dy;
    this.active = true;
  }
  return _createClass(AlienBullet, [{
    key: "update",
    value: function update() {
      this.x += this.dx;
      this.y += this.dy;
      if (this.y > CONFIG.LOGICAL_HEIGHT || this.x < 0 || this.x > CONFIG.LOGICAL_WIDTH) {
        this.active = false;
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.ENEMY_BULLET_WIDTH,
        h: CONFIG.ENEMY_BULLET_HEIGHT
      };
    }
  }]);
}();
var Explosion = function () {
  function Explosion(x, y, colorSet) {
    _classCallCheck(this, Explosion);
    this.x = x;
    this.y = y;
    this.frame = 0;
    this.timer = 0;
    this.done = false;
    this.colorSet = colorSet || [CONFIG.COLOR_EXPLOSION_1, CONFIG.COLOR_EXPLOSION_2, CONFIG.COLOR_EXPLOSION_3];
  }
  return _createClass(Explosion, [{
    key: "update",
    value: function update(dt) {
      if (this.done) return;
      this.timer += dt;
      var frameTime = CONFIG.EXPLOSION_DURATION / CONFIG.EXPLOSION_FRAMES;
      this.frame = Math.floor(this.timer / frameTime);
      if (this.frame >= CONFIG.EXPLOSION_FRAMES) {
        this.frame = CONFIG.EXPLOSION_FRAMES - 1;
        this.done = true;
      }
    }
  }, {
    key: "isDone",
    value: function isDone() {
      return this.done;
    }
  }]);
}();
var Star = function () {
  function Star() {
    _classCallCheck(this, Star);
    this.x = Math.random() * CONFIG.LOGICAL_WIDTH;
    this.y = Math.random() * CONFIG.LOGICAL_HEIGHT;
    var colors = ['#FFFFFF', '#FFFF00', '#00FFFF', '#FF0000', '#00FF00', '#FF00FF'];
    this.color = colors[Math.floor(Math.random() * colors.length)];
    this.brightness = 0.3 + Math.random() * 0.7;
    this.speed = CONFIG.STAR_SCROLL_SPEED * (0.5 + Math.random());
  }
  return _createClass(Star, [{
    key: "update",
    value: function update() {
      this.y += this.speed;
      if (this.y > CONFIG.LOGICAL_HEIGHT) {
        this.y = 0;
        this.x = Math.random() * CONFIG.LOGICAL_WIDTH;
      }
    }
  }]);
}();
var CollisionSystem = {
  checkPlayerBulletAliens: function checkPlayerBulletAliens(bullet, aliens) {
    if (!bullet || !bullet.active) return {
      hit: false,
      alien: null,
      score: 0
    };
    var br = bullet.getRect();
    var _iterator = _createForOfIteratorHelper(aliens),
      _step;
    try {
      for (_iterator.s(); !(_step = _iterator.n()).done;) {
        var alien = _step.value;
        if (!alien.alive) continue;
        var ar = alien.getRect();
        if (MathUtils.rectsOverlap(br.x, br.y, br.w, br.h, ar.x, ar.y, ar.w, ar.h)) {
          var score = void 0;
          if (alien.state === 'diving') {
            score = CONFIG.SCORE_DIVING[alien.type];
          } else {
            score = CONFIG.SCORE_IN_FORMATION[alien.type];
          }
          return {
            hit: true,
            alien: alien,
            score: score
          };
        }
      }
    } catch (err) {
      _iterator.e(err);
    } finally {
      _iterator.f();
    }
    return {
      hit: false,
      alien: null,
      score: 0
    };
  },
  checkAlienBulletsPlayer: function checkAlienBulletsPlayer(alienBullets, player) {
    if (!player.alive || player.exploding) return {
      hit: false,
      bullet: null
    };
    var pr = player.getRect();
    var _iterator2 = _createForOfIteratorHelper(alienBullets),
      _step2;
    try {
      for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
        var b = _step2.value;
        if (!b.active) continue;
        var br = b.getRect();
        if (MathUtils.rectsOverlap(pr.x, pr.y, pr.w, pr.h, br.x, br.y, br.w, br.h)) {
          return {
            hit: true,
            bullet: b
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
      bullet: null
    };
  },
  checkAlienPlayerCollision: function checkAlienPlayerCollision(aliens, player) {
    if (!player.alive || player.exploding) return {
      hit: false,
      alien: null
    };
    var pr = player.getRect();
    var _iterator3 = _createForOfIteratorHelper(aliens),
      _step3;
    try {
      for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
        var alien = _step3.value;
        if (!alien.alive || alien.state === 'formation') continue;
        var ar = alien.getRect();
        if (MathUtils.rectsOverlap(pr.x, pr.y, pr.w, pr.h, ar.x, ar.y, ar.w, ar.h)) {
          return {
            hit: true,
            alien: alien
          };
        }
      }
    } catch (err) {
      _iterator3.e(err);
    } finally {
      _iterator3.f();
    }
    return {
      hit: false,
      alien: null
    };
  }
};
var ALIEN_COLOR_MAPS = _defineProperty(_defineProperty(_defineProperty(_defineProperty({}, CONFIG.TYPE_BLUE, {
  1: CONFIG.COLOR_BLUE_ALIEN,
  2: CONFIG.COLOR_BLUE_ALIEN_DARK
}), CONFIG.TYPE_PURPLE, {
  1: CONFIG.COLOR_PURPLE_ALIEN,
  2: CONFIG.COLOR_PURPLE_ALIEN_DARK
}), CONFIG.TYPE_RED, {
  1: CONFIG.COLOR_RED_ALIEN,
  2: CONFIG.COLOR_BLUE_ALIEN
}), CONFIG.TYPE_FLAGSHIP, {
  1: CONFIG.COLOR_FLAGSHIP,
  2: CONFIG.COLOR_FLAGSHIP_ACCENT,
  3: CONFIG.COLOR_RED_ALIEN
});
var ALIEN_SPRITE_NAMES = ['FLAGSHIP', 'RED', 'PURPLE', 'BLUE'];
var GALAXIAN_TITLE_COLORS = [CONFIG.COLOR_HUD_RED, CONFIG.COLOR_HUD_YELLOW, CONFIG.COLOR_BLUE_ALIEN, CONFIG.COLOR_PURPLE_ALIEN, CONFIG.COLOR_RED_ALIEN, CONFIG.COLOR_HUD_RED, CONFIG.COLOR_HUD_YELLOW, CONFIG.COLOR_BLUE_ALIEN];
var Renderer = {
  init: function init(canvas) {
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    canvas.width = CONFIG.WIDTH;
    canvas.height = CONFIG.HEIGHT;
    this.ctx.imageSmoothingEnabled = false;
  },
  clear: function clear() {
    this.ctx.fillStyle = '#000';
    this.ctx.fillRect(0, 0, CONFIG.WIDTH, CONFIG.HEIGHT);
  },
  drawSprite: function drawSprite(sprite, x, y, colorMap) {
    var ctx = this.ctx;
    var s = CONFIG.SCALE;
    for (var row = 0; row < sprite.length; row++) {
      for (var col = 0; col < sprite[row].length; col++) {
        var pixel = sprite[row][col];
        if (pixel === 0) continue;
        var color = colorMap[pixel];
        if (!color) continue;
        ctx.fillStyle = color;
        ctx.fillRect((x + col) * s, (y + row) * s, s, s);
      }
    }
  },
  drawText: function drawText(str, x, y, color) {
    str = String(str).toUpperCase();
    var curX = x;
    for (var i = 0; i < str.length; i++) {
      var ch = str[i];
      if (ch === ' ') {
        curX += 6;
        continue;
      }
      var glyph = SPRITES.FONT[ch];
      if (glyph) {
        this.drawSprite(glyph, curX, y, {
          1: color
        });
      }
      curX += 6;
    }
  },
  drawCenteredText: function drawCenteredText(str, y, color) {
    var width = String(str).length * 6;
    var x = Math.floor((CONFIG.LOGICAL_WIDTH - width) / 2);
    this.drawText(str, x, y, color);
  },
  drawStarfield: function drawStarfield(stars) {
    var ctx = this.ctx;
    var s = CONFIG.SCALE;
    var _iterator4 = _createForOfIteratorHelper(stars),
      _step4;
    try {
      for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
        var star = _step4.value;
        ctx.fillStyle = star.color;
        ctx.globalAlpha = star.brightness;
        ctx.fillRect(star.x * s, star.y * s, s, s);
      }
    } catch (err) {
      _iterator4.e(err);
    } finally {
      _iterator4.f();
    }
    ctx.globalAlpha = 1;
  },
  drawAliens: function drawAliens(aliens) {
    var _iterator5 = _createForOfIteratorHelper(aliens),
      _step5;
    try {
      for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
        var alien = _step5.value;
        if (!alien.alive) continue;
        var spriteName = ALIEN_SPRITE_NAMES[alien.type] + '_' + alien.animFrame;
        var sprite = SPRITES[spriteName];
        if (!sprite) continue;
        var colorMap = ALIEN_COLOR_MAPS[alien.type];
        if (!colorMap) continue;
        this.drawSprite(sprite, alien.x, alien.y, colorMap);
      }
    } catch (err) {
      _iterator5.e(err);
    } finally {
      _iterator5.f();
    }
  },
  drawPlayer: function drawPlayer(player) {
    if (player.exploding) {
      var sprite = player.explodeFrame === 0 ? SPRITES.PLAYER_EXPLODE_0 : SPRITES.PLAYER_EXPLODE_1;
      this.drawSprite(sprite, player.x, player.y, {
        1: CONFIG.COLOR_EXPLOSION_1,
        2: CONFIG.COLOR_EXPLOSION_2,
        3: CONFIG.COLOR_EXPLOSION_3
      });
    } else if (player.alive) {
      this.drawSprite(SPRITES.PLAYER, player.x, player.y, {
        1: CONFIG.COLOR_PLAYER,
        2: CONFIG.COLOR_PLAYER_BLUE,
        3: CONFIG.COLOR_PLAYER_RED
      });
    }
  },
  drawBullet: function drawBullet(bullet) {
    if (!bullet || !bullet.active) return;
    var ctx = this.ctx;
    var s = CONFIG.SCALE;
    ctx.fillStyle = CONFIG.COLOR_BULLET;
    ctx.fillRect(bullet.x * s, bullet.y * s, CONFIG.BULLET_WIDTH * s, CONFIG.BULLET_HEIGHT * s);
  },
  drawAlienBullets: function drawAlienBullets(alienBullets) {
    var ctx = this.ctx;
    var s = CONFIG.SCALE;
    ctx.fillStyle = CONFIG.COLOR_ENEMY_BULLET;
    var _iterator6 = _createForOfIteratorHelper(alienBullets),
      _step6;
    try {
      for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
        var b = _step6.value;
        if (!b.active) continue;
        ctx.fillRect(b.x * s, b.y * s, CONFIG.ENEMY_BULLET_WIDTH * s, CONFIG.ENEMY_BULLET_HEIGHT * s);
      }
    } catch (err) {
      _iterator6.e(err);
    } finally {
      _iterator6.f();
    }
  },
  drawExplosions: function drawExplosions(explosions) {
    var _iterator7 = _createForOfIteratorHelper(explosions),
      _step7;
    try {
      for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
        var exp = _step7.value;
        if (exp.isDone()) continue;
        var sprite = SPRITES['EXPLOSION_' + exp.frame];
        if (!sprite) continue;
        var primaryColor = exp.colorSet && exp.colorSet[exp.frame] ? exp.colorSet[exp.frame] : CONFIG.COLOR_EXPLOSION_1;
        this.drawSprite(sprite, exp.x, exp.y, {
          1: primaryColor,
          2: CONFIG.COLOR_EXPLOSION_2,
          3: CONFIG.COLOR_EXPLOSION_3
        });
      }
    } catch (err) {
      _iterator7.e(err);
    } finally {
      _iterator7.f();
    }
  },
  drawHUD: function drawHUD(score, highScore, lives, wave) {
    this.drawText('1UP', 8, 2, CONFIG.COLOR_HUD_RED);
    var scoreStr = String(score).padStart(6, ' ');
    this.drawText(scoreStr, 2, 10, CONFIG.COLOR_TEXT);
    this.drawText('HIGH SCORE', 72, 2, CONFIG.COLOR_HUD_RED);
    var highStr = String(highScore).padStart(6, ' ');
    this.drawText(highStr, 84, 10, CONFIG.COLOR_TEXT);
    for (var i = 0; i < lives - 1; i++) {
      this.drawSprite(SPRITES.PLAYER, 2 + i * 18, 244, {
        1: CONFIG.COLOR_PLAYER,
        2: CONFIG.COLOR_PLAYER_BLUE,
        3: CONFIG.COLOR_PLAYER_RED
      });
    }
    for (var _i = 0; _i < wave; _i++) {
      this.drawSprite(SPRITES.FLAG_ICON, CONFIG.LOGICAL_WIDTH - 12 - _i * 10, 246, {
        1: CONFIG.COLOR_HUD_YELLOW
      });
    }
  },
  drawAttractAlienRow: function drawAttractAlienRow(sprite, colorMap, label, formationScore, divingScore, y) {
    this.drawSprite(sprite, 60, y, colorMap);
    this.drawText(label, 80, y + 2, CONFIG.COLOR_TEXT);
    this.drawText(String(formationScore), 140, y + 2, CONFIG.COLOR_TEXT);
    this.drawText(String(divingScore), 170, y + 2, CONFIG.COLOR_TEXT);
  },
  drawAttractScreen: function drawAttractScreen(state) {
    this.drawStarfield(state.stars);
    var t = state.attractTimer;
    var title = 'GALAXIAN';
    var titleWidth = title.length * 10;
    var titleStartX = Math.floor((CONFIG.LOGICAL_WIDTH - titleWidth) / 2);
    for (var i = 0; i < title.length; i++) {
      var ch = title[i];
      var glyph = SPRITES.FONT[ch];
      if (glyph) {
        var color = GALAXIAN_TITLE_COLORS[i % GALAXIAN_TITLE_COLORS.length];
        var ctx = this.ctx;
        var s = CONFIG.SCALE;
        var bx = titleStartX + i * 10;
        var by = 40;
        for (var row = 0; row < glyph.length; row++) {
          for (var col = 0; col < glyph[row].length; col++) {
            if (glyph[row][col] === 0) continue;
            ctx.fillStyle = color;
            ctx.fillRect((bx + col * 2) * s, (by + row * 2) * s, s * 2, s * 2);
          }
        }
      }
    }
    this.drawCenteredText('- SCORE ADVANCE TABLE -', 75, CONFIG.COLOR_HUD_YELLOW);
    this.drawText('CONVOY', 108, 87, CONFIG.COLOR_TEXT);
    this.drawText('CHARGER', 152, 87, CONFIG.COLOR_TEXT);
    var flagSprite = SPRITES.FLAGSHIP_0;
    if (flagSprite) {
      this.drawSprite(flagSprite, 34, 97, ALIEN_COLOR_MAPS[CONFIG.TYPE_FLAGSHIP]);
    }
    this.drawText('FLAGSHIP', 54, 99, CONFIG.COLOR_TEXT);
    this.drawText('60', 116, 99, CONFIG.COLOR_TEXT);
    this.drawText('300', 160, 99, CONFIG.COLOR_TEXT);
    this.drawText('W/1 ESCORT', 54, 111, CONFIG.COLOR_HUD_YELLOW);
    this.drawText('200', 160, 111, CONFIG.COLOR_HUD_YELLOW);
    this.drawText('W/2 ESCORTS', 54, 121, CONFIG.COLOR_HUD_YELLOW);
    this.drawText('800', 160, 121, CONFIG.COLOR_HUD_YELLOW);
    var redSprite = SPRITES.RED_0;
    if (redSprite) {
      this.drawSprite(redSprite, 34, 133, ALIEN_COLOR_MAPS[CONFIG.TYPE_RED]);
    }
    this.drawText('RED', 54, 135, CONFIG.COLOR_TEXT);
    this.drawText('50', 116, 135, CONFIG.COLOR_TEXT);
    this.drawText('100', 160, 135, CONFIG.COLOR_TEXT);
    var purpSprite = SPRITES.PURPLE_0;
    if (purpSprite) {
      this.drawSprite(purpSprite, 34, 147, ALIEN_COLOR_MAPS[CONFIG.TYPE_PURPLE]);
    }
    this.drawText('PURPLE', 54, 149, CONFIG.COLOR_TEXT);
    this.drawText('40', 116, 149, CONFIG.COLOR_TEXT);
    this.drawText('80', 160, 149, CONFIG.COLOR_TEXT);
    var blueSprite = SPRITES.BLUE_0;
    if (blueSprite) {
      this.drawSprite(blueSprite, 34, 161, ALIEN_COLOR_MAPS[CONFIG.TYPE_BLUE]);
    }
    this.drawText('BLUE', 54, 163, CONFIG.COLOR_TEXT);
    this.drawText('30', 116, 163, CONFIG.COLOR_TEXT);
    this.drawText('60', 160, 163, CONFIG.COLOR_TEXT);
    this.drawCenteredText('WE ARE THE GALAXIANS', 185, CONFIG.COLOR_BLUE_ALIEN);
    this.drawCenteredText('MISSION: DESTROY ALIENS', 197, CONFIG.COLOR_RED_ALIEN);
    this.drawCenteredText('ARROWS/WASD MOVE  SPACE FIRE', 215, CONFIG.COLOR_TEXT);
    this.drawText('HIGH SCORE', 72, 2, CONFIG.COLOR_HUD_RED);
    var highStr = String(state.highScore).padStart(6, ' ');
    this.drawText(highStr, 84, 10, CONFIG.COLOR_TEXT);
    var blinkOn = Math.floor(t / 500) % 2 === 0;
    if (blinkOn) {
      this.drawCenteredText('PRESS ENTER TO START', 230, CONFIG.COLOR_HUD_YELLOW);
    }
  },
  drawGameOver: function drawGameOver() {
    this.drawCenteredText('GAME OVER', 128, CONFIG.COLOR_HUD_RED);
  }
};
var Game = function () {
  function Game() {
    _classCallCheck(this, Game);
    this.state = 'attract';
    this.player = new Player(CONFIG.LOGICAL_WIDTH / 2 - 8, CONFIG.PLAYER_Y);
    this.aliens = [];
    this.bullet = null;
    this.alienBullets = [];
    this.explosions = [];
    this.stars = [];
    this.score = 0;
    this.highScore = 0;
    this.lives = CONFIG.STARTING_LIVES;
    this.wave = 1;
    this.formationOffsetX = 0;
    this.formationSwayDir = 1;
    this.diveTimer = 0;
    this.convoyTimer = 0;
    this.attractTimer = 0;
    this.gameOverTimer = 0;
    this.respawnTimer = 0;
    this.waveStartTimer = 0;
    this.extraLifeAwarded = false;
    this.sound = new SoundEngine();
    this.input = new InputHandler();
    for (var i = 0; i < CONFIG.STAR_COUNT; i++) {
      this.stars.push(new Star());
    }
  }
  return _createClass(Game, [{
    key: "initWave",
    value: function initWave() {
      this.aliens = [];
      this.formationOffsetX = 0;
      this.formationSwayDir = 1;
      for (var col = 4; col <= 5; col++) {
        this.aliens.push(new Alien(CONFIG.TYPE_FLAGSHIP, 0, col));
      }
      for (var _col = 2; _col <= 7; _col++) {
        this.aliens.push(new Alien(CONFIG.TYPE_RED, 1, _col));
      }
      for (var _col2 = 1; _col2 <= 8; _col2++) {
        this.aliens.push(new Alien(CONFIG.TYPE_PURPLE, 2, _col2));
      }
      for (var row = 3; row <= 5; row++) {
        for (var _col3 = 0; _col3 <= 9; _col3++) {
          this.aliens.push(new Alien(CONFIG.TYPE_BLUE, row, _col3));
        }
      }
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.state = 'playing';
      this.score = 0;
      this.lives = CONFIG.STARTING_LIVES;
      this.wave = 1;
      this.extraLifeAwarded = false;
      this.bullet = null;
      this.alienBullets = [];
      this.explosions = [];
      this.player.reset();
      this.player.lives = CONFIG.STARTING_LIVES;
      this.initWave();
      this.diveTimer = CONFIG.DIVE_INTERVAL_BASE;
      this.convoyTimer = CONFIG.CONVOY_INTERVAL;
      this.sound.init();
      this.sound.startDrone();
      this.sound.setDroneSpeed(0);
    }
  }, {
    key: "updateFormation",
    value: function updateFormation(dt) {
      this.formationOffsetX += CONFIG.FORMATION_SWAY_SPEED * this.formationSwayDir;
      if (this.formationOffsetX > CONFIG.FORMATION_SWAY_RANGE) {
        this.formationOffsetX = CONFIG.FORMATION_SWAY_RANGE;
        this.formationSwayDir = -1;
      } else if (this.formationOffsetX < -CONFIG.FORMATION_SWAY_RANGE) {
        this.formationOffsetX = -CONFIG.FORMATION_SWAY_RANGE;
        this.formationSwayDir = 1;
      }
    }
  }, {
    key: "updateDiveAI",
    value: function updateDiveAI(dt) {
      var diverCount = this.aliens.filter(function (a) {
        return a.alive && a.state === 'diving';
      }).length;
      if (diverCount >= CONFIG.MAX_DIVERS) return;
      this.diveTimer -= dt;
      if (this.diveTimer <= 0) {
        var interval = Math.max(CONFIG.DIVE_INTERVAL_MIN, CONFIG.DIVE_INTERVAL_BASE - (this.wave - 1) * 150);
        this.diveTimer = interval;
        var candidates = this.aliens.filter(function (a) {
          return a.alive && a.state === 'formation' && a.type !== CONFIG.TYPE_FLAGSHIP;
        });
        if (candidates.length > 0) {
          var alien = candidates[MathUtils.randomInt(0, candidates.length - 1)];
          this.launchDive(alien);
        }
      }
      this.convoyTimer -= dt;
      if (this.convoyTimer <= 0) {
        this.convoyTimer = CONFIG.CONVOY_INTERVAL;
        this.launchConvoy();
      }
      var aliveCount = this.aliens.filter(function (a) {
        return a.alive;
      }).length;
      if (aliveCount > 0 && aliveCount <= CONFIG.SWARM_THRESHOLD) {
        var inFormation = this.aliens.filter(function (a) {
          return a.alive && a.state === 'formation';
        });
        var _iterator8 = _createForOfIteratorHelper(inFormation),
          _step8;
        try {
          for (_iterator8.s(); !(_step8 = _iterator8.n()).done;) {
            var _alien = _step8.value;
            this.launchDive(_alien);
          }
        } catch (err) {
          _iterator8.e(err);
        } finally {
          _iterator8.f();
        }
      }
    }
  }, {
    key: "launchDive",
    value: function launchDive(alien) {
      var startX = alien.x;
      var startY = alien.y;
      var targetX = MathUtils.clamp(this.player.x + MathUtils.randomInt(-40, 40), 10, CONFIG.LOGICAL_WIDTH - 10);
      var exitY = CONFIG.LOGICAL_HEIGHT + 20;
      var cx1 = MathUtils.clamp(startX + MathUtils.randomInt(-60, 60), 0, CONFIG.LOGICAL_WIDTH);
      var cy1 = startY + 60;
      var cx2 = MathUtils.clamp(targetX + MathUtils.randomInt(-30, 30), 0, CONFIG.LOGICAL_WIDTH);
      var cy2 = CONFIG.LOGICAL_HEIGHT * 0.7;
      alien.startDive({
        x0: startX,
        y0: startY,
        cx1: cx1,
        cy1: cy1,
        cx2: cx2,
        cy2: cy2,
        x3: targetX,
        y3: exitY
      });
    }
  }, {
    key: "launchConvoy",
    value: function launchConvoy() {
      var flagships = this.aliens.filter(function (a) {
        return a.alive && a.state === 'formation' && a.type === CONFIG.TYPE_FLAGSHIP;
      });
      if (flagships.length === 0) return;
      var flagship = flagships[MathUtils.randomInt(0, flagships.length - 1)];
      var reds = this.aliens.filter(function (a) {
        return a.alive && a.state === 'formation' && a.type === CONFIG.TYPE_RED;
      });
      var escorts = reds.slice(0, Math.min(2, reds.length));
      flagship.escorts = escorts;
      var _iterator9 = _createForOfIteratorHelper(escorts),
        _step9;
      try {
        for (_iterator9.s(); !(_step9 = _iterator9.n()).done;) {
          var escort = _step9.value;
          escort.escorting = flagship;
        }
      } catch (err) {
        _iterator9.e(err);
      } finally {
        _iterator9.f();
      }
      this.launchDive(flagship);
      for (var i = 0; i < escorts.length; i++) {
        var offset = i === 0 ? -20 : 20;
        var path = {
          x0: escorts[i].x,
          y0: escorts[i].y,
          cx1: flagship.divePath.cx1 + offset,
          cy1: flagship.divePath.cy1,
          cx2: flagship.divePath.cx2 + offset,
          cy2: flagship.divePath.cy2,
          x3: MathUtils.clamp(flagship.divePath.x3 + offset, 0, CONFIG.LOGICAL_WIDTH),
          y3: flagship.divePath.y3
        };
        escorts[i].startDive(path);
      }
    }
  }, {
    key: "updateAlienBullets",
    value: function updateAlienBullets(dt) {
      this.alienBullets = this.alienBullets.filter(function (b) {
        return b.active;
      });
      if (this.alienBullets.length >= CONFIG.MAX_ALIEN_BULLETS) return;
      var divers = this.aliens.filter(function (a) {
        return a.alive && a.state === 'diving';
      });
      var _iterator0 = _createForOfIteratorHelper(divers),
        _step0;
      try {
        for (_iterator0.s(); !(_step0 = _iterator0.n()).done;) {
          var alien = _step0.value;
          if (this.alienBullets.length >= CONFIG.MAX_ALIEN_BULLETS) break;
          if (alien.y + 16 > this.player.y - 40) continue;
          if (Math.random() < 0.01) {
            var angle = MathUtils.angleTo(alien.x + 8, alien.y + 16, this.player.x + 8, this.player.y);
            var MIN_ANGLE = Math.PI * 0.33;
            var MAX_ANGLE = Math.PI * 0.67;
            angle = MathUtils.clamp(angle, MIN_ANGLE, MAX_ANGLE);
            var dx = Math.cos(angle) * CONFIG.ALIEN_BULLET_SPEED;
            var dy = Math.sin(angle) * CONFIG.ALIEN_BULLET_SPEED;
            this.alienBullets.push(new AlienBullet(alien.x + 7, alien.y + 14, dx, dy));
          }
        }
      } catch (err) {
        _iterator0.e(err);
      } finally {
        _iterator0.f();
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying(dt) {
      var _iterator1 = _createForOfIteratorHelper(this.stars),
        _step1;
      try {
        for (_iterator1.s(); !(_step1 = _iterator1.n()).done;) {
          var star = _step1.value;
          star.update();
        }
      } catch (err) {
        _iterator1.e(err);
      } finally {
        _iterator1.f();
      }
      this.player.update(this.input, dt);
      if (this.input.isFire() && (!this.bullet || !this.bullet.active)) {
        var b = this.player.fire();
        if (b) {
          this.bullet = b;
          this.sound.shoot();
        }
      }
      if (this.bullet) this.bullet.update();
      this.updateFormation(dt);
      var _iterator10 = _createForOfIteratorHelper(this.aliens),
        _step10;
      try {
        for (_iterator10.s(); !(_step10 = _iterator10.n()).done;) {
          var alien = _step10.value;
          alien.update(this.formationOffsetX, dt);
        }
      } catch (err) {
        _iterator10.e(err);
      } finally {
        _iterator10.f();
      }
      this.updateDiveAI(dt);
      this.updateAlienBullets(dt);
      var _iterator11 = _createForOfIteratorHelper(this.alienBullets),
        _step11;
      try {
        for (_iterator11.s(); !(_step11 = _iterator11.n()).done;) {
          var _b = _step11.value;
          _b.update();
        }
      } catch (err) {
        _iterator11.e(err);
      } finally {
        _iterator11.f();
      }
      var _iterator12 = _createForOfIteratorHelper(this.explosions),
        _step12;
      try {
        for (_iterator12.s(); !(_step12 = _iterator12.n()).done;) {
          var exp = _step12.value;
          exp.update(dt);
        }
      } catch (err) {
        _iterator12.e(err);
      } finally {
        _iterator12.f();
      }
      this.explosions = this.explosions.filter(function (e) {
        return !e.isDone();
      });
      this.checkCollisions();
      var aliveCount = this.aliens.filter(function (a) {
        return a.alive;
      }).length;
      if (aliveCount === 0) {
        this.state = 'waveComplete';
        this.waveStartTimer = CONFIG.WAVE_START_DELAY;
        this.sound.stopDrone();
      }
    }
  }, {
    key: "checkCollisions",
    value: function checkCollisions() {
      if (this.bullet && this.bullet.active) {
        var result = CollisionSystem.checkPlayerBulletAliens(this.bullet, this.aliens);
        if (result.hit) {
          this.bullet.active = false;
          result.alien.alive = false;
          var score = result.score;
          if (result.alien.type === CONFIG.TYPE_FLAGSHIP && result.alien.escorts) {
            var deadEscorts = result.alien.escorts.filter(function (e) {
              return !e.alive;
            }).length;
            if (deadEscorts >= 2) {
              score = CONFIG.SCORE_FLAGSHIP_2ESCORT;
            } else if (deadEscorts >= 1) {
              score = CONFIG.SCORE_FLAGSHIP_1ESCORT;
            }
            var _iterator13 = _createForOfIteratorHelper(result.alien.escorts),
              _step13;
            try {
              for (_iterator13.s(); !(_step13 = _iterator13.n()).done;) {
                var escort = _step13.value;
                if (escort.alive) {
                  escort.escorting = null;
                  escort.startReturn();
                }
              }
            } catch (err) {
              _iterator13.e(err);
            } finally {
              _iterator13.f();
            }
          }
          if (result.alien.escorting) {
            var fs = result.alien.escorting;
            fs.escorts = fs.escorts.filter(function (e) {
              return e !== result.alien;
            });
          }
          this.score += score;
          this.explosions.push(new Explosion(result.alien.x, result.alien.y));
          if (result.alien.type === CONFIG.TYPE_FLAGSHIP) {
            this.sound.flagshipHit();
          } else {
            this.sound.enemyHit();
          }
          if (!this.extraLifeAwarded && this.score >= CONFIG.EXTRA_LIFE_SCORE) {
            this.extraLifeAwarded = true;
            this.lives++;
            this.player.lives++;
            this.sound.extraLife();
          }
          if (this.score > this.highScore) {
            this.highScore = this.score;
          }
        }
      }
      var bulletHit = CollisionSystem.checkAlienBulletsPlayer(this.alienBullets, this.player);
      if (bulletHit.hit) {
        bulletHit.bullet.active = false;
        this.handlePlayerDeath();
      }
      var diveHit = CollisionSystem.checkAlienPlayerCollision(this.aliens, this.player);
      if (diveHit.hit) {
        diveHit.alien.alive = false;
        this.explosions.push(new Explosion(diveHit.alien.x, diveHit.alien.y));
        this.handlePlayerDeath();
      }
    }
  }, {
    key: "handlePlayerDeath",
    value: function handlePlayerDeath() {
      this.player.die();
      this.sound.playerDeath();
      this.sound.stopDrone();
      this.state = 'playerDeath';
      this.respawnTimer = CONFIG.RESPAWN_DELAY;
      this.lives--;
      this.player.lives = this.lives;
    }
  }, {
    key: "updatePlayerDeath",
    value: function updatePlayerDeath(dt) {
      var _iterator14 = _createForOfIteratorHelper(this.stars),
        _step14;
      try {
        for (_iterator14.s(); !(_step14 = _iterator14.n()).done;) {
          var star = _step14.value;
          star.update();
        }
      } catch (err) {
        _iterator14.e(err);
      } finally {
        _iterator14.f();
      }
      if (this.player.exploding) {
        this.player.explodeTimer += dt;
        if (this.player.explodeTimer > 200) {
          this.player.explodeFrame = 1;
        }
        if (this.player.explodeTimer > 400) {
          this.player.exploding = false;
        }
      }
      var _iterator15 = _createForOfIteratorHelper(this.explosions),
        _step15;
      try {
        for (_iterator15.s(); !(_step15 = _iterator15.n()).done;) {
          var exp = _step15.value;
          exp.update(dt);
        }
      } catch (err) {
        _iterator15.e(err);
      } finally {
        _iterator15.f();
      }
      this.explosions = this.explosions.filter(function (e) {
        return !e.isDone();
      });
      this.respawnTimer -= dt;
      if (this.respawnTimer <= 0) {
        if (this.lives <= 0) {
          this.state = 'gameOver';
          this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
        } else {
          this.player.reset();
          this.state = 'playing';
          this.sound.startDrone();
          var _iterator16 = _createForOfIteratorHelper(this.aliens),
            _step16;
          try {
            for (_iterator16.s(); !(_step16 = _iterator16.n()).done;) {
              var alien = _step16.value;
              if (alien.alive && alien.state !== 'formation') {
                alien.state = 'formation';
              }
            }
          } catch (err) {
            _iterator16.e(err);
          } finally {
            _iterator16.f();
          }
          this.alienBullets = [];
        }
      }
    }
  }, {
    key: "updateWaveComplete",
    value: function updateWaveComplete(dt) {
      var _iterator17 = _createForOfIteratorHelper(this.stars),
        _step17;
      try {
        for (_iterator17.s(); !(_step17 = _iterator17.n()).done;) {
          var star = _step17.value;
          star.update();
        }
      } catch (err) {
        _iterator17.e(err);
      } finally {
        _iterator17.f();
      }
      this.waveStartTimer -= dt;
      if (this.waveStartTimer <= 0) {
        this.wave++;
        this.initWave();
        this.bullet = null;
        this.alienBullets = [];
        this.state = 'playing';
        this.sound.startDrone();
        this.sound.setDroneSpeed(Math.min(15, this.wave));
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver(dt) {
      var _iterator18 = _createForOfIteratorHelper(this.stars),
        _step18;
      try {
        for (_iterator18.s(); !(_step18 = _iterator18.n()).done;) {
          var star = _step18.value;
          star.update();
        }
      } catch (err) {
        _iterator18.e(err);
      } finally {
        _iterator18.f();
      }
      this.gameOverTimer -= dt;
      if (this.gameOverTimer <= 0) {
        this.state = 'attract';
      }
    }
  }, {
    key: "updateAttract",
    value: function updateAttract(dt) {
      var _iterator19 = _createForOfIteratorHelper(this.stars),
        _step19;
      try {
        for (_iterator19.s(); !(_step19 = _iterator19.n()).done;) {
          var star = _step19.value;
          star.update();
        }
      } catch (err) {
        _iterator19.e(err);
      } finally {
        _iterator19.f();
      }
      this.attractTimer += dt;
      if (this.input.isStart()) {
        this.startGame();
      }
    }
  }, {
    key: "update",
    value: function update(dt) {
      switch (this.state) {
        case 'attract':
          this.updateAttract(dt);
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
    key: "render",
    value: function render() {
      Renderer.clear();
      switch (this.state) {
        case 'attract':
          Renderer.drawAttractScreen(this.getState());
          break;
        case 'playing':
        case 'playerDeath':
        case 'waveComplete':
          Renderer.drawStarfield(this.stars);
          Renderer.drawAliens(this.aliens);
          Renderer.drawPlayer(this.player);
          Renderer.drawBullet(this.bullet);
          Renderer.drawAlienBullets(this.alienBullets);
          Renderer.drawExplosions(this.explosions);
          Renderer.drawHUD(this.score, this.highScore, this.lives, this.wave);
          break;
        case 'gameOver':
          Renderer.drawStarfield(this.stars);
          Renderer.drawAliens(this.aliens);
          Renderer.drawHUD(this.score, this.highScore, this.lives, this.wave);
          Renderer.drawGameOver();
          break;
      }
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        player: this.player,
        aliens: this.aliens,
        bullet: this.bullet,
        alienBullets: this.alienBullets,
        explosions: this.explosions,
        stars: this.stars,
        score: this.score,
        highScore: this.highScore,
        lives: this.lives,
        wave: this.wave,
        formationOffsetX: this.formationOffsetX,
        attractTimer: this.attractTimer,
        gameOverTimer: this.gameOverTimer
      };
    }
  }]);
}();
var canvas = document.getElementById('gameCanvas');
Renderer.init(canvas);
var game = new Game();
var lastTime = 0;
var accumulator = 0;
function gameLoop(timestamp) {
  if (!lastTime) lastTime = timestamp;
  var delta = timestamp - lastTime;
  lastTime = timestamp;
  if (delta > CONFIG.MAX_DELTA) delta = CONFIG.MAX_DELTA;
  accumulator += delta;
  while (accumulator >= CONFIG.FRAME_TIME) {
    game.update(CONFIG.FRAME_TIME);
    accumulator -= CONFIG.FRAME_TIME;
  }
  game.render();
  requestAnimationFrame(gameLoop);
}
requestAnimationFrame(gameLoop);
