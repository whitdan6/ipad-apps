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
function _getPrototypeOf(t) { return _getPrototypeOf = Object.setPrototypeOf ? Object.getPrototypeOf.bind() : function (t) { return t.__proto__ || Object.getPrototypeOf(t); }, _getPrototypeOf(t); }
function _typeof(o) { "@babel/helpers - typeof"; return _typeof = "function" == typeof Symbol && "symbol" == typeof Symbol.iterator ? function (o) { return typeof o; } : function (o) { return o && "function" == typeof Symbol && o.constructor === Symbol && o !== Symbol.prototype ? "symbol" : typeof o; }, _typeof(o); }
function _classCallCheck(a, o) { if (!{}.isPrototypeOf.call(o.prototype, a)) throw new TypeError("Cannot call a class as a function"); }
function _defineProperties(r, t) { for (var o = 0; o < t.length; o++) { var i = t[o]; i.enumerable = i.enumerable || !1, i.configurable = !0, "value" in i && (i.writable = !0), Object.defineProperty(r, _toPropertyKey(i.key), i); } }
function _createClass(e, r, t) { return r && _defineProperties(e.prototype, r), t && _defineProperties(e, t), Object.defineProperty(e, "prototype", { writable: !1 }), e; }
function _toPropertyKey(r) { var o = _toPrimitive(r, "string"); return "symbol" == _typeof(o) ? o : o + ""; }
function _toPrimitive(t, e) { if ("object" != _typeof(t) && "function" != typeof t || !t) return t; for (var i, o, r = _toPrimitive.call, n = "undefined" != typeof Symbol && null != (i = t[Symbol.toPrimitive]), f = n ? 1 : 2; f--;) if ((n || "function" == typeof (i = "string" === e == !f ? t.valueOf : t.toString)) && ("object" != _typeof(o = n ? r.call(i, t, e || "default") : r.call(i, t)) && "function" != typeof o || !o)) return o; throw new TypeError(n ? "@@toPrimitive must return a primitive value." : "Cannot convert object to primitive value"); }
var CONFIG = {
  LOGICAL_WIDTH: 256,
  LOGICAL_HEIGHT: 231,
  SCALE: 3,
  GROUND_Y: 221,
  GROUND_HEIGHT: 10,
  SILO_LEFT_X: 32,
  SILO_CENTER_X: 128,
  SILO_RIGHT_X: 224,
  SILO_Y: 221,
  CITY_POSITIONS: [24, 48, 72, 184, 208, 232],
  CITY_Y: 211,
  ABM_PER_SILO: 10,
  ABM_SPEED_SIDE: 3,
  ABM_SPEED_CENTER: 7,
  ABM_TRAIL_MAX: 20,
  ICBM_BASE_SPEED: 0.6,
  ICBM_SPEED_INCREMENT: 0.1,
  MAX_ICBM_SLOTS: 8,
  MIRV_SPLIT_CHANCE: 0.3,
  MIRV_SPLIT_MIN_Y: 128,
  MIRV_SPLIT_MAX_Y: 159,
  EXPLOSION_MAX_RADIUS: 13,
  EXPLOSION_GROW_RATE: 0.8,
  EXPLOSION_HOLD_FRAMES: 15,
  EXPLOSION_SHRINK_RATE: 0.5,
  MAX_SMART_BOMBS_SCREEN: 3,
  SMART_BOMB_SPEED: 1.2,
  SMART_BOMB_EVADE_RADIUS: 20,
  BOMBER_SPEED: 0.8,
  SATELLITE_SPEED: 1.2,
  SCORE_MISSILE: 25,
  SCORE_SMART_BOMB: 125,
  SCORE_BOMBER: 100,
  SCORE_SATELLITE: 100,
  SCORE_ABM_BONUS: 5,
  SCORE_CITY_BONUS: 100,
  BONUS_CITY_THRESHOLD: 10000,
  WAVE_START_DURATION: 120,
  TALLY_DELAY: 30,
  BONUS_TICK_INTERVAL: 5
};
var MathUtils = {
  distance: function distance(x1, y1, x2, y2) {
    return Math.sqrt(Math.pow(x2 - x1, 2) + Math.pow(y2 - y1, 2));
  },
  angle: function angle(x1, y1, x2, y2) {
    return Math.atan2(y2 - y1, x2 - x1);
  },
  clamp: function clamp(val, min, max) {
    return Math.max(min, Math.min(max, val));
  },
  octagonalDist: function octagonalDist(dx, dy) {
    var adx = Math.abs(dx);
    var ady = Math.abs(dy);
    return Math.max(adx, ady, (adx + ady) * 0.375);
  },
  pointInExplosion: function pointInExplosion(px, py, cx, cy, radius) {
    return this.octagonalDist(px - cx, py - cy) <= radius;
  }
};
var CITY_1 = ["                ", "      XX        ", "     XXXX       ", "  X  XXXX  XX   ", "  XX XXXX XXXX  ", " XXXXXXXXXXXXXX "];
var CITY_2 = ["                ", "   XX    XX     ", "   XX    XX     ", " XXXX  XXXXXX   ", " XXXX  XXXXXX X ", "XXXXXXXXXXXXXXXX"];
var CITY_3 = ["                ", " X              ", " XX   XX   XX   ", " XX   XX   XX X ", "XXX XXXX XXXXXX ", "XXXXXXXXXXXXXXXX"];
var CITY_4 = ["                ", "     X          ", "  XX XX XX      ", "  XXXXXXXX  XX  ", " XXXXXXXXXX XXXX", "XXXXXXXXXXXXXXXX"];
var CITY_5 = ["                ", "   XX           ", "   XX   XX   X  ", "  XXX  XXXX XXX ", "  XXX XXXXX XXX ", " XXXXXXXXXXXXXX "];
var CITY_6 = ["                ", "       XX       ", " XX    XX    XX ", " XX  XXXXXX  XX ", " XX XXXXXXXX XXX", "XXXXXXXXXXXXXXXX"];
var CITY_RUBBLE = ["                ", "                ", "                ", "                ", "                ", " X  X  XX X  X  "];
var SILO = ["                ", "                ", "                ", "       XX       ", "      XXXX      ", "     XXXXXX     ", "    XXXXXXXX    ", "   XXXXXXXXXX   ", "  XXXXXXXXXXXX  ", " XXXXXXXXXXXXXX "];
var SILO_RUBBLE = ["                ", "                ", "                ", "                ", "                ", "                ", "                ", "                ", "  X  X    X  X  ", " X XX  XX XX X  "];
var BOMBER = ["XXXXXXXX", "X      X", "X  XX  X", "X  XX  X", "X  XX  X", "X  XX  X", "X      X", "XXXXXXXX"];
var SATELLITE = ["      ", " XXXX ", "X XX X", " XXXX "];
var FONT_STRINGS = {
  'A': ["  X  ", " X X ", "XXXXX", "X   X", "X   X", "X   X", "X   X"],
  'B': ["XXXX ", "X   X", "X   X", "XXXX ", "X   X", "X   X", "XXXX "],
  'C': [" XXX ", "X   X", "X    ", "X    ", "X    ", "X   X", " XXX "],
  'D': ["XXXX ", "X   X", "X   X", "X   X", "X   X", "X   X", "XXXX "],
  'E': ["XXXXX", "X    ", "X    ", "XXXX ", "X    ", "X    ", "XXXXX"],
  'F': ["XXXXX", "X    ", "X    ", "XXXX ", "X    ", "X    ", "X    "],
  'G': [" XXX ", "X   X", "X    ", "X  XX", "X   X", "X   X", " XXX "],
  'H': ["X   X", "X   X", "X   X", "XXXXX", "X   X", "X   X", "X   X"],
  'I': ["XXXXX", "  X  ", "  X  ", "  X  ", "  X  ", "  X  ", "XXXXX"],
  'J': ["XXXXX", "    X", "    X", "    X", "    X", "X   X", " XXX "],
  'K': ["X   X", "X  X ", "X X  ", "XX   ", "X X  ", "X  X ", "X   X"],
  'L': ["X    ", "X    ", "X    ", "X    ", "X    ", "X    ", "XXXXX"],
  'M': ["X   X", "XX XX", "X X X", "X   X", "X   X", "X   X", "X   X"],
  'N': ["X   X", "XX  X", "X X X", "X  XX", "X   X", "X   X", "X   X"],
  'O': [" XXX ", "X   X", "X   X", "X   X", "X   X", "X   X", " XXX "],
  'P': ["XXXX ", "X   X", "X   X", "XXXX ", "X    ", "X    ", "X    "],
  'Q': [" XXX ", "X   X", "X   X", "X   X", "X X X", "X  X ", " XX X"],
  'R': ["XXXX ", "X   X", "X   X", "XXXX ", "X X  ", "X  X ", "X   X"],
  'S': [" XXX ", "X   X", "X    ", " XXX ", "    X", "X   X", " XXX "],
  'T': ["XXXXX", "  X  ", "  X  ", "  X  ", "  X  ", "  X  ", "  X  "],
  'U': ["X   X", "X   X", "X   X", "X   X", "X   X", "X   X", " XXX "],
  'V': ["X   X", "X   X", "X   X", "X   X", "X   X", " X X ", "  X  "],
  'W': ["X   X", "X   X", "X   X", "X X X", "X X X", "XX XX", "X   X"],
  'X': ["X   X", "X   X", " X X ", "  X  ", " X X ", "X   X", "X   X"],
  'Y': ["X   X", "X   X", " X X ", "  X  ", "  X  ", "  X  ", "  X  "],
  'Z': ["XXXXX", "    X", "   X ", "  X  ", " X   ", "X    ", "XXXXX"],
  '0': [" XXX ", "X   X", "X  XX", "X X X", "XX  X", "X   X", " XXX "],
  '1': ["  X  ", " XX  ", "  X  ", "  X  ", "  X  ", "  X  ", "XXXXX"],
  '2': [" XXX ", "X   X", "    X", "   X ", "  X  ", " X   ", "XXXXX"],
  '3': [" XXX ", "X   X", "    X", "  XX ", "    X", "X   X", " XXX "],
  '4': ["   X ", "  XX ", " X X ", "X  X ", "XXXXX", "   X ", "   X "],
  '5': ["XXXXX", "X    ", "XXXX ", "    X", "    X", "X   X", " XXX "],
  '6': [" XXX ", "X   X", "X    ", "XXXX ", "X   X", "X   X", " XXX "],
  '7': ["XXXXX", "    X", "   X ", "  X  ", " X   ", " X   ", " X   "],
  '8': [" XXX ", "X   X", "X   X", " XXX ", "X   X", "X   X", " XXX "],
  '9': [" XXX ", "X   X", "X   X", " XXXX", "    X", "X   X", " XXX "],
  ' ': ["     ", "     ", "     ", "     ", "     ", "     ", "     "],
  '.': ["     ", "     ", "     ", "     ", "     ", "  X  ", "  X  "],
  ',': ["     ", "     ", "     ", "     ", "     ", "  X  ", " X   "],
  '!': ["  X  ", "  X  ", "  X  ", "  X  ", "  X  ", "     ", "  X  "],
  '?': [" XXX ", "X   X", "    X", "   X ", "  X  ", "     ", "  X  "],
  '-': ["     ", "     ", "     ", "XXXXX", "     ", "     ", "     "],
  ':': ["     ", "  X  ", "  X  ", "     ", "  X  ", "  X  ", "     "],
  '/': ["    X", "   X ", "   X ", "  X  ", " X   ", " X   ", "X    "]
};
var FONT = {};
for (var _char in FONT_STRINGS) {
  FONT[_char] = FONT_STRINGS[_char].map(function (row) {
    return row.split('').map(function (c) {
      return c === 'X' ? 1 : 0;
    });
  });
}
var CITY_1_NUM = CITY_1.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var CITY_2_NUM = CITY_2.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var CITY_3_NUM = CITY_3.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var CITY_4_NUM = CITY_4.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var CITY_5_NUM = CITY_5.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var CITY_6_NUM = CITY_6.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var CITY_RUBBLE_NUM = CITY_RUBBLE.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var SILO_NUM = SILO.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var BOMBER_NUM = BOMBER.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var SATELLITE_NUM = SATELLITE.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var SILO_RUBBLE_NUM = SILO_RUBBLE.map(function (row) {
  return row.split('').map(function (c) {
    return c === 'X' ? 1 : 0;
  });
});
var TERRAIN = ["00011111100001111110000111111000011111100001111110000111111000011111100001111110000111111000011111100001111110000111111000011111100001111110000111111000011111100001111110000111111000011111100001111110000111111000011111100001111110000111111000011111100001111110000111111"].map(function (row) {
  return row.split('').map(function (c) {
    return c === '1' ? 1 : 0;
  });
})[0];
var COLOR_SCHEMES = [{
  bg: '#000',
  structures: '#0cf',
  abmTrail: '#fff',
  icbmTrail: '#f55',
  crosshair: '#fff',
  expColors: ['#fff', '#ff0', '#f80', '#f00'],
  text: '#0cf',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#07f',
  abmTrail: '#fff',
  icbmTrail: '#f0f',
  crosshair: '#fff',
  expColors: ['#fff', '#0ff', '#07f', '#00f'],
  text: '#07f',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#0f0',
  abmTrail: '#fff',
  icbmTrail: '#f70',
  crosshair: '#fff',
  expColors: ['#fff', '#ff0', '#0f0', '#070'],
  text: '#0f0',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#ff0',
  abmTrail: '#fff',
  icbmTrail: '#f0f',
  crosshair: '#fff',
  expColors: ['#fff', '#ff0', '#f70', '#f00'],
  text: '#ff0',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#f0f',
  abmTrail: '#fff',
  icbmTrail: '#0ff',
  crosshair: '#fff',
  expColors: ['#fff', '#f0f', '#f07', '#f00'],
  text: '#f0f',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#f70',
  abmTrail: '#fff',
  icbmTrail: '#0f7',
  crosshair: '#fff',
  expColors: ['#fff', '#ff0', '#f70', '#f00'],
  text: '#f70',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#70f',
  abmTrail: '#fff',
  icbmTrail: '#ff0',
  crosshair: '#fff',
  expColors: ['#fff', '#f0f', '#70f', '#707'],
  text: '#70f',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#0f7',
  abmTrail: '#fff',
  icbmTrail: '#f07',
  crosshair: '#fff',
  expColors: ['#fff', '#0ff', '#0f7', '#077'],
  text: '#0f7',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#0ff',
  abmTrail: '#fff',
  icbmTrail: '#f77',
  crosshair: '#fff',
  expColors: ['#fff', '#0ff', '#07f', '#00f'],
  text: '#0ff',
  scoreText: '#fff'
}, {
  bg: '#000',
  structures: '#7f0',
  abmTrail: '#fff',
  icbmTrail: '#f07',
  crosshair: '#fff',
  expColors: ['#fff', '#ff0', '#7f0', '#070'],
  text: '#7f0',
  scoreText: '#fff'
}];
var SPRITES = {
  CITY_1: CITY_1_NUM,
  CITY_2: CITY_2_NUM,
  CITY_3: CITY_3_NUM,
  CITY_4: CITY_4_NUM,
  CITY_5: CITY_5_NUM,
  CITY_6: CITY_6_NUM,
  CITY_RUBBLE: CITY_RUBBLE_NUM,
  SILO: SILO_NUM,
  SILO_RUBBLE: SILO_RUBBLE_NUM,
  BOMBER: BOMBER_NUM,
  SATELLITE: SATELLITE_NUM,
  FONT: FONT
};
var InputHandler = function () {
  function InputHandler(canvas) {
    _classCallCheck(this, InputHandler);
    this.canvas = canvas;
    this.mouseX = 128;
    this.mouseY = 100;
    this._keys = new Set();
    this._keyDownBuffer = new Set();
    this._prevKeys = new Set();
    this._onMouseMove = this._onMouseMove.bind(this);
    this._onKeyDown = this._onKeyDown.bind(this);
    this._onKeyUp = this._onKeyUp.bind(this);
    this.canvas.addEventListener('mousemove', this._onMouseMove);
    window.addEventListener('keydown', this._onKeyDown);
    window.addEventListener('keyup', this._onKeyUp);
  }
  return _createClass(InputHandler, [{
    key: "update",
    value: function update() {
      this._prevKeys = new Set(this._keys);
    }
  }, {
    key: "clearBuffer",
    value: function clearBuffer() {
      this._keyDownBuffer.clear();
    }
  }, {
    key: "getCrosshairX",
    value: function getCrosshairX() {
      return this.mouseX;
    }
  }, {
    key: "getCrosshairY",
    value: function getCrosshairY() {
      return this.mouseY;
    }
  }, {
    key: "isSilo1Fire",
    value: function isSilo1Fire() {
      return this._keyDownBuffer.has('Digit1');
    }
  }, {
    key: "isSilo2Fire",
    value: function isSilo2Fire() {
      return this._keyDownBuffer.has('Digit2');
    }
  }, {
    key: "isSilo3Fire",
    value: function isSilo3Fire() {
      return this._keyDownBuffer.has('Digit3');
    }
  }, {
    key: "isStart",
    value: function isStart() {
      return this._keyDownBuffer.has('Enter') || this._keyDownBuffer.has('Space');
    }
  }, {
    key: "isDown",
    value: function isDown(code) {
      return this._keys.has(code);
    }
  }, {
    key: "justPressed",
    value: function justPressed(code) {
      return this._keyDownBuffer.has(code);
    }
  }, {
    key: "reset",
    value: function reset() {
      this._keys.clear();
      this._keyDownBuffer.clear();
    }
  }, {
    key: "_onMouseMove",
    value: function _onMouseMove(e) {
      var rect = this.canvas.getBoundingClientRect();
      var scaleX = CONFIG.LOGICAL_WIDTH / rect.width;
      var scaleY = CONFIG.LOGICAL_HEIGHT / rect.height;
      this.mouseX = MathUtils.clamp((e.clientX - rect.left) * scaleX, 0, 255);
      this.mouseY = MathUtils.clamp((e.clientY - rect.top) * scaleY, 16, 200);
    }
  }, {
    key: "_onKeyDown",
    value: function _onKeyDown(e) {
      this._keys.add(e.code);
      this._keyDownBuffer.add(e.code);
    }
  }, {
    key: "_onKeyUp",
    value: function _onKeyUp(e) {
      this._keys["delete"](e.code);
    }
  }]);
}();
var SoundEngine = function () {
  function SoundEngine() {
    _classCallCheck(this, SoundEngine);
    this.ctx = null;
    this.bomberNode = null;
    this.bomberGain = null;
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
    key: "abmLaunch",
    value: function abmLaunch() {
      this.init();
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(200, this.ctx.currentTime);
      osc.frequency.exponentialRampToValueAtTime(800, this.ctx.currentTime + 0.1);
      gain.gain.setValueAtTime(0.2, this.ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + 0.1);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(this.ctx.currentTime);
      osc.stop(this.ctx.currentTime + 0.1);
    }
  }, {
    key: "abmExplode",
    value: function abmExplode() {
      this._noise(0.1, 400, 0.25);
    }
  }, {
    key: "icbmExplode",
    value: function icbmExplode() {
      this.init();
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(120, this.ctx.currentTime);
      osc.frequency.exponentialRampToValueAtTime(40, this.ctx.currentTime + 0.25);
      gain.gain.setValueAtTime(0.4, this.ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + 0.25);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(this.ctx.currentTime);
      osc.stop(this.ctx.currentTime + 0.25);
    }
  }, {
    key: "cityDestroyed",
    value: function cityDestroyed() {
      this._noise(0.35, 150, 0.35);
    }
  }, {
    key: "incomingWarning",
    value: function incomingWarning() {
      this.init();
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'triangle';
      osc.frequency.setValueAtTime(400, t);
      osc.frequency.linearRampToValueAtTime(800, t + 0.15);
      osc.frequency.linearRampToValueAtTime(400, t + 0.3);
      osc.frequency.linearRampToValueAtTime(800, t + 0.45);
      osc.frequency.linearRampToValueAtTime(400, t + 0.6);
      gain.gain.setValueAtTime(0.25, t);
      gain.gain.exponentialRampToValueAtTime(0.001, t + 0.6);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 0.6);
    }
  }, {
    key: "tallyStart",
    value: function tallyStart() {
      this.init();
      var t = this.ctx.currentTime;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.setValueAtTime(440, t);
      osc.frequency.exponentialRampToValueAtTime(880, t + 0.1);
      gain.gain.setValueAtTime(0.2, t);
      gain.gain.exponentialRampToValueAtTime(0.001, t + 0.1);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(t);
      osc.stop(t + 0.1);
    }
  }, {
    key: "bonusCount",
    value: function bonusCount() {
      this._tone('square', 880, 0.05, 0.15);
    }
  }, {
    key: "bonusCity",
    value: function bonusCity() {
      var _this = this;
      this.init();
      var t = this.ctx.currentTime;
      var freqs = [523.25, 659.25, 783.99];
      freqs.forEach(function (freq, i) {
        var osc = _this.ctx.createOscillator();
        var gain = _this.ctx.createGain();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(freq, t + i * 0.08);
        gain.gain.setValueAtTime(0.2, t + i * 0.08);
        gain.gain.exponentialRampToValueAtTime(0.001, t + i * 0.08 + 0.15);
        osc.connect(gain);
        gain.connect(_this.ctx.destination);
        osc.start(t + i * 0.08);
        osc.stop(t + i * 0.08 + 0.15);
      });
    }
  }, {
    key: "smartBombEvade",
    value: function smartBombEvade() {
      this.init();
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(1200, this.ctx.currentTime);
      osc.frequency.exponentialRampToValueAtTime(300, this.ctx.currentTime + 0.08);
      gain.gain.setValueAtTime(0.2, this.ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + 0.08);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(this.ctx.currentTime);
      osc.stop(this.ctx.currentTime + 0.08);
    }
  }, {
    key: "bomberFlyby",
    value: function bomberFlyby() {
      if (this.bomberNode) return;
      this.init();
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'sawtooth';
      osc.frequency.setValueAtTime(90, this.ctx.currentTime);
      var lfo = this.ctx.createOscillator();
      var lfoGain = this.ctx.createGain();
      lfo.type = 'sine';
      lfo.frequency.setValueAtTime(6, this.ctx.currentTime);
      lfoGain.gain.setValueAtTime(8, this.ctx.currentTime);
      lfo.connect(lfoGain);
      lfoGain.connect(osc.frequency);
      gain.gain.setValueAtTime(0.15, this.ctx.currentTime);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start(this.ctx.currentTime);
      lfo.start(this.ctx.currentTime);
      this.bomberNode = osc;
      this.bomberGain = gain;
    }
  }, {
    key: "bomberFlybyStop",
    value: function bomberFlybyStop() {
      if (!this.bomberNode) return;
      var t = this.ctx.currentTime;
      this.bomberGain.gain.exponentialRampToValueAtTime(0.001, t + 0.1);
      this.bomberNode.stop(t + 0.1);
      this.bomberNode = null;
      this.bomberGain = null;
    }
  }, {
    key: "enemyDestroyed",
    value: function enemyDestroyed() {
      this._noise(0.12, 600, 0.2);
    }
  }, {
    key: "gameOver",
    value: function gameOver() {
      var _this2 = this;
      this.init();
      var t = this.ctx.currentTime;
      var freqs = [392, 349.23, 293.66, 261.63];
      freqs.forEach(function (freq, i) {
        var osc = _this2.ctx.createOscillator();
        var gain = _this2.ctx.createGain();
        osc.type = 'square';
        osc.frequency.setValueAtTime(freq, t + i * 0.2);
        gain.gain.setValueAtTime(0.25, t + i * 0.2);
        gain.gain.exponentialRampToValueAtTime(0.001, t + i * 0.2 + 0.3);
        osc.connect(gain);
        gain.connect(_this2.ctx.destination);
        osc.start(t + i * 0.2);
        osc.stop(t + i * 0.2 + 0.3);
      });
    }
  }]);
}();
var Silo = function () {
  function Silo(x, y, speed, id) {
    _classCallCheck(this, Silo);
    this.x = x;
    this.y = y;
    this.speed = speed;
    this.id = id;
    this.missiles = CONFIG.ABM_PER_SILO;
    this.destroyed = false;
  }
  return _createClass(Silo, [{
    key: "hasMissiles",
    value: function hasMissiles() {
      return !this.destroyed && this.missiles > 0;
    }
  }, {
    key: "fireMissile",
    value: function fireMissile() {
      if (!this.hasMissiles()) return false;
      this.missiles--;
      return true;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x - 8,
        y: this.y - 8,
        w: 16,
        h: 8
      };
    }
  }, {
    key: "destroy",
    value: function destroy() {
      this.destroyed = true;
      this.missiles = 0;
    }
  }, {
    key: "restoreForWave",
    value: function restoreForWave() {
      if (!this.destroyed) {
        this.missiles = CONFIG.ABM_PER_SILO;
      }
    }
  }]);
}();
var ABM = function () {
  function ABM(startX, startY, targetX, targetY, speed) {
    _classCallCheck(this, ABM);
    this.x = startX;
    this.y = startY;
    this.targetX = targetX;
    this.targetY = targetY;
    this.speed = speed;
    this.angle = MathUtils.angle(startX, startY, targetX, targetY);
    this.vx = Math.cos(this.angle) * speed;
    this.vy = Math.sin(this.angle) * speed;
    this.trail = [{
      x: startX,
      y: startY
    }];
    this.reachedTarget = false;
  }
  return _createClass(ABM, [{
    key: "update",
    value: function update() {
      if (this.reachedTarget) return true;
      this.x += this.vx;
      this.y += this.vy;
      this.trail.push({
        x: this.x,
        y: this.y
      });
      if (MathUtils.distance(this.x, this.y, this.targetX, this.targetY) < this.speed) {
        this.reachedTarget = true;
        return true;
      }
      return false;
    }
  }, {
    key: "hasReachedTarget",
    value: function hasReachedTarget() {
      return this.reachedTarget;
    }
  }]);
}();
var ICBM = function () {
  function ICBM(startX, startY, targetX, targetY, speed) {
    _classCallCheck(this, ICBM);
    this.x = startX;
    this.y = startY;
    this.targetX = targetX;
    this.targetY = targetY;
    this.speed = speed;
    this.angle = MathUtils.angle(startX, startY, targetX, targetY);
    this.vx = Math.cos(this.angle) * speed;
    this.vy = Math.sin(this.angle) * speed;
    this.trail = [{
      x: startX,
      y: startY
    }];
    this.isMIRV = false;
    this.hasSplit = false;
    this.splitAltitude = CONFIG.MIRV_SPLIT_MIN_Y + Math.random() * (CONFIG.MIRV_SPLIT_MAX_Y - CONFIG.MIRV_SPLIT_MIN_Y);
  }
  return _createClass(ICBM, [{
    key: "update",
    value: function update() {
      this.x += this.vx;
      this.y += this.vy;
      this.trail.push({
        x: this.x,
        y: this.y
      });
      if (this.isMIRV && !this.hasSplit && this.y >= this.splitAltitude) {
        return 'split';
      }
      if (this.y >= this.targetY) {
        return 'hit';
      }
      return null;
    }
  }, {
    key: "shouldSplit",
    value: function shouldSplit() {
      return this.isMIRV && !this.hasSplit && this.y >= this.splitAltitude;
    }
  }]);
}();
var SmartBomb = function (_ICBM) {
  function SmartBomb(startX, startY, targetX, targetY, speed) {
    _classCallCheck(this, SmartBomb);
    return _callSuper(this, SmartBomb, [startX, startY, targetX, targetY, speed]);
  }
  _inherits(SmartBomb, _ICBM);
  return _createClass(SmartBomb, [{
    key: "update",
    value: function update(explosions) {
      var _iterator = _createForOfIteratorHelper(explosions),
        _step;
      try {
        for (_iterator.s(); !(_step = _iterator.n()).done;) {
          var exp = _step.value;
          var dist = MathUtils.distance(this.x, this.y, exp.x, exp.y);
          if (dist < CONFIG.SMART_BOMB_EVADE_RADIUS + exp.getCurrentRadius()) {
            var angle = MathUtils.angle(exp.x, exp.y, this.x, this.y);
            var perpAngle = angle + Math.PI / 2;
            this.vx = Math.cos(perpAngle) * this.speed;
            this.vy = Math.sin(perpAngle) * this.speed;
            return null;
          }
        }
      } catch (err) {
        _iterator.e(err);
      } finally {
        _iterator.f();
      }
      this.x += this.vx;
      this.y += this.vy;
      this.trail.push({
        x: this.x,
        y: this.y
      });
      if (this.y >= this.targetY) return 'hit';
      return null;
    }
  }]);
}(ICBM);
var Explosion = function () {
  function Explosion(x, y, isEnemy) {
    _classCallCheck(this, Explosion);
    this.x = x;
    this.y = y;
    this.isEnemy = isEnemy;
    this.radius = 0;
    this.maxRadius = CONFIG.EXPLOSION_MAX_RADIUS;
    this.phase = 'grow';
    this.holdCounter = 0;
    this.frameAge = 0;
  }
  return _createClass(Explosion, [{
    key: "update",
    value: function update() {
      this.frameAge++;
      if (this.phase === 'grow') {
        this.radius += CONFIG.EXPLOSION_GROW_RATE;
        if (this.radius >= this.maxRadius) {
          this.radius = this.maxRadius;
          this.phase = 'hold';
        }
      } else if (this.phase === 'hold') {
        this.holdCounter++;
        if (this.holdCounter >= CONFIG.EXPLOSION_HOLD_FRAMES) {
          this.phase = 'shrink';
        }
      } else if (this.phase === 'shrink') {
        this.radius -= CONFIG.EXPLOSION_SHRINK_RATE;
        if (this.radius <= 0) {
          this.radius = 0;
          return false;
        }
      }
      return true;
    }
  }, {
    key: "containsPoint",
    value: function containsPoint(px, py) {
      return MathUtils.pointInExplosion(px, py, this.x, this.y, this.radius);
    }
  }, {
    key: "getCurrentRadius",
    value: function getCurrentRadius() {
      return this.radius;
    }
  }, {
    key: "getColorCycle",
    value: function getColorCycle() {
      return Math.floor(this.frameAge / 5) % 4;
    }
  }]);
}();
var City = function () {
  function City(x, y, spriteIndex) {
    _classCallCheck(this, City);
    this.x = x;
    this.y = y;
    this.spriteIndex = spriteIndex;
    this.alive = true;
  }
  return _createClass(City, [{
    key: "destroy",
    value: function destroy() {
      this.alive = false;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x - 8,
        y: this.y - 3,
        w: 16,
        h: 6
      };
    }
  }]);
}();
var Bomber = function () {
  function Bomber(x, y, vx) {
    _classCallCheck(this, Bomber);
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.active = true;
    this.bombTimer = 60 + Math.random() * 120;
    this.bombCooldown = 0;
  }
  return _createClass(Bomber, [{
    key: "update",
    value: function update() {
      this.x += this.vx;
      if (this.bombCooldown > 0) {
        this.bombCooldown--;
      } else if (this.bombTimer > 0) {
        this.bombTimer--;
      }
    }
  }, {
    key: "canDropBomb",
    value: function canDropBomb() {
      return this.active && this.bombTimer <= 0 && this.bombCooldown === 0;
    }
  }, {
    key: "dropBomb",
    value: function dropBomb() {
      if (!this.canDropBomb()) return null;
      this.bombTimer = 80 + Math.random() * 100;
      this.bombCooldown = 10;
      var targets = [];
      var cityX = [24, 48, 72, 184, 208, 232];
      for (var _i = 0, _cityX = cityX; _i < _cityX.length; _i++) {
        var x = _cityX[_i];
        targets.push({
          x: x,
          y: CONFIG.CITY_Y
        });
      }
      targets.push({
        x: CONFIG.SILO_LEFT_X,
        y: CONFIG.SILO_Y
      });
      targets.push({
        x: CONFIG.SILO_CENTER_X,
        y: CONFIG.SILO_Y
      });
      targets.push({
        x: CONFIG.SILO_RIGHT_X,
        y: CONFIG.SILO_Y
      });
      var target = targets[Math.floor(Math.random() * targets.length)];
      return new EnemyBomb(this.x, this.y, target.x, target.y, 1.0);
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x - 4,
        y: this.y - 2,
        w: 8,
        h: 4
      };
    }
  }]);
}();
var EnemyBomb = function () {
  function EnemyBomb(startX, startY, targetX, targetY, speed) {
    _classCallCheck(this, EnemyBomb);
    this.x = startX;
    this.y = startY;
    this.targetX = targetX;
    this.targetY = targetY;
    this.speed = speed;
    this.angle = MathUtils.angle(startX, startY, targetX, targetY);
    this.vx = Math.cos(this.angle) * speed;
    this.vy = Math.sin(this.angle) * speed;
    this.trail = [{
      x: startX,
      y: startY
    }];
  }
  return _createClass(EnemyBomb, [{
    key: "update",
    value: function update() {
      this.x += this.vx;
      this.y += this.vy;
      this.trail.push({
        x: this.x,
        y: this.y
      });
      if (this.y >= CONFIG.GROUND_Y) {
        return 'hit';
      }
      return null;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x - 1,
        y: this.y - 1,
        w: 2,
        h: 2
      };
    }
  }]);
}();
var Satellite = function () {
  function Satellite(x, y, vx) {
    _classCallCheck(this, Satellite);
    this.x = x;
    this.y = y;
    this.vx = vx;
  }
  return _createClass(Satellite, [{
    key: "update",
    value: function update() {
      this.x += this.vx;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x - 3,
        y: this.y - 2,
        w: 6,
        h: 4
      };
    }
  }]);
}();
var CollisionSystem = {
  checkExplosionsVsEnemies: function checkExplosionsVsEnemies(explosions, icbms, smartBombs, bombers, satellites, frameCount) {
    if (frameCount % 5 !== 0) return [];
    var hits = [];
    var _iterator2 = _createForOfIteratorHelper(explosions),
      _step2;
    try {
      for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
        var exp = _step2.value;
        if (exp.phase === 'shrink') continue;
        var _iterator3 = _createForOfIteratorHelper(icbms),
          _step3;
        try {
          for (_iterator3.s(); !(_step3 = _iterator3.n()).done;) {
            var icbm = _step3.value;
            if (exp.containsPoint(icbm.x, icbm.y)) {
              hits.push({
                type: 'icbm',
                entity: icbm,
                explosion: exp
              });
            }
          }
        } catch (err) {
          _iterator3.e(err);
        } finally {
          _iterator3.f();
        }
        var _iterator4 = _createForOfIteratorHelper(smartBombs),
          _step4;
        try {
          for (_iterator4.s(); !(_step4 = _iterator4.n()).done;) {
            var sb = _step4.value;
            if (exp.containsPoint(sb.x, sb.y)) {
              hits.push({
                type: 'smartBomb',
                entity: sb,
                explosion: exp
              });
            }
          }
        } catch (err) {
          _iterator4.e(err);
        } finally {
          _iterator4.f();
        }
        var _iterator5 = _createForOfIteratorHelper(bombers),
          _step5;
        try {
          for (_iterator5.s(); !(_step5 = _iterator5.n()).done;) {
            var bomber = _step5.value;
            if (exp.containsPoint(bomber.x, bomber.y)) {
              hits.push({
                type: 'bomber',
                entity: bomber,
                explosion: exp
              });
            }
          }
        } catch (err) {
          _iterator5.e(err);
        } finally {
          _iterator5.f();
        }
        var _iterator6 = _createForOfIteratorHelper(satellites),
          _step6;
        try {
          for (_iterator6.s(); !(_step6 = _iterator6.n()).done;) {
            var sat = _step6.value;
            if (exp.containsPoint(sat.x, sat.y)) {
              hits.push({
                type: 'satellite',
                entity: sat,
                explosion: exp
              });
            }
          }
        } catch (err) {
          _iterator6.e(err);
        } finally {
          _iterator6.f();
        }
      }
    } catch (err) {
      _iterator2.e(err);
    } finally {
      _iterator2.f();
    }
    return hits;
  },
  checkICBMsVsCities: function checkICBMsVsCities(icbms, cities) {
    var hits = [];
    var _iterator7 = _createForOfIteratorHelper(icbms),
      _step7;
    try {
      for (_iterator7.s(); !(_step7 = _iterator7.n()).done;) {
        var icbm = _step7.value;
        var _iterator8 = _createForOfIteratorHelper(cities),
          _step8;
        try {
          for (_iterator8.s(); !(_step8 = _iterator8.n()).done;) {
            var city = _step8.value;
            if (!city.alive) continue;
            var rect = city.getRect();
            if (icbm.x >= rect.x && icbm.x <= rect.x + rect.w && icbm.y >= rect.y && icbm.y <= rect.y + rect.h) {
              hits.push({
                icbm: icbm,
                city: city
              });
            }
          }
        } catch (err) {
          _iterator8.e(err);
        } finally {
          _iterator8.f();
        }
      }
    } catch (err) {
      _iterator7.e(err);
    } finally {
      _iterator7.f();
    }
    return hits;
  },
  checkICBMsVsSilos: function checkICBMsVsSilos(icbms, silos) {
    var hits = [];
    var _iterator9 = _createForOfIteratorHelper(icbms),
      _step9;
    try {
      for (_iterator9.s(); !(_step9 = _iterator9.n()).done;) {
        var icbm = _step9.value;
        var _iterator0 = _createForOfIteratorHelper(silos),
          _step0;
        try {
          for (_iterator0.s(); !(_step0 = _iterator0.n()).done;) {
            var silo = _step0.value;
            if (silo.destroyed) continue;
            var rect = silo.getRect();
            if (icbm.x >= rect.x && icbm.x <= rect.x + rect.w && icbm.y >= rect.y && icbm.y <= rect.y + rect.h) {
              hits.push({
                icbm: icbm,
                silo: silo
              });
            }
          }
        } catch (err) {
          _iterator0.e(err);
        } finally {
          _iterator0.f();
        }
      }
    } catch (err) {
      _iterator9.e(err);
    } finally {
      _iterator9.f();
    }
    return hits;
  },
  checkBombsVsCities: function checkBombsVsCities(bombs, cities) {
    var hits = [];
    var _iterator1 = _createForOfIteratorHelper(bombs),
      _step1;
    try {
      for (_iterator1.s(); !(_step1 = _iterator1.n()).done;) {
        var bomb = _step1.value;
        var _iterator10 = _createForOfIteratorHelper(cities),
          _step10;
        try {
          for (_iterator10.s(); !(_step10 = _iterator10.n()).done;) {
            var city = _step10.value;
            if (!city.alive) continue;
            var rect = city.getRect();
            if (bomb.x >= rect.x && bomb.x <= rect.x + rect.w && bomb.y >= rect.y && bomb.y <= rect.y + rect.h) {
              hits.push({
                bomb: bomb,
                city: city
              });
            }
          }
        } catch (err) {
          _iterator10.e(err);
        } finally {
          _iterator10.f();
        }
      }
    } catch (err) {
      _iterator1.e(err);
    } finally {
      _iterator1.f();
    }
    return hits;
  },
  checkBombsVsSilos: function checkBombsVsSilos(bombs, silos) {
    var hits = [];
    var _iterator11 = _createForOfIteratorHelper(bombs),
      _step11;
    try {
      for (_iterator11.s(); !(_step11 = _iterator11.n()).done;) {
        var bomb = _step11.value;
        var _iterator12 = _createForOfIteratorHelper(silos),
          _step12;
        try {
          for (_iterator12.s(); !(_step12 = _iterator12.n()).done;) {
            var silo = _step12.value;
            if (silo.destroyed) continue;
            var rect = silo.getRect();
            if (bomb.x >= rect.x && bomb.x <= rect.x + rect.w && bomb.y >= rect.y && bomb.y <= rect.y + rect.h) {
              hits.push({
                bomb: bomb,
                silo: silo
              });
            }
          }
        } catch (err) {
          _iterator12.e(err);
        } finally {
          _iterator12.f();
        }
      }
    } catch (err) {
      _iterator11.e(err);
    } finally {
      _iterator11.f();
    }
    return hits;
  }
};
var Renderer = {
  drawOctagon: function drawOctagon(ctx, cx, cy, radius, color) {
    ctx.fillStyle = color;
    for (var dy = -radius; dy <= radius; dy++) {
      var ady = Math.abs(dy);
      var dxMax = Math.floor(Math.min((radius - ady) / 0.375, radius - 0.375 * ady));
      if (dxMax >= 0) {
        var x = Math.floor(cx - dxMax);
        var y = Math.floor(cy + dy);
        var width = dxMax * 2 + 1;
        ctx.fillRect(x, y, width, 1);
      }
    }
  },
  drawSprite: function drawSprite(ctx, sprite, x, y, color) {
    ctx.fillStyle = color;
    for (var row = 0; row < sprite.length; row++) {
      for (var col = 0; col < sprite[row].length; col++) {
        if (sprite[row][col]) {
          ctx.fillRect(x + col, y + row, 1, 1);
        }
      }
    }
  },
  drawText: function drawText(ctx, text, x, y, color) {
    var currentX = x;
    for (var i = 0; i < text.length; i++) {
      var _char2 = text[i];
      if (_char2 === ' ') {
        currentX += 6;
        continue;
      }
      var sprite = SPRITES.FONT[_char2];
      if (sprite) {
        this.drawSprite(ctx, sprite, currentX, y, color);
        currentX += 6;
      } else {
        currentX += 6;
      }
    }
  },
  drawCenteredText: function drawCenteredText(ctx, text, y, color) {
    var width = text.length * 6 - 1;
    var x = Math.floor((CONFIG.LOGICAL_WIDTH - width) / 2);
    this.drawText(ctx, text, x, y, color);
  },
  render: function render(ctx, state) {
    var cs = state.colorScheme || COLOR_SCHEMES[0];
    ctx.fillStyle = cs.bg;
    ctx.fillRect(0, 0, CONFIG.LOGICAL_WIDTH, CONFIG.LOGICAL_HEIGHT);
    ctx.fillStyle = cs.structures;
    ctx.fillRect(0, CONFIG.GROUND_Y, CONFIG.LOGICAL_WIDTH, CONFIG.GROUND_HEIGHT);
    ctx.fillStyle = cs.structures;
    for (var x = 0; x < TERRAIN.length && x < CONFIG.LOGICAL_WIDTH; x++) {
      if (TERRAIN[x]) {
        ctx.fillRect(x, CONFIG.GROUND_Y - 1, 1, 1);
      }
    }
    if (state.state === 'attract') {
      this.renderAttractScreen(ctx, cs, state);
    } else if (state.state === 'gameOver') {
      this.renderGameOver(ctx, cs, state);
    } else {
      this.renderGameplay(ctx, state, cs);
    }
  },
  renderAttractScreen: function renderAttractScreen(ctx, cs, state) {
    this.renderGameplay(ctx, state, cs);
    var titleOpacity = Math.max(0, 1 - state.attractAnimationFrame / 200);
    if (titleOpacity > 0) {
      ctx.globalAlpha = titleOpacity;
      this.drawCenteredText(ctx, 'USE', 40, cs.text);
      this.drawCenteredText(ctx, 'MISSILE', 50, cs.text);
      this.drawCenteredText(ctx, 'COMMAND', 60, cs.text);
      ctx.globalAlpha = 1.0;
    }
    var _iterator13 = _createForOfIteratorHelper(state.attractExplosions),
      _step13;
    try {
      for (_iterator13.s(); !(_step13 = _iterator13.n()).done;) {
        var exp = _step13.value;
        var colorIdx = exp.getColorCycle();
        var color = cs.expColors[colorIdx];
        this.drawOctagon(ctx, Math.floor(exp.x), Math.floor(exp.y), Math.floor(exp.radius), color);
      }
    } catch (err) {
      _iterator13.e(err);
    } finally {
      _iterator13.f();
    }
    if (state.attractAnimationFrame > 220) {
      this.drawCenteredText(ctx, 'DEFEND CITIES', 85, cs.text);
      this.drawCenteredText(ctx, 'MOUSE TO AIM', 110, cs.scoreText);
      this.drawCenteredText(ctx, 'KEYS 1 2 3 FIRE SILOS', 120, cs.scoreText);
    }
    var scrollOffset = Math.floor(state.frameCount / 2 % 300) - 50;
    this.drawText(ctx, 'PRESS ENTER TO START', scrollOffset, 190, cs.text);
    if (state.highScore > 0) {
      this.drawCenteredText(ctx, "HIGH ".concat(state.highScore), 180, cs.scoreText);
    }
  },
  renderGameOver: function renderGameOver(ctx, cs, state) {
    this.renderGameplay(ctx, state, cs);
    this.drawCenteredText(ctx, 'THE END', 100, cs.text);
    this.drawCenteredText(ctx, "SCORE ".concat(state.score), 120, cs.scoreText);
    if (state.score === state.highScore && state.score > 0) {
      this.drawCenteredText(ctx, 'NEW HIGH SCORE', 140, cs.text);
    }
    this.drawCenteredText(ctx, 'PRESS ENTER TO RESTART', 170, cs.text);
  },
  renderGameplay: function renderGameplay(ctx, state, cs) {
    for (var i = 0; i < state.cities.length; i++) {
      var city = state.cities[i];
      if (city.alive) {
        var sprite = SPRITES["CITY_".concat(city.spriteIndex + 1)];
        this.drawSprite(ctx, sprite, city.x - 8, city.y - 3, cs.structures);
      } else {
        this.drawSprite(ctx, SPRITES.CITY_RUBBLE, city.x - 8, city.y - 3, cs.structures);
      }
    }
    var _iterator14 = _createForOfIteratorHelper(state.silos),
      _step14;
    try {
      for (_iterator14.s(); !(_step14 = _iterator14.n()).done;) {
        var silo = _step14.value;
        if (!silo.destroyed) {
          this.drawSprite(ctx, SPRITES.SILO, silo.x - 8, silo.y - 8, cs.structures);
          if (silo.missiles > 0) {
            var countStr = String(silo.missiles);
            this.drawText(ctx, countStr, silo.x - 2, silo.y + 2, cs.text);
          }
        } else {
          this.drawSprite(ctx, SPRITES.SILO_RUBBLE, silo.x - 8, silo.y - 4, cs.structures);
        }
      }
    } catch (err) {
      _iterator14.e(err);
    } finally {
      _iterator14.f();
    }
    ctx.fillStyle = cs.abmTrail;
    var _iterator15 = _createForOfIteratorHelper(state.persistentABMTrails),
      _step15;
    try {
      for (_iterator15.s(); !(_step15 = _iterator15.n()).done;) {
        var trail = _step15.value;
        var _iterator22 = _createForOfIteratorHelper(trail),
          _step22;
        try {
          for (_iterator22.s(); !(_step22 = _iterator22.n()).done;) {
            var pt = _step22.value;
            ctx.fillRect(Math.floor(pt.x), Math.floor(pt.y), 1, 1);
          }
        } catch (err) {
          _iterator22.e(err);
        } finally {
          _iterator22.f();
        }
      }
    } catch (err) {
      _iterator15.e(err);
    } finally {
      _iterator15.f();
    }
    ctx.fillStyle = cs.abmTrail;
    var _iterator16 = _createForOfIteratorHelper(state.abms),
      _step16;
    try {
      for (_iterator16.s(); !(_step16 = _iterator16.n()).done;) {
        var abm = _step16.value;
        var _iterator23 = _createForOfIteratorHelper(abm.trail),
          _step23;
        try {
          for (_iterator23.s(); !(_step23 = _iterator23.n()).done;) {
            var _pt = _step23.value;
            ctx.fillRect(Math.floor(_pt.x), Math.floor(_pt.y), 1, 1);
          }
        } catch (err) {
          _iterator23.e(err);
        } finally {
          _iterator23.f();
        }
      }
    } catch (err) {
      _iterator16.e(err);
    } finally {
      _iterator16.f();
    }
    ctx.fillStyle = cs.icbmTrail;
    var _iterator17 = _createForOfIteratorHelper(state.persistentICBMTrails),
      _step17;
    try {
      for (_iterator17.s(); !(_step17 = _iterator17.n()).done;) {
        var _trail = _step17.value;
        var _iterator24 = _createForOfIteratorHelper(_trail),
          _step24;
        try {
          for (_iterator24.s(); !(_step24 = _iterator24.n()).done;) {
            var _pt2 = _step24.value;
            ctx.fillRect(Math.floor(_pt2.x), Math.floor(_pt2.y), 1, 1);
          }
        } catch (err) {
          _iterator24.e(err);
        } finally {
          _iterator24.f();
        }
      }
    } catch (err) {
      _iterator17.e(err);
    } finally {
      _iterator17.f();
    }
    ctx.fillStyle = cs.icbmTrail;
    var allIcbms = [].concat(_toConsumableArray(state.icbms), _toConsumableArray(state.smartBombs), _toConsumableArray(state.enemyBombs));
    var _iterator18 = _createForOfIteratorHelper(allIcbms),
      _step18;
    try {
      for (_iterator18.s(); !(_step18 = _iterator18.n()).done;) {
        var icbm = _step18.value;
        var _iterator25 = _createForOfIteratorHelper(icbm.trail),
          _step25;
        try {
          for (_iterator25.s(); !(_step25 = _iterator25.n()).done;) {
            var _pt3 = _step25.value;
            ctx.fillRect(Math.floor(_pt3.x), Math.floor(_pt3.y), 1, 1);
          }
        } catch (err) {
          _iterator25.e(err);
        } finally {
          _iterator25.f();
        }
      }
    } catch (err) {
      _iterator18.e(err);
    } finally {
      _iterator18.f();
    }
    var _iterator19 = _createForOfIteratorHelper(state.explosions),
      _step19;
    try {
      for (_iterator19.s(); !(_step19 = _iterator19.n()).done;) {
        var exp = _step19.value;
        var colorIdx = exp.getColorCycle();
        var color = cs.expColors[colorIdx];
        this.drawOctagon(ctx, Math.floor(exp.x), Math.floor(exp.y), Math.floor(exp.radius), color);
      }
    } catch (err) {
      _iterator19.e(err);
    } finally {
      _iterator19.f();
    }
    var _iterator20 = _createForOfIteratorHelper(state.bombers),
      _step20;
    try {
      for (_iterator20.s(); !(_step20 = _iterator20.n()).done;) {
        var bomber = _step20.value;
        if (bomber.active) {
          this.drawSprite(ctx, SPRITES.BOMBER, bomber.x - 4, bomber.y - 2, cs.text);
        }
      }
    } catch (err) {
      _iterator20.e(err);
    } finally {
      _iterator20.f();
    }
    var _iterator21 = _createForOfIteratorHelper(state.satellites),
      _step21;
    try {
      for (_iterator21.s(); !(_step21 = _iterator21.n()).done;) {
        var sat = _step21.value;
        if (sat.active) {
          this.drawSprite(ctx, SPRITES.SATELLITE, sat.x - 3, sat.y - 2, cs.text);
        }
      }
    } catch (err) {
      _iterator21.e(err);
    } finally {
      _iterator21.f();
    }
    ctx.strokeStyle = cs.crosshair;
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(state.crosshairX - 5, state.crosshairY);
    ctx.lineTo(state.crosshairX + 5, state.crosshairY);
    ctx.moveTo(state.crosshairX, state.crosshairY - 5);
    ctx.lineTo(state.crosshairX, state.crosshairY + 5);
    ctx.stroke();
    this.drawText(ctx, "SCORE ".concat(state.score), 10, 5, cs.scoreText);
    var waveText = "WAVE ".concat(state.wave);
    var waveWidth = waveText.length * 6 - 1;
    this.drawText(ctx, waveText, CONFIG.LOGICAL_WIDTH - waveWidth - 10, 5, cs.scoreText);
    if (state.state === 'tally') {
      this.renderTally(ctx, state, cs);
    }
  },
  renderTally: function renderTally(ctx, state, cs) {
    var y = 80;
    this.drawCenteredText(ctx, "WAVE ".concat(state.wave, " COMPLETE"), y, cs.text);
    y += 20;
    this.drawCenteredText(ctx, "MISSILES ".concat(state.tallyMissilesLeft, " X 5"), y, cs.text);
    y += 10;
    this.drawCenteredText(ctx, "CITIES ".concat(state.tallyCitiesLeft, " X 100"), y, cs.text);
    y += 10;
    this.drawCenteredText(ctx, "MULTIPLIER ".concat(state.scoreMultiplier, "X"), y, cs.text);
  }
};
var Game = function () {
  function Game(canvas, input, soundEngine) {
    _classCallCheck(this, Game);
    this.canvas = canvas;
    this.input = input;
    this.sound = soundEngine;
    this.state = 'attract';
    this.score = 0;
    this.highScore = 0;
    this.wave = 0;
    this.scoreMultiplier = 1;
    this.nextBonusCity = CONFIG.BONUS_CITY_THRESHOLD;
    this.colorScheme = COLOR_SCHEMES[0];
    this.attractExplosions = [];
    this.attractAnimationFrame = 0;
    this.silos = [];
    this.cities = [];
    this.abms = [];
    this.icbms = [];
    this.smartBombs = [];
    this.bombers = [];
    this.satellites = [];
    this.explosions = [];
    this.enemyBombs = [];
    this.persistentABMTrails = [];
    this.persistentICBMTrails = [];
    this.crosshairX = 128;
    this.crosshairY = 100;
    this.frameCount = 0;
    this.stateTimer = 0;
    this.attackSlots = [];
    this.nextAttackTimer = 0;
    this.waveAttacksSpawned = 0;
    this.waveAttacksTotal = 0;
    this.tallyMissilesLeft = 0;
    this.tallyCitiesLeft = 0;
    this.initGame();
  }
  return _createClass(Game, [{
    key: "initGame",
    value: function initGame() {
      this.silos = [new Silo(CONFIG.SILO_LEFT_X, CONFIG.SILO_Y, CONFIG.ABM_SPEED_SIDE, 0), new Silo(CONFIG.SILO_CENTER_X, CONFIG.SILO_Y, CONFIG.ABM_SPEED_CENTER, 1), new Silo(CONFIG.SILO_RIGHT_X, CONFIG.SILO_Y, CONFIG.ABM_SPEED_SIDE, 2)];
      this.cities = CONFIG.CITY_POSITIONS.map(function (x, i) {
        return new City(x, CONFIG.CITY_Y, i);
      });
    }
  }, {
    key: "startGame",
    value: function startGame() {
      this.score = 0;
      this.wave = 0;
      this.scoreMultiplier = 1;
      this.nextBonusCity = CONFIG.BONUS_CITY_THRESHOLD;
      this.initGame();
      this.startWave();
    }
  }, {
    key: "checkBonusCity",
    value: function checkBonusCity() {
      if (this.score >= this.nextBonusCity) {
        var _iterator26 = _createForOfIteratorHelper(this.cities),
          _step26;
        try {
          for (_iterator26.s(); !(_step26 = _iterator26.n()).done;) {
            var city = _step26.value;
            if (!city.alive) {
              city.alive = true;
              this.sound.bonusCity();
              this.nextBonusCity += CONFIG.BONUS_CITY_THRESHOLD;
              return;
            }
          }
        } catch (err) {
          _iterator26.e(err);
        } finally {
          _iterator26.f();
        }
        this.nextBonusCity += CONFIG.BONUS_CITY_THRESHOLD;
      }
    }
  }, {
    key: "startWave",
    value: function startWave() {
      this.wave++;
      this.state = 'waveStart';
      this.stateTimer = CONFIG.WAVE_START_DURATION;
      var schemeIndex = Math.floor((this.wave - 1) / 2) % COLOR_SCHEMES.length;
      this.colorScheme = COLOR_SCHEMES[schemeIndex];
      var _iterator27 = _createForOfIteratorHelper(this.silos),
        _step27;
      try {
        for (_iterator27.s(); !(_step27 = _iterator27.n()).done;) {
          var silo = _step27.value;
          silo.restoreForWave();
        }
      } catch (err) {
        _iterator27.e(err);
      } finally {
        _iterator27.f();
      }
      this.abms = [];
      this.icbms = [];
      this.smartBombs = [];
      this.bombers = [];
      this.satellites = [];
      this.explosions = [];
      this.enemyBombs = [];
      this.attackSlots = [];
      this.persistentABMTrails = [];
      this.persistentICBMTrails = [];
      this.waveAttacksTotal = 2 + this.wave;
      this.waveAttacksSpawned = 0;
      this.nextAttackTimer = 30;
      this.sound.incomingWarning();
    }
  }, {
    key: "launchABM",
    value: function launchABM(silo, targetX, targetY) {
      if (!silo.fireMissile()) return;
      var abm = new ABM(silo.x, silo.y - 10, targetX, targetY, silo.speed);
      this.abms.push(abm);
      this.sound.abmLaunch();
    }
  }, {
    key: "spawnAttack",
    value: function spawnAttack() {
      if (this.waveAttacksSpawned >= this.waveAttacksTotal) return;
      if (this.attackSlots.length >= CONFIG.MAX_ICBM_SLOTS) return;
      var targets = [];
      var _iterator28 = _createForOfIteratorHelper(this.cities),
        _step28;
      try {
        for (_iterator28.s(); !(_step28 = _iterator28.n()).done;) {
          var city = _step28.value;
          if (city.alive) targets.push({
            x: city.x,
            y: city.y
          });
        }
      } catch (err) {
        _iterator28.e(err);
      } finally {
        _iterator28.f();
      }
      var _iterator29 = _createForOfIteratorHelper(this.silos),
        _step29;
      try {
        for (_iterator29.s(); !(_step29 = _iterator29.n()).done;) {
          var silo = _step29.value;
          if (!silo.destroyed) targets.push({
            x: silo.x,
            y: silo.y
          });
        }
      } catch (err) {
        _iterator29.e(err);
      } finally {
        _iterator29.f();
      }
      if (targets.length === 0) return;
      var target = targets[Math.floor(Math.random() * targets.length)];
      var startX = Math.random() * CONFIG.LOGICAL_WIDTH;
      var speed = 0.4 + this.wave * 0.05;
      var icbm = new ICBM(startX, 0, target.x, target.y, speed);
      if (this.wave >= 3 && Math.random() < CONFIG.MIRV_SPLIT_CHANCE) {
        icbm.isMIRV = true;
      }
      this.icbms.push(icbm);
      this.attackSlots.push(icbm);
      this.waveAttacksSpawned++;
    }
  }, {
    key: "spawnBomber",
    value: function spawnBomber() {
      if (this.wave < 5) return;
      if (this.bombers.length >= 2) return;
      var fromLeft = Math.random() < 0.5;
      var x = fromLeft ? 0 : CONFIG.LOGICAL_WIDTH;
      var y = 30 + Math.random() * 30;
      var vx = fromLeft ? CONFIG.BOMBER_SPEED : -CONFIG.BOMBER_SPEED;
      var bomber = new Bomber(x, y, vx);
      this.bombers.push(bomber);
    }
  }, {
    key: "spawnSatellite",
    value: function spawnSatellite() {
      if (this.wave < 7) return;
      if (this.satellites.length >= 1) return;
      var fromLeft = Math.random() < 0.5;
      var x = fromLeft ? 0 : CONFIG.LOGICAL_WIDTH;
      var y = 10 + Math.random() * 20;
      var vx = fromLeft ? CONFIG.SATELLITE_SPEED : -CONFIG.SATELLITE_SPEED;
      var satellite = new Satellite(x, y, vx);
      this.satellites.push(satellite);
    }
  }, {
    key: "update",
    value: function update() {
      this.frameCount++;
      this.input.update();
      this.crosshairX = this.input.getCrosshairX();
      this.crosshairY = this.input.getCrosshairY();
      if (this.state === 'attract') {
        this.updateAttract();
      } else if (this.state === 'waveStart') {
        this.updateWaveStart();
      } else if (this.state === 'playing') {
        this.updatePlaying();
      } else if (this.state === 'tally') {
        this.updateTally();
      } else if (this.state === 'gameOver') {
        this.updateGameOver();
      }
      this.input.clearBuffer();
    }
  }, {
    key: "updateAttract",
    value: function updateAttract() {
      this.attractAnimationFrame++;
      if (this.attractAnimationFrame < 200 && this.attractAnimationFrame % 10 === 0) {
        var x = 60 + Math.random() * 136;
        var y = 45 + Math.random() * 30;
        this.attractExplosions.push(new Explosion(x, y, false));
      }
      this.attractExplosions = this.attractExplosions.filter(function (exp) {
        return exp.update();
      });
      if (this.attractAnimationFrame > 400) {
        this.attractAnimationFrame = 0;
        this.attractExplosions = [];
      }
      if (this.input.isStart()) {
        this.startGame();
      }
    }
  }, {
    key: "updateWaveStart",
    value: function updateWaveStart() {
      this.stateTimer--;
      if (this.stateTimer <= 0) {
        this.state = 'playing';
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying() {
      var _this3 = this;
      if (this.input.isSilo1Fire() && this.silos[0].hasMissiles()) {
        this.launchABM(this.silos[0], this.crosshairX, this.crosshairY);
      }
      if (this.input.isSilo2Fire() && this.silos[1].hasMissiles()) {
        this.launchABM(this.silos[1], this.crosshairX, this.crosshairY);
      }
      if (this.input.isSilo3Fire() && this.silos[2].hasMissiles()) {
        this.launchABM(this.silos[2], this.crosshairX, this.crosshairY);
      }
      this.abms = this.abms.filter(function (abm) {
        var reached = abm.update();
        if (reached) {
          _this3.explosions.push(new Explosion(abm.targetX, abm.targetY, false));
          _this3.sound.abmExplode();
          _this3.persistentABMTrails.push(_toConsumableArray(abm.trail));
          return false;
        }
        return true;
      });
      this.icbms = this.icbms.filter(function (icbm) {
        var result = icbm.update();
        if (result === 'split') {
          var numChildren = 2 + Math.floor(Math.random() * 2);
          for (var i = 0; i < numChildren; i++) {
            var targets = [];
            var _iterator30 = _createForOfIteratorHelper(_this3.cities),
              _step30;
            try {
              for (_iterator30.s(); !(_step30 = _iterator30.n()).done;) {
                var city = _step30.value;
                if (city.alive) targets.push({
                  x: city.x,
                  y: city.y
                });
              }
            } catch (err) {
              _iterator30.e(err);
            } finally {
              _iterator30.f();
            }
            var _iterator31 = _createForOfIteratorHelper(_this3.silos),
              _step31;
            try {
              for (_iterator31.s(); !(_step31 = _iterator31.n()).done;) {
                var silo = _step31.value;
                if (!silo.destroyed) targets.push({
                  x: silo.x,
                  y: silo.y
                });
              }
            } catch (err) {
              _iterator31.e(err);
            } finally {
              _iterator31.f();
            }
            if (targets.length > 0) {
              var target = targets[Math.floor(Math.random() * targets.length)];
              var child = new ICBM(icbm.x, icbm.y, target.x, target.y, icbm.speed);
              _this3.icbms.push(child);
            }
          }
          icbm.hasSplit = true;
          return false;
        } else if (result === 'hit') {
          _this3.explosions.push(new Explosion(icbm.x, icbm.y, true));
          _this3.sound.icbmExplode();
          _this3.persistentICBMTrails.push(_toConsumableArray(icbm.trail));
          var idx = _this3.attackSlots.indexOf(icbm);
          if (idx >= 0) _this3.attackSlots.splice(idx, 1);
          return false;
        }
        return true;
      });
      this.smartBombs = this.smartBombs.filter(function (sb) {
        var result = sb.update(_this3.explosions);
        if (result === 'hit') {
          _this3.explosions.push(new Explosion(sb.x, sb.y, true));
          _this3.sound.icbmExplode();
          _this3.persistentICBMTrails.push(_toConsumableArray(sb.trail));
          var idx = _this3.attackSlots.indexOf(sb);
          if (idx >= 0) _this3.attackSlots.splice(idx, 1);
          return false;
        }
        return true;
      });
      this.enemyBombs = this.enemyBombs.filter(function (bomb) {
        var result = bomb.update();
        if (result === 'hit') {
          _this3.explosions.push(new Explosion(bomb.x, bomb.y, true));
          _this3.sound.icbmExplode();
          _this3.persistentICBMTrails.push(_toConsumableArray(bomb.trail));
          return false;
        }
        return true;
      });
      this.bombers = this.bombers.filter(function (bomber) {
        bomber.update();
        if (bomber.active && bomber.canDropBomb()) {
          var bomb = bomber.dropBomb();
          if (bomb) {
            _this3.enemyBombs.push(bomb);
          }
        }
        if (bomber.x < -20 || bomber.x > CONFIG.LOGICAL_WIDTH + 20) {
          return false;
        }
        return true;
      });
      this.satellites = this.satellites.filter(function (sat) {
        sat.update();
        if (sat.x < -20 || sat.x > CONFIG.LOGICAL_WIDTH + 20) {
          return false;
        }
        return true;
      });
      this.explosions = this.explosions.filter(function (exp) {
        return exp.update();
      });
      var hits = CollisionSystem.checkExplosionsVsEnemies(this.explosions, this.icbms, this.smartBombs, this.bombers, this.satellites, this.frameCount);
      var _iterator32 = _createForOfIteratorHelper(hits),
        _step32;
      try {
        var _loop = function _loop() {
          var hit = _step32.value;
          if (hit.type === 'icbm') {
            _this3.persistentICBMTrails.push(_toConsumableArray(hit.entity.trail));
            _this3.icbms = _this3.icbms.filter(function (i) {
              return i !== hit.entity;
            });
            var idx = _this3.attackSlots.indexOf(hit.entity);
            if (idx >= 0) _this3.attackSlots.splice(idx, 1);
            _this3.score += CONFIG.SCORE_MISSILE * _this3.scoreMultiplier;
            _this3.checkBonusCity();
            _this3.sound.enemyDestroyed();
          } else if (hit.type === 'smartBomb') {
            _this3.persistentICBMTrails.push(_toConsumableArray(hit.entity.trail));
            _this3.smartBombs = _this3.smartBombs.filter(function (sb) {
              return sb !== hit.entity;
            });
            var _idx = _this3.attackSlots.indexOf(hit.entity);
            if (_idx >= 0) _this3.attackSlots.splice(_idx, 1);
            _this3.score += CONFIG.SCORE_SMART_BOMB * _this3.scoreMultiplier;
            _this3.checkBonusCity();
            _this3.sound.enemyDestroyed();
          } else if (hit.type === 'bomber') {
            hit.entity.active = false;
            _this3.score += CONFIG.SCORE_BOMBER * _this3.scoreMultiplier;
            _this3.checkBonusCity();
            _this3.sound.enemyDestroyed();
          } else if (hit.type === 'satellite') {
            hit.entity.active = false;
            _this3.score += CONFIG.SCORE_SATELLITE * _this3.scoreMultiplier;
            _this3.checkBonusCity();
            _this3.sound.enemyDestroyed();
          }
        };
        for (_iterator32.s(); !(_step32 = _iterator32.n()).done;) {
          _loop();
        }
      } catch (err) {
        _iterator32.e(err);
      } finally {
        _iterator32.f();
      }
      var cityHits = CollisionSystem.checkICBMsVsCities(this.icbms, this.cities);
      var _iterator33 = _createForOfIteratorHelper(cityHits),
        _step33;
      try {
        var _loop2 = function _loop2() {
          var _step33$value = _step33.value,
            icbm = _step33$value.icbm,
            city = _step33$value.city;
          city.destroy();
          _this3.persistentICBMTrails.push(_toConsumableArray(icbm.trail));
          _this3.icbms = _this3.icbms.filter(function (i) {
            return i !== icbm;
          });
          var idx = _this3.attackSlots.indexOf(icbm);
          if (idx >= 0) _this3.attackSlots.splice(idx, 1);
          _this3.explosions.push(new Explosion(city.x, city.y, true));
          _this3.sound.cityDestroyed();
        };
        for (_iterator33.s(); !(_step33 = _iterator33.n()).done;) {
          _loop2();
        }
      } catch (err) {
        _iterator33.e(err);
      } finally {
        _iterator33.f();
      }
      var siloHits = CollisionSystem.checkICBMsVsSilos(this.icbms, this.silos);
      var _iterator34 = _createForOfIteratorHelper(siloHits),
        _step34;
      try {
        var _loop3 = function _loop3() {
          var _step34$value = _step34.value,
            icbm = _step34$value.icbm,
            silo = _step34$value.silo;
          silo.destroy();
          _this3.persistentICBMTrails.push(_toConsumableArray(icbm.trail));
          _this3.icbms = _this3.icbms.filter(function (i) {
            return i !== icbm;
          });
          var idx = _this3.attackSlots.indexOf(icbm);
          if (idx >= 0) _this3.attackSlots.splice(idx, 1);
          _this3.explosions.push(new Explosion(silo.x, silo.y, true));
          _this3.sound.cityDestroyed();
        };
        for (_iterator34.s(); !(_step34 = _iterator34.n()).done;) {
          _loop3();
        }
      } catch (err) {
        _iterator34.e(err);
      } finally {
        _iterator34.f();
      }
      var bombCityHits = CollisionSystem.checkBombsVsCities(this.enemyBombs, this.cities);
      var _iterator35 = _createForOfIteratorHelper(bombCityHits),
        _step35;
      try {
        var _loop4 = function _loop4() {
          var _step35$value = _step35.value,
            bomb = _step35$value.bomb,
            city = _step35$value.city;
          city.destroy();
          _this3.enemyBombs = _this3.enemyBombs.filter(function (b) {
            return b !== bomb;
          });
          _this3.explosions.push(new Explosion(city.x, city.y, true));
          _this3.sound.cityDestroyed();
        };
        for (_iterator35.s(); !(_step35 = _iterator35.n()).done;) {
          _loop4();
        }
      } catch (err) {
        _iterator35.e(err);
      } finally {
        _iterator35.f();
      }
      var bombSiloHits = CollisionSystem.checkBombsVsSilos(this.enemyBombs, this.silos);
      var _iterator36 = _createForOfIteratorHelper(bombSiloHits),
        _step36;
      try {
        var _loop5 = function _loop5() {
          var _step36$value = _step36.value,
            bomb = _step36$value.bomb,
            silo = _step36$value.silo;
          silo.destroy();
          _this3.enemyBombs = _this3.enemyBombs.filter(function (b) {
            return b !== bomb;
          });
          _this3.explosions.push(new Explosion(silo.x, silo.y, true));
          _this3.sound.cityDestroyed();
        };
        for (_iterator36.s(); !(_step36 = _iterator36.n()).done;) {
          _loop5();
        }
      } catch (err) {
        _iterator36.e(err);
      } finally {
        _iterator36.f();
      }
      this.nextAttackTimer--;
      if (this.nextAttackTimer <= 0) {
        this.spawnAttack();
        this.nextAttackTimer = Math.max(20, 60 - this.wave * 3);
      }
      if (this.wave >= 5 && this.frameCount % 300 === 0) {
        this.spawnBomber();
      }
      if (this.wave >= 7 && this.frameCount % 400 === 0) {
        this.spawnSatellite();
      }
      var allSpawnsComplete = this.waveAttacksSpawned >= this.waveAttacksTotal;
      var noActiveThreats = this.icbms.length === 0 && this.smartBombs.length === 0 && this.enemyBombs.length === 0;
      if (allSpawnsComplete && noActiveThreats) {
        this.startTally();
      }
      var allCitiesDead = this.cities.every(function (c) {
        return !c.alive;
      });
      if (allCitiesDead) {
        this.state = 'gameOver';
        this.sound.gameOver();
        if (this.score > this.highScore) {
          this.highScore = this.score;
        }
      }
    }
  }, {
    key: "startTally",
    value: function startTally() {
      this.state = 'tally';
      this.stateTimer = 0;
      this.tallyMissilesLeft = this.silos.reduce(function (sum, s) {
        return sum + s.missiles;
      }, 0);
      this.tallyCitiesLeft = this.cities.filter(function (c) {
        return c.alive;
      }).length;
      this.sound.tallyStart();
    }
  }, {
    key: "updateTally",
    value: function updateTally() {
      this.stateTimer++;
      if (this.stateTimer % CONFIG.BONUS_TICK_INTERVAL === 0) {
        if (this.tallyMissilesLeft > 0) {
          this.tallyMissilesLeft--;
          this.score += CONFIG.SCORE_ABM_BONUS * this.scoreMultiplier;
          this.checkBonusCity();
          this.sound.bonusCount();
        } else if (this.tallyCitiesLeft > 0) {
          this.tallyCitiesLeft--;
          this.score += CONFIG.SCORE_CITY_BONUS * this.scoreMultiplier;
          this.checkBonusCity();
          this.sound.bonusCity();
        } else {
          if (this.wave % 2 === 0 && this.scoreMultiplier < 6) {
            this.scoreMultiplier++;
          }
          this.startWave();
        }
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver() {
      if (this.input.isStart()) {
        this.startGame();
      }
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        silos: this.silos,
        cities: this.cities,
        abms: this.abms,
        icbms: this.icbms,
        smartBombs: this.smartBombs,
        bombers: this.bombers,
        satellites: this.satellites,
        explosions: this.explosions,
        enemyBombs: this.enemyBombs,
        persistentABMTrails: this.persistentABMTrails,
        persistentICBMTrails: this.persistentICBMTrails,
        score: this.score,
        highScore: this.highScore,
        wave: this.wave,
        scoreMultiplier: this.scoreMultiplier,
        crosshairX: this.crosshairX,
        crosshairY: this.crosshairY,
        stateTimer: this.stateTimer,
        tallyMissilesLeft: this.tallyMissilesLeft,
        tallyCitiesLeft: this.tallyCitiesLeft,
        frameCount: this.frameCount,
        colorScheme: this.colorScheme,
        attractExplosions: this.attractExplosions,
        attractAnimationFrame: this.attractAnimationFrame
      };
    }
  }]);
}();
var canvas = document.getElementById('game');
var ctx = canvas.getContext('2d', {
  alpha: false
});
canvas.width = CONFIG.LOGICAL_WIDTH * CONFIG.SCALE;
canvas.height = CONFIG.LOGICAL_HEIGHT * CONFIG.SCALE;
ctx.imageSmoothingEnabled = false;
ctx.scale(CONFIG.SCALE, CONFIG.SCALE);
var input = new InputHandler(canvas);
var soundEngine = new SoundEngine();
var game = new Game(canvas, input, soundEngine);
var lastTime = 0;
var FIXED_DT = 1000 / 60;
var accumulator = 0;
function gameLoop(currentTime) {
  var deltaTime = currentTime - lastTime;
  lastTime = currentTime;
  accumulator += deltaTime;
  while (accumulator >= FIXED_DT) {
    game.update();
    accumulator -= FIXED_DT;
  }
  Renderer.render(ctx, game.getState());
  requestAnimationFrame(gameLoop);
}
canvas.addEventListener('click', function () {
  return soundEngine.init();
}, {
  once: true
});
requestAnimationFrame(gameLoop);
