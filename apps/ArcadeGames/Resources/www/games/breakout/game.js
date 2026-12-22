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
  LOGICAL_WIDTH: 292,
  LOGICAL_HEIGHT: 200,
  SCALE: 3,
  WIDTH: 876,
  HEIGHT: 600,
  FPS: 60,
  FRAME_TIME: 16.667,
  MAX_DELTA: 200,
  BRICK_ROWS: 8,
  BRICK_COLS: 14,
  BRICK_WIDTH: 18,
  BRICK_HEIGHT: 6,
  BRICK_GAP: 1,
  BRICK_OFFSET_X: 11,
  BRICK_OFFSET_Y: 30,
  BRICK_COLORS: ['#CCCC00', '#CCCC00', '#00CC00', '#00CC00', '#CC6600', '#CC6600', '#CC0000', '#CC0000'],
  BRICK_POINTS: [1, 1, 3, 3, 5, 5, 7, 7],
  BALL_SIZE: 4,
  BALL_SPEED_1: 1.5,
  BALL_SPEED_2: 2.0,
  BALL_SPEED_3: 2.5,
  BALL_SPEED_4: 3.0,
  BALL_SERVE_SPEED: 1.5,
  PADDLE_WIDTH: 32,
  PADDLE_HEIGHT: 4,
  PADDLE_Y: 186,
  PADDLE_SPEED: 3,
  PADDLE_SHRINK_WIDTH: 16,
  WALL_POINTS: 448,
  MAX_WALLS: 2,
  BONUS_SCORE: 0,
  LIVES: 3,
  SERVE_DELAY: 1500,
  GAME_OVER_DELAY: 3000,
  BALL_LOST_DELAY: 1000,
  COLOR: '#ffffff',
  BG_COLOR: '#000000',
  WALL_COLOR: '#808080'
});
var MathUtils = {
  clamp: function clamp(val, min, max) {
    return Math.max(min, Math.min(max, val));
  },
  rectsOverlap: function rectsOverlap(ax, ay, aw, ah, bx, by, bw, bh) {
    return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
  },
  sign: function sign(x) {
    return x > 0 ? 1 : x < 0 ? -1 : 0;
  }
};
var FONT_ALPHA = {
  'A': [' ### ', '#   #', '#   #', '#####', '#   #', '#   #', '#   #'],
  'B': ['#### ', '#   #', '#   #', '#### ', '#   #', '#   #', '#### '],
  'C': [' ### ', '#   #', '#    ', '#    ', '#    ', '#   #', ' ### '],
  'D': ['#### ', '#   #', '#   #', '#   #', '#   #', '#   #', '#### '],
  'E': ['#####', '#    ', '#    ', '#### ', '#    ', '#    ', '#####'],
  'F': ['#####', '#    ', '#    ', '#### ', '#    ', '#    ', '#    '],
  'G': [' ### ', '#   #', '#    ', '# ###', '#   #', '#   #', ' ### '],
  'H': ['#   #', '#   #', '#   #', '#####', '#   #', '#   #', '#   #'],
  'I': [' ### ', '  #  ', '  #  ', '  #  ', '  #  ', '  #  ', ' ### '],
  'J': ['  ###', '   # ', '   # ', '   # ', '   # ', '#  # ', ' ##  '],
  'K': ['#   #', '#  # ', '# #  ', '##   ', '# #  ', '#  # ', '#   #'],
  'L': ['#    ', '#    ', '#    ', '#    ', '#    ', '#    ', '#####'],
  'M': ['#   #', '## ##', '# # #', '# # #', '#   #', '#   #', '#   #'],
  'N': ['#   #', '##  #', '##  #', '# # #', '#  ##', '#  ##', '#   #'],
  'O': [' ### ', '#   #', '#   #', '#   #', '#   #', '#   #', ' ### '],
  'P': ['#### ', '#   #', '#   #', '#### ', '#    ', '#    ', '#    '],
  'Q': [' ### ', '#   #', '#   #', '#   #', '# # #', '#  # ', ' ## #'],
  'R': ['#### ', '#   #', '#   #', '#### ', '# #  ', '#  # ', '#   #'],
  'S': [' ### ', '#   #', '#    ', ' ### ', '    #', '#   #', ' ### '],
  'T': ['#####', '  #  ', '  #  ', '  #  ', '  #  ', '  #  ', '  #  '],
  'U': ['#   #', '#   #', '#   #', '#   #', '#   #', '#   #', ' ### '],
  'V': ['#   #', '#   #', '#   #', '#   #', ' # # ', ' # # ', '  #  '],
  'W': ['#   #', '#   #', '#   #', '# # #', '# # #', '## ##', '#   #'],
  'X': ['#   #', '#   #', ' # # ', '  #  ', ' # # ', '#   #', '#   #'],
  'Y': ['#   #', '#   #', ' # # ', '  #  ', '  #  ', '  #  ', '  #  '],
  'Z': ['#####', '    #', '   # ', '  #  ', ' #   ', '#    ', '#####'],
  '0': [' ### ', '#   #', '#  ##', '# # #', '##  #', '#   #', ' ### '],
  '1': ['  #  ', ' ##  ', '  #  ', '  #  ', '  #  ', '  #  ', ' ### '],
  '2': [' ### ', '#   #', '    #', '  ## ', ' #   ', '#    ', '#####'],
  '3': [' ### ', '#   #', '    #', '  ## ', '    #', '#   #', ' ### '],
  '4': ['   # ', '  ## ', ' # # ', '#  # ', '#####', '   # ', '   # '],
  '5': ['#####', '#    ', '#### ', '    #', '    #', '#   #', ' ### '],
  '6': [' ### ', '#   #', '#    ', '#### ', '#   #', '#   #', ' ### '],
  '7': ['#####', '    #', '   # ', '  #  ', '  #  ', '  #  ', '  #  '],
  '8': [' ### ', '#   #', '#   #', ' ### ', '#   #', '#   #', ' ### '],
  '9': [' ### ', '#   #', '#   #', ' ####', '    #', '#   #', ' ### '],
  ' ': ['     ', '     ', '     ', '     ', '     ', '     ', '     '],
  '.': ['     ', '     ', '     ', '     ', '     ', '  #  ', '  #  '],
  ',': ['     ', '     ', '     ', '     ', '  #  ', '  #  ', ' #   '],
  ':': ['     ', '  #  ', '  #  ', '     ', '  #  ', '  #  ', '     '],
  '!': ['  #  ', '  #  ', '  #  ', '  #  ', '  #  ', '     ', '  #  '],
  '-': ['     ', '     ', '     ', '#####', '     ', '     ', '     '],
  '/': ['    #', '   # ', '   # ', '  #  ', ' #   ', ' #   ', '#    '],
  '(': ['  #  ', ' #   ', '#    ', '#    ', '#    ', ' #   ', '  #  '],
  ')': ['  #  ', '   # ', '    #', '    #', '    #', '   # ', '  #  '],
  "\xA9": [' ### ', '#   #', '# # #', '#  ##', '# # #', '#   #', ' ### ']
};
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this._keys = {};
    this._justPressed = {};
    window.addEventListener('keydown', function (e) {
      if (!_this._keys[e.code]) {
        _this._justPressed[e.code] = true;
      }
      _this._keys[e.code] = true;
      if (['ArrowLeft', 'ArrowRight', 'Space', 'Enter', 'KeyA', 'KeyD'].includes(e.code)) {
        e.preventDefault();
      }
    });
    window.addEventListener('keyup', function (e) {
      _this._keys[e.code] = false;
    });
  }
  return _createClass(InputHandler, [{
    key: "isLeft",
    value: function isLeft() {
      return !!(this._keys['ArrowLeft'] || this._keys['KeyA']);
    }
  }, {
    key: "isRight",
    value: function isRight() {
      return !!(this._keys['ArrowRight'] || this._keys['KeyD']);
    }
  }, {
    key: "isStartPressed",
    value: function isStartPressed() {
      return !!(this._justPressed['Enter'] || this._justPressed['Space']);
    }
  }, {
    key: "clearJustPressed",
    value: function clearJustPressed() {
      this._justPressed = {};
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
      try {
        this.ctx = new (window.AudioContext || window.webkitAudioContext)();
        this.initialized = true;
      } catch (e) {}
    }
  }, {
    key: "_playTone",
    value: function _playTone(freq, duration) {
      var type = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : 'square';
      var volume = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : 0.15;
      if (!this.ctx) return;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = type;
      osc.frequency.value = freq;
      gain.gain.setValueAtTime(volume, this.ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, this.ctx.currentTime + duration);
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      osc.start();
      osc.stop(this.ctx.currentTime + duration);
    }
  }, {
    key: "wallBounce",
    value: function wallBounce() {
      this._playTone(220, 0.05);
    }
  }, {
    key: "paddleHit",
    value: function paddleHit() {
      this._playTone(440, 0.06);
    }
  }, {
    key: "brickHit",
    value: function brickHit() {
      this._playTone(660, 0.03);
    }
  }, {
    key: "bonusBuzz",
    value: function bonusBuzz() {
      this._playTone(150, 0.2, 'sawtooth', 0.1);
    }
  }]);
}();
var Paddle = function () {
  function Paddle() {
    _classCallCheck(this, Paddle);
    this.width = CONFIG.PADDLE_WIDTH;
    this.height = CONFIG.PADDLE_HEIGHT;
    this.x = (CONFIG.LOGICAL_WIDTH - this.width) / 2;
    this.y = CONFIG.PADDLE_Y;
    this.speed = CONFIG.PADDLE_SPEED;
  }
  return _createClass(Paddle, [{
    key: "update",
    value: function update(input) {
      if (input.isLeft()) {
        this.x -= this.speed;
      }
      if (input.isRight()) {
        this.x += this.speed;
      }
      this.x = MathUtils.clamp(this.x, 0, CONFIG.LOGICAL_WIDTH - this.width);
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
  }, {
    key: "shrink",
    value: function shrink() {
      var centerX = this.x + this.width / 2;
      this.width = CONFIG.PADDLE_SHRINK_WIDTH;
      this.x = centerX - this.width / 2;
    }
  }, {
    key: "reset",
    value: function reset() {
      this.width = CONFIG.PADDLE_WIDTH;
      this.x = (CONFIG.LOGICAL_WIDTH - this.width) / 2;
    }
  }]);
}();
var Ball = function () {
  function Ball() {
    _classCallCheck(this, Ball);
    this.size = CONFIG.BALL_SIZE;
    this.x = 0;
    this.y = 0;
    this.vx = 0;
    this.vy = 0;
    this.speed = CONFIG.BALL_SERVE_SPEED;
    this.active = false;
  }
  return _createClass(Ball, [{
    key: "update",
    value: function update() {
      if (!this.active) return;
      this.x += this.vx;
      this.y += this.vy;
    }
  }, {
    key: "getRect",
    value: function getRect() {
      return {
        x: this.x,
        y: this.y,
        w: this.size,
        h: this.size
      };
    }
  }, {
    key: "serve",
    value: function serve(paddleX, paddleWidth) {
      this.x = paddleX + paddleWidth / 2 - this.size / 2;
      this.y = CONFIG.PADDLE_Y - this.size - 1;
      var angle = (Math.random() * 0.8 + 0.2) * (Math.random() < 0.5 ? -1 : 1);
      this.vx = this.speed * Math.sin(angle);
      this.vy = -this.speed * Math.cos(angle);
      this.active = true;
    }
  }, {
    key: "reset",
    value: function reset(paddleX, paddleWidth) {
      this.x = paddleX + paddleWidth / 2 - this.size / 2;
      this.y = CONFIG.PADDLE_Y - this.size - 1;
      this.vx = 0;
      this.vy = 0;
      this.speed = CONFIG.BALL_SERVE_SPEED;
      this.active = false;
    }
  }]);
}();
var Brick = function () {
  function Brick(x, y, row) {
    _classCallCheck(this, Brick);
    this.x = x;
    this.y = y;
    this.row = row;
    this.width = CONFIG.BRICK_WIDTH;
    this.height = CONFIG.BRICK_HEIGHT;
    this.alive = true;
    this.color = CONFIG.BRICK_COLORS[row];
    this.points = CONFIG.BRICK_POINTS[row];
  }
  return _createClass(Brick, [{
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
var BrickWall = function () {
  function BrickWall() {
    _classCallCheck(this, BrickWall);
    this.bricks = [];
    this._createGrid();
  }
  return _createClass(BrickWall, [{
    key: "_createGrid",
    value: function _createGrid() {
      this.bricks = [];
      for (var row = 0; row < CONFIG.BRICK_ROWS; row++) {
        for (var col = 0; col < CONFIG.BRICK_COLS; col++) {
          var x = CONFIG.BRICK_OFFSET_X + col * (CONFIG.BRICK_WIDTH + CONFIG.BRICK_GAP);
          var y = CONFIG.BRICK_OFFSET_Y + (CONFIG.BRICK_ROWS - 1 - row) * (CONFIG.BRICK_HEIGHT + CONFIG.BRICK_GAP);
          this.bricks.push(new Brick(x, y, row));
        }
      }
    }
  }, {
    key: "reset",
    value: function reset() {
      this.bricks.forEach(function (b) {
        return b.alive = true;
      });
    }
  }, {
    key: "allDestroyed",
    value: function allDestroyed() {
      return this.bricks.every(function (b) {
        return !b.alive;
      });
    }
  }, {
    key: "getAliveBricks",
    value: function getAliveBricks() {
      return this.bricks.filter(function (b) {
        return b.alive;
      });
    }
  }]);
}();
var CollisionSystem = {
  checkBallPaddle: function checkBallPaddle(ball, paddle, sound) {
    var br = ball.getRect();
    var pr = paddle.getRect();
    if (!MathUtils.rectsOverlap(br.x, br.y, br.w, br.h, pr.x, pr.y, pr.w, pr.h)) return false;
    if (ball.vy < 0) return false;
    var hitPos = (ball.x + ball.size / 2 - paddle.x) / paddle.width;
    var maxAngle = Math.PI / 3;
    var angle = (hitPos - 0.5) * 2 * maxAngle;
    ball.vx = ball.speed * Math.sin(angle);
    ball.vy = -ball.speed * Math.cos(angle);
    ball.y = paddle.y - ball.size;
    sound.paddleHit();
    return true;
  },
  checkBallWalls: function checkBallWalls(ball, sound) {
    var hit = null;
    if (ball.x <= 0) {
      ball.x = 0;
      ball.vx = Math.abs(ball.vx);
      hit = 'left';
    }
    if (ball.x + ball.size >= CONFIG.LOGICAL_WIDTH) {
      ball.x = CONFIG.LOGICAL_WIDTH - ball.size;
      ball.vx = -Math.abs(ball.vx);
      hit = 'right';
    }
    if (ball.y <= 0) {
      ball.y = 0;
      ball.vy = Math.abs(ball.vy);
      hit = 'top';
    }
    if (hit) sound.wallBounce();
    return hit;
  },
  checkBallBricks: function checkBallBricks(ball, bricks, sound) {
    var br = ball.getRect();
    var totalPoints = 0;
    var hitRow = -1;
    var aliveBricks = bricks.getAliveBricks();
    var _iterator = _createForOfIteratorHelper(aliveBricks),
      _step;
    try {
      for (_iterator.s(); !(_step = _iterator.n()).done;) {
        var brick = _step.value;
        var bkr = brick.getRect();
        if (MathUtils.rectsOverlap(br.x, br.y, br.w, br.h, bkr.x, bkr.y, bkr.w, bkr.h)) {
          brick.alive = false;
          totalPoints += brick.points;
          hitRow = Math.max(hitRow, brick.row);
          var overlapLeft = br.x + br.w - bkr.x;
          var overlapRight = bkr.x + bkr.w - br.x;
          var overlapTop = br.y + br.h - bkr.y;
          var overlapBottom = bkr.y + bkr.h - br.y;
          var minOverlapX = Math.min(overlapLeft, overlapRight);
          var minOverlapY = Math.min(overlapTop, overlapBottom);
          if (minOverlapX < minOverlapY) {
            ball.vx = -ball.vx;
          } else {
            ball.vy = -ball.vy;
          }
          sound.brickHit();
          break;
        }
      }
    } catch (err) {
      _iterator.e(err);
    } finally {
      _iterator.f();
    }
    return {
      points: totalPoints,
      hitRow: hitRow
    };
  },
  checkBallBottom: function checkBallBottom(ball) {
    return ball.y + ball.size >= CONFIG.LOGICAL_HEIGHT;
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
      this.ctx.fillStyle = CONFIG.BG_COLOR;
      this.ctx.fillRect(0, 0, CONFIG.WIDTH, CONFIG.HEIGHT);
    }
  }, {
    key: "drawChar",
    value: function drawChar(ch, x, y, color) {
      var glyph = FONT_ALPHA[ch.toUpperCase()];
      if (!glyph) return;
      var s = CONFIG.SCALE;
      this.ctx.fillStyle = color;
      for (var row = 0; row < glyph.length; row++) {
        for (var col = 0; col < glyph[row].length; col++) {
          if (glyph[row][col] === '#') {
            this.ctx.fillRect((x + col) * s, (y + row) * s, s, s);
          }
        }
      }
    }
  }, {
    key: "drawText",
    value: function drawText(text, x, y) {
      var color = arguments.length > 3 && arguments[3] !== undefined ? arguments[3] : CONFIG.COLOR;
      var str = String(text).toUpperCase();
      for (var i = 0; i < str.length; i++) {
        this.drawChar(str[i], x + i * 6, y, color);
      }
    }
  }, {
    key: "drawTextCentered",
    value: function drawTextCentered(text, y) {
      var color = arguments.length > 2 && arguments[2] !== undefined ? arguments[2] : CONFIG.COLOR;
      var str = String(text).toUpperCase();
      var textWidth = str.length * 6;
      var x = Math.floor((CONFIG.LOGICAL_WIDTH - textWidth) / 2);
      this.drawText(str, x, y, color);
    }
  }, {
    key: "drawBricks",
    value: function drawBricks(bricks) {
      var s = CONFIG.SCALE;
      var aliveBricks = bricks.getAliveBricks();
      var _iterator2 = _createForOfIteratorHelper(aliveBricks),
        _step2;
      try {
        for (_iterator2.s(); !(_step2 = _iterator2.n()).done;) {
          var brick = _step2.value;
          this.ctx.fillStyle = CONFIG.COLOR;
          this.ctx.fillRect(brick.x * s, brick.y * s, brick.width * s, brick.height * s);
          this.ctx.globalCompositeOperation = 'multiply';
          this.ctx.fillStyle = brick.color;
          this.ctx.fillRect(brick.x * s, brick.y * s, brick.width * s, brick.height * s);
          this.ctx.globalCompositeOperation = 'source-over';
        }
      } catch (err) {
        _iterator2.e(err);
      } finally {
        _iterator2.f();
      }
    }
  }, {
    key: "drawPaddle",
    value: function drawPaddle(paddle) {
      var s = CONFIG.SCALE;
      this.ctx.fillStyle = CONFIG.COLOR;
      this.ctx.fillRect(paddle.x * s, paddle.y * s, paddle.width * s, paddle.height * s);
    }
  }, {
    key: "drawBall",
    value: function drawBall(ball) {
      if (!ball.active) return;
      var s = CONFIG.SCALE;
      this.ctx.fillStyle = CONFIG.COLOR;
      this.ctx.fillRect(ball.x * s, ball.y * s, ball.size * s, ball.size * s);
    }
  }, {
    key: "drawBallAt",
    value: function drawBallAt(x, y) {
      var s = CONFIG.SCALE;
      this.ctx.fillStyle = CONFIG.COLOR;
      this.ctx.fillRect(x * s, y * s, CONFIG.BALL_SIZE * s, CONFIG.BALL_SIZE * s);
    }
  }, {
    key: "drawHUD",
    value: function drawHUD(state) {
      this.drawText('SCORE ' + String(state.score).padStart(4, '0'), 4, 4, CONFIG.COLOR);
      this.drawTextCentered('HIGH ' + String(state.highScore).padStart(4, '0'), 4, CONFIG.COLOR);
      var livesX = CONFIG.LOGICAL_WIDTH - 30;
      for (var i = 0; i < state.lives; i++) {
        this.drawBallAt(livesX + i * 8, 4);
      }
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen(attractBall) {
      this._drawAttractBricks();
      this.drawTextCentered('BREAKOUT', 100, '#CC0000');
      if (attractBall) {
        this.drawBallAt(attractBall.x, attractBall.y);
      }
      this.drawTextCentered('ARROWS OR A/D TO MOVE', 130, '#CCCC00');
      this.drawTextCentered('ENTER OR SPACE TO START', 145, '#CCCC00');
      this.drawTextCentered('(C) 1976 ATARI', 175, CONFIG.WALL_COLOR);
    }
  }, {
    key: "_drawAttractBricks",
    value: function _drawAttractBricks() {
      var s = CONFIG.SCALE;
      for (var row = 0; row < CONFIG.BRICK_ROWS; row++) {
        for (var col = 0; col < CONFIG.BRICK_COLS; col++) {
          var x = CONFIG.BRICK_OFFSET_X + col * (CONFIG.BRICK_WIDTH + CONFIG.BRICK_GAP);
          var y = CONFIG.BRICK_OFFSET_Y + (CONFIG.BRICK_ROWS - 1 - row) * (CONFIG.BRICK_HEIGHT + CONFIG.BRICK_GAP);
          var color = CONFIG.BRICK_COLORS[row];
          this.ctx.fillStyle = CONFIG.COLOR;
          this.ctx.fillRect(x * s, y * s, CONFIG.BRICK_WIDTH * s, CONFIG.BRICK_HEIGHT * s);
          this.ctx.globalCompositeOperation = 'multiply';
          this.ctx.fillStyle = color;
          this.ctx.fillRect(x * s, y * s, CONFIG.BRICK_WIDTH * s, CONFIG.BRICK_HEIGHT * s);
          this.ctx.globalCompositeOperation = 'source-over';
        }
      }
    }
  }, {
    key: "drawServing",
    value: function drawServing(ball, paddle) {
      var bx = paddle.x + paddle.width / 2 - CONFIG.BALL_SIZE / 2;
      var by = CONFIG.PADDLE_Y - CONFIG.BALL_SIZE - 1;
      this.drawBallAt(bx, by);
    }
  }, {
    key: "drawGameOver",
    value: function drawGameOver(score) {
      this.drawTextCentered('GAME OVER', 80, '#CC0000');
      this.drawTextCentered('SCORE ' + String(score).padStart(4, '0'), 100, CONFIG.COLOR);
      this.drawTextCentered('ENTER TO CONTINUE', 130, '#CCCC00');
    }
  }, {
    key: "drawScanlines",
    value: function drawScanlines() {
      var ctx = this.ctx;
      ctx.fillStyle = 'rgba(0, 0, 0, 0.08)';
      for (var y = 0; y < CONFIG.HEIGHT; y += 3) {
        ctx.fillRect(0, y, CONFIG.WIDTH, 1);
      }
    }
  }, {
    key: "drawWalls",
    value: function drawWalls() {
      var s = CONFIG.SCALE;
      this.ctx.fillStyle = CONFIG.WALL_COLOR;
      this.ctx.fillRect(0, 0, CONFIG.WIDTH, 1 * s);
    }
  }, {
    key: "render",
    value: function render(state) {
      this.clear();
      if (state.state === 'attract') {
        this.drawAttractScreen(state.attractBall);
      } else {
        this.drawWalls();
        this.drawBricks(state.bricks);
        this.drawPaddle(state.paddle);
        if (state.state === 'serving') {
          this.drawServing(state.ball, state.paddle);
        } else {
          this.drawBall(state.ball);
        }
        this.drawHUD(state);
        if (state.state === 'gameOver') {
          this.drawGameOver(state.score);
        }
      }
      this.drawScanlines();
    }
  }]);
}();
var Game = function () {
  function Game() {
    _classCallCheck(this, Game);
    this.state = 'attract';
    this.paddle = new Paddle();
    this.ball = new Ball();
    this.bricks = new BrickWall();
    this.score = 0;
    this.highScore = 0;
    this.lives = CONFIG.LIVES;
    this.wall = 1;
    this.hitCount = 0;
    this.paddleShrunk = false;
    this.timer = 0;
    this.sound = new SoundEngine();
    this.input = new InputHandler();
    this.attractBall = {
      x: CONFIG.LOGICAL_WIDTH / 2,
      y: CONFIG.LOGICAL_HEIGHT / 2,
      vx: 1.2,
      vy: -1.0
    };
  }
  return _createClass(Game, [{
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        paddle: this.paddle,
        ball: this.ball,
        bricks: this.bricks,
        score: this.score,
        highScore: this.highScore,
        lives: this.lives,
        wall: this.wall,
        hitCount: this.hitCount,
        paddleShrunk: this.paddleShrunk,
        attractBall: this.attractBall
      };
    }
  }, {
    key: "update",
    value: function update() {
      switch (this.state) {
        case 'attract':
          this._updateAttract();
          break;
        case 'serving':
          this._updateServing();
          break;
        case 'playing':
          this._updatePlaying();
          break;
        case 'ballLost':
          this._updateBallLost();
          break;
        case 'waveComplete':
          this._updateWaveComplete();
          break;
        case 'gameOver':
          this._updateGameOver();
          break;
      }
      this.input.clearJustPressed();
    }
  }, {
    key: "_updateAttract",
    value: function _updateAttract() {
      var ab = this.attractBall;
      ab.x += ab.vx;
      ab.y += ab.vy;
      if (ab.x <= 0 || ab.x + CONFIG.BALL_SIZE >= CONFIG.LOGICAL_WIDTH) ab.vx = -ab.vx;
      if (ab.y <= 0 || ab.y + CONFIG.BALL_SIZE >= CONFIG.LOGICAL_HEIGHT) ab.vy = -ab.vy;
      if (this.input.isStartPressed()) {
        this.sound.init();
        this._startGame();
      }
    }
  }, {
    key: "_startGame",
    value: function _startGame() {
      this.state = 'serving';
      this.score = 0;
      this.lives = CONFIG.LIVES;
      this.wall = 1;
      this.hitCount = 0;
      this.paddleShrunk = false;
      this.paddle.reset();
      this.bricks = new BrickWall();
      this.ball.reset(this.paddle.x, this.paddle.width);
      this.timer = Date.now();
    }
  }, {
    key: "_updateServing",
    value: function _updateServing() {
      this.paddle.update(this.input);
      this.ball.reset(this.paddle.x, this.paddle.width);
      var elapsed = Date.now() - this.timer;
      if (elapsed >= CONFIG.SERVE_DELAY || this.input.isStartPressed()) {
        this.ball.serve(this.paddle.x, this.paddle.width);
        this.state = 'playing';
      }
    }
  }, {
    key: "_updatePlaying",
    value: function _updatePlaying() {
      this.paddle.update(this.input);
      this.ball.update();
      if (CollisionSystem.checkBallPaddle(this.ball, this.paddle, this.sound)) {
        this.hitCount++;
        this._updateBallSpeed();
      }
      var wallHit = CollisionSystem.checkBallWalls(this.ball, this.sound);
      if (wallHit === 'top') {
        if (!this.paddleShrunk) {
          this.paddle.shrink();
          this.paddleShrunk = true;
        }
      }
      var brickResult = CollisionSystem.checkBallBricks(this.ball, this.bricks, this.sound);
      if (brickResult.points > 0) {
        this.score += brickResult.points;
        if (this.score > this.highScore) {
          this.highScore = this.score;
        }
        if (brickResult.hitRow >= 4) {
          this._applySpeedLevel(CONFIG.BALL_SPEED_4);
        }
        if (CONFIG.BONUS_SCORE > 0 && this.score >= CONFIG.BONUS_SCORE) {
          this.lives++;
          this.sound.bonusBuzz();
        }
      }
      if (this.bricks.allDestroyed()) {
        if (this.wall < CONFIG.MAX_WALLS) {
          this.state = 'waveComplete';
          this.timer = Date.now();
        } else {
          this.state = 'gameOver';
          this.timer = Date.now();
        }
        return;
      }
      if (CollisionSystem.checkBallBottom(this.ball)) {
        this.lives--;
        if (this.lives <= 0) {
          this.state = 'gameOver';
          this.timer = Date.now();
        } else {
          this.state = 'ballLost';
          this.timer = Date.now();
        }
      }
    }
  }, {
    key: "_updateBallLost",
    value: function _updateBallLost() {
      if (Date.now() - this.timer >= CONFIG.BALL_LOST_DELAY) {
        this.hitCount = 0;
        this.ball.speed = CONFIG.BALL_SERVE_SPEED;
        this.paddleShrunk = false;
        this.paddle.reset();
        this.ball.reset(this.paddle.x, this.paddle.width);
        this.state = 'serving';
        this.timer = Date.now();
      }
    }
  }, {
    key: "_updateWaveComplete",
    value: function _updateWaveComplete() {
      if (Date.now() - this.timer >= CONFIG.SERVE_DELAY) {
        this.wall++;
        this.hitCount = 0;
        this.paddleShrunk = false;
        this.paddle.reset();
        this.bricks = new BrickWall();
        this.ball.speed = CONFIG.BALL_SERVE_SPEED;
        this.ball.reset(this.paddle.x, this.paddle.width);
        this.state = 'serving';
        this.timer = Date.now();
      }
    }
  }, {
    key: "_updateGameOver",
    value: function _updateGameOver() {
      if (this.input.isStartPressed()) {
        this.sound.init();
        this._startGame();
      }
    }
  }, {
    key: "_updateBallSpeed",
    value: function _updateBallSpeed() {
      if (this.hitCount >= 12) {
        this._applySpeedLevel(CONFIG.BALL_SPEED_3);
      } else if (this.hitCount >= 4) {
        this._applySpeedLevel(CONFIG.BALL_SPEED_2);
      }
    }
  }, {
    key: "_applySpeedLevel",
    value: function _applySpeedLevel(newSpeed) {
      if (newSpeed <= this.ball.speed) return;
      var currentSpeed = Math.sqrt(this.ball.vx * this.ball.vx + this.ball.vy * this.ball.vy);
      if (currentSpeed > 0) {
        var scale = newSpeed / currentSpeed;
        this.ball.vx *= scale;
        this.ball.vy *= scale;
      }
      this.ball.speed = newSpeed;
    }
  }]);
}();
(function () {
  var canvas = document.getElementById('gameCanvas');
  var renderer = new Renderer(canvas);
  var game = new Game();
  window.game = game;
  var lastTime = 0;
  var accumulator = 0;
  function gameLoop(timestamp) {
    var delta = Math.min(timestamp - lastTime, CONFIG.MAX_DELTA);
    lastTime = timestamp;
    accumulator += delta;
    while (accumulator >= CONFIG.FRAME_TIME) {
      game.update();
      accumulator -= CONFIG.FRAME_TIME;
    }
    renderer.render(game.getState());
    requestAnimationFrame(gameLoop);
  }
  requestAnimationFrame(gameLoop);
})();
