'use strict';
function _slicedToArray(e, i) { return _iterableToArrayLimit(e, i) || _unsupportedIterableToArray(e, i) || _nonIterableRest(); }
function _nonIterableRest() { throw new TypeError("Invalid attempt to destructure non-iterable instance.\nIn order to be iterable, non-array objects must have a [Symbol.iterator]() method."); }
function _iterableToArrayLimit(r, l) { var t = null == r ? null : "undefined" != typeof Symbol && r[Symbol.iterator] || r["@@iterator"]; if (Array.isArray(r) && (null == t || t === ("undefined" != typeof Symbol && [][Symbol.iterator]) || t === []["@@iterator"])) return r; if (null != t) { var e, n, i, a, o = [], u = !0, f = !1; try { if (i = (t = t.call(r)).next, 0 === l) { if (Object(t) !== t) return; u = !1; } else for (; !(u = (e = i.call(t)).done) && (o.push(e.value), o.length !== l); u = !0); } catch (r) { f = !0, n = r; } finally { try { if (!u && null != (a = t["return"]) && (a = a.call(t), Object(a) !== a)) return; } finally { if (f) throw n; } } return o; } }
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
  LOGICAL_WIDTH: 292,
  LOGICAL_HEIGHT: 240,
  SCALE: 3,
  WIDTH: 876,
  HEIGHT: 720,
  WORLD_WIDTH: 2048,
  TERRAIN_Y: 228,
  SCANNER_Y: 12,
  SCANNER_HEIGHT: 16,
  PLAY_AREA_TOP: 28,
  PLAY_AREA_BOTTOM: 228,
  PLAYER_THRUST_ACCEL: 0.15,
  PLAYER_MAX_SPEED: 3,
  PLAYER_VERTICAL_SPEED: 2,
  PLAYER_DRAG: 0.98,
  PLAYER_WIDTH: 16,
  PLAYER_HEIGHT: 6,
  PLAYER_START_Y: 120,
  PLAYER_INVULN_TIME: 3000,
  PLAYER_BLINK_RATE: 100,
  MAX_LASERS: 4,
  LASER_SPEED: 6,
  LASER_LIFETIME: 40,
  LASER_WIDTH: 8,
  LASER_HEIGHT: 1,
  STARTING_BOMBS: 3,
  SMART_BOMB_FLASH_TIME: 300,
  HYPERSPACE_DEATH_CHANCE: 0.25,
  HYPERSPACE_DELAY: 1000,
  LANDER_SPEED: 0.8,
  LANDER_DESCENT_SPEED: 0.5,
  LANDER_ASCENT_SPEED: 0.4,
  LANDER_FIRE_INTERVAL: 2000,
  MUTANT_SPEED: 2.5,
  MUTANT_FIRE_INTERVAL: 800,
  BAITER_SPEED: 3.5,
  BAITER_FIRE_INTERVAL: 600,
  BAITER_SPAWN_DELAY: 20000,
  BOMBER_SPEED: 1.0,
  BOMBER_MINE_INTERVAL: 2000,
  MINE_LIFETIME: 10000,
  POD_SPEED: 0.5,
  SWARMER_SPEED: 2.5,
  SWARMER_FIRE_INTERVAL: 1000,
  SWARMER_COUNT_MIN: 5,
  SWARMER_COUNT_MAX: 7,
  ENEMY_BULLET_SPEED: 2,
  SCORE_LANDER: 150,
  SCORE_MUTANT: 150,
  SCORE_SWARMER: 150,
  SCORE_BAITER: 200,
  SCORE_BOMBER: 250,
  SCORE_POD: 1000,
  SCORE_RESCUE: 500,
  SCORE_DEPOSIT: 500,
  EXTRA_LIFE_SCORE: 10000,
  HUMANOID_COUNT: 10,
  HUMANOID_WALK_SPEED: 0.1,
  HUMANOID_FALL_ACCEL: 0.05,
  HUMANOID_SAFE_FALL: 35,
  WAVE_TABLE: [[15, 0, 0], [20, 3, 1], [20, 4, 3], [20, 5, 4]],
  PLANET_RESTORE_WAVE: 5,
  COLOR_BG: '#000000',
  COLOR_PLAYER: '#ffffff',
  COLOR_PLAYER_ENGINE: '#00ffff',
  COLOR_LANDER: '#00ff00',
  COLOR_MUTANT: '#cc44ff',
  COLOR_BAITER: '#ffff00',
  COLOR_BOMBER: '#ff0000',
  COLOR_POD: '#ff0000',
  COLOR_SWARMER: '#ff4400',
  COLOR_HUMANOID: '#00ff00',
  COLOR_MINE: '#ffffff',
  COLOR_LASER: '#ffffff',
  COLOR_ENEMY_BULLET: '#ffff00',
  COLOR_TERRAIN: '#bb5500',
  COLOR_TERRAIN_HIGHLIGHT: '#00cc00',
  COLOR_SCANNER_BG: '#000033',
  COLOR_TEXT: '#ffffff',
  STARTING_LIVES: 3,
  WAVE_START_DELAY: 2000,
  RESPAWN_DELAY: 2000,
  GAME_OVER_DURATION: 3000,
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
  randomRange: function randomRange(min, max) {
    return Math.random() * (max - min) + min;
  },
  lerp: function lerp(a, b, t) {
    return a + (b - a) * t;
  },
  wrapWorld: function wrapWorld(x) {
    x = x % CONFIG.WORLD_WIDTH;
    if (x < 0) x += CONFIG.WORLD_WIDTH;
    return x;
  },
  worldDistance: function worldDistance(x1, x2) {
    var dx = Math.abs(x2 - x1);
    if (dx > CONFIG.WORLD_WIDTH / 2) {
      dx = CONFIG.WORLD_WIDTH - dx;
    }
    return dx;
  },
  worldToScreen: function worldToScreen(worldX, cameraX) {
    var screenX = worldX - cameraX;
    if (screenX > CONFIG.WORLD_WIDTH / 2) {
      screenX -= CONFIG.WORLD_WIDTH;
    } else if (screenX < -CONFIG.WORLD_WIDTH / 2) {
      screenX += CONFIG.WORLD_WIDTH;
    }
    return screenX;
  },
  rectsOverlap: function rectsOverlap(ax, ay, aw, ah, bx, by, bw, bh) {
    return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
  }
};
var SPRITES = {
  PLAYER_RIGHT: [[0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0]],
  PLAYER_LEFT: [[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0], [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0], [0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0]],
  LANDER: [[0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 0, 1, 1, 0, 1, 0], [1, 0, 0, 0, 0, 0, 0, 1], [0, 0, 0, 0, 0, 0, 0, 0]],
  MUTANT: [[0, 1, 0, 0, 1, 1, 0, 0, 1, 0], [1, 0, 1, 1, 1, 1, 1, 1, 0, 1], [0, 1, 1, 0, 1, 1, 0, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 0, 1, 1, 0, 0, 1, 1, 0, 1], [0, 1, 0, 1, 0, 0, 1, 0, 1, 0], [1, 0, 0, 0, 1, 1, 0, 0, 0, 1]],
  BAITER: [[0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0], [0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0]],
  BOMBER: [[1, 1, 1, 1, 1, 1, 1, 1], [1, 0, 1, 1, 1, 1, 0, 1], [1, 1, 1, 0, 0, 1, 1, 1], [1, 1, 0, 1, 1, 0, 1, 1], [1, 1, 0, 1, 1, 0, 1, 1], [1, 1, 1, 0, 0, 1, 1, 1], [1, 0, 1, 1, 1, 1, 0, 1], [1, 1, 1, 1, 1, 1, 1, 1]],
  POD: [[0, 0, 0, 1, 1, 0, 0, 0], [0, 1, 0, 1, 1, 0, 1, 0], [0, 0, 1, 1, 1, 1, 0, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 1, 1, 1, 1, 0, 0], [0, 1, 0, 1, 1, 0, 1, 0], [0, 0, 0, 1, 1, 0, 0, 0]],
  SWARMER: [[0, 1, 1, 0], [1, 1, 1, 1], [0, 1, 1, 0], [0, 0, 1, 0]],
  HUMANOID: [[0, 1, 1, 0], [0, 1, 1, 0], [1, 1, 1, 1], [1, 1, 1, 1], [0, 1, 1, 0], [0, 1, 1, 0], [0, 1, 1, 0], [1, 0, 0, 1]],
  MINE: [[0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  EXPLOSION: [[[0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 1, 1, 1, 0, 0, 0], [0, 1, 1, 1, 1, 1, 0, 0], [0, 0, 1, 1, 1, 0, 0, 0], [0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0, 0, 0]], [[0, 0, 1, 0, 0, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [1, 0, 1, 1, 1, 1, 0, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 0, 1, 1, 1, 1, 0, 1], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 0, 0, 1, 0, 0]], [[1, 0, 0, 1, 0, 0, 1, 0], [0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 0, 1, 0, 0, 1], [1, 0, 0, 0, 0, 0, 1, 0], [0, 0, 1, 0, 0, 1, 0, 0], [0, 1, 0, 0, 1, 0, 1, 0], [1, 0, 0, 1, 0, 0, 0, 1], [0, 0, 1, 0, 0, 1, 0, 0]]],
  PLAYER_EXPLOSION: [[[0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0], [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 1, 1, 0, 0], [0, 0, 0, 1, 0, 1, 1, 0, 1, 1, 0, 1, 0, 1, 0, 1], [0, 0, 1, 0, 1, 0, 1, 1, 0, 1, 1, 0, 1, 0, 0, 0], [1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 0], [0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0]], [[0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0], [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0], [1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0], [0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0], [0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1]]],
  TERRAIN: null
};
function generateTerrain() {
  var terrain = new Uint8Array(CONFIG.WORLD_WIDTH);
  var W = CONFIG.WORLD_WIDTH;
  var TAU = Math.PI * 2;
  for (var x = 0; x < W; x++) {
    var h = Math.sin(x / W * TAU * 2) * 6 + Math.sin(x / W * TAU * 5) * 4 + Math.sin(x / W * TAU * 13) * 2 + Math.sin(x / W * TAU * 31) * 1;
    terrain[x] = Math.round(Math.max(1, h + 10));
  }
  return terrain;
}
SPRITES.TERRAIN = generateTerrain();
function terrainSurfaceY(worldX) {
  var idx = Math.floor(MathUtils.wrapWorld(worldX));
  return CONFIG.TERRAIN_Y - SPRITES.TERRAIN[idx];
}
var FONT = {
  'A': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'B': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'C': [[0, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [0, 1, 1, 1, 1]],
  'D': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'E': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 1, 1, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
  'F': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 1, 1, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
  'G': [[0, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'H': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'I': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [1, 1, 1, 1, 1]],
  'J': [[0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'K': [[1, 0, 0, 1, 0], [1, 0, 1, 0, 0], [1, 1, 0, 0, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0]],
  'L': [[1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
  'M': [[1, 0, 0, 0, 1], [1, 1, 0, 1, 1], [1, 0, 1, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'N': [[1, 0, 0, 0, 1], [1, 1, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 1], [1, 0, 0, 0, 1]],
  'O': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'P': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
  'Q': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 1, 0], [0, 1, 1, 0, 1]],
  'R': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
  'S': [[0, 1, 1, 1, 1], [1, 0, 0, 0, 0], [0, 1, 1, 1, 0], [0, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'T': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  'U': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'V': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0]],
  'W': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 1, 0, 1, 1], [1, 0, 0, 0, 1]],
  'X': [[1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 1, 0], [1, 0, 0, 0, 1]],
  'Y': [[1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  'Z': [[1, 1, 1, 1, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [1, 1, 1, 1, 1]],
  '0': [[0, 1, 1, 1, 0], [1, 0, 0, 1, 1], [1, 0, 1, 0, 1], [1, 1, 0, 0, 1], [0, 1, 1, 1, 0]],
  '1': [[0, 0, 1, 0, 0], [0, 1, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 1, 1, 0]],
  '2': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 1, 1, 0], [0, 1, 0, 0, 0], [1, 1, 1, 1, 1]],
  '3': [[1, 1, 1, 1, 0], [0, 0, 0, 0, 1], [0, 1, 1, 1, 0], [0, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  '4': [[1, 0, 0, 1, 0], [1, 0, 0, 1, 0], [1, 1, 1, 1, 1], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0]],
  '5': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [0, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  '6': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  '7': [[1, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  '8': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  '9': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  ' ': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]]
};
SPRITES.FONT = FONT;
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this.keys = {};
    this.justPressedKeys = {};
    this._prev = {};
    window.addEventListener('keydown', function (e) {
      _this.keys[e.code] = true;
      e.preventDefault();
    });
    window.addEventListener('keyup', function (e) {
      _this.keys[e.code] = false;
      e.preventDefault();
    });
  }
  return _createClass(InputHandler, [{
    key: "update",
    value: function update() {
      for (var code in this.keys) {
        this.justPressedKeys[code] = this.keys[code] && !this._prev[code];
      }
      Object.assign(this._prev, this.keys);
    }
  }, {
    key: "isDown",
    value: function isDown(code) {
      return !!this.keys[code];
    }
  }, {
    key: "justPressed",
    value: function justPressed(code) {
      return !!this.justPressedKeys[code];
    }
  }, {
    key: "reset",
    value: function reset() {
      this.keys = {};
      this.justPressedKeys = {};
      this._prev = {};
    }
  }, {
    key: "isUp",
    value: function isUp() {
      return this.isDown('ArrowUp') || this.isDown('KeyW');
    }
  }, {
    key: "isDownDir",
    value: function isDownDir() {
      return this.isDown('ArrowDown') || this.isDown('KeyS');
    }
  }, {
    key: "isThrust",
    value: function isThrust() {
      return this.isDown('ShiftLeft') || this.isDown('ShiftRight');
    }
  }, {
    key: "isReverse",
    value: function isReverse() {
      return this.isDown('KeyA') || this.isDown('ArrowLeft');
    }
  }, {
    key: "isFire",
    value: function isFire() {
      return this.isDown('Space');
    }
  }, {
    key: "justPressedFire",
    value: function justPressedFire() {
      return this.justPressed('Space');
    }
  }, {
    key: "justPressedSmartBomb",
    value: function justPressedSmartBomb() {
      return this.justPressed('KeyD') || this.justPressed('KeyZ');
    }
  }, {
    key: "justPressedHyperspace",
    value: function justPressedHyperspace() {
      return this.justPressed('KeyH');
    }
  }, {
    key: "justPressedStart",
    value: function justPressedStart() {
      return this.justPressed('Enter');
    }
  }, {
    key: "justPressedReverse",
    value: function justPressedReverse() {
      return this.justPressed('KeyA') || this.justPressed('ArrowLeft');
    }
  }]);
}();
var SoundEngine = function () {
  function SoundEngine() {
    _classCallCheck(this, SoundEngine);
    this.ctx = null;
    this.thrustNode = null;
    this.thrustGain = null;
  }
  return _createClass(SoundEngine, [{
    key: "init",
    value: function init() {
      if (this.ctx) return;
      this.ctx = new (window.AudioContext || window.webkitAudioContext)();
    }
  }, {
    key: "_tone",
    value: function _tone(type, freq, duration) {
      var volume = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : 0.3;
      this.init();
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(freq, this.ctx.currentTime);
      gain.gain.setValueAtTime(volume, this.ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + duration);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(this.ctx.currentTime);
      osc.stop(this.ctx.currentTime + duration);
      return {
        osc: osc,
        gain: gain
      };
    }
  }, {
    key: "_noise",
    value: function _noise(duration, freq) {
      var volume = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : 0.3;
      this.init();
      var bufferSize = this.ctx.sampleRate * duration;
      var buffer = this.ctx.createBuffer(1, bufferSize, this.ctx.sampleRate);
      var data = buffer.getChannelData(0);
      for (var i = 0; i < bufferSize; i++) {
        data[i] = Math.random() * 2 - 1;
      }
      var source = this.ctx.createBufferSource();
      source.buffer = buffer;
      var filter = this.ctx.createBiquadFilter();
      filter.type = 'bandpass';
      filter.frequency.setValueAtTime(freq, this.ctx.currentTime);
      filter.Q.setValueAtTime(1, this.ctx.currentTime);
      var gain = this.ctx.createGain();
      gain.gain.setValueAtTime(volume, this.ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + duration);
      source.connect(filter);
      filter.connect(gain);
      gain.connect(this.ctx.destination);
      source.start(this.ctx.currentTime);
      source.stop(this.ctx.currentTime + duration);
      return {
        source: source,
        filter: filter,
        gain: gain
      };
    }
  }, {
    key: "laser",
    value: function laser() {
      this.init();
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(2000, this.ctx.currentTime);
      osc.frequency.exponentialRampToValueAtTime(200, this.ctx.currentTime + 0.08);
      gain.gain.setValueAtTime(0.3, this.ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + 0.08);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(this.ctx.currentTime);
      osc.stop(this.ctx.currentTime + 0.08);
    }
  }, {
    key: "explosion",
    value: function explosion() {
      this._noise(0.15, 200, 0.3);
    }
  }, {
    key: "bigExplosion",
    value: function bigExplosion() {
      this._noise(0.3, 100, 0.4);
    }
  }, {
    key: "smartBomb",
    value: function smartBomb() {
      this.init();
      var t = this.ctx.currentTime;
      var bufferSize = this.ctx.sampleRate * 0.5;
      var buffer = this.ctx.createBuffer(1, bufferSize, this.ctx.sampleRate);
      var data = buffer.getChannelData(0);
      for (var i = 0; i < bufferSize; i++) {
        data[i] = Math.random() * 2 - 1;
      }
      var noiseSource = this.ctx.createBufferSource();
      noiseSource.buffer = buffer;
      var noiseFilter = this.ctx.createBiquadFilter();
      noiseFilter.type = 'bandpass';
      noiseFilter.frequency.setValueAtTime(200, t);
      noiseFilter.frequency.exponentialRampToValueAtTime(4000, t + 0.25);
      noiseFilter.frequency.exponentialRampToValueAtTime(200, t + 0.5);
      var noiseGain = this.ctx.createGain();
      noiseGain.gain.setValueAtTime(0.4, t);
      noiseGain.gain.exponentialRampToValueAtTime(0.001, t + 0.5);
      noiseSource.connect(noiseFilter);
      noiseFilter.connect(noiseGain);
      noiseGain.connect(this.ctx.destination);
      noiseSource.start(t);
      noiseSource.stop(t + 0.5);
      var osc = this.ctx.createOscillator();
      var oscGain = this.ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(100, t);
      osc.frequency.exponentialRampToValueAtTime(2000, t + 0.25);
      osc.frequency.exponentialRampToValueAtTime(100, t + 0.5);
      oscGain.gain.setValueAtTime(0.3, t);
      oscGain.gain.exponentialRampToValueAtTime(0.001, t + 0.5);
      osc.connect(oscGain);
      oscGain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 0.5);
    }
  }, {
    key: "hyperspace",
    value: function hyperspace() {
      this.init();
      var t = this.ctx.currentTime;
      this._noise(0.3, 400, 0.25);
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(800, t);
      osc.frequency.exponentialRampToValueAtTime(200, t + 0.3);
      gain.gain.setValueAtTime(0.3, t);
      gain.gain.exponentialRampToValueAtTime(0.001, t + 0.3);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 0.3);
    }
  }, {
    key: "humanoidCaptured",
    value: function humanoidCaptured() {
      this.init();
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(300, t);
      for (var i = 0; i < 8; i++) {
        var time = t + i * 0.05;
        var freq = 300 + i * 112.5 + (i % 2 === 0 ? 50 : -50);
        osc.frequency.setValueAtTime(Math.max(freq, 10), time);
      }
      osc.frequency.setValueAtTime(1200, t + 0.4);
      gain.gain.setValueAtTime(0.3, t);
      gain.gain.exponentialRampToValueAtTime(0.001, t + 0.4);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 0.4);
    }
  }, {
    key: "humanoidSaved",
    value: function humanoidSaved() {
      var _this2 = this;
      this.init();
      var t = this.ctx.currentTime;
      var notes = [523.25, 659.25, 783.99];
      notes.forEach(function (freq, i) {
        var osc = _this2.ctx.createOscillator();
        var gain = _this2.ctx.createGain();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(freq, t + i * 0.2);
        gain.gain.setValueAtTime(0.001, t);
        gain.gain.setValueAtTime(0.3, t + i * 0.2);
        gain.gain.exponentialRampToValueAtTime(0.001, t + i * 0.2 + 0.2);
        osc.connect(gain);
        gain.connect(_this2.ctx.destination);
        osc.start(t + i * 0.2);
        osc.stop(t + i * 0.2 + 0.2);
      });
    }
  }, {
    key: "humanoidFalling",
    value: function humanoidFalling() {
      this.init();
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(600, t);
      osc.frequency.exponentialRampToValueAtTime(100, t + 0.8);
      gain.gain.setValueAtTime(0.3, t);
      gain.gain.exponentialRampToValueAtTime(0.001, t + 0.8);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 0.8);
    }
  }, {
    key: "planetExplode",
    value: function planetExplode() {
      this.init();
      var t = this.ctx.currentTime;
      var bufferSize = this.ctx.sampleRate * 2;
      var buffer = this.ctx.createBuffer(1, bufferSize, this.ctx.sampleRate);
      var data = buffer.getChannelData(0);
      for (var i = 0; i < bufferSize; i++) {
        data[i] = Math.random() * 2 - 1;
      }
      var noiseSource = this.ctx.createBufferSource();
      noiseSource.buffer = buffer;
      var noiseFilter = this.ctx.createBiquadFilter();
      noiseFilter.type = 'lowpass';
      noiseFilter.frequency.setValueAtTime(1000, t);
      noiseFilter.frequency.exponentialRampToValueAtTime(50, t + 2);
      var noiseGain = this.ctx.createGain();
      noiseGain.gain.setValueAtTime(0.5, t);
      noiseGain.gain.exponentialRampToValueAtTime(0.001, t + 2);
      noiseSource.connect(noiseFilter);
      noiseFilter.connect(noiseGain);
      noiseGain.connect(this.ctx.destination);
      noiseSource.start(t);
      noiseSource.stop(t + 2);
      var osc = this.ctx.createOscillator();
      var oscGain = this.ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(80, t);
      osc.frequency.exponentialRampToValueAtTime(20, t + 2);
      oscGain.gain.setValueAtTime(0.3, t);
      oscGain.gain.exponentialRampToValueAtTime(0.001, t + 2);
      osc.connect(oscGain);
      oscGain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 2);
    }
  }, {
    key: "mutantTransform",
    value: function mutantTransform() {
      this.init();
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(100, t);
      osc.frequency.exponentialRampToValueAtTime(2000, t + 0.3);
      gain.gain.setValueAtTime(0.25, t);
      gain.gain.exponentialRampToValueAtTime(0.001, t + 0.3);
      var shaper = this.ctx.createWaveShaper();
      var curve = new Float32Array(256);
      for (var i = 0; i < 256; i++) {
        var x = i / 128 - 1;
        curve[i] = (Math.PI + 3) * x / (Math.PI + 3 * Math.abs(x));
      }
      shaper.curve = curve;
      osc.connect(shaper);
      shaper.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 0.3);
    }
  }, {
    key: "waveStart",
    value: function waveStart() {
      var _this3 = this;
      this.init();
      var t = this.ctx.currentTime;
      var notes = [392, 523.25, 659.25];
      notes.forEach(function (freq, i) {
        var osc = _this3.ctx.createOscillator();
        var gain = _this3.ctx.createGain();
        osc.type = 'square';
        osc.frequency.setValueAtTime(freq, t + i * 0.15);
        gain.gain.setValueAtTime(0.001, t);
        gain.gain.setValueAtTime(0.25, t + i * 0.15);
        gain.gain.exponentialRampToValueAtTime(0.001, t + i * 0.15 + 0.15);
        osc.connect(gain);
        gain.connect(_this3.ctx.destination);
        osc.start(t + i * 0.15);
        osc.stop(t + i * 0.15 + 0.15);
      });
    }
  }, {
    key: "extraLife",
    value: function extraLife() {
      var _this4 = this;
      this.init();
      var t = this.ctx.currentTime;
      var notes = [523.25, 659.25, 783.99, 1046.5];
      notes.forEach(function (freq, i) {
        var osc = _this4.ctx.createOscillator();
        var gain = _this4.ctx.createGain();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(freq, t + i * 0.08);
        gain.gain.setValueAtTime(0.001, t);
        gain.gain.setValueAtTime(0.3, t + i * 0.08);
        gain.gain.exponentialRampToValueAtTime(0.001, t + i * 0.08 + 0.1);
        osc.connect(gain);
        gain.connect(_this4.ctx.destination);
        osc.start(t + i * 0.08);
        osc.stop(t + i * 0.08 + 0.1);
      });
    }
  }, {
    key: "thrust",
    value: function thrust(on) {
      this.init();
      var t = this.ctx.currentTime;
      if (on) {
        if (!this.thrustNode) {
          var bufferSize = this.ctx.sampleRate * 2;
          var buffer = this.ctx.createBuffer(1, bufferSize, this.ctx.sampleRate);
          var data = buffer.getChannelData(0);
          for (var i = 0; i < bufferSize; i++) {
            data[i] = Math.random() * 2 - 1;
          }
          this.thrustNode = this.ctx.createBufferSource();
          this.thrustNode.buffer = buffer;
          this.thrustNode.loop = true;
          var filter = this.ctx.createBiquadFilter();
          filter.type = 'bandpass';
          filter.frequency.setValueAtTime(150, t);
          filter.Q.setValueAtTime(2, t);
          this.thrustGain = this.ctx.createGain();
          this.thrustGain.gain.setValueAtTime(0.001, t);
          this.thrustNode.connect(filter);
          filter.connect(this.thrustGain);
          this.thrustGain.connect(this.ctx.destination);
          this.thrustNode.start(t);
        }
        this.thrustGain.gain.cancelScheduledValues(t);
        this.thrustGain.gain.setValueAtTime(this.thrustGain.gain.value || 0.001, t);
        this.thrustGain.gain.exponentialRampToValueAtTime(0.2, t + 0.05);
      } else {
        if (this.thrustGain) {
          this.thrustGain.gain.cancelScheduledValues(t);
          this.thrustGain.gain.setValueAtTime(this.thrustGain.gain.value || 0.2, t);
          this.thrustGain.gain.exponentialRampToValueAtTime(0.001, t + 0.1);
        }
      }
    }
  }]);
}();
var Player = function () {
  function Player() {
    _classCallCheck(this, Player);
    this.x = CONFIG.WORLD_WIDTH / 2;
    this.y = CONFIG.PLAYER_START_Y;
    this.vx = 0;
    this.vy = 0;
    this.facing = 1;
    this.alive = true;
    this.invulnerable = false;
    this.invulnTimer = 0;
    this.thrustActive = false;
    this.carriedHumanoid = null;
  }
  return _createClass(Player, [{
    key: "update",
    value: function update(input) {
      if (input.isDown('ArrowUp') || input.isDown('KeyW')) {
        this.vy = -CONFIG.PLAYER_VERTICAL_SPEED;
      } else if (input.isDown('ArrowDown') || input.isDown('KeyS')) {
        this.vy = CONFIG.PLAYER_VERTICAL_SPEED;
      } else {
        this.vy = 0;
      }
      this.thrustActive = false;
      if (input.isDown('ArrowRight')) {
        this.facing = 1;
        this.thrustActive = true;
        this.vx += CONFIG.PLAYER_THRUST_ACCEL;
      } else if (input.isDown('ArrowLeft')) {
        this.facing = -1;
        this.thrustActive = true;
        this.vx -= CONFIG.PLAYER_THRUST_ACCEL;
      } else if (input.isDown('ShiftLeft') || input.isDown('ShiftRight')) {
        this.thrustActive = true;
        this.vx += this.facing * CONFIG.PLAYER_THRUST_ACCEL;
      }
      this.vx *= CONFIG.PLAYER_DRAG;
      this.vx = MathUtils.clamp(this.vx, -CONFIG.PLAYER_MAX_SPEED, CONFIG.PLAYER_MAX_SPEED);
      if (input.justPressed('KeyA')) {
        this.facing = -this.facing;
      }
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.y = MathUtils.clamp(this.y + this.vy, CONFIG.PLAY_AREA_TOP, terrainSurfaceY(this.x) - CONFIG.PLAYER_HEIGHT);
      if (this.invulnerable) {
        this.invulnTimer -= CONFIG.FRAME_TIME;
        if (this.invulnTimer <= 0) this.invulnerable = false;
      }
      if (this.carriedHumanoid) {
        this.carriedHumanoid.x = this.x;
        this.carriedHumanoid.y = this.y + CONFIG.PLAYER_HEIGHT;
      }
    }
  }, {
    key: "fire",
    value: function fire(activeLaserCount) {
      if (activeLaserCount >= CONFIG.MAX_LASERS) return null;
      return new Laser(this.x + (this.facing === 1 ? CONFIG.PLAYER_WIDTH : 0), this.y + Math.floor(CONFIG.PLAYER_HEIGHT / 2), this.facing);
    }
  }, {
    key: "catchHumanoid",
    value: function catchHumanoid(humanoid) {
      this.carriedHumanoid = humanoid;
      humanoid.state = 'carried';
      humanoid.captor = null;
    }
  }, {
    key: "depositHumanoid",
    value: function depositHumanoid(terrain) {
      if (!this.carriedHumanoid) return false;
      var terrainIdx = Math.floor(this.x) % CONFIG.WORLD_WIDTH;
      var terrainHeight = terrain[terrainIdx < 0 ? terrainIdx + CONFIG.WORLD_WIDTH : terrainIdx];
      var surfaceY = CONFIG.TERRAIN_Y - terrainHeight;
      if (this.y > surfaceY - 20) {
        this.carriedHumanoid.x = this.x;
        this.carriedHumanoid.y = surfaceY - 8;
        this.carriedHumanoid.state = 'walking';
        this.carriedHumanoid.fallVy = 0;
        this.carriedHumanoid = null;
        return true;
      }
      return false;
    }
  }, {
    key: "die",
    value: function die() {
      this.alive = false;
      this.carriedHumanoid = null;
    }
  }, {
    key: "respawn",
    value: function respawn() {
      this.alive = true;
      this.x = CONFIG.WORLD_WIDTH / 2;
      this.y = CONFIG.PLAYER_START_Y;
      this.vx = 0;
      this.vy = 0;
      this.facing = 1;
      this.invulnerable = true;
      this.invulnTimer = CONFIG.PLAYER_INVULN_TIME;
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
var Laser = function () {
  function Laser(x, y, dir) {
    _classCallCheck(this, Laser);
    this.x = x;
    this.y = y;
    this.vx = dir * CONFIG.LASER_SPEED;
    this.alive = true;
    this.lifetime = CONFIG.LASER_LIFETIME;
  }
  return _createClass(Laser, [{
    key: "update",
    value: function update() {
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.lifetime--;
      if (this.lifetime <= 0) this.alive = false;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: CONFIG.LASER_WIDTH,
        h: CONFIG.LASER_HEIGHT
      };
    }
  }]);
}();
var Lander = function () {
  function Lander(x, y, targetHumanoid) {
    _classCallCheck(this, Lander);
    this.x = x;
    this.y = y;
    this.vx = (Math.random() - 0.5) * CONFIG.LANDER_SPEED * 2;
    this.vy = 0;
    this.alive = true;
    this.state = 'seeking';
    this.targetHumanoid = targetHumanoid;
    this.carriedHumanoid = null;
    this.fireTimer = CONFIG.LANDER_FIRE_INTERVAL * (0.5 + Math.random());
  }
  return _createClass(Lander, [{
    key: "update",
    value: function update(playerX, playerY) {
      this.fireTimer -= CONFIG.FRAME_TIME;
      switch (this.state) {
        case 'seeking':
          if (this.targetHumanoid && this.targetHumanoid.alive && this.targetHumanoid.state === 'walking') {
            var rawDx = this.targetHumanoid.x - this.x;
            var dx = rawDx;
            if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
              dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
            }
            if (dx > 0) {
              this.vx += 0.02;
            } else {
              this.vx -= 0.02;
            }
            this.vx = MathUtils.clamp(this.vx, -CONFIG.LANDER_SPEED, CONFIG.LANDER_SPEED);
            if (Math.abs(MathUtils.worldDistance(this.x, this.targetHumanoid.x)) < 20) {
              this.state = 'descending';
              this.vx *= 0.3;
            }
          } else {
            this.vx += (Math.random() - 0.5) * 0.1;
            this.vx = MathUtils.clamp(this.vx, -CONFIG.LANDER_SPEED, CONFIG.LANDER_SPEED);
            this.vy += (Math.random() - 0.5) * 0.05;
            this.vy = MathUtils.clamp(this.vy, -0.3, 0.3);
          }
          break;
        case 'descending':
          this.vy = CONFIG.LANDER_DESCENT_SPEED;
          if (this.targetHumanoid && this.targetHumanoid.alive && this.targetHumanoid.state === 'walking') {
            if (Math.abs(this.y - this.targetHumanoid.y) < 10 && Math.abs(MathUtils.worldDistance(this.x, this.targetHumanoid.x)) < 12) {
              this.state = 'capturing';
            }
          } else {
            this.state = 'seeking';
            this.vy = 0;
          }
          break;
        case 'capturing':
          this.carriedHumanoid = this.targetHumanoid;
          this.carriedHumanoid.state = 'captured';
          this.carriedHumanoid.captor = this;
          this.vy = 0;
          this.state = 'ascending';
          break;
        case 'ascending':
          this.vy = -CONFIG.LANDER_ASCENT_SPEED;
          if (this.carriedHumanoid) {
            this.carriedHumanoid.x = this.x;
            this.carriedHumanoid.y = this.y + 8;
          }
          if (this.y <= CONFIG.PLAY_AREA_TOP) {
            this.state = 'mutating';
            if (this.carriedHumanoid) {
              this.carriedHumanoid.alive = false;
              this.carriedHumanoid = null;
            }
          }
          break;
        case 'mutating':
          break;
      }
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.y = MathUtils.clamp(this.y + this.vy, CONFIG.PLAY_AREA_TOP, terrainSurfaceY(this.x) - 8);
    }
  }, {
    key: "fire",
    value: function fire(playerX, playerY) {
      if (this.fireTimer > 0) return null;
      this.fireTimer = CONFIG.LANDER_FIRE_INTERVAL * (0.5 + Math.random());
      var dx = playerX - this.x;
      if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
        dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
      }
      var dy = playerY - this.y;
      var dist = Math.sqrt(dx * dx + dy * dy) || 1;
      return new Bullet(this.x, this.y, dx / dist * CONFIG.ENEMY_BULLET_SPEED, dy / dist * CONFIG.ENEMY_BULLET_SPEED);
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 8,
        h: 8
      };
    }
  }]);
}();
var Mutant = function () {
  function Mutant(x, y) {
    _classCallCheck(this, Mutant);
    this.x = x;
    this.y = y;
    this.vx = (Math.random() - 0.5) * CONFIG.MUTANT_SPEED;
    this.vy = (Math.random() - 0.5) * CONFIG.MUTANT_SPEED;
    this.alive = true;
    this.fireTimer = CONFIG.MUTANT_FIRE_INTERVAL * (0.5 + Math.random());
  }
  return _createClass(Mutant, [{
    key: "update",
    value: function update(playerX, playerY) {
      this.fireTimer -= CONFIG.FRAME_TIME;
      var dx = playerX - this.x;
      if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
        dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
      }
      var dy = playerY - this.y;
      this.vx += (dx > 0 ? 0.08 : -0.08) + (Math.random() - 0.5) * 0.1;
      this.vy += (dy > 0 ? 0.06 : -0.06) + (Math.random() - 0.5) * 0.08;
      this.vx = MathUtils.clamp(this.vx, -CONFIG.MUTANT_SPEED, CONFIG.MUTANT_SPEED);
      this.vy = MathUtils.clamp(this.vy, -CONFIG.MUTANT_SPEED, CONFIG.MUTANT_SPEED);
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.y = MathUtils.clamp(this.y + this.vy, CONFIG.PLAY_AREA_TOP, terrainSurfaceY(this.x) - 8);
    }
  }, {
    key: "fire",
    value: function fire(playerX, playerY) {
      if (this.fireTimer > 0) return null;
      this.fireTimer = CONFIG.MUTANT_FIRE_INTERVAL * (0.5 + Math.random());
      var dx = playerX - this.x;
      if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
        dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
      }
      var dy = playerY - this.y;
      var dist = Math.sqrt(dx * dx + dy * dy) || 1;
      var spread = (Math.random() - 0.5) * 0.3;
      return new Bullet(this.x, this.y, dx / dist * CONFIG.ENEMY_BULLET_SPEED + spread, dy / dist * CONFIG.ENEMY_BULLET_SPEED + spread);
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 10,
        h: 8
      };
    }
  }]);
}();
var Baiter = function () {
  function Baiter(x, y) {
    _classCallCheck(this, Baiter);
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
    this.alive = true;
    this.fireTimer = CONFIG.BAITER_FIRE_INTERVAL * (0.5 + Math.random());
  }
  return _createClass(Baiter, [{
    key: "update",
    value: function update(playerX, playerY) {
      this.fireTimer -= CONFIG.FRAME_TIME;
      var dx = playerX - this.x;
      if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
        dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
      }
      var dy = playerY - this.y;
      var dist = Math.sqrt(dx * dx + dy * dy) || 1;
      this.vx += dx / dist * 0.15;
      this.vy += dy / dist * 0.12;
      var speed = Math.sqrt(this.vx * this.vx + this.vy * this.vy);
      if (speed > CONFIG.BAITER_SPEED) {
        this.vx = this.vx / speed * CONFIG.BAITER_SPEED;
        this.vy = this.vy / speed * CONFIG.BAITER_SPEED;
      }
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.y = MathUtils.clamp(this.y + this.vy, CONFIG.PLAY_AREA_TOP, terrainSurfaceY(this.x) - 8);
    }
  }, {
    key: "fire",
    value: function fire(playerX, playerY) {
      if (this.fireTimer > 0) return null;
      this.fireTimer = CONFIG.BAITER_FIRE_INTERVAL * (0.5 + Math.random());
      var dx = playerX - this.x;
      if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
        dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
      }
      var dy = playerY - this.y;
      var dist = Math.sqrt(dx * dx + dy * dy) || 1;
      return new Bullet(this.x, this.y, dx / dist * CONFIG.ENEMY_BULLET_SPEED * 1.5, dy / dist * CONFIG.ENEMY_BULLET_SPEED * 1.5);
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 12,
        h: 5
      };
    }
  }]);
}();
var Bomber = function () {
  function Bomber(x, y) {
    _classCallCheck(this, Bomber);
    this.x = x;
    this.y = y;
    this.baseY = y;
    this.vx = (Math.random() < 0.5 ? -1 : 1) * CONFIG.BOMBER_SPEED;
    this.alive = true;
    this.sinePhase = Math.random() * Math.PI * 2;
    this.mineTimer = CONFIG.BOMBER_MINE_INTERVAL * (0.5 + Math.random());
  }
  return _createClass(Bomber, [{
    key: "update",
    value: function update() {
      this.mineTimer -= CONFIG.FRAME_TIME;
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.sinePhase += 0.05;
      this.y = MathUtils.clamp(this.baseY + Math.sin(this.sinePhase) * 30, CONFIG.PLAY_AREA_TOP, terrainSurfaceY(this.x) - 8);
    }
  }, {
    key: "dropMine",
    value: function dropMine() {
      if (this.mineTimer > 0) return null;
      this.mineTimer = CONFIG.BOMBER_MINE_INTERVAL * (0.5 + Math.random());
      return new Mine(this.x, this.y);
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 8,
        h: 8
      };
    }
  }]);
}();
var Mine = function () {
  function Mine(x, y) {
    _classCallCheck(this, Mine);
    this.x = x;
    this.y = y;
    this.alive = true;
    this.lifetime = CONFIG.MINE_LIFETIME;
  }
  return _createClass(Mine, [{
    key: "update",
    value: function update() {
      this.lifetime -= CONFIG.FRAME_TIME;
      if (this.lifetime <= 0) this.alive = false;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 5,
        h: 5
      };
    }
  }]);
}();
var Pod = function () {
  function Pod(x, y) {
    _classCallCheck(this, Pod);
    this.x = x;
    this.y = y;
    this.vx = (Math.random() - 0.5) * CONFIG.POD_SPEED * 2;
    this.vy = (Math.random() - 0.5) * CONFIG.POD_SPEED * 2;
    this.alive = true;
  }
  return _createClass(Pod, [{
    key: "update",
    value: function update() {
      this.vx += (Math.random() - 0.5) * 0.02;
      this.vy += (Math.random() - 0.5) * 0.02;
      this.vx = MathUtils.clamp(this.vx, -CONFIG.POD_SPEED, CONFIG.POD_SPEED);
      this.vy = MathUtils.clamp(this.vy, -CONFIG.POD_SPEED, CONFIG.POD_SPEED);
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.y = MathUtils.clamp(this.y + this.vy, CONFIG.PLAY_AREA_TOP, terrainSurfaceY(this.x) - 8);
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 8,
        h: 8
      };
    }
  }]);
}();
var Swarmer = function () {
  function Swarmer(x, y) {
    _classCallCheck(this, Swarmer);
    this.x = x;
    this.y = y;
    this.vx = (Math.random() - 0.5) * CONFIG.SWARMER_SPEED;
    this.vy = (Math.random() - 0.5) * CONFIG.SWARMER_SPEED;
    this.alive = true;
    this.fireTimer = CONFIG.SWARMER_FIRE_INTERVAL * (0.5 + Math.random());
  }
  return _createClass(Swarmer, [{
    key: "update",
    value: function update(playerX, playerY) {
      this.fireTimer -= CONFIG.FRAME_TIME;
      var dx = playerX - this.x;
      if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
        dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
      }
      var dy = playerY - this.y;
      this.vx += (dx > 0 ? 0.1 : -0.1) + (Math.random() - 0.5) * 0.15;
      this.vy += (dy > 0 ? 0.08 : -0.08) + (Math.random() - 0.5) * 0.12;
      this.vx = MathUtils.clamp(this.vx, -CONFIG.SWARMER_SPEED, CONFIG.SWARMER_SPEED);
      this.vy = MathUtils.clamp(this.vy, -CONFIG.SWARMER_SPEED, CONFIG.SWARMER_SPEED);
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.y = MathUtils.clamp(this.y + this.vy, CONFIG.PLAY_AREA_TOP, terrainSurfaceY(this.x) - 8);
    }
  }, {
    key: "fire",
    value: function fire(playerX, playerY) {
      if (this.fireTimer > 0) return null;
      this.fireTimer = CONFIG.SWARMER_FIRE_INTERVAL * (0.5 + Math.random());
      var dx = playerX - this.x;
      if (Math.abs(dx) > CONFIG.WORLD_WIDTH / 2) {
        dx = dx > 0 ? dx - CONFIG.WORLD_WIDTH : dx + CONFIG.WORLD_WIDTH;
      }
      var dy = playerY - this.y;
      var dist = Math.sqrt(dx * dx + dy * dy) || 1;
      return new Bullet(this.x, this.y, dx / dist * CONFIG.ENEMY_BULLET_SPEED, dy / dist * CONFIG.ENEMY_BULLET_SPEED);
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 4,
        h: 4
      };
    }
  }]);
}();
var Humanoid = function () {
  function Humanoid(x, terrain) {
    _classCallCheck(this, Humanoid);
    this.x = x;
    var idx = Math.floor(x) % CONFIG.WORLD_WIDTH;
    var h = terrain[idx < 0 ? idx + CONFIG.WORLD_WIDTH : idx];
    this.y = CONFIG.TERRAIN_Y - h - 8;
    this.alive = true;
    this.state = 'walking';
    this.captor = null;
    this.fallVy = 0;
    this.walkDir = Math.random() < 0.5 ? -1 : 1;
    this.fallStartY = 0;
  }
  return _createClass(Humanoid, [{
    key: "update",
    value: function update(terrain) {
      switch (this.state) {
        case 'walking':
          this.x = MathUtils.wrapWorld(this.x + this.walkDir * CONFIG.HUMANOID_WALK_SPEED);
          var idx = Math.floor(this.x) % CONFIG.WORLD_WIDTH;
          var h = terrain[idx < 0 ? idx + CONFIG.WORLD_WIDTH : idx];
          this.y = CONFIG.TERRAIN_Y - h - 8;
          if (Math.random() < 0.005) this.walkDir = -this.walkDir;
          break;
        case 'captured':
          break;
        case 'falling':
          this.fallVy += CONFIG.HUMANOID_FALL_ACCEL;
          this.y += this.fallVy;
          var fi = Math.floor(this.x) % CONFIG.WORLD_WIDTH;
          var th = terrain[fi < 0 ? fi + CONFIG.WORLD_WIDTH : fi];
          var surfaceY = CONFIG.TERRAIN_Y - th - 8;
          if (this.y >= surfaceY) {
            this.y = surfaceY;
            var fallDistance = this.y - this.fallStartY;
            if (fallDistance > CONFIG.HUMANOID_SAFE_FALL) {
              this.alive = false;
            } else {
              this.state = 'walking';
              this.fallVy = 0;
            }
          }
          break;
        case 'carried':
          break;
      }
    }
  }, {
    key: "release",
    value: function release() {
      this.state = 'falling';
      this.fallVy = 0;
      this.fallStartY = this.y;
      this.captor = null;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 4,
        h: 8
      };
    }
  }]);
}();
var Bullet = function () {
  function Bullet(x, y, vx, vy) {
    _classCallCheck(this, Bullet);
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.alive = true;
    this.lifetime = 180;
  }
  return _createClass(Bullet, [{
    key: "update",
    value: function update() {
      this.x = MathUtils.wrapWorld(this.x + this.vx);
      this.y += this.vy;
      if (this.y < 0 || this.y > CONFIG.LOGICAL_HEIGHT) this.alive = false;
      this.lifetime--;
      if (this.lifetime <= 0) this.alive = false;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: 2,
        h: 2
      };
    }
  }]);
}();
var Particle = function () {
  function Particle(x, y, vx, vy, color, life) {
    _classCallCheck(this, Particle);
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.color = color;
    this.life = life;
    this.maxLife = life;
  }
  return _createClass(Particle, [{
    key: "update",
    value: function update() {
      this.x += this.vx;
      this.y += this.vy;
      this.life -= CONFIG.FRAME_TIME;
      return this.life > 0;
    }
  }]);
}();
var CollisionSystem = {
  _screenX: function _screenX(worldX, cameraX) {
    return MathUtils.worldToScreen(worldX, cameraX);
  },
  _isOnScreen: function _isOnScreen(screenX, margin) {
    return screenX >= -margin && screenX < CONFIG.LOGICAL_WIDTH + margin;
  },
  _checkOverlap: function _checkOverlap(ax, ay, aw, ah, bx, by, bw, bh, cameraX) {
    var asx = this._screenX(ax, cameraX);
    var bsx = this._screenX(bx, cameraX);
    if (!this._isOnScreen(asx, 40) && !this._isOnScreen(bsx, 40)) return false;
    return MathUtils.rectsOverlap(asx, ay, aw, ah, bsx, by, bw, bh);
  },
  checkLaserEnemies: function checkLaserEnemies(lasers, landers, mutants, baiters, bombers, pods, swarmers, cameraX) {
    var hits = [];
    var enemyGroups = [{
      list: landers,
      type: 'lander',
      score: CONFIG.SCORE_LANDER,
      color: CONFIG.COLOR_LANDER
    }, {
      list: mutants,
      type: 'mutant',
      score: CONFIG.SCORE_MUTANT,
      color: CONFIG.COLOR_MUTANT
    }, {
      list: baiters,
      type: 'baiter',
      score: CONFIG.SCORE_BAITER,
      color: CONFIG.COLOR_BAITER
    }, {
      list: bombers,
      type: 'bomber',
      score: CONFIG.SCORE_BOMBER,
      color: CONFIG.COLOR_BOMBER
    }, {
      list: pods,
      type: 'pod',
      score: CONFIG.SCORE_POD,
      color: CONFIG.COLOR_POD
    }, {
      list: swarmers,
      type: 'swarmer',
      score: CONFIG.SCORE_SWARMER,
      color: CONFIG.COLOR_SWARMER
    }];
    var _iterator = _createForOfIteratorHelper(lasers),
      _step;
    try {
      for (_iterator.s(); !(_step = _iterator.n()).done;) {
        var laser = _step.value;
        if (!laser.alive) continue;
        var lr = laser.getRect();
        var laserHit = false;
        var _iterator2 = _createForOfIteratorHelper(enemyGroups),
          _step2;
        try {
          for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
            var group = _step2.value;
            if (laserHit) break;
            var _iterator3 = _createForOfIteratorHelper(group.list),
              _step3;
            try {
              for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
                var enemy = _step3.value;
                if (!enemy.alive) continue;
                var er = enemy.getRect();
                if (this._checkOverlap(lr.x, lr.y, lr.w, lr.h, er.x, er.y, er.w, er.h, cameraX)) {
                  hits.push({
                    type: group.type,
                    enemy: enemy,
                    laser: laser,
                    score: group.score,
                    color: group.color
                  });
                  laser.alive = false;
                  laserHit = true;
                  break;
                }
              }
            } catch (err) {
              _iterator3.e(err);
            } finally {
              _iterator3.f();
            }
          }
        } catch (err) {
          _iterator2.e(err);
        } finally {
          _iterator2.f();
        }
      }
    } catch (err) {
      _iterator.e(err);
    } finally {
      _iterator.f();
    }
    return hits;
  },
  checkPlayerCollisions: function checkPlayerCollisions(player, landers, mutants, baiters, bombers, mines, pods, swarmers, enemyBullets, cameraX) {
    if (!player.alive || player.invulnerable) return false;
    var pr = player.getRect();
    var enemyLists = [landers, mutants, baiters, bombers, mines, pods, swarmers];
    for (var _i = 0, _enemyLists = enemyLists; _i < _enemyLists.length; _i++) {
      var list = _enemyLists[_i];
      var _iterator4 = _createForOfIteratorHelper(list),
        _step4;
      try {
        for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
          var enemy = _step4.value;
          if (!enemy.alive) continue;
          var er = enemy.getRect();
          if (this._checkOverlap(pr.x, pr.y, pr.w, pr.h, er.x, er.y, er.w, er.h, cameraX)) {
            return true;
          }
        }
      } catch (err) {
        _iterator4.e(err);
      } finally {
        _iterator4.f();
      }
    }
    var _iterator5 = _createForOfIteratorHelper(enemyBullets),
      _step5;
    try {
      for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
        var bullet = _step5.value;
        if (!bullet.alive) continue;
        var br = bullet.getRect();
        if (this._checkOverlap(pr.x, pr.y, pr.w, pr.h, br.x, br.y, br.w, br.h, cameraX)) {
          return true;
        }
      }
    } catch (err) {
      _iterator5.e(err);
    } finally {
      _iterator5.f();
    }
    return false;
  },
  checkPlayerHumanoid: function checkPlayerHumanoid(player, humanoids, cameraX) {
    if (!player.alive) return null;
    if (player.carriedHumanoid) return null;
    var pr = player.getRect();
    var _iterator6 = _createForOfIteratorHelper(humanoids),
      _step6;
    try {
      for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
        var h = _step6.value;
        if (!h.alive || h.state !== 'falling') continue;
        var hr = h.getRect();
        if (this._checkOverlap(pr.x, pr.y, pr.w, pr.h, hr.x, hr.y, hr.w, hr.h, cameraX)) {
          return h;
        }
      }
    } catch (err) {
      _iterator6.e(err);
    } finally {
      _iterator6.f();
    }
    return null;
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
    key: "drawSprite",
    value: function drawSprite(sprite, screenX, screenY, color) {
      this.ctx.fillStyle = color;
      for (var row = 0; row < sprite.length; row++) {
        for (var col = 0; col < sprite[row].length; col++) {
          if (sprite[row][col]) {
            this.ctx.fillRect(Math.round(screenX + col), Math.round(screenY + row), 1, 1);
          }
        }
      }
    }
  }, {
    key: "drawText",
    value: function drawText(text, x, y, color, size) {
      if (size === undefined) size = 1;
      this.ctx.fillStyle = color;
      var str = text.toUpperCase();
      var cx = x;
      for (var i = 0; i < str.length; i++) {
        var charData = SPRITES.FONT[str[i]];
        if (charData) {
          for (var row = 0; row < charData.length; row++) {
            for (var col = 0; col < charData[row].length; col++) {
              if (charData[row][col]) {
                this.ctx.fillRect(Math.round(cx + col * size), Math.round(y + row * size), size, size);
              }
            }
          }
        }
        cx += 6 * size;
      }
    }
  }, {
    key: "textWidth",
    value: function textWidth(text, size) {
      if (size === undefined) size = 1;
      return text.length * 6 * size - size;
    }
  }, {
    key: "drawTextCentered",
    value: function drawTextCentered(text, y, color, size) {
      if (size === undefined) size = 1;
      var w = this.textWidth(text, size);
      var x = Math.floor((CONFIG.LOGICAL_WIDTH - w) / 2);
      this.drawText(text, x, y, color, size);
    }
  }, {
    key: "drawTerrain",
    value: function drawTerrain(terrain, cameraX, planetAlive) {
      if (!planetAlive) return;
      var ctx = this.ctx;
      ctx.strokeStyle = CONFIG.COLOR_TERRAIN;
      ctx.lineWidth = 1;
      ctx.beginPath();
      for (var screenX = 0; screenX < CONFIG.LOGICAL_WIDTH; screenX++) {
        var worldX = MathUtils.wrapWorld(Math.floor(cameraX + screenX));
        var h = terrain[worldX] || 0;
        var y = CONFIG.TERRAIN_Y - h;
        if (screenX === 0) {
          ctx.moveTo(screenX, y);
        } else {
          ctx.lineTo(screenX, y);
        }
      }
      ctx.stroke();
      ctx.beginPath();
      for (var _screenX2 = 0; _screenX2 < CONFIG.LOGICAL_WIDTH; _screenX2++) {
        var _worldX = MathUtils.wrapWorld(Math.floor(cameraX + _screenX2));
        var _h = terrain[_worldX] || 0;
        var _y = CONFIG.TERRAIN_Y - _h;
        if (_screenX2 === 0) ctx.moveTo(_screenX2, _y);else ctx.lineTo(_screenX2, _y);
      }
      ctx.lineTo(CONFIG.LOGICAL_WIDTH - 1, CONFIG.LOGICAL_HEIGHT);
      ctx.lineTo(0, CONFIG.LOGICAL_HEIGHT);
      ctx.closePath();
      ctx.fillStyle = CONFIG.COLOR_TERRAIN;
      ctx.globalAlpha = 0.15;
      ctx.fill();
      ctx.globalAlpha = 1.0;
    }
  }, {
    key: "drawScanner",
    value: function drawScanner(state) {
      var ctx = this.ctx;
      var scaleX = CONFIG.LOGICAL_WIDTH / CONFIG.WORLD_WIDTH;
      var scannerBottom = CONFIG.SCANNER_Y + CONFIG.SCANNER_HEIGHT;
      ctx.fillStyle = CONFIG.COLOR_SCANNER_BG;
      ctx.fillRect(0, CONFIG.SCANNER_Y, CONFIG.LOGICAL_WIDTH, CONFIG.SCANNER_HEIGHT);
      ctx.strokeStyle = CONFIG.COLOR_SCANNER_BORDER || '#333366';
      ctx.lineWidth = 1;
      ctx.strokeRect(0, CONFIG.SCANNER_Y, CONFIG.LOGICAL_WIDTH, CONFIG.SCANNER_HEIGHT);
      if (state.planetAlive) {
        ctx.fillStyle = CONFIG.COLOR_TERRAIN;
        var step = 8;
        for (var wx = 0; wx < CONFIG.WORLD_WIDTH; wx += step) {
          var h = state.terrain[wx] || 0;
          var sx = wx * scaleX;
          var sy = scannerBottom - h / CONFIG.LOGICAL_HEIGHT * CONFIG.SCANNER_HEIGHT;
          ctx.fillRect(Math.round(sx), Math.round(sy), 1, 1);
        }
      }
      var _iterator7 = _createForOfIteratorHelper(state.humanoids),
        _step7;
      try {
        for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
          var _h2 = _step7.value;
          if (!_h2.alive) continue;
          ctx.fillStyle = CONFIG.COLOR_HUMANOID;
          var _sx2 = _h2.x * scaleX;
          var _sy2 = CONFIG.SCANNER_Y + _h2.y / CONFIG.LOGICAL_HEIGHT * CONFIG.SCANNER_HEIGHT;
          ctx.fillRect(Math.round(_sx2), Math.round(_sy2), 1, 1);
        }
      } catch (err) {
        _iterator7.e(err);
      } finally {
        _iterator7.f();
      }
      var drawDots = function drawDots(list, color) {
        ctx.fillStyle = color;
        var _iterator8 = _createForOfIteratorHelper(list),
          _step8;
        try {
          for (_iterator8.s(); !(_step8 = _iterator8.n()).done;) {
            var e = _step8.value;
            if (!e.alive) continue;
            var _sx = e.x * scaleX;
            var _sy = CONFIG.SCANNER_Y + e.y / CONFIG.LOGICAL_HEIGHT * CONFIG.SCANNER_HEIGHT;
            ctx.fillRect(Math.round(_sx), Math.round(_sy), 1, 1);
          }
        } catch (err) {
          _iterator8.e(err);
        } finally {
          _iterator8.f();
        }
      };
      drawDots(state.landers, CONFIG.COLOR_LANDER);
      drawDots(state.mutants, CONFIG.COLOR_MUTANT);
      drawDots(state.baiters, CONFIG.COLOR_BAITER);
      drawDots(state.bombers, CONFIG.COLOR_BOMBER);
      drawDots(state.pods, CONFIG.COLOR_POD);
      drawDots(state.swarmers, CONFIG.COLOR_SWARMER);
      drawDots(state.mines, CONFIG.COLOR_MINE || '#888888');
      if (state.player.alive) {
        ctx.fillStyle = CONFIG.COLOR_PLAYER;
        var px = state.player.x * scaleX;
        var py = CONFIG.SCANNER_Y + state.player.y / CONFIG.LOGICAL_HEIGHT * CONFIG.SCANNER_HEIGHT;
        ctx.fillRect(Math.round(px) - 1, Math.round(py), 2, 1);
      }
      var vpX = MathUtils.wrapWorld(state.cameraX) * scaleX;
      var vpW = CONFIG.LOGICAL_WIDTH * scaleX;
      ctx.strokeStyle = CONFIG.COLOR_PLAYER;
      ctx.lineWidth = 1;
      ctx.strokeRect(Math.round(vpX), CONFIG.SCANNER_Y, Math.round(vpW), CONFIG.SCANNER_HEIGHT);
    }
  }, {
    key: "drawHUD",
    value: function drawHUD(state) {
      var ctx = this.ctx;
      var scoreStr = String(state.score).padStart(7, '0');
      this.drawText(scoreStr, 4, 2, CONFIG.COLOR_TEXT);
      var hiStr = String(state.hiScore).padStart(7, '0');
      this.drawTextCentered(hiStr, 2, CONFIG.COLOR_HI_SCORE || '#ff4444');
      var livesX = CONFIG.LOGICAL_WIDTH - 80;
      for (var i = 0; i < Math.min(state.lives, 5); i++) {
        this.drawSprite(SPRITES.PLAYER_RIGHT, livesX + i * 12, 2, CONFIG.COLOR_PLAYER);
      }
      if (state.lives > 5) {
        this.drawText(String(state.lives), livesX + 60, 2, CONFIG.COLOR_TEXT);
      }
      var bombsX = CONFIG.LOGICAL_WIDTH - 80;
      for (var _i2 = 0; _i2 < Math.min(state.bombs, 5); _i2++) {
        ctx.fillStyle = CONFIG.COLOR_BOMB || '#00ff00';
        ctx.fillRect(bombsX + _i2 * 6, 11, 4, 4);
      }
      if (state.bombs > 5) {
        this.drawText(String(state.bombs), bombsX + 32, 11, CONFIG.COLOR_TEXT);
      }
      this.drawText('W' + state.wave, CONFIG.LOGICAL_WIDTH - 24, 11, CONFIG.COLOR_TEXT);
    }
  }, {
    key: "drawEntities",
    value: function drawEntities(state) {
      var cameraX = state.cameraX;
      var ctx = this.ctx;
      var margin = 20;
      var _iterator9 = _createForOfIteratorHelper(state.humanoids),
        _step9;
      try {
        for (_iterator9.s(); !(_step9 = _iterator9.n()).done;) {
          var h = _step9.value;
          if (!h.alive) continue;
          var sx = MathUtils.worldToScreen(h.x, cameraX);
          if (sx >= -margin && sx < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.HUMANOID, sx, h.y, CONFIG.COLOR_HUMANOID);
          }
        }
      } catch (err) {
        _iterator9.e(err);
      } finally {
        _iterator9.f();
      }
      var _iterator0 = _createForOfIteratorHelper(state.landers),
        _step0;
      try {
        for (_iterator0.s(); !(_step0 = _iterator0.n()).done;) {
          var l = _step0.value;
          if (!l.alive) continue;
          var _sx3 = MathUtils.worldToScreen(l.x, cameraX);
          if (_sx3 >= -margin && _sx3 < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.LANDER, _sx3, l.y, CONFIG.COLOR_LANDER);
          }
        }
      } catch (err) {
        _iterator0.e(err);
      } finally {
        _iterator0.f();
      }
      var _iterator1 = _createForOfIteratorHelper(state.mutants),
        _step1;
      try {
        for (_iterator1.s(); !(_step1 = _iterator1.n()).done;) {
          var m = _step1.value;
          if (!m.alive) continue;
          var _sx4 = MathUtils.worldToScreen(m.x, cameraX);
          if (_sx4 >= -margin && _sx4 < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.MUTANT, _sx4, m.y, CONFIG.COLOR_MUTANT);
          }
        }
      } catch (err) {
        _iterator1.e(err);
      } finally {
        _iterator1.f();
      }
      var _iterator10 = _createForOfIteratorHelper(state.baiters),
        _step10;
      try {
        for (_iterator10.s(); !(_step10 = _iterator10.n()).done;) {
          var b = _step10.value;
          if (!b.alive) continue;
          var _sx5 = MathUtils.worldToScreen(b.x, cameraX);
          if (_sx5 >= -margin && _sx5 < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.BAITER, _sx5, b.y, CONFIG.COLOR_BAITER);
          }
        }
      } catch (err) {
        _iterator10.e(err);
      } finally {
        _iterator10.f();
      }
      var _iterator11 = _createForOfIteratorHelper(state.bombers),
        _step11;
      try {
        for (_iterator11.s(); !(_step11 = _iterator11.n()).done;) {
          var _b = _step11.value;
          if (!_b.alive) continue;
          var _sx6 = MathUtils.worldToScreen(_b.x, cameraX);
          if (_sx6 >= -margin && _sx6 < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.BOMBER, _sx6, _b.y, CONFIG.COLOR_BOMBER);
          }
        }
      } catch (err) {
        _iterator11.e(err);
      } finally {
        _iterator11.f();
      }
      var _iterator12 = _createForOfIteratorHelper(state.mines),
        _step12;
      try {
        for (_iterator12.s(); !(_step12 = _iterator12.n()).done;) {
          var _m = _step12.value;
          if (!_m.alive) continue;
          var _sx7 = MathUtils.worldToScreen(_m.x, cameraX);
          if (_sx7 >= -margin && _sx7 < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.MINE, _sx7, _m.y, CONFIG.COLOR_MINE || '#888888');
          }
        }
      } catch (err) {
        _iterator12.e(err);
      } finally {
        _iterator12.f();
      }
      var _iterator13 = _createForOfIteratorHelper(state.pods),
        _step13;
      try {
        for (_iterator13.s(); !(_step13 = _iterator13.n()).done;) {
          var p = _step13.value;
          if (!p.alive) continue;
          var _sx8 = MathUtils.worldToScreen(p.x, cameraX);
          if (_sx8 >= -margin && _sx8 < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.POD, _sx8, p.y, CONFIG.COLOR_POD);
          }
        }
      } catch (err) {
        _iterator13.e(err);
      } finally {
        _iterator13.f();
      }
      var _iterator14 = _createForOfIteratorHelper(state.swarmers),
        _step14;
      try {
        for (_iterator14.s(); !(_step14 = _iterator14.n()).done;) {
          var s = _step14.value;
          if (!s.alive) continue;
          var _sx9 = MathUtils.worldToScreen(s.x, cameraX);
          if (_sx9 >= -margin && _sx9 < CONFIG.LOGICAL_WIDTH + margin) {
            this.drawSprite(SPRITES.SWARMER, _sx9, s.y, CONFIG.COLOR_SWARMER);
          }
        }
      } catch (err) {
        _iterator14.e(err);
      } finally {
        _iterator14.f();
      }
      ctx.fillStyle = CONFIG.COLOR_BULLET || '#ffffff';
      var _iterator15 = _createForOfIteratorHelper(state.enemyBullets),
        _step15;
      try {
        for (_iterator15.s(); !(_step15 = _iterator15.n()).done;) {
          var _b2 = _step15.value;
          if (!_b2.alive) continue;
          var _sx0 = MathUtils.worldToScreen(_b2.x, cameraX);
          if (_sx0 >= -margin && _sx0 < CONFIG.LOGICAL_WIDTH + margin) {
            ctx.fillRect(Math.round(_sx0), Math.round(_b2.y), 2, 2);
          }
        }
      } catch (err) {
        _iterator15.e(err);
      } finally {
        _iterator15.f();
      }
      ctx.fillStyle = CONFIG.COLOR_LASER || '#ffffff';
      var _iterator16 = _createForOfIteratorHelper(state.lasers),
        _step16;
      try {
        for (_iterator16.s(); !(_step16 = _iterator16.n()).done;) {
          var _l = _step16.value;
          if (!_l.alive) continue;
          var _sx1 = MathUtils.worldToScreen(_l.x, cameraX);
          if (_sx1 >= -margin && _sx1 < CONFIG.LOGICAL_WIDTH + margin) {
            var lr = _l.getRect();
            ctx.fillRect(Math.round(_sx1), Math.round(_l.y), lr.w, lr.h);
          }
        }
      } catch (err) {
        _iterator16.e(err);
      } finally {
        _iterator16.f();
      }
      if (state.player.alive) {
        if (state.player.invulnerable && Math.floor(state.player.invulnTimer / 80) % 2 === 0) {} else {
          var psx = MathUtils.worldToScreen(state.player.x, cameraX);
          var sprite = state.player.facing === 1 ? SPRITES.PLAYER_RIGHT : SPRITES.PLAYER_LEFT;
          this.drawSprite(sprite, psx, state.player.y, CONFIG.COLOR_PLAYER);
          if (state.player.facing === 1) {
            ctx.fillStyle = '#ff55ff';
            ctx.fillRect(Math.round(psx + 3), Math.round(state.player.y + 3), 1, 1);
            ctx.fillStyle = '#ffff55';
            ctx.fillRect(Math.round(psx + 4), Math.round(state.player.y + 3), 1, 1);
            ctx.fillStyle = '#5555ff';
            ctx.fillRect(Math.round(psx), Math.round(state.player.y + 4), 2, 1);
          } else {
            ctx.fillStyle = '#ff55ff';
            ctx.fillRect(Math.round(psx + 12), Math.round(state.player.y + 3), 1, 1);
            ctx.fillStyle = '#ffff55';
            ctx.fillRect(Math.round(psx + 11), Math.round(state.player.y + 3), 1, 1);
            ctx.fillStyle = '#5555ff';
            ctx.fillRect(Math.round(psx + 14), Math.round(state.player.y + 4), 2, 1);
          }
          if (state.player.thrustActive) {
            var flameX = state.player.facing === 1 ? psx - 3 : psx + CONFIG.PLAYER_WIDTH + 1;
            var flameW = 2 + Math.random() * 2;
            ctx.fillStyle = '#ff6600';
            ctx.fillRect(Math.round(flameX), Math.round(state.player.y + 4), Math.round(flameW), 2);
            ctx.fillStyle = '#ffff00';
            ctx.fillRect(Math.round(flameX), Math.round(state.player.y + 4), 1, 2);
          }
        }
      }
      var _iterator17 = _createForOfIteratorHelper(state.particles),
        _step17;
      try {
        for (_iterator17.s(); !(_step17 = _iterator17.n()).done;) {
          var _p = _step17.value;
          var _sx10 = MathUtils.worldToScreen(_p.x, cameraX);
          if (_sx10 >= -margin && _sx10 < CONFIG.LOGICAL_WIDTH + margin) {
            var alpha = _p.life / _p.maxLife;
            ctx.globalAlpha = alpha;
            ctx.fillStyle = _p.color;
            ctx.fillRect(Math.round(_sx10), Math.round(_p.y), 1, 1);
          }
        }
      } catch (err) {
        _iterator17.e(err);
      } finally {
        _iterator17.f();
      }
      ctx.globalAlpha = 1.0;
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen(state) {
      this.drawTextCentered('DEFENDER', 30, CONFIG.COLOR_TEXT, 3);
      var enemyInfo = [{
        sprite: SPRITES.LANDER,
        name: 'LANDER',
        score: CONFIG.SCORE_LANDER,
        color: CONFIG.COLOR_LANDER
      }, {
        sprite: SPRITES.MUTANT,
        name: 'MUTANT',
        score: CONFIG.SCORE_MUTANT,
        color: CONFIG.COLOR_MUTANT
      }, {
        sprite: SPRITES.BAITER,
        name: 'BAITER',
        score: CONFIG.SCORE_BAITER,
        color: CONFIG.COLOR_BAITER
      }, {
        sprite: SPRITES.BOMBER,
        name: 'BOMBER',
        score: CONFIG.SCORE_BOMBER,
        color: CONFIG.COLOR_BOMBER
      }, {
        sprite: SPRITES.POD,
        name: 'POD',
        score: CONFIG.SCORE_POD,
        color: CONFIG.COLOR_POD
      }, {
        sprite: SPRITES.SWARMER,
        name: 'SWARMER',
        score: CONFIG.SCORE_SWARMER,
        color: CONFIG.COLOR_SWARMER
      }];
      var cycleTime = 2000;
      var currentIdx = Math.floor(state.attractTimer / cycleTime) % enemyInfo.length;
      var info = enemyInfo[currentIdx];
      var showcaseY = 80;
      var spriteX = CONFIG.LOGICAL_WIDTH / 2 - 30;
      this.drawSprite(info.sprite, spriteX, showcaseY, info.color);
      this.drawText(info.name, spriteX + 14, showcaseY, info.color);
      this.drawText(String(info.score) + ' PTS', spriteX + 14, showcaseY + 10, CONFIG.COLOR_TEXT);
      var controlsY = 120;
      this.drawTextCentered('CONTROLS', controlsY, CONFIG.COLOR_TEXT, 1);
      this.drawText('ARROWS  MOVE', 70, controlsY + 12, '#aaaaaa');
      this.drawText('SHIFT   THRUST', 70, controlsY + 22, '#aaaaaa');
      this.drawText('SPACE   FIRE', 70, controlsY + 32, '#aaaaaa');
      this.drawText('D OR Z  SMART BOMB', 70, controlsY + 42, '#aaaaaa');
      this.drawText('H       HYPERSPACE', 70, controlsY + 52, '#aaaaaa');
      if (state.hiScore > 0) {
        this.drawTextCentered('HI SCORE ' + String(state.hiScore).padStart(7, '0'), 180, CONFIG.COLOR_HI_SCORE || '#ff4444');
      }
      if (Math.floor(state.attractTimer / 500) % 2 === 0) {
        this.drawTextCentered('PRESS ENTER TO PLAY', 200, CONFIG.COLOR_TEXT);
      }
      this.drawTerrain(state.terrain, state.attractCameraX || 0, true);
    }
  }, {
    key: "drawGameOver",
    value: function drawGameOver(state) {
      this.ctx.fillStyle = 'rgba(0,0,0,0.5)';
      this.ctx.fillRect(0, CONFIG.PLAY_AREA_TOP, CONFIG.LOGICAL_WIDTH, CONFIG.PLAY_AREA_BOTTOM - CONFIG.PLAY_AREA_TOP);
      this.drawTextCentered('GAME OVER', CONFIG.LOGICAL_HEIGHT / 2 - 10, CONFIG.COLOR_TEXT, 2);
      this.drawTextCentered('SCORE ' + String(state.score).padStart(7, '0'), CONFIG.LOGICAL_HEIGHT / 2 + 15, CONFIG.COLOR_TEXT);
    }
  }, {
    key: "render",
    value: function render(state) {
      var ctx = this.ctx;
      ctx.setTransform(CONFIG.SCALE, 0, 0, CONFIG.SCALE, 0, 0);
      ctx.imageSmoothingEnabled = false;
      ctx.fillStyle = CONFIG.COLOR_BG;
      ctx.fillRect(0, 0, CONFIG.LOGICAL_WIDTH, CONFIG.LOGICAL_HEIGHT);
      switch (state.state) {
        case 'attract':
          this.drawAttractScreen(state);
          break;
        case 'playing':
        case 'playerDeath':
        case 'respawn':
        case 'waveStart':
        case 'waveComplete':
          this.drawGameplay(state);
          break;
        case 'gameOver':
          this.drawGameplay(state);
          this.drawGameOver(state);
          break;
      }
    }
  }, {
    key: "drawGameplay",
    value: function drawGameplay(state) {
      var ctx = this.ctx;
      this.drawTerrain(state.terrain, state.cameraX, state.planetAlive);
      if (!state.planetAlive) {
        ctx.fillStyle = '#444444';
        for (var i = 0; i < 20; i++) {
          var sx = (i * 97 + Math.floor(state.cameraX * 0.1)) % CONFIG.LOGICAL_WIDTH;
          var sy = CONFIG.PLAY_AREA_TOP + i * 53 % (CONFIG.PLAY_AREA_BOTTOM - CONFIG.PLAY_AREA_TOP);
          ctx.fillRect(sx, sy, 1, 1);
        }
      }
      this.drawEntities(state);
      this.drawScanner(state);
      this.drawHUD(state);
      if (state.smartBombFlash > 0) {
        var alpha = state.smartBombFlash / CONFIG.SMART_BOMB_FLASH_TIME;
        ctx.fillStyle = 'rgba(255,255,255,' + alpha + ')';
        ctx.fillRect(0, CONFIG.PLAY_AREA_TOP, CONFIG.LOGICAL_WIDTH, CONFIG.PLAY_AREA_BOTTOM - CONFIG.PLAY_AREA_TOP);
      }
      if (state.state === 'waveStart') {
        this.drawTextCentered('WAVE ' + state.wave, CONFIG.LOGICAL_HEIGHT / 2 - 5, CONFIG.COLOR_TEXT, 2);
      }
      if (state.state === 'waveComplete') {
        this.drawTextCentered('WAVE COMPLETE', CONFIG.LOGICAL_HEIGHT / 2 - 20, CONFIG.COLOR_TEXT, 2);
        if (state.waveBonus !== undefined && state.waveBonus > 0) {
          this.drawTextCentered('BONUS ' + state.waveBonus, CONFIG.LOGICAL_HEIGHT / 2 + 5, '#00ff00');
        }
        var aliveCount = state.humanoids.filter(function (h) {
          return h.alive;
        }).length;
        this.drawTextCentered(aliveCount + ' HUMANOIDS SAVED', CONFIG.LOGICAL_HEIGHT / 2 + 18, CONFIG.COLOR_HUMANOID);
      }
    }
  }]);
}();
var Game = function () {
  function Game() {
    _classCallCheck(this, Game);
    this.state = 'attract';
    this.player = new Player();
    this.lasers = [];
    this.landers = [];
    this.mutants = [];
    this.baiters = [];
    this.bombers = [];
    this.mines = [];
    this.pods = [];
    this.swarmers = [];
    this.humanoids = [];
    this.enemyBullets = [];
    this.particles = [];
    this.terrain = SPRITES.TERRAIN;
    this.cameraX = 0;
    this.score = 0;
    this.hiScore = 0;
    this.lives = CONFIG.STARTING_LIVES;
    this.bombs = CONFIG.STARTING_BOMBS;
    this.wave = 0;
    this.waveBonus = 0;
    this.smartBombFlash = 0;
    this.planetAlive = true;
    this.stateTimer = 0;
    this.baiterTimer = 0;
    this.attractTimer = 0;
    this.attractCameraX = 0;
    this.sound = new SoundEngine();
    this.input = new InputHandler();
  }
  return _createClass(Game, [{
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        player: this.player,
        lasers: this.lasers,
        landers: this.landers,
        mutants: this.mutants,
        baiters: this.baiters,
        bombers: this.bombers,
        mines: this.mines,
        pods: this.pods,
        swarmers: this.swarmers,
        humanoids: this.humanoids,
        enemyBullets: this.enemyBullets,
        particles: this.particles,
        terrain: this.terrain,
        cameraX: this.cameraX,
        score: this.score,
        hiScore: this.hiScore,
        lives: this.lives,
        bombs: this.bombs,
        wave: this.wave,
        waveBonus: this.waveBonus,
        smartBombFlash: this.smartBombFlash,
        planetAlive: this.planetAlive,
        attractTimer: this.attractTimer,
        attractCameraX: this.attractCameraX
      };
    }
  }, {
    key: "addScore",
    value: function addScore(pts) {
      var prev = this.score;
      this.score += pts;
      if (this.score > this.hiScore) this.hiScore = this.score;
      var prevThreshold = Math.floor(prev / CONFIG.EXTRA_LIFE_SCORE);
      var newThreshold = Math.floor(this.score / CONFIG.EXTRA_LIFE_SCORE);
      if (newThreshold > prevThreshold) {
        this.lives++;
        this.bombs++;
        this.sound.extraLife();
      }
    }
  }, {
    key: "spawnExplosion",
    value: function spawnExplosion(x, y, color, count) {
      if (count === undefined) count = 10;
      for (var i = 0; i < count; i++) {
        var angle = Math.random() * Math.PI * 2;
        var speed = MathUtils.randomRange(0.5, 2);
        this.particles.push(new Particle(x, y, Math.cos(angle) * speed, Math.sin(angle) * speed, color, MathUtils.randomRange(300, 600)));
      }
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.sound.init();
      this.score = 0;
      this.lives = CONFIG.STARTING_LIVES;
      this.bombs = CONFIG.STARTING_BOMBS;
      this.wave = 0;
      this.planetAlive = true;
      this.lasers = [];
      this.enemyBullets = [];
      this.particles = [];
      this.player = new Player();
      this.player.respawn();
      this.humanoids = [];
      for (var i = 0; i < CONFIG.HUMANOID_COUNT; i++) {
        var x = MathUtils.randomInt(0, CONFIG.WORLD_WIDTH - 1);
        this.humanoids.push(new Humanoid(x, this.terrain));
      }
      this.cameraX = this.player.x - CONFIG.LOGICAL_WIDTH / 2;
      this.nextWave();
    }
  }, {
    key: "nextWave",
    value: function nextWave() {
      this.wave++;
      this.state = 'waveStart';
      this.stateTimer = CONFIG.WAVE_START_DELAY;
      this.baiterTimer = CONFIG.BAITER_SPAWN_DELAY;
      this.sound.waveStart();
      if (this.wave > 1 && this.wave % CONFIG.PLANET_RESTORE_WAVE === 0 && !this.planetAlive) {
        this.planetAlive = true;
        this.humanoids = [];
        for (var i = 0; i < CONFIG.HUMANOID_COUNT; i++) {
          var x = MathUtils.randomInt(0, CONFIG.WORLD_WIDTH - 1);
          this.humanoids.push(new Humanoid(x, this.terrain));
        }
      }
      this.landers = [];
      this.mutants = [];
      this.baiters = [];
      this.bombers = [];
      this.pods = [];
      this.swarmers = [];
      this.mines = [];
      this.enemyBullets = [];
      var waveIdx = Math.min(this.wave - 1, CONFIG.WAVE_TABLE.length - 1);
      var _CONFIG$WAVE_TABLE$wa = _slicedToArray(CONFIG.WAVE_TABLE[waveIdx], 3),
        numLanders = _CONFIG$WAVE_TABLE$wa[0],
        numBombers = _CONFIG$WAVE_TABLE$wa[1],
        numPods = _CONFIG$WAVE_TABLE$wa[2];
      var aliveHumanoids = this.humanoids.filter(function (h) {
        return h.alive && h.state === 'walking';
      });
      for (var _i3 = 0; _i3 < numLanders; _i3++) {
        var _x = MathUtils.randomInt(0, CONFIG.WORLD_WIDTH - 1);
        var y = MathUtils.randomInt(CONFIG.PLAY_AREA_TOP, CONFIG.PLAY_AREA_TOP + 60);
        var target = aliveHumanoids.length > 0 ? aliveHumanoids[MathUtils.randomInt(0, aliveHumanoids.length - 1)] : null;
        this.landers.push(new Lander(_x, y, target));
      }
      for (var _i4 = 0; _i4 < numBombers; _i4++) {
        var _x2 = MathUtils.randomInt(0, CONFIG.WORLD_WIDTH - 1);
        var _y2 = MathUtils.randomInt(CONFIG.PLAY_AREA_TOP + 20, CONFIG.PLAY_AREA_BOTTOM - 40);
        this.bombers.push(new Bomber(_x2, _y2));
      }
      for (var _i5 = 0; _i5 < numPods; _i5++) {
        var _x3 = MathUtils.randomInt(0, CONFIG.WORLD_WIDTH - 1);
        var _y3 = MathUtils.randomInt(CONFIG.PLAY_AREA_TOP + 20, CONFIG.PLAY_AREA_BOTTOM - 40);
        this.pods.push(new Pod(_x3, _y3));
      }
    }
  }, {
    key: "updateCamera",
    value: function updateCamera() {
      var targetX = this.player.facing === 1 ? this.player.x - CONFIG.LOGICAL_WIDTH * 0.33 : this.player.x - CONFIG.LOGICAL_WIDTH * 0.67;
      var dx = targetX - this.cameraX;
      var halfWorld = CONFIG.WORLD_WIDTH / 2;
      if (dx > halfWorld) dx -= CONFIG.WORLD_WIDTH;
      if (dx < -halfWorld) dx += CONFIG.WORLD_WIDTH;
      this.cameraX = MathUtils.wrapWorld(this.cameraX + dx * 0.1);
    }
  }, {
    key: "update",
    value: function update() {
      this.input.update();
      switch (this.state) {
        case 'attract':
          this.updateAttract();
          break;
        case 'waveStart':
          this.updateWaveStart();
          break;
        case 'playing':
          this.updatePlaying();
          break;
        case 'playerDeath':
          this.updatePlayerDeath();
          break;
        case 'respawn':
          this.updateRespawn();
          break;
        case 'waveComplete':
          this.updateWaveComplete();
          break;
        case 'gameOver':
          this.updateGameOver();
          break;
      }
      if (this.smartBombFlash > 0) {
        this.smartBombFlash -= CONFIG.FRAME_TIME;
        if (this.smartBombFlash < 0) this.smartBombFlash = 0;
      }
      this.particles = this.particles.filter(function (p) {
        return p.update();
      });
    }
  }, {
    key: "updateAttract",
    value: function updateAttract() {
      this.attractTimer += CONFIG.FRAME_TIME;
      this.attractCameraX = MathUtils.wrapWorld(this.attractCameraX + 0.3);
      if (this.input.justPressed('Enter')) {
        this.startGame();
      }
    }
  }, {
    key: "updateWaveStart",
    value: function updateWaveStart() {
      this.stateTimer -= CONFIG.FRAME_TIME;
      this.updateCamera();
      if (this.stateTimer <= 0) {
        this.state = 'playing';
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying() {
      var _this5 = this;
      this.player.update(this.input);
      this.sound.thrust(this.player.thrustActive);
      this.updateCamera();
      if (this.input.isDown('Space')) {
        var activeLasers = this.lasers.filter(function (l) {
          return l.alive;
        }).length;
        if (activeLasers < CONFIG.MAX_LASERS) {
          this.lasers.push(this.player.fire());
          this.sound.laser();
        }
      }
      if ((this.input.justPressed('KeyD') || this.input.justPressed('KeyZ')) && this.bombs > 0) {
        this.bombs--;
        this.smartBombFlash = CONFIG.SMART_BOMB_FLASH_TIME;
        this.sound.smartBomb();
        this.killOnScreenEnemies();
      }
      if (this.input.justPressed('KeyH')) {
        this.player.x = MathUtils.randomInt(0, CONFIG.WORLD_WIDTH - 1);
        this.player.y = MathUtils.randomInt(CONFIG.PLAY_AREA_TOP + 20, CONFIG.TERRAIN_Y - 30);
        this.player.vx = 0;
        this.sound.hyperspace();
        if (Math.random() < CONFIG.HYPERSPACE_DEATH_CHANCE) {
          this.playerDied();
          return;
        }
      }
      if (this.player.carriedHumanoid) {
        if (this.player.depositHumanoid(this.terrain)) {
          this.addScore(CONFIG.SCORE_DEPOSIT);
          this.sound.humanoidSaved();
        }
      }
      this.lasers.forEach(function (l) {
        return l.update();
      });
      this.lasers = this.lasers.filter(function (l) {
        return l.alive;
      });
      this.landers.forEach(function (l) {
        return l.update(_this5.player.x, _this5.player.y);
      });
      this.mutants.forEach(function (m) {
        return m.update(_this5.player.x, _this5.player.y);
      });
      this.baiters.forEach(function (b) {
        return b.update(_this5.player.x, _this5.player.y);
      });
      this.bombers.forEach(function (b) {
        return b.update();
      });
      this.mines.forEach(function (m) {
        return m.update();
      });
      this.pods.forEach(function (p) {
        return p.update();
      });
      this.swarmers.forEach(function (s) {
        return s.update(_this5.player.x, _this5.player.y);
      });
      this.humanoids.forEach(function (h) {
        return h.update(_this5.terrain);
      });
      this.enemyBullets.forEach(function (b) {
        return b.update();
      });
      this.processEnemyFiring();
      var _iterator18 = _createForOfIteratorHelper(this.bombers),
        _step18;
      try {
        for (_iterator18.s(); !(_step18 = _iterator18.n()).done;) {
          var bomber = _step18.value;
          if (!bomber.alive) continue;
          var mine = bomber.dropMine();
          if (mine) this.mines.push(mine);
        }
      } catch (err) {
        _iterator18.e(err);
      } finally {
        _iterator18.f();
      }
      for (var i = this.landers.length - 1; i >= 0; i--) {
        var l = this.landers[i];
        if (l.state === 'mutating') {
          this.mutants.push(new Mutant(l.x, l.y));
          this.sound.mutantTransform();
          this.landers.splice(i, 1);
        }
      }
      var hits = CollisionSystem.checkLaserEnemies(this.lasers, this.landers, this.mutants, this.baiters, this.bombers, this.pods, this.swarmers, this.cameraX);
      var _iterator19 = _createForOfIteratorHelper(hits),
        _step19;
      try {
        for (_iterator19.s(); !(_step19 = _iterator19.n()).done;) {
          var hit = _step19.value;
          this.addScore(hit.score);
          hit.enemy.alive = false;
          this.spawnExplosion(hit.enemy.x, hit.enemy.y, hit.color || '#ffffff');
          this.sound.explosion();
          if (hit.type === 'lander' && hit.enemy.carriedHumanoid) {
            hit.enemy.carriedHumanoid.release();
            this.sound.humanoidFalling();
          }
          if (hit.type === 'pod') {
            var count = MathUtils.randomInt(CONFIG.SWARMER_COUNT_MIN, CONFIG.SWARMER_COUNT_MAX);
            for (var _i7 = 0; _i7 < count; _i7++) {
              this.swarmers.push(new Swarmer(hit.enemy.x + (Math.random() - 0.5) * 10, hit.enemy.y + (Math.random() - 0.5) * 10));
            }
          }
        }
      } catch (err) {
        _iterator19.e(err);
      } finally {
        _iterator19.f();
      }
      if (CollisionSystem.checkPlayerCollisions(this.player, this.landers, this.mutants, this.baiters, this.bombers, this.mines, this.pods, this.swarmers, this.enemyBullets, this.cameraX)) {
        this.playerDied();
        return;
      }
      var caught = CollisionSystem.checkPlayerHumanoid(this.player, this.humanoids, this.cameraX);
      if (caught) {
        this.player.catchHumanoid(caught);
        this.addScore(CONFIG.SCORE_RESCUE);
        this.sound.humanoidSaved();
      }
      this.landers = this.landers.filter(function (l) {
        return l.alive;
      });
      this.mutants = this.mutants.filter(function (m) {
        return m.alive;
      });
      this.baiters = this.baiters.filter(function (b) {
        return b.alive;
      });
      this.bombers = this.bombers.filter(function (b) {
        return b.alive;
      });
      this.mines = this.mines.filter(function (m) {
        return m.alive;
      });
      this.pods = this.pods.filter(function (p) {
        return p.alive;
      });
      this.swarmers = this.swarmers.filter(function (s) {
        return s.alive;
      });
      this.enemyBullets = this.enemyBullets.filter(function (b) {
        return b.alive;
      });
      if (this.planetAlive && this.humanoids.length > 0 && this.humanoids.every(function (h) {
        return !h.alive;
      })) {
        this.planetAlive = false;
        this.sound.planetExplode();
        for (var _i6 = 0; _i6 < 40; _i6++) {
          var px = MathUtils.randomInt(0, CONFIG.WORLD_WIDTH - 1);
          this.spawnExplosion(px, CONFIG.TERRAIN_Y, CONFIG.COLOR_TERRAIN, 3);
        }
        var _iterator20 = _createForOfIteratorHelper(this.landers),
          _step20;
        try {
          for (_iterator20.s(); !(_step20 = _iterator20.n()).done;) {
            var _l2 = _step20.value;
            if (_l2.alive) {
              this.mutants.push(new Mutant(_l2.x, _l2.y));
            }
          }
        } catch (err) {
          _iterator20.e(err);
        } finally {
          _iterator20.f();
        }
        this.landers = [];
      }
      this.baiterTimer -= CONFIG.FRAME_TIME;
      if (this.baiterTimer <= 0) {
        this.baiterTimer = CONFIG.BAITER_SPAWN_DELAY / 2;
        var bx = MathUtils.wrapWorld(this.player.x + (Math.random() < 0.5 ? -200 : 200));
        var by = MathUtils.randomInt(CONFIG.PLAY_AREA_TOP, CONFIG.TERRAIN_Y - 30);
        this.baiters.push(new Baiter(bx, by));
      }
      var totalEnemies = this.landers.length + this.mutants.length + this.baiters.length + this.bombers.length + this.pods.length + this.swarmers.length;
      if (totalEnemies === 0) {
        this.state = 'waveComplete';
        this.stateTimer = 3000;
        var aliveHumanoids = this.humanoids.filter(function (h) {
          return h.alive;
        }).length;
        var multiplier = Math.min(this.wave, 5) * 100;
        this.waveBonus = aliveHumanoids * multiplier;
        this.addScore(this.waveBonus);
      }
    }
  }, {
    key: "processEnemyFiring",
    value: function processEnemyFiring() {
      var _this6 = this;
      var fireAndAdd = function fireAndAdd(list) {
        var _iterator21 = _createForOfIteratorHelper(list),
          _step21;
        try {
          for (_iterator21.s(); !(_step21 = _iterator21.n()).done;) {
            var e = _step21.value;
            if (!e.alive) continue;
            var bullet = e.fire(_this6.player.x, _this6.player.y);
            if (bullet) _this6.enemyBullets.push(bullet);
          }
        } catch (err) {
          _iterator21.e(err);
        } finally {
          _iterator21.f();
        }
      };
      fireAndAdd(this.landers);
      fireAndAdd(this.mutants);
      fireAndAdd(this.baiters);
      fireAndAdd(this.swarmers);
    }
  }, {
    key: "killOnScreenEnemies",
    value: function killOnScreenEnemies() {
      var _this7 = this;
      var halfW = CONFIG.LOGICAL_WIDTH / 2;
      var killList = function killList(arr) {
        var _iterator22 = _createForOfIteratorHelper(arr),
          _step22;
        try {
          for (_iterator22.s(); !(_step22 = _iterator22.n()).done;) {
            var e = _step22.value;
            if (!e.alive) continue;
            var dist = Math.abs(MathUtils.worldDistance(e.x, _this7.player.x));
            if (dist < halfW + 20) {
              e.alive = false;
              _this7.spawnExplosion(e.x, e.y, '#ffffff', 8);
              if (e.carriedHumanoid) {
                e.carriedHumanoid.release();
              }
            }
          }
        } catch (err) {
          _iterator22.e(err);
        } finally {
          _iterator22.f();
        }
      };
      killList(this.landers);
      killList(this.mutants);
      killList(this.baiters);
      killList(this.bombers);
      killList(this.pods);
      killList(this.swarmers);
      killList(this.mines);
      var _iterator23 = _createForOfIteratorHelper(this.enemyBullets),
        _step23;
      try {
        for (_iterator23.s(); !(_step23 = _iterator23.n()).done;) {
          var b = _step23.value;
          if (!b.alive) continue;
          var dist = Math.abs(MathUtils.worldDistance(b.x, this.player.x));
          if (dist < halfW + 20) b.alive = false;
        }
      } catch (err) {
        _iterator23.e(err);
      } finally {
        _iterator23.f();
      }
    }
  }, {
    key: "playerDied",
    value: function playerDied() {
      this.player.die();
      this.sound.bigExplosion();
      this.spawnExplosion(this.player.x, this.player.y, CONFIG.COLOR_PLAYER, 25);
      this.state = 'playerDeath';
      this.stateTimer = CONFIG.RESPAWN_DELAY;
      this.sound.thrust(false);
      if (this.player.carriedHumanoid) {
        this.player.carriedHumanoid.release();
        this.player.carriedHumanoid = null;
      }
    }
  }, {
    key: "updatePlayerDeath",
    value: function updatePlayerDeath() {
      this.stateTimer -= CONFIG.FRAME_TIME;
      this.updateEnemiesOnly();
      this.updateCamera();
      if (this.stateTimer <= 0) {
        this.lives--;
        if (this.lives <= 0) {
          this.state = 'gameOver';
          this.stateTimer = CONFIG.GAME_OVER_DURATION;
        } else {
          this.player.respawn();
          this.state = 'playing';
        }
      }
    }
  }, {
    key: "updateRespawn",
    value: function updateRespawn() {
      this.updatePlaying();
    }
  }, {
    key: "updateWaveComplete",
    value: function updateWaveComplete() {
      var _this8 = this;
      this.stateTimer -= CONFIG.FRAME_TIME;
      this.updateCamera();
      this.humanoids.forEach(function (h) {
        return h.update(_this8.terrain);
      });
      if (this.stateTimer <= 0) {
        this.nextWave();
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver() {
      this.stateTimer -= CONFIG.FRAME_TIME;
      this.updateEnemiesOnly();
      if (this.stateTimer <= 0) {
        this.state = 'attract';
        this.attractTimer = 0;
      }
    }
  }, {
    key: "updateEnemiesOnly",
    value: function updateEnemiesOnly() {
      var _this9 = this;
      this.landers.forEach(function (l) {
        return l.update(_this9.player.x, _this9.player.y);
      });
      this.mutants.forEach(function (m) {
        return m.update(_this9.player.x, _this9.player.y);
      });
      this.baiters.forEach(function (b) {
        return b.update(_this9.player.x, _this9.player.y);
      });
      this.bombers.forEach(function (b) {
        return b.update();
      });
      this.mines.forEach(function (m) {
        return m.update();
      });
      this.pods.forEach(function (p) {
        return p.update();
      });
      this.swarmers.forEach(function (s) {
        return s.update(_this9.player.x, _this9.player.y);
      });
      this.humanoids.forEach(function (h) {
        return h.update(_this9.terrain);
      });
      this.enemyBullets.forEach(function (b) {
        return b.update();
      });
      this.enemyBullets = this.enemyBullets.filter(function (b) {
        return b.alive;
      });
      for (var i = this.landers.length - 1; i >= 0; i--) {
        var l = this.landers[i];
        if (l.state === 'mutating') {
          this.mutants.push(new Mutant(l.x, l.y));
          this.sound.mutantTransform();
          this.landers.splice(i, 1);
        }
      }
    }
  }]);
}();
var canvas = document.getElementById('gameCanvas');
var renderer = new Renderer(canvas);
var game = new Game();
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
  renderer.render(game.getState());
  requestAnimationFrame(gameLoop);
}
requestAnimationFrame(gameLoop);
