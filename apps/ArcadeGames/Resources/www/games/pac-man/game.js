'use strict';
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
  LOGICAL_HEIGHT: 308,
  SCALE: 3,
  WIDTH: 672,
  HEIGHT: 924,
  HUD_HEIGHT: 20,
  TILE_SIZE: 8,
  MAZE_COLS: 28,
  MAZE_ROWS: 36,
  MAZE_OFFSET_Y: 20,
  BASE_SPEED: 1.25,
  PACMAN_START_COL: 14,
  PACMAN_START_ROW: 26,
  PACMAN_RADIUS: 6,
  PACMAN_MOUTH_ANGLE: 0.25,
  PACMAN_ANIM_INTERVAL: 8,
  PACMAN_SPEED_NORMAL: 0.80,
  PACMAN_SPEED_FRIGHT: 0.90,
  GHOST_SPEED_NORMAL: 0.75,
  GHOST_SPEED_FRIGHT: 0.50,
  GHOST_SPEED_TUNNEL: 0.40,
  ELROY1_SPEED: 0.80,
  ELROY2_SPEED: 0.85,
  GHOST_WIDTH: 16,
  GHOST_HEIGHT: 16,
  GHOST_RADIUS: 8,
  GHOST_HOUSE_COL: 13,
  GHOST_HOUSE_ROW: 18,
  GHOST_SCATTER_DURATION: 420,
  GHOST_CHASE_DURATION: 1200,
  GHOST_FRIGHTENED_DURATIONS: [360, 360, 300, 240, 180, 300, 120, 120, 60, 300, 60, 60, 0],
  GHOST_RESPAWN_DELAY: 180,
  GHOST_ANIM_INTERVAL: 10,
  DOT_EAT_PAUSE: 1,
  POWER_PELLET_EAT_PAUSE: 3,
  BLINKY_SCATTER_COL: 25,
  BLINKY_SCATTER_ROW: 1,
  PINKY_SCATTER_COL: 2,
  PINKY_SCATTER_ROW: 1,
  INKY_SCATTER_COL: 25,
  INKY_SCATTER_ROW: 29,
  CLYDE_SCATTER_COL: 2,
  CLYDE_SCATTER_ROW: 29,
  DOT_RADIUS: 1,
  POWER_PELLET_RADIUS: 3,
  TOTAL_DOTS: 244,
  SCORE_DOT: 10,
  SCORE_POWER_PELLET: 50,
  SCORE_GHOST_1: 200,
  SCORE_GHOST_2: 400,
  SCORE_GHOST_3: 800,
  SCORE_GHOST_4: 1600,
  STARTING_LIVES: 3,
  EXTRA_LIFE_SCORE: 10000,
  FRUIT_SPAWN_COL: 13,
  FRUIT_SPAWN_ROW: 17,
  FRUIT_DURATION: 600,
  FRUIT_SPAWN_DOTS_1: 174,
  FRUIT_SPAWN_DOTS_2: 74,
  FRUIT_CHERRY: 'cherry',
  FRUIT_STRAWBERRY: 'strawberry',
  FRUIT_ORANGE: 'orange',
  FRUIT_APPLE: 'apple',
  SCORE_CHERRY: 100,
  SCORE_STRAWBERRY: 300,
  SCORE_ORANGE: 500,
  SCORE_APPLE: 700,
  FPS: 60,
  FRAME_TIME: 1000 / 60,
  MAX_DELTA: 200,
  READY_DURATION: 2000,
  DEATH_DURATION: 2000,
  GHOST_EATEN_PAUSE: 500,
  GAME_OVER_DURATION: 3000,
  COLOR_MAZE: '#2121FF',
  COLOR_DOT: '#FFB897',
  COLOR_POWER_PELLET: '#FFB897',
  COLOR_PACMAN: '#FFFF00',
  COLOR_BLINKY: '#FF0000',
  COLOR_PINKY: '#FFB8FF',
  COLOR_INKY: '#00FFFF',
  COLOR_CLYDE: '#FFB852',
  COLOR_FRIGHTENED: '#2121DE',
  COLOR_FRIGHTENED_FLASH: '#FFFFFF',
  COLOR_TEXT: '#FFFFFF',
  COLOR_BG: '#000000'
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
  manhattanDistance: function manhattanDistance(col1, row1, col2, row2) {
    return Math.abs(col2 - col1) + Math.abs(row2 - row1);
  },
  wrapX: function wrapX(x) {
    if (x < 0) return CONFIG.LOGICAL_WIDTH - CONFIG.TILE_SIZE;
    if (x >= CONFIG.LOGICAL_WIDTH) return 0;
    return x;
  }
};
var SPRITES = {
  PACMAN_CLOSED: [[0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0]],
  PACMAN_OPEN: [[0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0]],
  GHOST: [[0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 1], [1, 1, 1, 2, 2, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 1], [1, 1, 1, 3, 3, 1, 1, 1, 1, 1, 3, 3, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1], [1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 1]],
  GHOST_FRIGHTENED: [[0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1], [1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 1], [1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 1, 1], [1, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 1]],
  FONT: {
    '0': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 1, 1], [1, 0, 1, 0, 1], [1, 1, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '1': [[0, 0, 1, 0, 0], [0, 1, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 1, 1, 0]],
    '2': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 1, 1, 1, 1]],
    '3': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '4': [[0, 0, 0, 1, 0], [0, 0, 1, 1, 0], [0, 1, 0, 1, 0], [1, 0, 0, 1, 0], [1, 1, 1, 1, 1], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0]],
    '5': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '6': [[0, 0, 1, 1, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '7': [[1, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [0, 1, 0, 0, 0], [0, 1, 0, 0, 0]],
    '8': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    '9': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 1, 1, 0, 0]],
    'A': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'B': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
    'C': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'D': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
    'E': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
    'F': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
    'G': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'H': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'I': [[0, 1, 1, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 1, 1, 0]],
    'K': [[1, 0, 0, 0, 1], [1, 0, 0, 1, 0], [1, 0, 1, 0, 0], [1, 1, 0, 0, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
    'L': [[1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
    'M': [[1, 0, 0, 0, 1], [1, 1, 0, 1, 1], [1, 0, 1, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'N': [[1, 0, 0, 0, 1], [1, 1, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
    'O': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'P': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
    'R': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
    'S': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [0, 1, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'T': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
    'U': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
    'V': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0]],
    'W': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 1, 0, 1, 1], [1, 0, 0, 0, 1]],
    'Y': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
    '-': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [1, 1, 1, 1, 1], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
    '!': [[0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 0, 0, 0], [0, 0, 1, 0, 0]],
    '/': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
    '©': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 1, 1, 1], [1, 0, 1, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]]
  },
  EYES_RIGHT: [[0, 1, 1, 0, 1, 1], [0, 1, 1, 0, 1, 1], [0, 0, 0, 0, 0, 0]],
  EYES_LEFT: [[1, 1, 0, 1, 1, 0], [1, 1, 0, 1, 1, 0], [0, 0, 0, 0, 0, 0]],
  EYES_UP: [[1, 1, 0, 1, 1, 0], [0, 1, 0, 0, 1, 0], [0, 0, 0, 0, 0, 0]],
  EYES_DOWN: [[0, 0, 0, 0, 0, 0], [0, 1, 0, 0, 1, 0], [1, 1, 0, 1, 1, 0]],
  CHERRY: [[0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0], [0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0], [1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1], [1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1], [1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1], [1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1], [0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]],
  STRAWBERRY: [[0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0]],
  ORANGE: [[0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0]],
  APPLE: [[0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0], [0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0]]
};
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this.keysDown = new Set();
    this.keysJustPressed = new Set();
    this._onKeyDown = function (e) {
      if (['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'Enter'].includes(e.key)) {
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
    key: "isUp",
    value: function isUp() {
      return this.isDown('ArrowUp') || this.isDown('w') || this.isDown('W');
    }
  }, {
    key: "isDownPressed",
    value: function isDownPressed() {
      return this.isDown('ArrowDown') || this.isDown('s') || this.isDown('S');
    }
  }, {
    key: "isStart",
    value: function isStart() {
      return this.justPressed('Enter');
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
    this.wakkaPlaying = false;
    this.wakkaToggle = false;
    this.wakkaIntervalId = null;
    this.sirenOscillator = null;
    this.sirenGainNode = null;
    this.sirenLFO = null;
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
    key: "startWakka",
    value: function startWakka() {
      var _this2 = this;
      if (!this.ctx || this.wakkaPlaying) return;
      this.wakkaPlaying = true;
      this.wakkaToggle = false;
      this.wakkaIntervalId = setInterval(function () {
        if (!_this2.ctx || !_this2.wakkaPlaying) return;
        _this2.playWakkaMunch();
      }, 170);
    }
  }, {
    key: "playWakkaMunch",
    value: function playWakkaMunch() {
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      this.wakkaToggle = !this.wakkaToggle;
      var real = new Float32Array(32);
      var imag = new Float32Array(32);
      for (var i = 0; i < 32; i++) {
        var t = i / 32;
        var value = t < 0.5 ? 1 : -1;
        value = Math.round(value * 7.5) / 7.5;
        real[i] = value;
        imag[i] = 0;
      }
      var wave = this.ctx.createPeriodicWave(real, imag, {
        disableNormalization: false
      });
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.setPeriodicWave(wave);
      var freq1 = this.wakkaToggle ? 500 : 400;
      var freq2 = this.wakkaToggle ? 380 : 320;
      osc.frequency.setValueAtTime(freq1, now);
      osc.frequency.linearRampToValueAtTime(freq2, now + 0.04);
      gain.gain.setValueAtTime(0.18, now);
      gain.gain.linearRampToValueAtTime(0.01, now + 0.04);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + 0.05);
    }
  }, {
    key: "stopWakka",
    value: function stopWakka() {
      if (!this.wakkaPlaying) return;
      this.wakkaPlaying = false;
      if (this.wakkaIntervalId) {
        clearInterval(this.wakkaIntervalId);
        this.wakkaIntervalId = null;
      }
    }
  }, {
    key: "playPowerPelletSiren",
    value: function playPowerPelletSiren() {
      var _this3 = this;
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var duration = 6.0;
      this.sirenOscillator = this.ctx.createOscillator();
      this.sirenGainNode = this.ctx.createGain();
      this.sirenLFO = this.ctx.createOscillator();
      var lfoGain = this.ctx.createGain();
      this.sirenOscillator.type = 'square';
      this.sirenOscillator.frequency.setValueAtTime(220, now);
      this.sirenLFO.type = 'triangle';
      this.sirenLFO.frequency.setValueAtTime(4.5, now);
      lfoGain.gain.setValueAtTime(160, now);
      this.sirenLFO.connect(lfoGain);
      lfoGain.connect(this.sirenOscillator.frequency);
      this.sirenGainNode.gain.setValueAtTime(0.15, now);
      this.sirenGainNode.gain.setValueAtTime(0.15, now + duration - 0.5);
      this.sirenGainNode.gain.linearRampToValueAtTime(0, now + duration);
      this.sirenOscillator.connect(this.sirenGainNode);
      this.sirenGainNode.connect(this.ctx.destination);
      this.sirenOscillator.start(now);
      this.sirenLFO.start(now);
      this.sirenOscillator.stop(now + duration);
      this.sirenLFO.stop(now + duration);
      setTimeout(function () {
        if (_this3.sirenOscillator) {
          _this3.sirenOscillator.disconnect();
          _this3.sirenOscillator = null;
        }
        if (_this3.sirenGainNode) {
          _this3.sirenGainNode.disconnect();
          _this3.sirenGainNode = null;
        }
        if (_this3.sirenLFO) {
          _this3.sirenLFO.disconnect();
          _this3.sirenLFO = null;
        }
      }, duration * 1000 + 100);
    }
  }, {
    key: "playGhostEaten",
    value: function playGhostEaten() {
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var duration = 0.5;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(200, now);
      osc.frequency.exponentialRampToValueAtTime(1200, now + duration);
      gain.gain.setValueAtTime(0.18, now);
      gain.gain.linearRampToValueAtTime(0, now + duration);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + duration);
    }
  }, {
    key: "playDeath",
    value: function playDeath() {
      if (!this.ctx) return;
      var now = this.ctx.currentTime;
      var duration = 1.5;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(523, now);
      osc.frequency.exponentialRampToValueAtTime(65, now + duration);
      gain.gain.setValueAtTime(0.12, now);
      gain.gain.setValueAtTime(0.12, now + duration - 0.1);
      gain.gain.linearRampToValueAtTime(0, now + duration);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(now);
      osc.stop(now + duration);
    }
  }]);
}();
var PacMan = function () {
  function PacMan(startCol, startRow) {
    _classCallCheck(this, PacMan);
    this.col = startCol;
    this.row = startRow;
    this.x = startCol * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
    this.y = startRow * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
    this.currentDir = {
      dx: 0,
      dy: 0
    };
    this.nextDir = {
      dx: 0,
      dy: 0
    };
    this.speed = CONFIG.BASE_SPEED * CONFIG.PACMAN_SPEED_NORMAL;
    this.pauseFrames = 0;
    this.mouthOpen = false;
    this.animTimer = 0;
    this.alive = true;
    this.deathAnimFrame = 0;
  }
  return _createClass(PacMan, [{
    key: "update",
    value: function update(input, mazeWalls) {
      if (!this.alive) return;
      if (this.pauseFrames > 0) {
        this.pauseFrames--;
        return;
      }
      if (input.isLeft()) {
        this.nextDir = {
          dx: -1,
          dy: 0
        };
      } else if (input.isRight()) {
        this.nextDir = {
          dx: 1,
          dy: 0
        };
      } else if (input.isUp()) {
        this.nextDir = {
          dx: 0,
          dy: -1
        };
      } else if (input.isDownPressed()) {
        this.nextDir = {
          dx: 0,
          dy: 1
        };
      }
      this.tryTurn(mazeWalls);
      if (this.currentDir.dx !== 0 || this.currentDir.dy !== 0) {
        var nextX = this.x + this.currentDir.dx * this.speed;
        var nextY = this.y + this.currentDir.dy * this.speed;
        if (this.canMove(this.currentDir, mazeWalls, nextX, nextY)) {
          this.x = nextX;
          this.y = nextY;
          this.x = MathUtils.wrapX(this.x);
        }
      }
      var tile = MathUtils.pixelToGrid(this.x, this.y);
      this.col = tile.col;
      this.row = tile.row;
      this.animTimer++;
      if (this.animTimer >= CONFIG.PACMAN_ANIM_INTERVAL) {
        this.mouthOpen = !this.mouthOpen;
        this.animTimer = 0;
      }
    }
  }, {
    key: "canMove",
    value: function canMove(dir, mazeWalls, nextX, nextY) {
      var radius = CONFIG.TILE_SIZE / 2 - 1;
      var checkX = nextX;
      var checkY = nextY;
      if (dir.dx > 0) {
        checkX = nextX + radius;
      } else if (dir.dx < 0) {
        checkX = nextX - radius;
      }
      if (dir.dy > 0) {
        checkY = nextY + radius;
      } else if (dir.dy < 0) {
        checkY = nextY - radius;
      }
      checkX = MathUtils.wrapX(checkX);
      var tile = MathUtils.pixelToGrid(checkX, checkY);
      if (tile.row < 0 || tile.row >= CONFIG.MAZE_ROWS) {
        return false;
      }
      if (tile.col < 0 || tile.col >= CONFIG.MAZE_COLS) {
        if (tile.row >= 14 && tile.row <= 17) {
          return true;
        }
        return false;
      }
      if (mazeWalls[tile.col] && mazeWalls[tile.col][tile.row]) {
        return false;
      }
      if (dir.dx !== 0) {
        var topX = MathUtils.wrapX(checkX);
        var bottomX = MathUtils.wrapX(checkX);
        var topTile = MathUtils.pixelToGrid(topX, nextY - radius);
        var bottomTile = MathUtils.pixelToGrid(bottomX, nextY + radius);
        if (topTile.col >= 0 && topTile.col < CONFIG.MAZE_COLS && topTile.row >= 0 && topTile.row < CONFIG.MAZE_ROWS) {
          if (mazeWalls[topTile.col] && mazeWalls[topTile.col][topTile.row]) {
            return false;
          }
        }
        if (bottomTile.col >= 0 && bottomTile.col < CONFIG.MAZE_COLS && bottomTile.row >= 0 && bottomTile.row < CONFIG.MAZE_ROWS) {
          if (mazeWalls[bottomTile.col] && mazeWalls[bottomTile.col][bottomTile.row]) {
            return false;
          }
        }
      }
      if (dir.dy !== 0) {
        var leftX = MathUtils.wrapX(nextX - radius);
        var rightX = MathUtils.wrapX(nextX + radius);
        var leftTile = MathUtils.pixelToGrid(leftX, checkY);
        var rightTile = MathUtils.pixelToGrid(rightX, checkY);
        if (leftTile.col >= 0 && leftTile.col < CONFIG.MAZE_COLS && leftTile.row >= 0 && leftTile.row < CONFIG.MAZE_ROWS) {
          if (mazeWalls[leftTile.col] && mazeWalls[leftTile.col][leftTile.row]) {
            return false;
          }
        }
        if (rightTile.col >= 0 && rightTile.col < CONFIG.MAZE_COLS && rightTile.row >= 0 && rightTile.row < CONFIG.MAZE_ROWS) {
          if (mazeWalls[rightTile.col] && mazeWalls[rightTile.col][rightTile.row]) {
            return false;
          }
        }
      }
      return true;
    }
  }, {
    key: "tryTurn",
    value: function tryTurn(mazeWalls) {
      var centerX = this.col * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
      var centerY = this.row * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
      if (Math.abs(this.x - centerX) <= 2 && Math.abs(this.y - centerY) <= 2) {
        if ((this.nextDir.dx !== this.currentDir.dx || this.nextDir.dy !== this.currentDir.dy) && (this.nextDir.dx !== 0 || this.nextDir.dy !== 0)) {
          var testX = this.x + this.nextDir.dx * this.speed;
          var testY = this.y + this.nextDir.dy * this.speed;
          if (this.canMove(this.nextDir, mazeWalls, testX, testY)) {
            this.currentDir = {
              dx: this.nextDir.dx,
              dy: this.nextDir.dy
            };
            this.x = centerX;
            this.y = centerY;
          }
        }
      }
    }
  }, {
    key: "die",
    value: function die() {
      this.alive = false;
      this.deathAnimFrame = 0;
      this.currentDir = {
        dx: 0,
        dy: 0
      };
    }
  }]);
}();
var Ghost = function () {
  function Ghost(type, startCol, startRow) {
    _classCallCheck(this, Ghost);
    this.type = type;
    this.col = startCol;
    this.row = startRow;
    this.x = startCol * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
    this.y = startRow * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
    this.currentDir = {
      dx: 0,
      dy: -1
    };
    this.speed = CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_NORMAL;
    this.mode = 'scatter';
    this.modeTimer = CONFIG.GHOST_SCATTER_DURATION;
    this.modeIndex = 0;
    this.targetCol = 0;
    this.targetRow = 0;
    this.frightenedTimer = 0;
    this.flashWhite = false;
    this.respawnTimer = 0;
    this.elroyMode = 0;
    this.frame = 0;
    this.animTimer = 0;
  }
  return _createClass(Ghost, [{
    key: "update",
    value: function update(pacman, mazeWalls, powerPelletActive, ghosts) {
      if (this.mode === 'eaten') {
        var targetCol = CONFIG.GHOST_HOUSE_COL;
        var targetRow = CONFIG.GHOST_HOUSE_ROW;
        var dist = MathUtils.manhattanDistance(this.col, this.row, targetCol, targetRow);
        if (dist <= 1) {
          this.respawnTimer--;
          if (this.respawnTimer <= 0) {
            this.mode = 'scatter';
            this.modeTimer = CONFIG.GHOST_SCATTER_DURATION;
            this.speed = CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_NORMAL;
          }
          return;
        }
        var _centerX = this.col * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
        var _centerY = this.row * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
        if (Math.abs(this.x - _centerX) <= 0.5 && Math.abs(this.y - _centerY) <= 0.5) {
          this.targetCol = targetCol;
          this.targetRow = targetRow;
          var newDir = this.chooseDirection(mazeWalls);
          if (newDir) {
            this.currentDir = newDir;
          }
          this.x = _centerX;
          this.y = _centerY;
        }
        this.x += this.currentDir.dx * (CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_NORMAL * 2);
        this.y += this.currentDir.dy * (CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_NORMAL * 2);
        this.x = MathUtils.wrapX(this.x);
        var _newTile = MathUtils.pixelToGrid(this.x, this.y);
        this.col = _newTile.col;
        this.row = _newTile.row;
        return;
      }
      if (this.mode !== 'frightened') {
        this.updateMode();
      } else {
        this.frightenedTimer--;
        if (this.frightenedTimer <= 0) {
          this.mode = this.modeIndex % 2 === 0 ? 'scatter' : 'chase';
          this.speed = CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_NORMAL;
        }
        this.flashWhite = this.frightenedTimer < 120 && Math.floor(this.frightenedTimer / 15) % 2 === 0;
      }
      var target = this.calculateTarget(pacman, ghosts);
      this.targetCol = target.col;
      this.targetRow = target.row;
      var centerX = this.col * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
      var centerY = this.row * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2;
      if (Math.abs(this.x - centerX) <= 0.5 && Math.abs(this.y - centerY) <= 0.5) {
        var _newDir = this.chooseDirection(mazeWalls);
        if (_newDir) {
          this.currentDir = _newDir;
        }
        this.x = centerX;
        this.y = centerY;
      }
      var moveSpeed = this.mode === 'frightened' ? CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_FRIGHT : this.speed;
      var inTunnel = (this.col <= 5 || this.col >= 22) && this.row >= 14 && this.row <= 17;
      if (inTunnel) {
        moveSpeed = CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_TUNNEL;
      }
      this.x += this.currentDir.dx * moveSpeed;
      this.y += this.currentDir.dy * moveSpeed;
      this.x = MathUtils.wrapX(this.x);
      var newTile = MathUtils.pixelToGrid(this.x, this.y);
      this.col = newTile.col;
      this.row = newTile.row;
      this.animTimer++;
      if (this.animTimer >= CONFIG.GHOST_ANIM_INTERVAL) {
        this.frame = (this.frame + 1) % 2;
        this.animTimer = 0;
      }
    }
  }, {
    key: "updateMode",
    value: function updateMode() {
      this.modeTimer--;
      if (this.modeTimer <= 0) {
        this.modeIndex++;
        if (this.modeIndex === 1) {
          this.mode = 'chase';
          this.modeTimer = CONFIG.GHOST_CHASE_DURATION;
        } else if (this.modeIndex === 2) {
          this.mode = 'scatter';
          this.modeTimer = CONFIG.GHOST_SCATTER_DURATION;
        } else if (this.modeIndex === 3) {
          this.mode = 'chase';
          this.modeTimer = CONFIG.GHOST_CHASE_DURATION;
        } else if (this.modeIndex === 4) {
          this.mode = 'scatter';
          this.modeTimer = 300;
        } else if (this.modeIndex === 5) {
          this.mode = 'chase';
          this.modeTimer = CONFIG.GHOST_CHASE_DURATION;
        } else if (this.modeIndex === 6) {
          this.mode = 'scatter';
          this.modeTimer = 300;
        } else {
          this.mode = 'chase';
          this.modeTimer = 999999;
        }
      }
    }
  }, {
    key: "calculateTarget",
    value: function calculateTarget(pacman, ghosts) {
      if (this.mode === 'scatter') {
        if (this.type === 'blinky') {
          return {
            col: CONFIG.BLINKY_SCATTER_COL,
            row: CONFIG.BLINKY_SCATTER_ROW
          };
        }
        if (this.type === 'pinky') {
          return {
            col: CONFIG.PINKY_SCATTER_COL,
            row: CONFIG.PINKY_SCATTER_ROW
          };
        }
        if (this.type === 'inky') {
          return {
            col: CONFIG.INKY_SCATTER_COL,
            row: CONFIG.INKY_SCATTER_ROW
          };
        }
        return {
          col: CONFIG.CLYDE_SCATTER_COL,
          row: CONFIG.CLYDE_SCATTER_ROW
        };
      } else if (this.mode === 'chase') {
        if (this.type === 'blinky') {
          return {
            col: pacman.col,
            row: pacman.row
          };
        } else if (this.type === 'pinky') {
          var targetCol = pacman.col + pacman.currentDir.dx * 4;
          var targetRow = pacman.row + pacman.currentDir.dy * 4;
          if (pacman.currentDir.dy === -1 && pacman.currentDir.dx === 0) {
            targetCol -= 4;
          }
          return {
            col: MathUtils.clamp(targetCol, 0, CONFIG.MAZE_COLS - 1),
            row: MathUtils.clamp(targetRow, 0, CONFIG.MAZE_ROWS - 1)
          };
        } else if (this.type === 'inky') {
          var pivotCol = pacman.col + pacman.currentDir.dx * 2;
          var pivotRow = pacman.row + pacman.currentDir.dy * 2;
          var blinky = ghosts ? ghosts.find(function (g) {
            return g.type === 'blinky';
          }) : null;
          if (!blinky) {
            return {
              col: pivotCol,
              row: pivotRow
            };
          }
          var vectorCol = pivotCol - blinky.col;
          var vectorRow = pivotRow - blinky.row;
          var _targetCol = blinky.col + vectorCol * 2;
          var _targetRow = blinky.row + vectorRow * 2;
          return {
            col: MathUtils.clamp(_targetCol, 0, CONFIG.MAZE_COLS - 1),
            row: MathUtils.clamp(_targetRow, 0, CONFIG.MAZE_ROWS - 1)
          };
        } else {
          var dist = MathUtils.manhattanDistance(this.col, this.row, pacman.col, pacman.row);
          if (dist > 8) {
            return {
              col: pacman.col,
              row: pacman.row
            };
          } else {
            return {
              col: CONFIG.CLYDE_SCATTER_COL,
              row: CONFIG.CLYDE_SCATTER_ROW
            };
          }
        }
      } else {
        return {
          col: MathUtils.randomInt(0, CONFIG.MAZE_COLS - 1),
          row: MathUtils.randomInt(0, CONFIG.MAZE_ROWS - 1)
        };
      }
    }
  }, {
    key: "chooseDirection",
    value: function chooseDirection(mazeWalls) {
      var validDirs = this.getValidDirections(mazeWalls);
      if (validDirs.length === 0) {
        return this.currentDir;
      }
      if (validDirs.length === 1) {
        return validDirs[0];
      }
      if (this.mode === 'frightened') {
        var randomIndex = MathUtils.randomInt(0, validDirs.length - 1);
        return validDirs[randomIndex];
      }
      var bestDir = validDirs[0];
      var bestDist = Infinity;
      var _iterator = _createForOfIteratorHelper(validDirs),
        _step;
      try {
        for (_iterator.s(); !(_step = _iterator.n()).done;) {
          var dir = _step.value;
          var nextCol = this.col + dir.dx;
          var nextRow = this.row + dir.dy;
          var dist = MathUtils.manhattanDistance(nextCol, nextRow, this.targetCol, this.targetRow);
          if (dist < bestDist) {
            bestDist = dist;
            bestDir = dir;
          }
        }
      } catch (err) {
        _iterator.e(err);
      } finally {
        _iterator.f();
      }
      return bestDir;
    }
  }, {
    key: "getValidDirections",
    value: function getValidDirections(mazeWalls) {
      var dirs = [{
        dx: 0,
        dy: -1
      }, {
        dx: 0,
        dy: 1
      }, {
        dx: -1,
        dy: 0
      }, {
        dx: 1,
        dy: 0
      }];
      var valid = [];
      for (var _i = 0, _dirs = dirs; _i < _dirs.length; _i++) {
        var dir = _dirs[_i];
        if (dir.dx === -this.currentDir.dx && dir.dy === -this.currentDir.dy) {
          continue;
        }
        var nextCol = this.col + dir.dx;
        var nextRow = this.row + dir.dy;
        if (nextCol < 0 || nextCol >= CONFIG.MAZE_COLS || nextRow < 0 || nextRow >= CONFIG.MAZE_ROWS) {
          continue;
        }
        if (mazeWalls[nextCol] && mazeWalls[nextCol][nextRow]) {
          continue;
        }
        valid.push(dir);
      }
      return valid;
    }
  }, {
    key: "setFrightened",
    value: function setFrightened() {
      var level = arguments.length > 0 && arguments[0] !== undefined ? arguments[0] : 1;
      if (this.mode === 'eaten') return;
      this.mode = 'frightened';
      var duration = CONFIG.GHOST_FRIGHTENED_DURATIONS[Math.min(level - 1, CONFIG.GHOST_FRIGHTENED_DURATIONS.length - 1)];
      this.frightenedTimer = duration;
      this.speed = CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_FRIGHT;
      this.flashWhite = false;
      this.currentDir = {
        dx: -this.currentDir.dx,
        dy: -this.currentDir.dy
      };
    }
  }, {
    key: "setEaten",
    value: function setEaten() {
      this.mode = 'eaten';
      this.respawnTimer = CONFIG.GHOST_RESPAWN_DELAY;
      this.speed = CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_NORMAL * 2;
    }
  }, {
    key: "setElroyMode",
    value: function setElroyMode(dotsRemaining) {
      if (this.type !== 'blinky') return;
      if (dotsRemaining <= 10) {
        this.elroyMode = 2;
        this.speed = CONFIG.BASE_SPEED * CONFIG.ELROY2_SPEED;
      } else if (dotsRemaining <= 20) {
        this.elroyMode = 1;
        this.speed = CONFIG.BASE_SPEED * CONFIG.ELROY1_SPEED;
      } else {
        this.elroyMode = 0;
        this.speed = CONFIG.BASE_SPEED * CONFIG.GHOST_SPEED_NORMAL;
      }
    }
  }, {
    key: "getColor",
    value: function getColor() {
      if (this.mode === 'eaten') {
        return CONFIG.COLOR_EYES;
      }
      if (this.mode === 'frightened') {
        return this.flashWhite ? CONFIG.COLOR_FRIGHTENED_FLASH : CONFIG.COLOR_FRIGHTENED;
      }
      if (this.type === 'blinky') {
        return CONFIG.COLOR_BLINKY;
      }
      if (this.type === 'pinky') {
        return CONFIG.COLOR_PINKY;
      }
      if (this.type === 'inky') {
        return CONFIG.COLOR_INKY;
      }
      return CONFIG.COLOR_CLYDE;
    }
  }]);
}();
var CollisionSystem = {
  checkPacmanWall: function checkPacmanWall(pacman, direction, mazeWalls) {
    var tileSize = CONFIG.TILE_SIZE;
    var nextX = pacman.x + direction.dx * pacman.speed;
    var nextY = pacman.y + direction.dy * pacman.speed;
    var radius = CONFIG.PACMAN_RADIUS;
    var corners = [{
      x: nextX - radius,
      y: nextY - radius
    }, {
      x: nextX + radius,
      y: nextY - radius
    }, {
      x: nextX - radius,
      y: nextY + radius
    }, {
      x: nextX + radius,
      y: nextY + radius
    }];
    for (var _i2 = 0, _corners = corners; _i2 < _corners.length; _i2++) {
      var corner = _corners[_i2];
      var col = Math.floor(corner.x / tileSize);
      var row = Math.floor(corner.y / tileSize);
      if (col < 0 || col >= CONFIG.MAZE_COLS || row < 0 || row >= CONFIG.MAZE_ROWS) {
        return true;
      }
      if (mazeWalls[col] && mazeWalls[col][row]) {
        return true;
      }
    }
    return false;
  },
  checkPacmanDot: function checkPacmanDot(pacman, dots) {
    var col = Math.floor(pacman.x / CONFIG.TILE_SIZE);
    var row = Math.floor(pacman.y / CONFIG.TILE_SIZE);
    if (col < 0 || col >= CONFIG.MAZE_COLS || row < 0 || row >= CONFIG.MAZE_ROWS) {
      return null;
    }
    var dotType = dots[col] && dots[col][row];
    if (dotType === 2 || dotType === 3) {
      return {
        type: dotType,
        col: col,
        row: row
      };
    }
    return null;
  },
  checkPacmanGhosts: function checkPacmanGhosts(pacman, ghosts) {
    var pacmanRadius = CONFIG.PACMAN_RADIUS;
    var ghostRadius = CONFIG.GHOST_RADIUS;
    var _iterator2 = _createForOfIteratorHelper(ghosts),
      _step2;
    try {
      for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
        var ghost = _step2.value;
        if (ghost.mode === 'eaten') continue;
        var dx = pacman.x - ghost.x;
        var dy = pacman.y - ghost.y;
        var distance = Math.sqrt(dx * dx + dy * dy);
        if (distance < pacmanRadius + ghostRadius) {
          return ghost;
        }
      }
    } catch (err) {
      _iterator2.e(err);
    } finally {
      _iterator2.f();
    }
    return null;
  },
  isCenteredOnTile: function isCenteredOnTile(x, y) {
    var tileSize = CONFIG.TILE_SIZE;
    var centerX = Math.floor(x / tileSize) * tileSize + tileSize / 2;
    var centerY = Math.floor(y / tileSize) * tileSize + tileSize / 2;
    var dx = Math.abs(x - centerX);
    var dy = Math.abs(y - centerY);
    return dx < 2 && dy < 2;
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
  }
  return _createClass(Renderer, [{
    key: "render",
    value: function render(gameState) {
      this.ctx.setTransform(CONFIG.SCALE, 0, 0, CONFIG.SCALE, 0, 0);
      this.ctx.fillStyle = CONFIG.COLOR_BG;
      this.ctx.fillRect(0, 0, CONFIG.LOGICAL_WIDTH, CONFIG.LOGICAL_HEIGHT);
      switch (gameState.state) {
        case 'attract':
          this.renderAttract(gameState);
          break;
        case 'ready':
          this.renderReady(gameState);
          break;
        case 'playing':
          this.renderPlaying(gameState);
          break;
        case 'pacmanDeath':
          this.renderDeath(gameState);
          break;
        case 'gameOver':
          this.renderGameOver(gameState);
          break;
      }
    }
  }, {
    key: "renderAttract",
    value: function renderAttract(state) {
      this.drawText('PAC-MAN', CONFIG.LOGICAL_WIDTH / 2 - 35, 30, CONFIG.COLOR_PACMAN);
      this.drawText('CHARACTER / NICKNAME', CONFIG.LOGICAL_WIDTH / 2 - 75, 55, CONFIG.COLOR_TEXT);
      var ghostY = 75;
      var ghostData = [{
        color: CONFIG.COLOR_BLINKY,
        name: '-SHADOW',
        nick: 'BLINKY'
      }, {
        color: CONFIG.COLOR_PINKY,
        name: '-SPEEDY',
        nick: 'PINKY'
      }, {
        color: CONFIG.COLOR_INKY,
        name: '-BASHFUL',
        nick: 'INKY'
      }, {
        color: CONFIG.COLOR_CLYDE,
        name: '-POKEY',
        nick: 'CLYDE'
      }];
      for (var i = 0; i < 4; i++) {
        var y = ghostY + i * 18;
        this.drawSprite(SPRITES.GHOST, 20, y - 5, ghostData[i].color);
        this.drawText(ghostData[i].name, 40, y, ghostData[i].color);
        this.drawText(ghostData[i].nick, 110, y, ghostData[i].color);
      }
      var dotY = 155;
      this.ctx.fillStyle = CONFIG.COLOR_DOT;
      this.ctx.beginPath();
      this.ctx.arc(30, dotY + 3, CONFIG.DOT_RADIUS, 0, Math.PI * 2);
      this.ctx.fill();
      this.drawText('10 PTS', 45, dotY, CONFIG.COLOR_TEXT);
      this.ctx.fillStyle = CONFIG.COLOR_POWER_PELLET;
      this.ctx.beginPath();
      this.ctx.arc(30, dotY + 18, CONFIG.POWER_PELLET_RADIUS, 0, Math.PI * 2);
      this.ctx.fill();
      this.drawText('50 PTS', 45, dotY + 15, CONFIG.COLOR_TEXT);
      this.drawText('HIGH SCORE', CONFIG.LOGICAL_WIDTH / 2 - 50, 205, CONFIG.COLOR_TEXT);
      this.drawText(state.highScore.toString(), CONFIG.LOGICAL_WIDTH / 2 - 20, 220, CONFIG.COLOR_PACMAN);
      this.drawText('PRESS ENTER', CONFIG.LOGICAL_WIDTH / 2 - 54, 250, CONFIG.COLOR_PACMAN);
      this.drawText('© 1980 NAMCO', CONFIG.LOGICAL_WIDTH / 2 - 54, 275, CONFIG.COLOR_TEXT);
    }
  }, {
    key: "renderReady",
    value: function renderReady(state) {
      this.ctx.save();
      this.ctx.translate(0, CONFIG.MAZE_OFFSET_Y);
      this.drawMaze(state.mazeWalls);
      this.drawDots(state.dots, state.powerPelletBlink);
      this.drawPacman(state.pacman);
      var _iterator3 = _createForOfIteratorHelper(state.ghosts),
        _step3;
      try {
        for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
          var ghost = _step3.value;
          this.drawGhost(ghost);
        }
      } catch (err) {
        _iterator3.e(err);
      } finally {
        _iterator3.f();
      }
      this.drawText('READY!', CONFIG.LOGICAL_WIDTH / 2 - 30, 140, CONFIG.COLOR_PACMAN);
      this.ctx.restore();
      this.drawHUD(state);
    }
  }, {
    key: "renderPlaying",
    value: function renderPlaying(state) {
      this.ctx.save();
      this.ctx.translate(0, CONFIG.MAZE_OFFSET_Y);
      this.drawMaze(state.mazeWalls);
      this.drawDots(state.dots, state.powerPelletBlink);
      this.drawPacman(state.pacman);
      var _iterator4 = _createForOfIteratorHelper(state.ghosts),
        _step4;
      try {
        for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
          var ghost = _step4.value;
          this.drawGhost(ghost);
        }
      } catch (err) {
        _iterator4.e(err);
      } finally {
        _iterator4.f();
      }
      if (state.fruit) {
        var sprite = this.getFruitSprite(state.fruit.type);
        var color = this.getFruitColor(state.fruit.type);
        this.drawSprite(sprite, state.fruit.x - 6, state.fruit.y - 6, color);
      }
      var _iterator5 = _createForOfIteratorHelper(state.scorePopups),
        _step5;
      try {
        for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
          var popup = _step5.value;
          this.drawScorePopup(popup.score, popup.x, popup.y);
        }
      } catch (err) {
        _iterator5.e(err);
      } finally {
        _iterator5.f();
      }
      this.ctx.restore();
      this.drawHUD(state);
    }
  }, {
    key: "renderDeath",
    value: function renderDeath(state) {
      this.ctx.save();
      this.ctx.translate(0, CONFIG.MAZE_OFFSET_Y);
      this.drawMaze(state.mazeWalls);
      this.drawDots(state.dots, state.powerPelletBlink);
      var frame = state.pacman.deathAnimFrame;
      var FREEZE_FRAMES = 30;
      var SPIN_FRAMES = 60;
      var COLLAPSE_FRAMES = 30;
      if (frame < FREEZE_FRAMES) {
        this.drawSprite(SPRITES.PACMAN_CLOSED, state.pacman.x - 8, state.pacman.y - 8, CONFIG.COLOR_PACMAN);
      } else if (frame < FREEZE_FRAMES + SPIN_FRAMES) {
        var spinFrame = frame - FREEZE_FRAMES;
        var direction = Math.floor(spinFrame / 5) % 4;
        this.ctx.save();
        this.ctx.translate(state.pacman.x, state.pacman.y);
        this.ctx.rotate(direction * Math.PI / 2);
        var sprite = Math.floor(spinFrame / 2.5) % 2 === 0 ? SPRITES.PACMAN_OPEN : SPRITES.PACMAN_CLOSED;
        this.drawSprite(sprite, -8, -8, CONFIG.COLOR_PACMAN);
        this.ctx.restore();
      } else if (frame < FREEZE_FRAMES + SPIN_FRAMES + COLLAPSE_FRAMES) {
        var collapseFrame = frame - FREEZE_FRAMES - SPIN_FRAMES;
        var scale = 1 - collapseFrame / COLLAPSE_FRAMES;
        this.ctx.save();
        this.ctx.translate(state.pacman.x, state.pacman.y);
        this.ctx.rotate(Math.PI / 2);
        this.ctx.scale(scale, scale);
        this.drawSprite(SPRITES.PACMAN_OPEN, -8, -8, CONFIG.COLOR_PACMAN);
        this.ctx.restore();
      }
      this.ctx.restore();
      this.drawHUD(state);
    }
  }, {
    key: "renderGameOver",
    value: function renderGameOver(state) {
      this.ctx.save();
      this.ctx.translate(0, CONFIG.MAZE_OFFSET_Y);
      this.drawMaze(state.mazeWalls);
      this.drawText('GAME OVER', CONFIG.LOGICAL_WIDTH / 2 - 45, 140, CONFIG.COLOR_TEXT);
      this.ctx.restore();
      this.drawHUD(state);
    }
  }, {
    key: "drawMaze",
    value: function drawMaze(mazeWalls) {
      this.ctx.fillStyle = CONFIG.COLOR_MAZE;
      for (var col = 0; col < CONFIG.MAZE_COLS; col++) {
        for (var row = 0; row < CONFIG.MAZE_ROWS; row++) {
          if (mazeWalls[col] && mazeWalls[col][row]) {
            this.ctx.fillRect(col * CONFIG.TILE_SIZE, row * CONFIG.TILE_SIZE, CONFIG.TILE_SIZE, CONFIG.TILE_SIZE);
          }
        }
      }
    }
  }, {
    key: "drawDots",
    value: function drawDots(dots, powerPelletBlink) {
      this.ctx.fillStyle = CONFIG.COLOR_DOT;
      for (var col = 0; col < CONFIG.MAZE_COLS; col++) {
        for (var row = 0; row < CONFIG.MAZE_ROWS; row++) {
          var dotType = dots[col] && dots[col][row];
          if (dotType === 2) {
            this.ctx.fillRect(col * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2 - CONFIG.DOT_RADIUS, row * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2 - CONFIG.DOT_RADIUS, CONFIG.DOT_RADIUS * 2, CONFIG.DOT_RADIUS * 2);
          } else if (dotType === 3 && (powerPelletBlink < 30 || powerPelletBlink % 10 < 5)) {
            this.ctx.beginPath();
            this.ctx.arc(col * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2, row * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2, CONFIG.POWER_PELLET_RADIUS, 0, Math.PI * 2);
            this.ctx.fill();
          }
        }
      }
    }
  }, {
    key: "drawPacman",
    value: function drawPacman(pacman) {
      if (!pacman.alive) return;
      this.ctx.save();
      this.ctx.translate(pacman.x, pacman.y);
      if (pacman.currentDir.dx > 0) {
        this.ctx.rotate(0);
      } else if (pacman.currentDir.dx < 0) {
        this.ctx.rotate(Math.PI);
      } else if (pacman.currentDir.dy < 0) {
        this.ctx.rotate(-Math.PI / 2);
      } else if (pacman.currentDir.dy > 0) {
        this.ctx.rotate(Math.PI / 2);
      }
      this.ctx.fillStyle = CONFIG.COLOR_PACMAN;
      this.ctx.beginPath();
      if (pacman.mouthOpen) {
        this.ctx.arc(0, 0, CONFIG.PACMAN_RADIUS, CONFIG.PACMAN_MOUTH_ANGLE, -CONFIG.PACMAN_MOUTH_ANGLE);
        this.ctx.lineTo(0, 0);
      } else {
        this.ctx.arc(0, 0, CONFIG.PACMAN_RADIUS, 0, Math.PI * 2);
      }
      this.ctx.fill();
      this.ctx.restore();
    }
  }, {
    key: "drawGhost",
    value: function drawGhost(ghost) {
      if (ghost.mode === 'eaten') {
        var eyeSprite = SPRITES.EYES_RIGHT;
        if (ghost.currentDir.dx < 0) eyeSprite = SPRITES.EYES_LEFT;else if (ghost.currentDir.dy < 0) eyeSprite = SPRITES.EYES_UP;else if (ghost.currentDir.dy > 0) eyeSprite = SPRITES.EYES_DOWN;
        this.drawSprite(eyeSprite, ghost.x - 3, ghost.y - 1, '#FFFFFF');
      } else {
        var sprite = ghost.mode === 'frightened' ? SPRITES.GHOST_FRIGHTENED : SPRITES.GHOST;
        this.drawGhostSprite(sprite, ghost.x - 8, ghost.y - 8, ghost.getColor());
      }
    }
  }, {
    key: "drawGhostSprite",
    value: function drawGhostSprite(sprite, x, y, bodyColor) {
      for (var row = 0; row < sprite.length; row++) {
        for (var col = 0; col < sprite[row].length; col++) {
          var pixel = sprite[row][col];
          if (pixel === 1) {
            this.ctx.fillStyle = bodyColor;
            this.ctx.fillRect(x + col, y + row, 1, 1);
          } else if (pixel === 2) {
            this.ctx.fillStyle = '#FFFFFF';
            this.ctx.fillRect(x + col, y + row, 1, 1);
          } else if (pixel === 3) {
            this.ctx.fillStyle = '#2121DE';
            this.ctx.fillRect(x + col, y + row, 1, 1);
          }
        }
      }
    }
  }, {
    key: "drawHUD",
    value: function drawHUD(state) {
      this.ctx.fillStyle = CONFIG.COLOR_BG;
      this.ctx.fillRect(0, 0, CONFIG.LOGICAL_WIDTH, CONFIG.MAZE_OFFSET_Y);
      var scoreStr = state.score.toString().padStart(6, '0');
      this.drawText('1UP', 24, 2, CONFIG.COLOR_TEXT);
      this.drawText(scoreStr, 8, 11, CONFIG.COLOR_TEXT);
      this.drawText('HIGH SCORE', 100, 2, CONFIG.COLOR_TEXT);
      if (state.highScore > 0) {
        var highScoreStr = state.highScore.toString().padStart(6, '0');
        this.drawText(highScoreStr, 108, 11, CONFIG.COLOR_TEXT);
      }
      var livesY = CONFIG.LOGICAL_HEIGHT - 8;
      for (var i = 0; i < state.lives - 1; i++) {
        this.ctx.fillStyle = CONFIG.COLOR_PACMAN;
        this.ctx.beginPath();
        this.ctx.arc(10 + i * 16, livesY, 5, 0, Math.PI * 2);
        this.ctx.fill();
      }
      if (state.fruitsCollected && state.fruitsCollected.length > 0) {
        for (var _i3 = 0; _i3 < Math.min(state.fruitsCollected.length, 7); _i3++) {
          var fruitType = state.fruitsCollected[_i3];
          var sprite = this.getFruitSprite(fruitType);
          var x = CONFIG.LOGICAL_WIDTH - 20 - _i3 * 16;
          this.drawSprite(sprite, x, CONFIG.LOGICAL_HEIGHT - 16, this.getFruitColor(fruitType));
        }
      }
    }
  }, {
    key: "getFruitSprite",
    value: function getFruitSprite(fruitType) {
      switch (fruitType) {
        case CONFIG.FRUIT_CHERRY:
          return SPRITES.CHERRY;
        case CONFIG.FRUIT_STRAWBERRY:
          return SPRITES.STRAWBERRY;
        case CONFIG.FRUIT_ORANGE:
          return SPRITES.ORANGE;
        case CONFIG.FRUIT_APPLE:
          return SPRITES.APPLE;
        default:
          return SPRITES.CHERRY;
      }
    }
  }, {
    key: "getFruitColor",
    value: function getFruitColor(fruitType) {
      switch (fruitType) {
        case CONFIG.FRUIT_CHERRY:
          return '#FF0000';
        case CONFIG.FRUIT_STRAWBERRY:
          return '#FF8888';
        case CONFIG.FRUIT_ORANGE:
          return '#FFAA00';
        case CONFIG.FRUIT_APPLE:
          return '#00FF00';
        default:
          return '#FF0000';
      }
    }
  }, {
    key: "drawText",
    value: function drawText(text, x, y, color) {
      this.ctx.fillStyle = color;
      var offsetX = 0;
      for (var i = 0; i < text.length; i++) {
        var _char = text[i];
        var glyph = SPRITES.FONT[_char];
        if (glyph) {
          this.drawSprite(glyph, x + offsetX, y, color);
          offsetX += 6;
        } else if (_char === ' ') {
          offsetX += 6;
        }
      }
    }
  }, {
    key: "drawSprite",
    value: function drawSprite(sprite, x, y, color) {
      this.ctx.fillStyle = color;
      for (var row = 0; row < sprite.length; row++) {
        for (var col = 0; col < sprite[row].length; col++) {
          if (sprite[row][col]) {
            this.ctx.fillRect(x + col, y + row, 1, 1);
          }
        }
      }
    }
  }, {
    key: "drawScorePopup",
    value: function drawScorePopup(score, x, y) {
      this.drawText(score.toString(), x - 10, y - 5, CONFIG.COLOR_PACMAN);
    }
  }]);
}();
var MAZE_TEMPLATE = "\n############################\n#............##............#\n#.####.#####.##.#####.####.#\n#O####.#####.##.#####.####O#\n#.####.#####.##.#####.####.#\n#..........................#\n#.####.##.########.##.####.#\n#.####.##.########.##.####.#\n#......##....##....##......#\n######.##### ## #####.######\n######.##### ## #####.######\n######.##          ##.######\n######.## ######## ##.######\n######.## #      # ##.######\n      .   #      #   .\n######.## #      # ##.######\n######.## ######## ##.######\n######.##          ##.######\n######.## ######## ##.######\n######.## ######## ##.######\n#............##............#\n#.####.#####.##.#####.####.#\n#.####.#####.##.#####.####.#\n#O..##................##..O#\n###.##.##.########.##.##.###\n###.##.##.########.##.##.###\n#......##....##....##......#\n#.##########.##.##########.#\n#.##########.##.##########.#\n#..........................#\n############################\n";
var Game = function () {
  function Game() {
    _classCallCheck(this, Game);
    this.state = 'attract';
    this.pacman = null;
    this.ghosts = [];
    this.mazeWalls = [];
    this.dots = [];
    this.dotsRemaining = 0;
    this.score = 0;
    this.highScore = parseInt(localStorage.getItem('pacmanHighScore')) || 0;
    this.lives = CONFIG.STARTING_LIVES;
    this.nextLifeScore = CONFIG.EXTRA_LIFE_SCORE;
    this.level = 1;
    this.readyTimer = 0;
    this.deathTimer = 0;
    this.gameOverTimer = 0;
    this.powerPelletActive = false;
    this.powerPelletTimer = 0;
    this.ghostComboCounter = 0;
    this.fruit = null;
    this.fruitSpawned1 = false;
    this.fruitSpawned2 = false;
    this.fruitsCollected = [];
    this.powerPelletBlink = 0;
    this.scorePopups = [];
    this.sound = null;
    this.initMaze();
  }
  return _createClass(Game, [{
    key: "initMaze",
    value: function initMaze() {
      var lines = MAZE_TEMPLATE.trim().split('\n');
      this.mazeWalls = [];
      this.dots = [];
      for (var col = 0; col < CONFIG.MAZE_COLS; col++) {
        this.mazeWalls[col] = [];
        this.dots[col] = [];
        for (var row = 0; row < CONFIG.MAZE_ROWS; row++) {
          this.mazeWalls[col][row] = false;
          this.dots[col][row] = 0;
        }
      }
      var dotCount = 0;
      for (var _row = 0; _row < lines.length && _row < CONFIG.MAZE_ROWS; _row++) {
        var line = lines[_row];
        for (var _col = 0; _col < line.length && _col < CONFIG.MAZE_COLS; _col++) {
          var _char2 = line[_col];
          if (_char2 === '#') {
            this.mazeWalls[_col][_row] = true;
          } else if (_char2 === '.') {
            this.dots[_col][_row] = 2;
            dotCount++;
          } else if (_char2 === 'O') {
            this.dots[_col][_row] = 3;
            dotCount++;
          }
        }
      }
      this.dotsRemaining = dotCount;
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.state = 'ready';
      this.readyTimer = CONFIG.READY_DURATION;
      this.score = 0;
      this.lives = CONFIG.STARTING_LIVES;
      this.initMaze();
      this.spawnEntities();
    }
  }, {
    key: "spawnEntities",
    value: function spawnEntities() {
      this.pacman = new PacMan(CONFIG.PACMAN_START_COL, CONFIG.PACMAN_START_ROW);
      this.ghosts = [new Ghost('blinky', 13, 11), new Ghost('pinky', 1, 1), new Ghost('inky', 26, 1), new Ghost('clyde', 13, 23)];
    }
  }, {
    key: "update",
    value: function update(input, sound, dt) {
      this.sound = sound;
      switch (this.state) {
        case 'attract':
          this.updateAttract(input);
          break;
        case 'ready':
          this.updateReady(input);
          break;
        case 'playing':
          this.updatePlaying(input);
          break;
        case 'pacmanDeath':
          this.updateDeath();
          break;
        case 'gameOver':
          this.updateGameOver(input);
          break;
      }
      this.powerPelletBlink++;
    }
  }, {
    key: "updateAttract",
    value: function updateAttract(input) {
      if (input.isStart()) {
        this.sound.init();
        this.startGame();
      }
    }
  }, {
    key: "updateReady",
    value: function updateReady(input) {
      this.readyTimer -= CONFIG.FRAME_TIME;
      if (this.readyTimer <= 0) {
        this.state = 'playing';
        this.sound.startWakka();
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying(input) {
      this.pacman.update(input, this.mazeWalls);
      var dotData = CollisionSystem.checkPacmanDot(this.pacman, this.dots);
      if (dotData) {
        this.dots[dotData.col][dotData.row] = 0;
        this.dotsRemaining--;
        if (dotData.type === 3) {
          this.addScore(CONFIG.SCORE_POWER_PELLET);
          this.activatePowerPellet();
          this.pacman.pauseFrames = CONFIG.POWER_PELLET_EAT_PAUSE;
        } else {
          this.addScore(CONFIG.SCORE_DOT);
          this.pacman.pauseFrames = CONFIG.DOT_EAT_PAUSE;
        }
        var blinky = this.ghosts.find(function (g) {
          return g.type === 'blinky';
        });
        if (blinky) {
          blinky.setElroyMode(this.dotsRemaining);
        }
        if (!this.fruitSpawned1 && this.dotsRemaining === CONFIG.FRUIT_SPAWN_DOTS_1) {
          this.spawnFruit();
          this.fruitSpawned1 = true;
        }
        if (!this.fruitSpawned2 && this.dotsRemaining === CONFIG.FRUIT_SPAWN_DOTS_2) {
          this.spawnFruit();
          this.fruitSpawned2 = true;
        }
      }
      if (this.fruit) {
        this.fruit.timer--;
        if (this.fruit.timer <= 0) {
          this.fruit = null;
        }
        if (this.fruit) {
          var dist = Math.hypot(this.pacman.x - this.fruit.x, this.pacman.y - this.fruit.y);
          if (dist < 10) {
            var score = this.getFruitScore(this.fruit.type);
            this.addScore(score);
            this.fruitsCollected.push(this.fruit.type);
            this.fruit = null;
            this.sound.playGhostEaten();
          }
        }
      }
      if (this.powerPelletActive) {
        this.powerPelletTimer--;
        if (this.powerPelletTimer <= 0) {
          this.powerPelletActive = false;
          this.sound.stopWakka();
          this.sound.startWakka();
        }
      }
      var _iterator6 = _createForOfIteratorHelper(this.ghosts),
        _step6;
      try {
        for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
          var ghost = _step6.value;
          ghost.update(this.pacman, this.mazeWalls, this.powerPelletActive, this.ghosts);
        }
      } catch (err) {
        _iterator6.e(err);
      } finally {
        _iterator6.f();
      }
      var hitGhost = CollisionSystem.checkPacmanGhosts(this.pacman, this.ghosts);
      if (hitGhost) {
        if (hitGhost.mode === 'frightened') {
          var scores = [CONFIG.SCORE_GHOST_1, CONFIG.SCORE_GHOST_2, CONFIG.SCORE_GHOST_3, CONFIG.SCORE_GHOST_4];
          var _score = scores[this.ghostComboCounter];
          this.addScore(_score);
          this.ghostComboCounter++;
          hitGhost.setEaten();
          this.sound.playGhostEaten();
          this.scorePopups.push({
            score: _score,
            x: hitGhost.x,
            y: hitGhost.y,
            timer: 60
          });
        } else if (hitGhost.mode !== 'eaten') {
          this.killPacman();
        }
      }
      this.scorePopups = this.scorePopups.filter(function (p) {
        p.timer--;
        return p.timer > 0;
      });
      if (this.dotsRemaining === 0) {
        this.state = 'gameOver';
        this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
      }
    }
  }, {
    key: "updateDeath",
    value: function updateDeath() {
      this.deathTimer -= CONFIG.FRAME_TIME;
      var TOTAL_DEATH_FRAMES = 120;
      var elapsed = CONFIG.DEATH_DURATION - this.deathTimer;
      this.pacman.deathAnimFrame = Math.floor(elapsed / CONFIG.DEATH_DURATION * TOTAL_DEATH_FRAMES);
      if (this.deathTimer <= 0) {
        this.lives--;
        if (this.lives > 0) {
          this.spawnEntities();
          this.state = 'ready';
          this.readyTimer = CONFIG.READY_DURATION;
        } else {
          this.state = 'gameOver';
          this.gameOverTimer = CONFIG.GAME_OVER_DURATION;
          if (this.score > this.highScore) {
            this.highScore = this.score;
            localStorage.setItem('pacmanHighScore', this.highScore.toString());
          }
        }
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver(input) {
      this.gameOverTimer -= CONFIG.FRAME_TIME;
      if (this.gameOverTimer <= 0 && input.isStart()) {
        this.state = 'attract';
      }
    }
  }, {
    key: "activatePowerPellet",
    value: function activatePowerPellet() {
      this.powerPelletActive = true;
      var level = this.level || 1;
      var duration = CONFIG.GHOST_FRIGHTENED_DURATIONS[Math.min(level - 1, CONFIG.GHOST_FRIGHTENED_DURATIONS.length - 1)];
      this.powerPelletTimer = duration;
      this.ghostComboCounter = 0;
      var _iterator7 = _createForOfIteratorHelper(this.ghosts),
        _step7;
      try {
        for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
          var ghost = _step7.value;
          ghost.setFrightened(level);
        }
      } catch (err) {
        _iterator7.e(err);
      } finally {
        _iterator7.f();
      }
      this.sound.stopWakka();
      this.sound.playPowerPelletSiren();
    }
  }, {
    key: "killPacman",
    value: function killPacman() {
      this.pacman.die();
      this.state = 'pacmanDeath';
      this.deathTimer = CONFIG.DEATH_DURATION;
      this.sound.stopWakka();
      this.sound.playDeath();
    }
  }, {
    key: "addScore",
    value: function addScore(points) {
      this.score += points;
      if (this.score >= this.nextLifeScore) {
        this.lives++;
        this.nextLifeScore += CONFIG.EXTRA_LIFE_SCORE;
      }
    }
  }, {
    key: "spawnFruit",
    value: function spawnFruit() {
      var fruitType = CONFIG.FRUIT_CHERRY;
      if (this.level >= 2) fruitType = CONFIG.FRUIT_STRAWBERRY;
      if (this.level >= 3) fruitType = CONFIG.FRUIT_ORANGE;
      if (this.level >= 5) fruitType = CONFIG.FRUIT_APPLE;
      this.fruit = {
        type: fruitType,
        x: CONFIG.FRUIT_SPAWN_COL * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2,
        y: CONFIG.FRUIT_SPAWN_ROW * CONFIG.TILE_SIZE + CONFIG.TILE_SIZE / 2,
        timer: CONFIG.FRUIT_DURATION
      };
    }
  }, {
    key: "getFruitScore",
    value: function getFruitScore(fruitType) {
      switch (fruitType) {
        case CONFIG.FRUIT_CHERRY:
          return CONFIG.SCORE_CHERRY;
        case CONFIG.FRUIT_STRAWBERRY:
          return CONFIG.SCORE_STRAWBERRY;
        case CONFIG.FRUIT_ORANGE:
          return CONFIG.SCORE_ORANGE;
        case CONFIG.FRUIT_APPLE:
          return CONFIG.SCORE_APPLE;
        default:
          return 100;
      }
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        pacman: this.pacman,
        ghosts: this.ghosts,
        mazeWalls: this.mazeWalls,
        dots: this.dots,
        score: this.score,
        highScore: this.highScore,
        lives: this.lives,
        powerPelletActive: this.powerPelletActive,
        powerPelletBlink: this.powerPelletBlink,
        scorePopups: this.scorePopups,
        fruit: this.fruit,
        fruitsCollected: this.fruitsCollected
      };
    }
  }]);
}();
var lastTime = performance.now();
var accumulator = 0;
var input = new InputHandler();
var sound = new SoundEngine();
var game = new Game();
var canvas = document.getElementById('gameCanvas');
var renderer = new Renderer(canvas);
function gameLoop(timestamp) {
  var delta = timestamp - lastTime;
  lastTime = timestamp;
  if (delta > CONFIG.MAX_DELTA) delta = CONFIG.MAX_DELTA;
  accumulator += delta;
  while (accumulator >= CONFIG.FRAME_TIME) {
    game.update(input, sound, CONFIG.FRAME_TIME);
    input.update();
    accumulator -= CONFIG.FRAME_TIME;
  }
  renderer.render(game.getState());
  requestAnimationFrame(gameLoop);
}
requestAnimationFrame(gameLoop);
