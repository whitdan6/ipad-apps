'use strict';
function _createForOfIteratorHelper(e, t) { var _n = "undefined" != typeof Symbol && e[Symbol.iterator] || e["@@iterator"]; if (!_n) { if (Array.isArray(e) || (_n = _unsupportedIterableToArray(e)) || t && e && "number" == typeof e.length) { _n && (e = _n); var o = 0, F = function F() {}; return { s: F, n: function n() { return o >= e.length ? { done: !0 } : { done: !1, value: e[o++] }; }, e: function e(r) { throw r; }, f: F }; } throw new TypeError("Invalid attempt to iterate non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); } var a, i, u = !0; return { s: function s() { _n = _n.call(e); }, n: function n() { u = !0; var r = _n.next(); return r.done ? { done: !0 } : { value: r.value, done: u = !1 }; }, e: function e(r) { a = !0, i = r; }, f: function f() { try { if (!u) { var r = _n["return"]; if (null != r && (r = r.call(_n), Object(r) !== r)) throw TypeError("iterator result is not an object"); } } finally { if (a) throw i; } } }; }
function _unsupportedIterableToArray(t, e) { if (t) { if ("string" == typeof t) return _arrayLikeToArray(t, e); var o = {}.toString.call(t).slice(8, -1); return "Object" === o && t.constructor && (o = t.constructor.name), "Map" === o || "Set" === o ? Array.from(t) : "Arguments" === o || /^(?:Ui|I)nt(?:8|16|32)(?:Clamped)?Array$/.test(o) ? _arrayLikeToArray(t, e) : void 0; } }
function _arrayLikeToArray(r, a) { (null == a || a > r.length) && (a = r.length); for (var e = 0, n = Array(a); e < a; e++) n[e] = r[e]; return n; }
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
  LOGICAL_WIDTH: 240,
  LOGICAL_HEIGHT: 256,
  SCALE: 3,
  WIDTH: 720,
  HEIGHT: 768,
  GRID_COLS: 30,
  GRID_ROWS: 32,
  TILE_SIZE: 8,
  PLAYER_SPEED: 2,
  PLAYER_AREA_TOP: 208,
  PLAYER_WIDTH: 8,
  PLAYER_HEIGHT: 8,
  BULLET_SPEED: 6,
  BULLET_WIDTH: 1,
  BULLET_HEIGHT: 4,
  CENTIPEDE_SPEED: 1,
  CENTIPEDE_FAST_SPEED: 2,
  CENTIPEDE_FAST_SCORE: 40000,
  CENTIPEDE_SEGMENTS: 12,
  SPIDER_SPEED: 1,
  SPIDER_FAST_SPEED: 2,
  SPIDER_FAST_SCORE: 5000,
  SPIDER_SCORE_CLOSE: 900,
  SPIDER_SCORE_MED: 600,
  SPIDER_SCORE_FAR: 300,
  SPIDER_CLOSE_DIST: 16,
  SPIDER_MED_DIST: 32,
  SPIDER_SPAWN_DELAY: 96,
  SPIDER_RESPAWN_DELAY: 128,
  SPIDER_UPPER_ROW: 96,
  FLEA_SPEED: 2,
  FLEA_FAST_SPEED: 3,
  FLEA_MUSHROOM_CHANCE: 0.25,
  FLEA_MIN_MUSHROOMS: 5,
  FLEA_HITS: 2,
  SCORPION_SPEED: 1,
  SCORPION_SCORE: 1000,
  MUSHROOM_HITS: 4,
  MUSHROOM_SCORE: 1,
  MUSHROOM_RESTORE_SCORE: 5,
  HEAD_SCORE: 100,
  BODY_SCORE: 10,
  FLEA_SCORE: 200,
  STARTING_LIVES: 3,
  MAX_LIVES: 6,
  EXTRA_LIFE_SCORE: 12000,
  INITIAL_MUSHROOM_COUNT: 46,
  FPS: 60,
  FRAME_TIME: 1000 / 60,
  MAX_DELTA: 200,
  PLAYER_DEATH_DURATION: 1500,
  WAVE_START_DELAY: 1000,
  GAME_OVER_DURATION: 3000,
  COLOR_BG: '#000000',
  COLOR_PLAYER: '#00ff00',
  COLOR_CENTIPEDE_HEAD: '#ff4444',
  COLOR_CENTIPEDE_BODY: '#00cc44',
  COLOR_MUSHROOM: '#ff8844',
  COLOR_MUSHROOM_POISON: '#cc44ff',
  COLOR_SPIDER: '#ffcc00',
  COLOR_FLEA: '#ff44ff',
  COLOR_SCORPION: '#4488ff',
  COLOR_BULLET: '#ffffff',
  COLOR_TEXT: '#ffffff',
  COLOR_SCORE: '#ff4444'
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
  },
  gridToPixel: function gridToPixel(col, row) {
    return {
      x: col * CONFIG.TILE_SIZE,
      y: row * CONFIG.TILE_SIZE
    };
  },
  pixelToGrid: function pixelToGrid(x, y) {
    return {
      col: Math.floor(x / CONFIG.TILE_SIZE),
      row: Math.floor(y / CONFIG.TILE_SIZE)
    };
  },
  rectsOverlapObj: function rectsOverlapObj(a, b) {
    return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
  }
};
var SPRITES = {};
SPRITES.PLAYER = [[0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 0, 0, 0], [0, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 0, 0], [1, 1, 0, 1, 0, 1, 1, 0], [1, 0, 0, 1, 0, 0, 1, 0], [1, 0, 0, 0, 0, 0, 1, 0]];
SPRITES.PLAYER_EXPLODE_1 = [[0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0], [1, 0, 0, 1, 1, 0, 0, 1], [0, 0, 1, 0, 0, 1, 0, 0], [0, 0, 1, 0, 0, 1, 0, 0], [1, 0, 0, 1, 1, 0, 0, 1], [0, 1, 0, 0, 0, 0, 1, 0], [0, 0, 1, 0, 0, 1, 0, 0]];
SPRITES.PLAYER_EXPLODE_2 = [[1, 0, 0, 0, 0, 0, 0, 1], [0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0], [0, 0, 1, 0, 0, 1, 0, 0], [1, 0, 0, 0, 0, 0, 0, 1]];
SPRITES.CENTIPEDE_HEAD = [[0, 1, 0, 0, 0, 0, 1, 0], [0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 0, 1, 1, 1, 1, 1], [1, 1, 0, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.CENTIPEDE_HEAD_ALT = [[1, 0, 0, 0, 0, 0, 0, 1], [0, 1, 0, 0, 0, 0, 1, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 0, 1, 1, 1], [1, 1, 1, 1, 0, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.CENTIPEDE_BODY = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0], [1, 0, 0, 0, 0, 0, 0, 1]];
SPRITES.CENTIPEDE_BODY_ALT = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 0, 0], [1, 0, 0, 0, 0, 0, 0, 1], [0, 1, 0, 0, 0, 0, 1, 0]];
SPRITES.SPIDER = [[0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0], [1, 0, 1, 1, 1, 1, 0, 1], [1, 1, 0, 1, 1, 0, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 0, 1, 1, 0, 1, 1], [1, 0, 0, 0, 0, 0, 0, 1], [0, 0, 0, 0, 0, 0, 0, 0]];
SPRITES.SPIDER_ALT = [[0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 0, 0, 1, 1, 0, 0, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 0, 1, 1, 0, 1, 0], [0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0]];
SPRITES.FLEA = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [0, 1, 0, 1, 1, 0, 1, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0], [1, 0, 0, 0, 0, 0, 0, 1]];
SPRITES.FLEA_ALT = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [0, 1, 0, 1, 1, 0, 1, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0], [0, 0, 1, 0, 0, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.SCORPION = [[1, 0, 0, 0, 0, 0, 0, 0], [0, 1, 0, 0, 0, 1, 1, 0], [0, 0, 1, 0, 1, 1, 1, 1], [0, 0, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 0, 1], [1, 0, 1, 1, 1, 1, 1, 0], [0, 1, 0, 1, 0, 1, 0, 0], [1, 0, 0, 0, 1, 0, 0, 0]];
SPRITES.SCORPION_ALT = [[1, 0, 0, 0, 0, 0, 0, 0], [0, 1, 0, 0, 0, 1, 1, 0], [0, 0, 1, 0, 1, 1, 1, 1], [0, 0, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 0, 1], [1, 0, 1, 1, 1, 1, 1, 0], [1, 0, 0, 1, 0, 1, 0, 0], [0, 1, 0, 0, 0, 0, 1, 0]];
SPRITES.MUSHROOM_0 = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.MUSHROOM_1 = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 0, 0, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.MUSHROOM_2 = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 0, 0, 0, 0], [1, 1, 1, 1, 0, 0, 0, 0], [1, 1, 1, 1, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.MUSHROOM_3 = [[0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 1, 1, 0, 0, 0, 0], [0, 0, 1, 1, 0, 0, 0, 0], [0, 0, 1, 1, 0, 0, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.MUSHROOM_POISON_0 = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 0, 1, 0, 1, 1, 0], [1, 0, 1, 0, 1, 0, 1, 1], [1, 1, 0, 1, 0, 1, 0, 1], [1, 0, 1, 0, 1, 0, 1, 1], [0, 1, 0, 1, 0, 1, 1, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.MUSHROOM_POISON_1 = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 0, 1, 0, 1, 1, 0], [1, 0, 1, 0, 1, 0, 1, 1], [1, 1, 0, 1, 0, 1, 0, 1], [1, 0, 1, 0, 0, 0, 1, 1], [0, 1, 0, 1, 0, 1, 1, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.MUSHROOM_POISON_2 = [[0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 0, 1, 0, 1, 1, 0], [1, 0, 1, 0, 0, 0, 0, 0], [1, 1, 0, 1, 0, 0, 0, 0], [1, 0, 1, 0, 0, 0, 0, 0], [0, 1, 0, 1, 0, 1, 1, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.MUSHROOM_POISON_3 = [[0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 1, 0, 0, 0, 0, 0], [0, 0, 1, 0, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]];
SPRITES.BULLET = [[0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0]];
var FONT = {};
FONT['A'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]];
FONT['B'] = [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]];
FONT['C'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['D'] = [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]];
FONT['E'] = [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]];
FONT['F'] = [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]];
FONT['G'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['H'] = [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]];
FONT['I'] = [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [1, 1, 1, 1, 1]];
FONT['J'] = [[0, 0, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['K'] = [[1, 0, 0, 0, 1], [1, 0, 0, 1, 0], [1, 0, 1, 0, 0], [1, 1, 0, 0, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]];
FONT['L'] = [[1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]];
FONT['M'] = [[1, 0, 0, 0, 1], [1, 1, 0, 1, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]];
FONT['N'] = [[1, 0, 0, 0, 1], [1, 1, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 1], [1, 0, 0, 0, 1]];
FONT['O'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['P'] = [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]];
FONT['Q'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 0], [0, 1, 1, 0, 1]];
FONT['R'] = [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]];
FONT['S'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [0, 1, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['T'] = [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]];
FONT['U'] = [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['V'] = [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0]];
FONT['W'] = [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 1, 0, 1, 1], [1, 0, 0, 0, 1]];
FONT['X'] = [[1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 0, 1, 0], [1, 0, 0, 0, 1]];
FONT['Y'] = [[1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]];
FONT['Z'] = [[1, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]];
FONT['0'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 1, 1], [1, 0, 1, 0, 1], [1, 1, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['1'] = [[0, 0, 1, 0, 0], [0, 1, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 1, 1, 0]];
FONT['2'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 1, 1, 1, 1]];
FONT['3'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['4'] = [[0, 0, 0, 1, 0], [0, 0, 1, 1, 0], [0, 1, 0, 1, 0], [1, 0, 0, 1, 0], [1, 1, 1, 1, 1], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0]];
FONT['5'] = [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['6'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['7'] = [[1, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]];
FONT['8'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['9'] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT[' '] = [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]];
FONT['.'] = [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0]];
FONT['-'] = [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]];
FONT['>'] = [[1, 0, 0, 0, 0], [0, 1, 0, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0]];
FONT['<'] = [[0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 1, 0], [0, 0, 0, 0, 1]];
FONT['!'] = [[0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0]];
FONT['*'] = [[0, 0, 0, 0, 0], [0, 0, 1, 0, 0], [1, 0, 1, 0, 1], [0, 1, 1, 1, 0], [1, 0, 1, 0, 1], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0]];
FONT["\xA9"] = [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 0], [1, 0, 1, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]];
FONT['='] = [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]];
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this.keys = {};
    this.justPressedKeys = {};
    this._keyDownBuffer = {};
    window.addEventListener('keydown', function (e) {
      if (!e.repeat) {
        _this._keyDownBuffer[e.key] = true;
      }
      _this.keys[e.key] = true;
      e.preventDefault();
    });
    window.addEventListener('keyup', function (e) {
      _this.keys[e.key] = false;
      e.preventDefault();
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
      return this.isDown('ArrowLeft') || this.isDown('a');
    }
  }, {
    key: "isRight",
    value: function isRight() {
      return this.isDown('ArrowRight') || this.isDown('d');
    }
  }, {
    key: "isUp",
    value: function isUp() {
      return this.isDown('ArrowUp') || this.isDown('w');
    }
  }, {
    key: "isDownDir",
    value: function isDownDir() {
      return this.isDown('ArrowDown') || this.isDown('s');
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
      return Object.values(this.keys).some(function (v) {
        return v;
      });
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
  }
  return _createClass(SoundEngine, [{
    key: "init",
    value: function init() {
      if (this.initialized) return;
      this.ctx = new (window.AudioContext || window.webkitAudioContext)();
      this.initialized = true;
    }
  }, {
    key: "_createEnvelope",
    value: function _createEnvelope(duration) {
      var attack = arguments.length > 1 && arguments[1] !== undefined ? arguments[1] : 0.01;
      var release = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : 0.05;
      var gain = this.ctx.createGain();
      var now = this.ctx.currentTime;
      gain.gain.setValueAtTime(0, now);
      gain.gain.linearRampToValueAtTime(1, now + attack);
      gain.gain.setValueAtTime(1, now + attack);
      gain.gain.linearRampToValueAtTime(0, now + duration - release);
      return {
        gain: gain,
        now: now
      };
    }
  }, {
    key: "_createNoiseBuffer",
    value: function _createNoiseBuffer(duration) {
      var sampleRate = this.ctx.sampleRate;
      var length = sampleRate * duration;
      var buffer = this.ctx.createBuffer(1, length, sampleRate);
      var data = buffer.getChannelData(0);
      for (var i = 0; i < length; i++) {
        data[i] = Math.random() * 2 - 1;
      }
      return buffer;
    }
  }, {
    key: "playerFire",
    value: function playerFire() {
      if (!this.initialized) return;
      var _this$_createEnvelope = this._createEnvelope(0.04, 0.002, 0.01),
        gain = _this$_createEnvelope.gain,
        now = _this$_createEnvelope.now;
      gain.gain.setValueAtTime(0.3, now);
      var osc = this.ctx.createOscillator();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(2000, now);
      osc.frequency.linearRampToValueAtTime(500, now + 0.04);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + 0.04);
    }
  }, {
    key: "segmentHit",
    value: function segmentHit() {
      if (!this.initialized) return;
      var duration = 0.08;
      var _this$_createEnvelope2 = this._createEnvelope(duration, 0.005, 0.03),
        gain = _this$_createEnvelope2.gain,
        now = _this$_createEnvelope2.now;
      gain.gain.setValueAtTime(0.4, now);
      var noiseSource = this.ctx.createBufferSource();
      noiseSource.buffer = this._createNoiseBuffer(duration);
      var bandpass = this.ctx.createBiquadFilter();
      bandpass.type = 'bandpass';
      bandpass.frequency.value = 600;
      bandpass.Q.value = 2;
      noiseSource.connect(bandpass);
      bandpass.connect(gain);
      gain.connect(this.ctx.destination);
      noiseSource.start(now);
      noiseSource.stop(now + duration);
    }
  }, {
    key: "mushroomHit",
    value: function mushroomHit() {
      if (!this.initialized) return;
      var duration = 0.015;
      var _this$_createEnvelope3 = this._createEnvelope(duration, 0.001, 0.005),
        gain = _this$_createEnvelope3.gain,
        now = _this$_createEnvelope3.now;
      gain.gain.setValueAtTime(0.2, now);
      var osc = this.ctx.createOscillator();
      osc.type = 'square';
      osc.frequency.setValueAtTime(800, now);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + duration);
    }
  }, {
    key: "spiderSound",
    value: function spiderSound() {
      if (!this.initialized) return;
      var duration = 0.15;
      var _this$_createEnvelope4 = this._createEnvelope(duration, 0.01, 0.03),
        gain = _this$_createEnvelope4.gain,
        now = _this$_createEnvelope4.now;
      gain.gain.setValueAtTime(0.25, now);
      var osc1 = this.ctx.createOscillator();
      osc1.type = 'sine';
      osc1.frequency.setValueAtTime(400, now);
      var osc2 = this.ctx.createOscillator();
      osc2.type = 'triangle';
      osc2.frequency.setValueAtTime(350, now);
      var lfo = this.ctx.createOscillator();
      lfo.type = 'sine';
      lfo.frequency.setValueAtTime(8, now);
      var lfoGain = this.ctx.createGain();
      lfoGain.gain.setValueAtTime(100, now);
      lfo.connect(lfoGain);
      lfoGain.connect(osc1.frequency);
      lfoGain.connect(osc2.frequency);
      var mixer = this.ctx.createGain();
      mixer.gain.setValueAtTime(0.5, now);
      osc1.connect(mixer);
      osc2.connect(mixer);
      mixer.connect(gain);
      gain.connect(this.ctx.destination);
      lfo.start(now);
      osc1.start(now);
      osc2.start(now);
      lfo.stop(now + duration);
      osc1.stop(now + duration);
      osc2.stop(now + duration);
    }
  }, {
    key: "fleaDrop",
    value: function fleaDrop() {
      if (!this.initialized) return;
      var duration = 0.2;
      var _this$_createEnvelope5 = this._createEnvelope(duration, 0.01, 0.05),
        gain = _this$_createEnvelope5.gain,
        now = _this$_createEnvelope5.now;
      gain.gain.setValueAtTime(0.3, now);
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(1200, now);
      osc.frequency.linearRampToValueAtTime(200, now + duration);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + duration);
    }
  }, {
    key: "scorpionSound",
    value: function scorpionSound() {
      if (!this.initialized) return;
      var duration = 0.3;
      var _this$_createEnvelope6 = this._createEnvelope(duration, 0.01, 0.05),
        gain = _this$_createEnvelope6.gain,
        now = _this$_createEnvelope6.now;
      gain.gain.setValueAtTime(0.2, now);
      var osc = this.ctx.createOscillator();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(150, now);
      var pulseGain = this.ctx.createGain();
      var pulseLfo = this.ctx.createOscillator();
      pulseLfo.type = 'square';
      pulseLfo.frequency.setValueAtTime(12, now);
      pulseLfo.connect(pulseGain.gain);
      pulseGain.gain.setValueAtTime(0.5, now);
      osc.connect(pulseGain);
      pulseGain.connect(gain);
      gain.connect(this.ctx.destination);
      pulseLfo.start(now);
      osc.start(now);
      pulseLfo.stop(now + duration);
      osc.stop(now + duration);
    }
  }, {
    key: "playerDeath",
    value: function playerDeath() {
      if (!this.initialized) return;
      var duration = 0.5;
      var _this$_createEnvelope7 = this._createEnvelope(duration, 0.01, 0.1),
        gain = _this$_createEnvelope7.gain,
        now = _this$_createEnvelope7.now;
      gain.gain.setValueAtTime(0.4, now);
      var noiseSource = this.ctx.createBufferSource();
      noiseSource.buffer = this._createNoiseBuffer(duration);
      var noiseGain = this.ctx.createGain();
      noiseGain.gain.setValueAtTime(0.3, now);
      noiseGain.gain.linearRampToValueAtTime(0, now + duration);
      noiseSource.connect(noiseGain);
      noiseGain.connect(gain);
      var osc = this.ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(400, now);
      osc.frequency.linearRampToValueAtTime(50, now + duration);
      var oscGain = this.ctx.createGain();
      oscGain.gain.setValueAtTime(0.5, now);
      osc.connect(oscGain);
      oscGain.connect(gain);
      gain.connect(this.ctx.destination);
      noiseSource.start(now);
      osc.start(now);
      noiseSource.stop(now + duration);
      osc.stop(now + duration);
    }
  }, {
    key: "extraLife",
    value: function extraLife() {
      var _this2 = this;
      if (!this.initialized) return;
      var notes = [523, 659, 784, 1047];
      var noteLen = 0.08;
      var gap = 0.02;
      notes.forEach(function (freq, i) {
        var startTime = _this2.ctx.currentTime + i * (noteLen + gap);
        var osc = _this2.ctx.createOscillator();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(freq, startTime);
        var g = _this2.ctx.createGain();
        g.gain.setValueAtTime(0, startTime);
        g.gain.linearRampToValueAtTime(0.3, startTime + 0.01);
        g.gain.setValueAtTime(0.3, startTime + noteLen - 0.02);
        g.gain.linearRampToValueAtTime(0, startTime + noteLen);
        osc.connect(g);
        g.connect(_this2.ctx.destination);
        osc.start(startTime);
        osc.stop(startTime + noteLen);
      });
    }
  }, {
    key: "waveComplete",
    value: function waveComplete() {
      if (!this.initialized) return;
      var steps = 6;
      var stepLen = 0.06;
      for (var i = 0; i < steps; i++) {
        var startTime = this.ctx.currentTime + i * stepLen;
        var freq = 400 + 400 * i / (steps - 1);
        var osc = this.ctx.createOscillator();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(freq, startTime);
        var g = this.ctx.createGain();
        g.gain.setValueAtTime(0, startTime);
        g.gain.linearRampToValueAtTime(0.25, startTime + 0.01);
        g.gain.setValueAtTime(0.25, startTime + stepLen - 0.015);
        g.gain.linearRampToValueAtTime(0, startTime + stepLen);
        osc.connect(g);
        g.connect(this.ctx.destination);
        osc.start(startTime);
        osc.stop(startTime + stepLen);
      }
    }
  }, {
    key: "centipedeMove",
    value: function centipedeMove() {
      if (!this.initialized) return;
      var duration = 0.06;
      var now = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      osc.type = 'square';
      osc.frequency.setValueAtTime(80, now);
      var g = this.ctx.createGain();
      g.gain.setValueAtTime(0, now);
      g.gain.linearRampToValueAtTime(0.15, now + 0.005);
      g.gain.setValueAtTime(0.15, now + duration - 0.02);
      g.gain.linearRampToValueAtTime(0, now + duration);
      osc.connect(g);
      g.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + duration);
    }
  }]);
}();
var CentipedeSegment = function () {
  function CentipedeSegment(col, row, isHead, direction) {
    _classCallCheck(this, CentipedeSegment);
    this.col = col;
    this.row = row;
    this.x = col * CONFIG.TILE_SIZE;
    this.y = row * CONFIG.TILE_SIZE;
    this.isHead = isHead;
    this.alive = true;
    this.dir = direction;
    this.frame = 0;
    this.frameTimer = 0;
    this.speed = CONFIG.CENTIPEDE_SPEED;
    this.poisonDive = false;
    this.moveTimer = 0;
    this.dropping = false;
    this.targetRow = row;
  }
  return _createClass(CentipedeSegment, [{
    key: "update",
    value: function update(mushrooms, score) {
      if (!this.alive) return;
      this.speed = score >= CONFIG.CENTIPEDE_FAST_SCORE ? CONFIG.CENTIPEDE_FAST_SPEED : CONFIG.CENTIPEDE_SPEED;
      this.frameTimer++;
      if (this.frameTimer >= 8) {
        this.frame = (this.frame + 1) % 2;
        this.frameTimer = 0;
      }
      if (this.poisonDive) {
        this.y += this.speed;
        this.row = Math.floor(this.y / CONFIG.TILE_SIZE);
        if (this.y >= CONFIG.LOGICAL_HEIGHT) {
          this.y = 0;
          this.row = 0;
          this.col = Math.floor(this.x / CONFIG.TILE_SIZE);
          this.poisonDive = false;
          this.dropping = false;
        }
        return;
      }
      if (this.dropping) {
        this.y += this.speed;
        if (this.y >= this.targetRow * CONFIG.TILE_SIZE) {
          this.y = this.targetRow * CONFIG.TILE_SIZE;
          this.row = this.targetRow;
          this.dropping = false;
        }
        return;
      }
      this.x += this.dir * this.speed;
      if (this.x % CONFIG.TILE_SIZE === 0) {
        this.col = Math.floor(this.x / CONFIG.TILE_SIZE);
        var nextCol = this.col + this.dir;
        var blocked = false;
        if (nextCol < 0 || nextCol >= Math.floor(CONFIG.LOGICAL_WIDTH / CONFIG.TILE_SIZE)) {
          blocked = true;
        }
        if (!blocked && mushrooms[nextCol] && mushrooms[nextCol][this.row]) {
          var mush = mushrooms[nextCol][this.row];
          if (mush.alive) {
            if (mush.poisoned) {
              this.startPoisonDive();
              return;
            }
            blocked = true;
          }
        }
        if (blocked) {
          this.reverseAndDrop();
        }
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.TILE_SIZE,
        h: CONFIG.TILE_SIZE
      };
    }
  }, {
    key: "reverseAndDrop",
    value: function reverseAndDrop() {
      this.dir *= -1;
      this.targetRow = this.row + 1;
      this.dropping = true;
    }
  }, {
    key: "startPoisonDive",
    value: function startPoisonDive() {
      this.poisonDive = true;
    }
  }]);
}();
var Spider = function () {
  function Spider(side) {
    _classCallCheck(this, Spider);
    this.x = side === 'left' ? 0 : CONFIG.LOGICAL_WIDTH - CONFIG.TILE_SIZE;
    this.y = CONFIG.PLAYER_AREA_TOP;
    this.alive = true;
    this.dx = side === 'left' ? 1 : -1;
    this.dy = 1;
    this.frame = 0;
    this.frameTimer = 0;
    this.speed = CONFIG.SPIDER_SPEED;
    this.dirChangeTimer = 0;
    this.dirChangeInterval = MathUtils.randomInt(16, 32);
  }
  return _createClass(Spider, [{
    key: "update",
    value: function update(score) {
      if (!this.alive) return;
      this.speed = score >= CONFIG.SPIDER_FAST_SCORE ? CONFIG.SPIDER_FAST_SPEED : CONFIG.SPIDER_SPEED;
      var upperRow = CONFIG.SPIDER_UPPER_ROW;
      if (score >= 60000) {
        var progress = Math.min((score - 60000) / 120000, 1);
        var rowShift = Math.floor(progress * 6);
        upperRow = CONFIG.SPIDER_UPPER_ROW + rowShift;
      }
      var upperY = upperRow * CONFIG.TILE_SIZE;
      var lowerY = CONFIG.LOGICAL_HEIGHT - CONFIG.TILE_SIZE;
      this.x += this.dx * this.speed;
      this.y += this.dy * this.speed;
      this.dirChangeTimer++;
      if (this.dirChangeTimer >= this.dirChangeInterval) {
        this.dy *= -1;
        this.dirChangeTimer = 0;
        this.dirChangeInterval = MathUtils.randomInt(16, 32);
      }
      if (this.y < upperY) {
        this.y = upperY;
        this.dy = 1;
      }
      if (this.y > lowerY) {
        this.y = lowerY;
        this.dy = -1;
      }
      if (this.x < -CONFIG.TILE_SIZE || this.x > CONFIG.LOGICAL_WIDTH) {
        this.alive = false;
      }
      this.frameTimer++;
      if (this.frameTimer >= 6) {
        this.frame = (this.frame + 1) % 2;
        this.frameTimer = 0;
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.TILE_SIZE,
        h: CONFIG.TILE_SIZE
      };
    }
  }]);
}();
var Flea = function () {
  function Flea(col) {
    _classCallCheck(this, Flea);
    this.x = col * CONFIG.TILE_SIZE;
    this.y = 0;
    this.alive = true;
    this.hits = 0;
    this.speed = CONFIG.FLEA_SPEED;
    this.frame = 0;
    this.frameTimer = 0;
    this.dropTimer = 0;
  }
  return _createClass(Flea, [{
    key: "update",
    value: function update(mushrooms) {
      if (!this.alive) return;
      this.y += this.speed;
      this.dropTimer++;
      if (this.dropTimer >= 4) {
        this.dropTimer = 0;
        if (Math.random() < CONFIG.FLEA_MUSHROOM_CHANCE) {
          var col = Math.floor(this.x / CONFIG.TILE_SIZE);
          var row = Math.floor(this.y / CONFIG.TILE_SIZE);
          if (col >= 0 && row >= 0 && col < Math.floor(CONFIG.LOGICAL_WIDTH / CONFIG.TILE_SIZE) && row < Math.floor(CONFIG.LOGICAL_HEIGHT / CONFIG.TILE_SIZE)) {
            if (!mushrooms[col]) mushrooms[col] = {};
            if (!mushrooms[col][row] || !mushrooms[col][row].alive) {
              mushrooms[col][row] = {
                hits: 0,
                poisoned: false,
                alive: true
              };
            }
          }
        }
      }
      if (this.y > CONFIG.LOGICAL_HEIGHT) {
        this.alive = false;
      }
      this.frameTimer++;
      if (this.frameTimer >= 6) {
        this.frame = (this.frame + 1) % 2;
        this.frameTimer = 0;
      }
    }
  }, {
    key: "hit",
    value: function hit() {
      this.hits++;
      if (this.hits >= CONFIG.FLEA_HITS) {
        this.alive = false;
      } else {
        this.speed = CONFIG.FLEA_FAST_SPEED;
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.TILE_SIZE,
        h: CONFIG.TILE_SIZE
      };
    }
  }]);
}();
var Scorpion = function () {
  function Scorpion(side, row) {
    _classCallCheck(this, Scorpion);
    this.x = side === 'left' ? -CONFIG.TILE_SIZE : CONFIG.LOGICAL_WIDTH;
    this.dir = side === 'left' ? 1 : -1;
    this.y = row * CONFIG.TILE_SIZE;
    this.row = row;
    this.alive = true;
    this.frame = 0;
    this.frameTimer = 0;
  }
  return _createClass(Scorpion, [{
    key: "update",
    value: function update(mushrooms) {
      if (!this.alive) return;
      this.x += this.dir * CONFIG.SCORPION_SPEED;
      var col = Math.floor(this.x / CONFIG.TILE_SIZE);
      if (col >= 0 && col < Math.floor(CONFIG.LOGICAL_WIDTH / CONFIG.TILE_SIZE)) {
        if (mushrooms[col] && mushrooms[col][this.row] && mushrooms[col][this.row].alive) {
          mushrooms[col][this.row].poisoned = true;
        }
      }
      if (this.dir === 1 && this.x > CONFIG.LOGICAL_WIDTH) {
        this.alive = false;
      } else if (this.dir === -1 && this.x < -CONFIG.TILE_SIZE) {
        this.alive = false;
      }
      this.frameTimer++;
      if (this.frameTimer >= 8) {
        this.frame = (this.frame + 1) % 2;
        this.frameTimer = 0;
      }
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.TILE_SIZE,
        h: CONFIG.TILE_SIZE
      };
    }
  }]);
}();
var Player = function () {
  function Player() {
    _classCallCheck(this, Player);
    this.x = CONFIG.LOGICAL_WIDTH / 2 - CONFIG.PLAYER_WIDTH / 2;
    this.y = CONFIG.LOGICAL_HEIGHT - CONFIG.PLAYER_HEIGHT * 2;
    this.alive = true;
    this.exploding = false;
    this.explodeFrame = 0;
    this.explodeTimer = 0;
  }
  return _createClass(Player, [{
    key: "update",
    value: function update(input, mushrooms) {
      if (!this.alive || this.exploding) return;
      var speed = CONFIG.PLAYER_SPEED;
      var nextX = this.x;
      var nextY = this.y;
      if (input.isLeft()) nextX -= speed;
      if (input.isRight()) nextX += speed;
      if (input.isUp()) nextY -= speed;
      if (input.isDownDir()) nextY += speed;
      nextX = MathUtils.clamp(nextX, 0, CONFIG.LOGICAL_WIDTH - CONFIG.PLAYER_WIDTH);
      nextY = MathUtils.clamp(nextY, CONFIG.PLAYER_AREA_TOP, CONFIG.LOGICAL_HEIGHT - CONFIG.PLAYER_HEIGHT);
      var playerCol = Math.floor(nextX / CONFIG.TILE_SIZE);
      var playerRow = Math.floor(nextY / CONFIG.TILE_SIZE);
      var playerColEnd = Math.floor((nextX + CONFIG.PLAYER_WIDTH - 1) / CONFIG.TILE_SIZE);
      var playerRowEnd = Math.floor((nextY + CONFIG.PLAYER_HEIGHT - 1) / CONFIG.TILE_SIZE);
      var blocked = false;
      for (var c = playerCol; c <= playerColEnd; c++) {
        for (var r = playerRow; r <= playerRowEnd; r++) {
          if (mushrooms[c] && mushrooms[c][r] && mushrooms[c][r].alive) {
            blocked = true;
            break;
          }
        }
        if (blocked) break;
      }
      if (!blocked) {
        this.x = nextX;
        this.y = nextY;
      } else {
        var hx = nextX;
        var hy = this.y;
        var hBlocked = false;
        var hcStart = Math.floor(hx / CONFIG.TILE_SIZE);
        var hcEnd = Math.floor((hx + CONFIG.PLAYER_WIDTH - 1) / CONFIG.TILE_SIZE);
        var hrStart = Math.floor(hy / CONFIG.TILE_SIZE);
        var hrEnd = Math.floor((hy + CONFIG.PLAYER_HEIGHT - 1) / CONFIG.TILE_SIZE);
        for (var c = hcStart; c <= hcEnd; c++) {
          for (var r = hrStart; r <= hrEnd; r++) {
            if (mushrooms[c] && mushrooms[c][r] && mushrooms[c][r].alive) {
              hBlocked = true;
              break;
            }
          }
          if (hBlocked) break;
        }
        if (!hBlocked) this.x = hx;
        var vx = this.x;
        var vy = nextY;
        var vBlocked = false;
        var vcStart = Math.floor(vx / CONFIG.TILE_SIZE);
        var vcEnd = Math.floor((vx + CONFIG.PLAYER_WIDTH - 1) / CONFIG.TILE_SIZE);
        var vrStart = Math.floor(vy / CONFIG.TILE_SIZE);
        var vrEnd = Math.floor((vy + CONFIG.PLAYER_HEIGHT - 1) / CONFIG.TILE_SIZE);
        for (var c = vcStart; c <= vcEnd; c++) {
          for (var r = vrStart; r <= vrEnd; r++) {
            if (mushrooms[c] && mushrooms[c][r] && mushrooms[c][r].alive) {
              vBlocked = true;
              break;
            }
          }
          if (vBlocked) break;
        }
        if (!vBlocked) this.y = vy;
      }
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
  }, {
    key: "die",
    value: function die() {
      this.alive = false;
      this.exploding = true;
      this.explodeFrame = 0;
      this.explodeTimer = 0;
    }
  }, {
    key: "updateDeath",
    value: function updateDeath(dt) {
      if (!this.exploding) return;
      this.explodeTimer += dt;
      this.explodeFrame = this.explodeTimer > CONFIG.PLAYER_DEATH_DURATION / 2 ? 1 : 0;
      if (this.explodeTimer >= CONFIG.PLAYER_DEATH_DURATION) {
        this.exploding = false;
      }
    }
  }]);
}();
var Bullet = function () {
  function Bullet(x, y) {
    _classCallCheck(this, Bullet);
    this.x = x;
    this.y = y;
    this.alive = true;
  }
  return _createClass(Bullet, [{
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
        w: CONFIG.BULLET_WIDTH,
        h: CONFIG.BULLET_HEIGHT
      };
    }
  }]);
}();
var CollisionSystem = {
  checkBulletVsCentipede: function checkBulletVsCentipede(bullet, segments, mushrooms) {
    var bulletRect = bullet.getRect();
    for (var i = 0; i < segments.length; i++) {
      var seg = segments[i];
      if (!seg.alive) continue;
      if (MathUtils.rectsOverlapObj(bulletRect, seg.getRect())) {
        seg.alive = false;
        bullet.alive = false;
        var segGrid = MathUtils.pixelToGrid(seg.x, seg.y);
        var gridCol = segGrid.col;
        var gridRow = segGrid.row;
        if (gridCol >= 0 && gridCol < CONFIG.GRID_COLS && gridRow >= 0 && gridRow < CONFIG.GRID_ROWS) {
          if (!mushrooms[gridCol][gridRow]) {
            mushrooms[gridCol][gridRow] = {
              hits: 0,
              poisoned: false,
              alive: true
            };
          }
        }
        var isHead = seg.isHead;
        var score = isHead ? CONFIG.HEAD_SCORE : CONFIG.BODY_SCORE;
        if (!isHead) {
          var foundNext = false;
          for (var j = i + 1; j < segments.length; j++) {
            if (segments[j].alive && !foundNext) {
              segments[j].isHead = true;
              segments[j].reverseAndDrop();
              foundNext = true;
              break;
            }
          }
        }
        return {
          hit: true,
          isHead: isHead,
          segment: seg,
          score: score
        };
      }
    }
    return {
      hit: false,
      isHead: false,
      segment: null,
      score: 0
    };
  },
  checkBulletVsSpider: function checkBulletVsSpider(bullet, spider) {
    if (!spider || !spider.alive) return {
      hit: false,
      score: 0
    };
    if (MathUtils.rectsOverlapObj(bullet.getRect(), spider.getRect())) {
      spider.alive = false;
      bullet.alive = false;
      var playerY = CONFIG.LOGICAL_HEIGHT - CONFIG.PLAYER_HEIGHT * 2;
      var distance = Math.abs(spider.y - playerY);
      var score;
      if (distance <= CONFIG.SPIDER_CLOSE_DIST) {
        score = CONFIG.SPIDER_SCORE_CLOSE;
      } else if (distance <= CONFIG.SPIDER_MED_DIST) {
        score = CONFIG.SPIDER_SCORE_MED;
      } else {
        score = CONFIG.SPIDER_SCORE_FAR;
      }
      return {
        hit: true,
        score: score
      };
    }
    return {
      hit: false,
      score: 0
    };
  },
  checkBulletVsFlea: function checkBulletVsFlea(bullet, flea) {
    if (!flea || !flea.alive) return {
      hit: false,
      killed: false,
      score: 0
    };
    if (MathUtils.rectsOverlapObj(bullet.getRect(), flea.getRect())) {
      bullet.alive = false;
      flea.hit();
      var killed = !flea.alive;
      return {
        hit: true,
        killed: killed,
        score: killed ? CONFIG.FLEA_SCORE : 0
      };
    }
    return {
      hit: false,
      killed: false,
      score: 0
    };
  },
  checkBulletVsScorpion: function checkBulletVsScorpion(bullet, scorpion) {
    if (!scorpion || !scorpion.alive) return {
      hit: false,
      score: 0
    };
    if (MathUtils.rectsOverlapObj(bullet.getRect(), scorpion.getRect())) {
      scorpion.alive = false;
      bullet.alive = false;
      return {
        hit: true,
        score: CONFIG.SCORPION_SCORE
      };
    }
    return {
      hit: false,
      score: 0
    };
  },
  checkBulletVsMushroom: function checkBulletVsMushroom(bullet, mushrooms) {
    var bGrid = MathUtils.pixelToGrid(bullet.x, bullet.y);
    var gridCol = bGrid.col;
    var gridRow = bGrid.row;
    if (gridCol >= 0 && gridCol < CONFIG.GRID_COLS && gridRow >= 0 && gridRow < CONFIG.GRID_ROWS) {
      var m = mushrooms[gridCol][gridRow];
      if (m && m.alive) {
        m.hits++;
        if (m.hits >= CONFIG.MUSHROOM_HITS) {
          m.alive = false;
        }
        bullet.alive = false;
        return {
          hit: true,
          destroyed: !m.alive,
          score: CONFIG.MUSHROOM_SCORE
        };
      }
    }
    return {
      hit: false,
      destroyed: false,
      score: 0
    };
  },
  checkSpiderVsPlayer: function checkSpiderVsPlayer(spider, player) {
    if (!spider || !spider.alive || !player || !player.alive) return false;
    return MathUtils.rectsOverlapObj(spider.getRect(), player.getRect());
  },
  checkCentipedeVsPlayer: function checkCentipedeVsPlayer(segments, player) {
    if (!player || !player.alive) return false;
    var playerRect = player.getRect();
    var _iterator = _createForOfIteratorHelper(segments),
      _step;
    try {
      for (_iterator.s(); !(_step = _iterator.n()).done;) {
        var seg = _step.value;
        if (seg.alive && MathUtils.rectsOverlapObj(seg.getRect(), playerRect)) {
          return true;
        }
      }
    } catch (err) {
      _iterator.e(err);
    } finally {
      _iterator.f();
    }
    return false;
  },
  checkFleaVsPlayer: function checkFleaVsPlayer(flea, player) {
    if (!flea || !flea.alive || !player || !player.alive) return false;
    return MathUtils.rectsOverlapObj(flea.getRect(), player.getRect());
  },
  checkSpiderVsMushrooms: function checkSpiderVsMushrooms(spider, mushrooms) {
    if (!spider || !spider.alive) return;
    var centerX = spider.x + 4;
    var centerY = spider.y + 4;
    var sGrid = MathUtils.pixelToGrid(centerX, centerY);
    var gridCol = sGrid.col;
    var gridRow = sGrid.row;
    if (gridCol >= 0 && gridCol < CONFIG.GRID_COLS && gridRow >= 0 && gridRow < CONFIG.GRID_ROWS) {
      var m = mushrooms[gridCol][gridRow];
      if (m && m.alive) {
        m.alive = false;
      }
    }
  }
};
var Renderer = function () {
  function Renderer(canvas) {
    _classCallCheck(this, Renderer);
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    canvas.width = CONFIG.WIDTH;
    canvas.height = CONFIG.HEIGHT;
    this.ctx.imageSmoothingEnabled = false;
  }
  return _createClass(Renderer, [{
    key: "clear",
    value: function clear() {
      this.ctx.fillStyle = CONFIG.COLOR_BG;
      this.ctx.fillRect(0, 0, CONFIG.WIDTH, CONFIG.HEIGHT);
    }
  }, {
    key: "drawSprite",
    value: function drawSprite(sprite, x, y, color) {
      this.ctx.fillStyle = color;
      for (var row = 0; row < sprite.length; row++) {
        for (var col = 0; col < sprite[row].length; col++) {
          if (sprite[row][col]) {
            this.ctx.fillRect((x + col) * CONFIG.SCALE, (y + row) * CONFIG.SCALE, CONFIG.SCALE, CONFIG.SCALE);
          }
        }
      }
    }
  }, {
    key: "drawText",
    value: function drawText(text, x, y, color) {
      var charWidth = 6;
      for (var i = 0; i < text.length; i++) {
        var ch = text[i].toUpperCase();
        var glyph = FONT[ch];
        if (glyph) {
          this.drawSprite(glyph, x + i * charWidth, y, color);
        }
      }
    }
  }, {
    key: "measureText",
    value: function measureText(text) {
      return text.length * 6;
    }
  }, {
    key: "drawCenteredText",
    value: function drawCenteredText(text, y, color) {
      var width = this.measureText(text);
      var x = Math.floor((CONFIG.LOGICAL_WIDTH - width) / 2);
      this.drawText(text, x, y, color);
    }
  }, {
    key: "drawMushrooms",
    value: function drawMushrooms(mushrooms) {
      for (var col = 0; col < CONFIG.GRID_COLS; col++) {
        for (var row = 0; row < CONFIG.GRID_ROWS; row++) {
          var m = mushrooms[col][row];
          if (m && m.alive) {
            var spriteKey = m.poisoned ? 'MUSHROOM_POISON_' + m.hits : 'MUSHROOM_' + m.hits;
            var color = m.poisoned ? CONFIG.COLOR_MUSHROOM_POISON : CONFIG.COLOR_MUSHROOM;
            this.drawSprite(SPRITES[spriteKey], col * CONFIG.TILE_SIZE, row * CONFIG.TILE_SIZE, color);
          }
        }
      }
    }
  }, {
    key: "drawCentipede",
    value: function drawCentipede(segments) {
      var _iterator2 = _createForOfIteratorHelper(segments),
        _step2;
      try {
        for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
          var seg = _step2.value;
          if (!seg.alive) continue;
          var sprite = seg.isHead ? seg.frame ? SPRITES.CENTIPEDE_HEAD_ALT : SPRITES.CENTIPEDE_HEAD : seg.frame ? SPRITES.CENTIPEDE_BODY_ALT : SPRITES.CENTIPEDE_BODY;
          var color = seg.isHead ? CONFIG.COLOR_CENTIPEDE_HEAD : CONFIG.COLOR_CENTIPEDE_BODY;
          this.drawSprite(sprite, seg.x, seg.y, color);
        }
      } catch (err) {
        _iterator2.e(err);
      } finally {
        _iterator2.f();
      }
    }
  }, {
    key: "drawSpider",
    value: function drawSpider(spider) {
      if (!spider || !spider.alive) return;
      var sprite = spider.frame ? SPRITES.SPIDER_ALT : SPRITES.SPIDER;
      this.drawSprite(sprite, spider.x, spider.y, CONFIG.COLOR_SPIDER);
    }
  }, {
    key: "drawFlea",
    value: function drawFlea(flea) {
      if (!flea || !flea.alive) return;
      var sprite = flea.frame ? SPRITES.FLEA_ALT : SPRITES.FLEA;
      this.drawSprite(sprite, flea.x, flea.y, CONFIG.COLOR_FLEA);
    }
  }, {
    key: "drawScorpion",
    value: function drawScorpion(scorpion) {
      if (!scorpion || !scorpion.alive) return;
      var sprite = scorpion.frame ? SPRITES.SCORPION_ALT : SPRITES.SCORPION;
      this.drawSprite(sprite, scorpion.x, scorpion.y, CONFIG.COLOR_SCORPION);
    }
  }, {
    key: "drawPlayer",
    value: function drawPlayer(player) {
      if (!player) return;
      if (player.exploding) {
        var sprite = player.explodeFrame % 2 === 0 ? SPRITES.PLAYER_EXPLODE_1 : SPRITES.PLAYER_EXPLODE_2;
        this.drawSprite(sprite, player.x, player.y, CONFIG.COLOR_PLAYER);
      } else if (player.alive) {
        this.drawSprite(SPRITES.PLAYER, player.x, player.y, CONFIG.COLOR_PLAYER);
      }
    }
  }, {
    key: "drawBullet",
    value: function drawBullet(bullet) {
      if (!bullet || !bullet.alive) return;
      this.drawSprite(SPRITES.BULLET, bullet.x, bullet.y, CONFIG.COLOR_BULLET);
    }
  }, {
    key: "drawHUD",
    value: function drawHUD(score, highScore, lives, wave) {
      this.drawText(String(score).padStart(6, '0'), 2, 1, CONFIG.COLOR_SCORE);
      this.drawCenteredText('HIGH ' + String(highScore).padStart(6, '0'), 1, CONFIG.COLOR_TEXT);
      for (var i = 0; i < lives - 1; i++) {
        this.drawSprite(SPRITES.PLAYER, 2 + i * 10, CONFIG.LOGICAL_HEIGHT - 9, CONFIG.COLOR_PLAYER);
      }
    }
  }, {
    key: "drawScorePopups",
    value: function drawScorePopups(popups) {
      var _iterator3 = _createForOfIteratorHelper(popups),
        _step3;
      try {
        for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
          var popup = _step3.value;
          this.drawText(String(popup.score), popup.x, popup.y, CONFIG.COLOR_TEXT);
        }
      } catch (err) {
        _iterator3.e(err);
      } finally {
        _iterator3.f();
      }
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen(timer) {
      this.clear();
      this.drawCenteredText('HIGH ' + String(parseInt(localStorage.getItem('centipedeHighScore')) || 0).padStart(6, '0'), 1, CONFIG.COLOR_TEXT);
      this.drawCenteredText('CENTIPEDE', 30, CONFIG.COLOR_CENTIPEDE_HEAD);
      this.drawCenteredText('© 1980 ATARI', 45, CONFIG.COLOR_TEXT);
      var decorativeCols = [3, 7, 11, 15, 19, 23, 27];
      var decorativeRows = [9, 10, 11];
      for (var _i = 0, _decorativeCols = decorativeCols; _i < _decorativeCols.length; _i++) {
        var col = _decorativeCols[_i];
        var _iterator4 = _createForOfIteratorHelper(decorativeRows),
          _step4;
        try {
          for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
            var row = _step4.value;
            if ((col + row) % 3 === 0) {
              this.drawSprite(SPRITES.MUSHROOM_0, col * CONFIG.TILE_SIZE, row * CONFIG.TILE_SIZE, CONFIG.COLOR_MUSHROOM);
            }
          }
        } catch (err) {
          _iterator4.e(err);
        } finally {
          _iterator4.f();
        }
      }
      this.drawCenteredText('SCORE TABLE', 100, CONFIG.COLOR_TEXT);
      var tableX = 50;
      var valX = 140;
      this.drawSprite(SPRITES.CENTIPEDE_HEAD, tableX, 115, CONFIG.COLOR_CENTIPEDE_HEAD);
      this.drawText('HEAD', tableX + 12, 115, CONFIG.COLOR_CENTIPEDE_HEAD);
      this.drawText('100', valX, 115, CONFIG.COLOR_TEXT);
      this.drawSprite(SPRITES.CENTIPEDE_BODY, tableX, 127, CONFIG.COLOR_CENTIPEDE_BODY);
      this.drawText('BODY', tableX + 12, 127, CONFIG.COLOR_CENTIPEDE_BODY);
      this.drawText('10', valX, 127, CONFIG.COLOR_TEXT);
      this.drawSprite(SPRITES.SPIDER, tableX, 139, CONFIG.COLOR_SPIDER);
      this.drawText('SPIDER', tableX + 12, 139, CONFIG.COLOR_SPIDER);
      this.drawText('300-900', valX, 139, CONFIG.COLOR_TEXT);
      this.drawSprite(SPRITES.FLEA, tableX, 151, CONFIG.COLOR_FLEA);
      this.drawText('FLEA', tableX + 12, 151, CONFIG.COLOR_FLEA);
      this.drawText('200', valX, 151, CONFIG.COLOR_TEXT);
      this.drawSprite(SPRITES.SCORPION, tableX, 163, CONFIG.COLOR_SCORPION);
      this.drawText('SCORPION', tableX + 12, 163, CONFIG.COLOR_SCORPION);
      this.drawText('1000', valX, 163, CONFIG.COLOR_TEXT);
      this.drawCenteredText('ARROWS OR WASD  MOVE', 185, CONFIG.COLOR_PLAYER);
      this.drawCenteredText('SPACE  FIRE', 197, CONFIG.COLOR_PLAYER);
      if (Math.floor(timer / 500) % 2 === 0) {
        this.drawCenteredText('PRESS ENTER TO START', 215, CONFIG.COLOR_TEXT);
      }
    }
  }, {
    key: "drawGameOver",
    value: function drawGameOver(score, highScore) {
      this.drawCenteredText('GAME OVER', 110, CONFIG.COLOR_CENTIPEDE_HEAD);
      this.drawCenteredText('SCORE ' + String(score).padStart(6, '0'), 130, CONFIG.COLOR_TEXT);
    }
  }]);
}();
var Game = function () {
  function Game() {
    _classCallCheck(this, Game);
    this.state = 'attract';
    this.player = null;
    this.bullet = null;
    this.centipede = [];
    this.spider = null;
    this.flea = null;
    this.scorpion = null;
    this.mushrooms = [];
    this.score = 0;
    this.highScore = parseInt(localStorage.getItem('centipedeHighScore')) || 0;
    this.lives = CONFIG.STARTING_LIVES;
    this.wave = 1;
    this.waveInCycle = 1;
    this.scorePopups = [];
    this.deathTimer = 0;
    this.waveTimer = 0;
    this.gameOverTimer = 0;
    this.attractTimer = 0;
    this.spiderTimer = 0;
    this.spiderDelay = CONFIG.SPIDER_SPAWN_DELAY;
    this.nextLifeScore = CONFIG.EXTRA_LIFE_SCORE;
    this.fleaActive = false;
    this.scorpionActive = false;
  }
  return _createClass(Game, [{
    key: "initMushrooms",
    value: function initMushrooms() {
      this.mushrooms = [];
      for (var col = 0; col < CONFIG.GRID_COLS; col++) {
        this.mushrooms[col] = [];
        for (var row = 0; row < CONFIG.GRID_ROWS; row++) {
          this.mushrooms[col][row] = null;
        }
      }
      var placed = 0;
      while (placed < CONFIG.INITIAL_MUSHROOM_COUNT) {
        var _col = MathUtils.randomInt(0, CONFIG.GRID_COLS - 1);
        var _row = MathUtils.randomInt(1, 25);
        if (!this.mushrooms[_col][_row]) {
          this.mushrooms[_col][_row] = {
            hits: 0,
            poisoned: false,
            alive: true
          };
          placed++;
        }
      }
    }
  }, {
    key: "spawnCentipede",
    value: function spawnCentipede() {
      this.centipede = [];
      var chainLength = Math.max(0, CONFIG.CENTIPEDE_SEGMENTS - (this.waveInCycle - 1));
      var independentHeads = this.waveInCycle - 1;
      if (chainLength > 0) {
        for (var i = 0; i < chainLength; i++) {
          var isHead = i === 0;
          this.centipede.push(new CentipedeSegment(CONFIG.GRID_COLS - 1 - i, 0, isHead, -1));
        }
      }
      for (var _i2 = 0; _i2 < independentHeads; _i2++) {
        var col = MathUtils.randomInt(0, CONFIG.GRID_COLS - 1);
        var dir = Math.random() < 0.5 ? 1 : -1;
        this.centipede.push(new CentipedeSegment(col, 0, true, dir));
      }
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.state = 'playing';
      this.score = 0;
      this.lives = CONFIG.STARTING_LIVES;
      this.wave = 1;
      this.waveInCycle = 1;
      this.nextLifeScore = CONFIG.EXTRA_LIFE_SCORE;
      this.player = new Player();
      this.bullet = null;
      this.spider = null;
      this.flea = null;
      this.scorpion = null;
      this.scorePopups = [];
      this.spiderTimer = 0;
      this.spiderDelay = CONFIG.SPIDER_SPAWN_DELAY;
      this.initMushrooms();
      this.spawnCentipede();
    }
  }, {
    key: "addScore",
    value: function addScore(points, x, y) {
      this.score += points;
      if (points > 1) {
        this.scorePopups.push({
          score: points,
          x: x,
          y: y,
          timer: 0
        });
      }
      if (this.score >= this.nextLifeScore) {
        this.lives = Math.min(this.lives + 1, CONFIG.MAX_LIVES);
        this.nextLifeScore += CONFIG.EXTRA_LIFE_SCORE;
      }
      if (this.score > this.highScore) {
        this.highScore = this.score;
        localStorage.setItem('centipedeHighScore', this.highScore);
      }
    }
  }, {
    key: "restoreMushrooms",
    value: function restoreMushrooms() {
      var restoredCount = 0;
      for (var col = 0; col < CONFIG.GRID_COLS; col++) {
        for (var row = 0; row < CONFIG.GRID_ROWS; row++) {
          var m = this.mushrooms[col][row];
          if (m) {
            if (m.hits > 0 || m.poisoned || !m.alive) {
              if (!m.alive) {
                m.alive = true;
              }
              m.hits = 0;
              m.poisoned = false;
              restoredCount++;
            }
          }
        }
      }
      this.score += restoredCount * CONFIG.MUSHROOM_RESTORE_SCORE;
    }
  }, {
    key: "countBottomMushrooms",
    value: function countBottomMushrooms() {
      var count = 0;
      var topRow = Math.floor(CONFIG.PLAYER_AREA_TOP / CONFIG.TILE_SIZE);
      for (var col = 0; col < CONFIG.GRID_COLS; col++) {
        for (var row = topRow; row < CONFIG.GRID_ROWS; row++) {
          if (this.mushrooms[col][row] && this.mushrooms[col][row].alive) {
            count++;
          }
        }
      }
      return count;
    }
  }, {
    key: "update",
    value: function update(input, sound, dt) {
      switch (this.state) {
        case 'attract':
          this.attractTimer += dt;
          if (input.isStart()) {
            sound.init();
            this.startGame();
          }
          break;
        case 'playing':
          this.updatePlaying(input, sound, dt);
          break;
        case 'playerDeath':
          this.deathTimer += dt;
          this.player.updateDeath(dt);
          if (this.deathTimer >= CONFIG.PLAYER_DEATH_DURATION) {
            if (this.lives <= 0) {
              this.state = 'gameOver';
              this.gameOverTimer = 0;
            } else {
              this.player = new Player();
              this.bullet = null;
              this.spider = null;
              this.flea = null;
              this.scorpion = null;
              this.state = 'playing';
            }
          }
          break;
        case 'waveComplete':
          this.waveTimer += dt;
          if (this.waveTimer >= CONFIG.WAVE_START_DELAY) {
            this.wave++;
            this.waveInCycle = (this.wave - 1) % 12 + 1;
            this.spider = null;
            this.flea = null;
            this.scorpion = null;
            this.spiderTimer = 0;
            this.restoreMushrooms();
            this.spawnCentipede();
            this.state = 'playing';
          }
          break;
        case 'gameOver':
          this.gameOverTimer += dt;
          if (this.gameOverTimer >= CONFIG.GAME_OVER_DURATION) {
            this.state = 'attract';
            this.attractTimer = 0;
          }
          break;
      }
      var _iterator5 = _createForOfIteratorHelper(this.scorePopups),
        _step5;
      try {
        for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
          var popup = _step5.value;
          popup.timer += dt;
          popup.y -= 0.5;
        }
      } catch (err) {
        _iterator5.e(err);
      } finally {
        _iterator5.f();
      }
      this.scorePopups = this.scorePopups.filter(function (p) {
        return p.timer < 1000;
      });
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying(input, sound, dt) {
      this.player.update(input, this.mushrooms);
      if (input.isFire() && !this.bullet) {
        this.bullet = new Bullet(this.player.x + CONFIG.PLAYER_WIDTH / 2, this.player.y);
        sound.playerFire();
      }
      if (this.bullet) {
        this.bullet.update();
        if (!this.bullet.alive) this.bullet = null;
      }
      var _iterator6 = _createForOfIteratorHelper(this.centipede),
        _step6;
      try {
        for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
          var seg = _step6.value;
          if (seg.alive) seg.update(this.mushrooms, this.score);
        }
      } catch (err) {
        _iterator6.e(err);
      } finally {
        _iterator6.f();
      }
      this.spiderTimer++;
      if (!this.spider && this.spiderTimer >= this.spiderDelay) {
        var side = Math.random() < 0.5 ? 'left' : 'right';
        this.spider = new Spider(side);
        this.spiderTimer = 0;
        this.spiderDelay = CONFIG.SPIDER_RESPAWN_DELAY;
      }
      if (this.spider) {
        this.spider.update(this.score);
        if (!this.spider.alive) {
          this.spider = null;
        }
        if (this.spider) {
          CollisionSystem.checkSpiderVsMushrooms(this.spider, this.mushrooms);
        }
      }
      if (!this.flea && !this.scorpion && this.waveInCycle > 1) {
        if (this.countBottomMushrooms() < CONFIG.FLEA_MIN_MUSHROOMS) {
          var col = MathUtils.randomInt(0, CONFIG.GRID_COLS - 1);
          this.flea = new Flea(col);
          sound.fleaDrop();
        }
      }
      if (this.flea) {
        this.flea.update(this.mushrooms);
        if (!this.flea.alive) this.flea = null;
      }
      if (!this.scorpion && !this.flea && this.waveInCycle > 1 && Math.random() < 0.001) {
        var _side = Math.random() < 0.5 ? 'left' : 'right';
        var row = MathUtils.randomInt(2, 15);
        this.scorpion = new Scorpion(_side, row);
      }
      if (this.scorpion) {
        this.scorpion.update(this.mushrooms);
        if (!this.scorpion.alive) this.scorpion = null;
      }
      if (this.bullet) {
        var centResult = CollisionSystem.checkBulletVsCentipede(this.bullet, this.centipede, this.mushrooms);
        if (centResult.hit) {
          this.addScore(centResult.score, centResult.segment.x, centResult.segment.y);
          sound.segmentHit();
          this.bullet = null;
        }
        if (this.bullet && this.spider) {
          var spiderResult = CollisionSystem.checkBulletVsSpider(this.bullet, this.spider);
          if (spiderResult.hit) {
            this.addScore(spiderResult.score, this.spider.x, this.spider.y);
            this.spider = null;
            this.bullet = null;
          }
        }
        if (this.bullet && this.flea) {
          var fleaResult = CollisionSystem.checkBulletVsFlea(this.bullet, this.flea);
          if (fleaResult.hit) {
            if (fleaResult.killed) {
              this.addScore(fleaResult.score, this.flea.x, this.flea.y);
              this.flea = null;
            }
            this.bullet = null;
          }
        }
        if (this.bullet && this.scorpion) {
          var scorpResult = CollisionSystem.checkBulletVsScorpion(this.bullet, this.scorpion);
          if (scorpResult.hit) {
            this.addScore(scorpResult.score, this.scorpion.x, this.scorpion.y);
            this.scorpion = null;
            this.bullet = null;
          }
        }
        if (this.bullet) {
          var mushResult = CollisionSystem.checkBulletVsMushroom(this.bullet, this.mushrooms);
          if (mushResult.hit) {
            this.addScore(mushResult.score, this.bullet.x, this.bullet.y);
            sound.mushroomHit();
            this.bullet = null;
          }
        }
      }
      if (this.player.alive) {
        var playerKilled = false;
        if (this.spider && CollisionSystem.checkSpiderVsPlayer(this.spider, this.player)) {
          playerKilled = true;
        }
        if (!playerKilled && CollisionSystem.checkCentipedeVsPlayer(this.centipede, this.player)) {
          playerKilled = true;
        }
        if (!playerKilled && this.flea && CollisionSystem.checkFleaVsPlayer(this.flea, this.player)) {
          playerKilled = true;
        }
        if (playerKilled) {
          this.player.die();
          this.lives--;
          this.bullet = null;
          this.deathTimer = 0;
          this.state = 'playerDeath';
          sound.playerDeath();
        }
      }
      var aliveSegments = this.centipede.filter(function (s) {
        return s.alive;
      });
      if (aliveSegments.length === 0) {
        this.state = 'waveComplete';
        this.waveTimer = 0;
        sound.waveComplete();
      }
      if (this.centipede.some(function (s) {
        return s.alive;
      })) {
        sound.centipedeMove();
      }
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        player: this.player,
        bullet: this.bullet,
        centipede: this.centipede,
        spider: this.spider,
        flea: this.flea,
        scorpion: this.scorpion,
        mushrooms: this.mushrooms,
        score: this.score,
        highScore: this.highScore,
        lives: this.lives,
        wave: this.wave,
        waveInCycle: this.waveInCycle,
        scorePopups: this.scorePopups,
        deathTimer: this.deathTimer,
        waveTimer: this.waveTimer,
        gameOverTimer: this.gameOverTimer,
        attractTimer: this.attractTimer
      };
    }
  }]);
}();
(function main() {
  var canvas = document.getElementById('gameCanvas');
  var renderer = new Renderer(canvas);
  var input = new InputHandler();
  var sound = new SoundEngine();
  var game = new Game();
  var lastTime = performance.now();
  var accumulator = 0;
  function gameLoop(currentTime) {
    var dt = Math.min(currentTime - lastTime, CONFIG.MAX_DELTA);
    lastTime = currentTime;
    accumulator += dt;
    while (accumulator >= CONFIG.FRAME_TIME) {
      input.update();
      game.update(input, sound, CONFIG.FRAME_TIME);
      accumulator -= CONFIG.FRAME_TIME;
    }
    var gs = game.getState();
    renderer.clear();
    switch (gs.state) {
      case 'attract':
        renderer.drawAttractScreen(gs.attractTimer);
        break;
      case 'playing':
      case 'playerDeath':
      case 'waveComplete':
        renderer.drawMushrooms(gs.mushrooms);
        renderer.drawCentipede(gs.centipede);
        if (gs.spider) renderer.drawSpider(gs.spider);
        if (gs.flea) renderer.drawFlea(gs.flea);
        if (gs.scorpion) renderer.drawScorpion(gs.scorpion);
        if (gs.bullet) renderer.drawBullet(gs.bullet);
        renderer.drawPlayer(gs.player);
        renderer.drawHUD(gs.score, gs.highScore, gs.lives, gs.wave);
        renderer.drawScorePopups(gs.scorePopups);
        break;
      case 'gameOver':
        renderer.drawMushrooms(gs.mushrooms);
        renderer.drawHUD(gs.score, gs.highScore, gs.lives, gs.wave);
        renderer.drawGameOver(gs.score, gs.highScore);
        break;
    }
    requestAnimationFrame(gameLoop);
  }
  requestAnimationFrame(gameLoop);
})();
