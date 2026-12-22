function _typeof(o) { "@babel/helpers - typeof"; return _typeof = "function" == typeof Symbol && "symbol" == typeof Symbol.iterator ? function (o) { return typeof o; } : function (o) { return o && "function" == typeof Symbol && o.constructor === Symbol && o !== Symbol.prototype ? "symbol" : typeof o; }, _typeof(o); }
function _classCallCheck(a, o) { if (!{}.isPrototypeOf.call(o.prototype, a)) throw new TypeError("Cannot call a class as a function"); }
function _defineProperties(r, t) { for (var o = 0; o < t.length; o++) { var i = t[o]; i.enumerable = i.enumerable || !1, i.configurable = !0, "value" in i && (i.writable = !0), Object.defineProperty(r, _toPropertyKey(i.key), i); } }
function _createClass(e, r, t) { return r && _defineProperties(e.prototype, r), t && _defineProperties(e, t), Object.defineProperty(e, "prototype", { writable: !1 }), e; }
function _toPropertyKey(r) { var o = _toPrimitive(r, "string"); return "symbol" == _typeof(o) ? o : o + ""; }
function _toPrimitive(t, e) { if ("object" != _typeof(t) && "function" != typeof t || !t) return t; for (var i, o, r = _toPrimitive.call, n = "undefined" != typeof Symbol && null != (i = t[Symbol.toPrimitive]), f = n ? 1 : 2; f--;) if ((n || "function" == typeof (i = "string" === e == !f ? t.valueOf : t.toString)) && ("object" != _typeof(o = n ? r.call(i, t, e || "default") : r.call(i, t)) && "function" != typeof o || !o)) return o; throw new TypeError(n ? "@@toPrimitive must return a primitive value." : "Cannot convert object to primitive value"); }
var CONFIG = Object.freeze({
  LOGICAL_WIDTH: 320,
  LOGICAL_HEIGHT: 200,
  SCALE: 3,
  WIDTH: 960,
  HEIGHT: 600,
  PADDLE_WIDTH: 4,
  PADDLE_HEIGHT: 24,
  PADDLE_OFFSET: 16,
  PADDLE_SPEED: 3,
  BALL_SIZE: 4,
  BALL_INITIAL_SPEED: 2,
  BALL_MAX_SPEED: 5,
  BALL_ACCELERATION: 0.05,
  WINNING_SCORE: 11,
  NET_DASH_HEIGHT: 4,
  NET_GAP: 4,
  NET_WIDTH: 2,
  SCORE_Y: 16,
  SERVE_DELAY: 1000,
  GAME_OVER_DELAY: 3000,
  AI_SPEED: 2.5,
  AI_REACTION_DISTANCE: 160,
  FPS: 60,
  FRAME_TIME: 16.667,
  MAX_DELTA: 200,
  COLOR: '#ffffff',
  BG_COLOR: '#000000'
});
function clamp(val, min, max) {
  return Math.max(min, Math.min(max, val));
}
function sign(val) {
  return val > 0 ? 1 : val < 0 ? -1 : 0;
}
function rectsOverlap(ax, ay, aw, ah, bx, by, bw, bh) {
  return ax < bx + bw && ax + aw > bx && ay < by + bh && ay + ah > by;
}
var FONT_DIGITS = {
  '0': [[0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 1, 1, 1], [1, 1, 0, 0, 1, 0, 1, 1], [1, 1, 0, 1, 0, 0, 1, 1], [1, 1, 1, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0]],
  '1': [[0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 0, 0, 0], [0, 1, 1, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 0]],
  '2': [[0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 0, 1, 1, 1, 0, 0], [0, 0, 1, 1, 1, 0, 0, 0], [0, 1, 1, 0, 0, 0, 0, 0], [1, 1, 0, 0, 0, 0, 0, 0], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1]],
  '3': [[0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 1, 1, 1, 1, 1, 0], [0, 0, 1, 1, 1, 1, 1, 0], [0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0]],
  '4': [[0, 0, 0, 0, 1, 1, 1, 0], [0, 0, 0, 1, 1, 1, 1, 0], [0, 0, 1, 1, 0, 1, 1, 0], [0, 1, 1, 0, 0, 1, 1, 0], [1, 1, 0, 0, 0, 1, 1, 0], [1, 1, 0, 0, 0, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 0, 0, 0, 1, 1, 0]],
  '5': [[1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 0, 0], [1, 1, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0]],
  '6': [[0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 0, 0], [1, 1, 0, 0, 0, 0, 0, 0], [1, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0]],
  '7': [[1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 0, 0, 0, 1, 1, 0], [0, 0, 0, 0, 1, 1, 0, 0], [0, 0, 0, 0, 1, 1, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 0, 0, 0]],
  '8': [[0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0], [0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0]],
  '9': [[0, 1, 1, 1, 1, 1, 1, 0], [1, 1, 1, 1, 1, 1, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [0, 0, 0, 0, 0, 0, 1, 1], [1, 1, 0, 0, 0, 0, 1, 1], [1, 1, 1, 1, 1, 1, 1, 1], [0, 1, 1, 1, 1, 1, 1, 0]]
};
var InputHandler = function () {
  function InputHandler() {
    var _this = this;
    _classCallCheck(this, InputHandler);
    this.keys = {};
    this.justPressed = {};
    window.addEventListener('keydown', function (e) {
      if (!_this.keys[e.code]) _this.justPressed[e.code] = true;
      _this.keys[e.code] = true;
      e.preventDefault();
    });
    window.addEventListener('keyup', function (e) {
      _this.keys[e.code] = false;
      e.preventDefault();
    });
  }
  return _createClass(InputHandler, [{
    key: "getP1Direction",
    value: function getP1Direction() {
      if (this.keys['KeyW'] || this.keys['ArrowUp']) return -1;
      if (this.keys['KeyS'] || this.keys['ArrowDown']) return 1;
      return 0;
    }
  }, {
    key: "isStartPressed",
    value: function isStartPressed() {
      var pressed = this.justPressed['Enter'];
      return !!pressed;
    }
  }, {
    key: "clearJustPressed",
    value: function clearJustPressed() {
      this.justPressed = {};
    }
  }]);
}();
var SoundEngine = function () {
  function SoundEngine() {
    _classCallCheck(this, SoundEngine);
    this.ctx = null;
  }
  return _createClass(SoundEngine, [{
    key: "init",
    value: function init() {
      if (this.ctx) return;
      this.ctx = new (window.AudioContext || window.webkitAudioContext)();
    }
  }, {
    key: "_beep",
    value: function _beep(freq, duration) {
      if (!this.ctx) return;
      var osc = this.ctx.createOscillator();
      var gain = this.ctx.createGain();
      osc.type = 'square';
      osc.frequency.value = freq;
      gain.gain.value = 0.3;
      osc.connect(gain);
      gain.connect(this.ctx.destination);
      var now = this.ctx.currentTime;
      osc.start(now);
      gain.gain.setValueAtTime(0.3, now);
      gain.gain.linearRampToValueAtTime(0, now + duration);
      osc.stop(now + duration);
    }
  }, {
    key: "paddleHit",
    value: function paddleHit() {
      this._beep(459, 0.096);
    }
  }, {
    key: "wallHit",
    value: function wallHit() {
      this._beep(226, 0.096);
    }
  }, {
    key: "score",
    value: function score() {
      this._beep(490, 0.257);
    }
  }]);
}();
var Paddle = function () {
  function Paddle(x, y) {
    _classCallCheck(this, Paddle);
    this.x = x;
    this.y = y;
    this.width = CONFIG.PADDLE_WIDTH;
    this.height = CONFIG.PADDLE_HEIGHT;
    this.score = 0;
  }
  return _createClass(Paddle, [{
    key: "update",
    value: function update(direction) {
      this.y += direction * CONFIG.PADDLE_SPEED;
      this.y = clamp(this.y, 0, CONFIG.LOGICAL_HEIGHT - this.height);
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
    key: "reset",
    value: function reset() {
      this.y = (CONFIG.LOGICAL_HEIGHT - this.height) / 2;
    }
  }]);
}();
var Ball = function () {
  function Ball() {
    _classCallCheck(this, Ball);
    this.size = CONFIG.BALL_SIZE;
    this.reset();
  }
  return _createClass(Ball, [{
    key: "reset",
    value: function reset() {
      this.x = (CONFIG.LOGICAL_WIDTH - this.size) / 2;
      this.y = (CONFIG.LOGICAL_HEIGHT - this.size) / 2;
      this.vx = 0;
      this.vy = 0;
      this.speed = CONFIG.BALL_INITIAL_SPEED;
      this.active = false;
    }
  }, {
    key: "serve",
    value: function serve(direction) {
      this.speed = CONFIG.BALL_INITIAL_SPEED;
      this.vx = this.speed * direction;
      this.vy = 0;
      this.active = true;
    }
  }, {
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
  }]);
}();
var AIController = function () {
  function AIController() {
    _classCallCheck(this, AIController);
    this.targetY = CONFIG.LOGICAL_HEIGHT / 2;
  }
  return _createClass(AIController, [{
    key: "update",
    value: function update(ball, paddle) {
      if (ball.vx > 0 && ball.x > CONFIG.LOGICAL_WIDTH - CONFIG.AI_REACTION_DISTANCE) {
        this.targetY = ball.y + ball.size / 2 - paddle.height / 2;
      }
      var diff = this.targetY - paddle.y;
      if (Math.abs(diff) < 2) return 0;
      if (diff < 0) return -1;
      return 1;
    }
  }]);
}();
function checkBallPaddle(ball, paddle, sound) {
  var br = ball.getRect();
  var pr = paddle.getRect();
  if (!rectsOverlap(br.x, br.y, br.w, br.h, pr.x, pr.y, pr.w, pr.h)) return false;
  var ballCenter = ball.y + ball.size / 2;
  var relativeY = (ballCenter - paddle.y) / paddle.height;
  var segment = Math.floor(clamp(relativeY, 0, 0.999) * 8);
  var deflections = [-0.8, -0.6, -0.3, -0.1, 0.1, 0.3, 0.6, 0.8];
  ball.speed = Math.min(ball.speed + CONFIG.BALL_ACCELERATION, CONFIG.BALL_MAX_SPEED);
  ball.vx = (ball.vx > 0 ? -1 : 1) * ball.speed;
  ball.vy = deflections[segment] * ball.speed;
  if (ball.vx > 0) {
    ball.x = paddle.x + paddle.width;
  } else {
    ball.x = paddle.x - ball.size;
  }
  sound.paddleHit();
  return true;
}
function checkBallWalls(ball, sound) {
  if (ball.y <= 0) {
    ball.y = 0;
    ball.vy = Math.abs(ball.vy);
    sound.wallHit();
    return true;
  }
  if (ball.y + ball.size >= CONFIG.LOGICAL_HEIGHT) {
    ball.y = CONFIG.LOGICAL_HEIGHT - ball.size;
    ball.vy = -Math.abs(ball.vy);
    sound.wallHit();
    return true;
  }
  return false;
}
function checkBallScore(ball) {
  if (ball.x + ball.size < 0) return -1;
  if (ball.x > CONFIG.LOGICAL_WIDTH) return 1;
  return 0;
}
var FONT_ALPHA = {
  'A': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'C': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'E': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
  'G': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'I': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [1, 1, 1, 1, 1]],
  'L': [[1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
  'M': [[1, 0, 0, 0, 1], [1, 1, 0, 1, 1], [1, 0, 1, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'N': [[1, 0, 0, 0, 1], [1, 1, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'O': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'P': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
  'R': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
  'S': [[0, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [0, 1, 1, 1, 0], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'T': [[1, 1, 1, 1, 1], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  'V': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0]],
  'W': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 1, 0, 1], [1, 1, 0, 1, 1], [1, 0, 0, 0, 1]],
  'Y': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  'D': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'H': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]],
  'U': [[1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  'B': [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0]],
  'K': [[1, 0, 0, 0, 1], [1, 0, 0, 1, 0], [1, 0, 1, 0, 0], [1, 1, 0, 0, 0], [1, 0, 1, 0, 0], [1, 0, 0, 1, 0], [1, 0, 0, 0, 1]],
  'F': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]],
  ' ': [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]],
  '/': [[0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 1, 0, 0, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0]],
  '0': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 1, 1], [1, 0, 1, 0, 1], [1, 1, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  '1': [[0, 0, 1, 0, 0], [0, 1, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 1, 1, 1, 0]],
  '2': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 1, 1, 0], [0, 1, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 1]],
  '3': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 0, 1, 1, 0], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  '4': [[0, 0, 0, 1, 0], [0, 0, 1, 1, 0], [0, 1, 0, 1, 0], [1, 0, 0, 1, 0], [1, 1, 1, 1, 1], [0, 0, 0, 1, 0], [0, 0, 0, 1, 0]],
  '5': [[1, 1, 1, 1, 1], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  '6': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  '7': [[1, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 1, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0], [0, 0, 1, 0, 0]],
  '8': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]],
  '9': [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 1], [0, 0, 0, 0, 1], [0, 0, 0, 0, 1], [0, 1, 1, 1, 0]]
};
var Renderer = function () {
  function Renderer(canvas, ctx) {
    _classCallCheck(this, Renderer);
    this.canvas = canvas;
    this.ctx = ctx;
  }
  return _createClass(Renderer, [{
    key: "render",
    value: function render(gameState) {
      var ctx = this.ctx;
      ctx.setTransform(CONFIG.SCALE, 0, 0, CONFIG.SCALE, 0, 0);
      ctx.imageSmoothingEnabled = false;
      ctx.fillStyle = CONFIG.BG_COLOR;
      ctx.fillRect(0, 0, CONFIG.LOGICAL_WIDTH, CONFIG.LOGICAL_HEIGHT);
      switch (gameState.state) {
        case 'attract':
          this.drawAttractScreen();
          break;
        case 'serving':
        case 'playing':
        case 'scored':
          this.drawNet();
          this.drawScore(gameState.paddle1.score, gameState.paddle2.score);
          this.drawPaddle(gameState.paddle1);
          this.drawPaddle(gameState.paddle2);
          if (gameState.ball.active) this.drawBall(gameState.ball);
          break;
        case 'gameOver':
          this.drawNet();
          this.drawScore(gameState.paddle1.score, gameState.paddle2.score);
          this.drawPaddle(gameState.paddle1);
          this.drawPaddle(gameState.paddle2);
          this.drawGameOver(gameState.winner);
          break;
      }
      this.drawScanlines();
    }
  }, {
    key: "drawPaddle",
    value: function drawPaddle(paddle) {
      this.ctx.fillStyle = CONFIG.COLOR;
      this.ctx.fillRect(paddle.x, paddle.y, paddle.width, paddle.height);
    }
  }, {
    key: "drawBall",
    value: function drawBall(ball) {
      this.ctx.fillStyle = CONFIG.COLOR;
      this.ctx.fillRect(ball.x, ball.y, ball.size, ball.size);
    }
  }, {
    key: "drawNet",
    value: function drawNet() {
      this.ctx.fillStyle = CONFIG.COLOR;
      var x = Math.floor(CONFIG.LOGICAL_WIDTH / 2) - Math.floor(CONFIG.NET_WIDTH / 2);
      for (var y = 0; y < CONFIG.LOGICAL_HEIGHT; y += CONFIG.NET_DASH_HEIGHT + CONFIG.NET_GAP) {
        this.ctx.fillRect(x, y, CONFIG.NET_WIDTH, CONFIG.NET_DASH_HEIGHT);
      }
    }
  }, {
    key: "drawDigit",
    value: function drawDigit(digit, x, y) {
      var glyph = FONT_DIGITS[String(digit)];
      if (!glyph) return;
      this.ctx.fillStyle = CONFIG.COLOR;
      for (var row = 0; row < glyph.length; row++) {
        for (var col = 0; col < glyph[row].length; col++) {
          if (glyph[row][col]) {
            this.ctx.fillRect(x + col, y + row, 1, 1);
          }
        }
      }
    }
  }, {
    key: "drawAlpha",
    value: function drawAlpha(ch, x, y) {
      var glyph = FONT_ALPHA[ch];
      if (!glyph) return;
      this.ctx.fillStyle = CONFIG.COLOR;
      for (var row = 0; row < glyph.length; row++) {
        for (var col = 0; col < glyph[row].length; col++) {
          if (glyph[row][col]) {
            this.ctx.fillRect(x + col, y + row, 1, 1);
          }
        }
      }
    }
  }, {
    key: "drawText",
    value: function drawText(text, x, y, charWidth) {
      charWidth = charWidth || 6;
      for (var i = 0; i < text.length; i++) {
        this.drawAlpha(text[i].toUpperCase(), x + i * charWidth, y);
      }
    }
  }, {
    key: "drawTextCentered",
    value: function drawTextCentered(text, y, charWidth) {
      charWidth = charWidth || 6;
      var totalWidth = text.length * charWidth;
      var x = Math.floor((CONFIG.LOGICAL_WIDTH - totalWidth) / 2);
      this.drawText(text, x, y, charWidth);
    }
  }, {
    key: "drawScore",
    value: function drawScore(score1, score2) {
      var s1 = String(score1);
      var s2 = String(score2);
      var digitWidth = 9;
      var p1Right = Math.floor(CONFIG.LOGICAL_WIDTH * 0.25) + 8;
      for (var i = s1.length - 1; i >= 0; i--) {
        var dx = p1Right - (s1.length - i) * digitWidth;
        this.drawDigit(parseInt(s1[i]), dx, CONFIG.SCORE_Y);
      }
      var p2Left = Math.floor(CONFIG.LOGICAL_WIDTH * 0.75) - 8;
      for (var _i = 0; _i < s2.length; _i++) {
        this.drawDigit(parseInt(s2[_i]), p2Left + _i * digitWidth, CONFIG.SCORE_Y);
      }
    }
  }, {
    key: "drawAttractScreen",
    value: function drawAttractScreen() {
      this.drawNet();
      this.ctx.fillStyle = CONFIG.COLOR;
      this.ctx.fillRect(CONFIG.PADDLE_OFFSET, (CONFIG.LOGICAL_HEIGHT - CONFIG.PADDLE_HEIGHT) / 2, CONFIG.PADDLE_WIDTH, CONFIG.PADDLE_HEIGHT);
      this.ctx.fillRect(CONFIG.LOGICAL_WIDTH - CONFIG.PADDLE_OFFSET - CONFIG.PADDLE_WIDTH, (CONFIG.LOGICAL_HEIGHT - CONFIG.PADDLE_HEIGHT) / 2, CONFIG.PADDLE_WIDTH, CONFIG.PADDLE_HEIGHT);
      this.drawBlockPONG(Math.floor(CONFIG.LOGICAL_WIDTH / 2) - 50, 40);
      this.drawTextCentered('PRESS ENTER TO START', 100);
      this.drawTextCentered('W/S  MOVE PADDLE', 120);
      this.drawTextCentered('FIRST TO 11 WINS', 140);
    }
  }, {
    key: "drawBlockPONG",
    value: function drawBlockPONG(startX, startY) {
      var ctx = this.ctx;
      ctx.fillStyle = CONFIG.COLOR;
      var s = 2;
      var x = startX;
      this.drawBlockLetter(x, startY, s, [[1, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 1, 1, 1, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0]]);
      x += 14;
      this.drawBlockLetter(x, startY, s, [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]]);
      x += 14;
      this.drawBlockLetter(x, startY, s, [[1, 0, 0, 0, 1], [1, 1, 0, 0, 1], [1, 1, 0, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 0, 1, 0, 1], [1, 0, 0, 1, 1], [1, 0, 0, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1]]);
      x += 14;
      this.drawBlockLetter(x, startY, s, [[0, 1, 1, 1, 0], [1, 0, 0, 0, 1], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 0, 0, 0], [1, 0, 1, 1, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [1, 0, 0, 0, 1], [0, 1, 1, 1, 0]]);
    }
  }, {
    key: "drawBlockLetter",
    value: function drawBlockLetter(x, y, s, grid) {
      var ctx = this.ctx;
      ctx.fillStyle = CONFIG.COLOR;
      for (var row = 0; row < grid.length; row++) {
        for (var col = 0; col < grid[row].length; col++) {
          if (grid[row][col]) {
            ctx.fillRect(x + col * s, y + row * s, s, s);
          }
        }
      }
    }
  }, {
    key: "drawGameOver",
    value: function drawGameOver(winner) {
      var text = 'PLAYER ' + winner + ' WINS';
      this.drawTextCentered(text, Math.floor(CONFIG.LOGICAL_HEIGHT / 2) - 4);
    }
  }, {
    key: "drawScanlines",
    value: function drawScanlines() {
      this.ctx.fillStyle = 'rgba(0,0,0,0.15)';
      for (var y = 0; y < CONFIG.LOGICAL_HEIGHT; y += 2) {
        this.ctx.fillRect(0, y, CONFIG.LOGICAL_WIDTH, 1);
      }
    }
  }]);
}();
var Game = function () {
  function Game(canvas) {
    _classCallCheck(this, Game);
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    this.sound = new SoundEngine();
    this.input = new InputHandler();
    this.renderer = new Renderer(canvas, this.ctx);
    this.ai = new AIController();
    this.state = 'attract';
    this.stateTimer = 0;
    this.serveDirection = 1;
    this.winner = 0;
    this.resetGame();
  }
  return _createClass(Game, [{
    key: "resetGame",
    value: function resetGame() {
      this.paddle1 = new Paddle(CONFIG.PADDLE_OFFSET, (CONFIG.LOGICAL_HEIGHT - CONFIG.PADDLE_HEIGHT) / 2);
      this.paddle2 = new Paddle(CONFIG.LOGICAL_WIDTH - CONFIG.PADDLE_OFFSET - CONFIG.PADDLE_WIDTH, (CONFIG.LOGICAL_HEIGHT - CONFIG.PADDLE_HEIGHT) / 2);
      this.ball = new Ball();
      this.paddle1.score = 0;
      this.paddle2.score = 0;
      this.winner = 0;
    }
  }, {
    key: "update",
    value: function update() {
      switch (this.state) {
        case 'attract':
          this.updateAttract();
          break;
        case 'serving':
          this.updateServing();
          break;
        case 'playing':
          this.updatePlaying();
          break;
        case 'scored':
          this.updateScored();
          break;
        case 'gameOver':
          this.updateGameOver();
          break;
      }
      this.input.clearJustPressed();
    }
  }, {
    key: "render",
    value: function render() {
      this.renderer.render(this.getState());
    }
  }, {
    key: "getState",
    value: function getState() {
      return {
        state: this.state,
        paddle1: this.paddle1,
        paddle2: this.paddle2,
        ball: this.ball,
        winner: this.winner
      };
    }
  }, {
    key: "updateAttract",
    value: function updateAttract() {
      if (this.input.isStartPressed()) {
        this.sound.init();
        this.resetGame();
        this.state = 'serving';
        this.stateTimer = 0;
        this.serveDirection = 1;
      }
    }
  }, {
    key: "updateServing",
    value: function updateServing() {
      this.paddle1.update(this.input.getP1Direction());
      this.paddle2.update(this.ai.update(this.ball, this.paddle2));
      this.stateTimer += CONFIG.FRAME_TIME;
      if (this.stateTimer >= CONFIG.SERVE_DELAY) {
        this.ball.serve(this.serveDirection);
        this.state = 'playing';
        this.stateTimer = 0;
      }
    }
  }, {
    key: "updatePlaying",
    value: function updatePlaying() {
      this.paddle1.update(this.input.getP1Direction());
      this.paddle2.update(this.ai.update(this.ball, this.paddle2));
      this.ball.update();
      checkBallPaddle(this.ball, this.paddle1, this.sound);
      checkBallPaddle(this.ball, this.paddle2, this.sound);
      checkBallWalls(this.ball, this.sound);
      var scored = checkBallScore(this.ball);
      if (scored !== 0) {
        if (scored === 1) {
          this.paddle1.score++;
          this.serveDirection = -1;
        } else {
          this.paddle2.score++;
          this.serveDirection = 1;
        }
        this.sound.score();
        this.ball.active = false;
        if (this.paddle1.score >= CONFIG.WINNING_SCORE) {
          this.winner = 1;
          this.state = 'gameOver';
          this.stateTimer = 0;
        } else if (this.paddle2.score >= CONFIG.WINNING_SCORE) {
          this.winner = 2;
          this.state = 'gameOver';
          this.stateTimer = 0;
        } else {
          this.state = 'scored';
          this.stateTimer = 0;
        }
      }
    }
  }, {
    key: "updateScored",
    value: function updateScored() {
      this.paddle1.update(this.input.getP1Direction());
      this.paddle2.update(this.ai.update(this.ball, this.paddle2));
      this.stateTimer += CONFIG.FRAME_TIME;
      if (this.stateTimer >= CONFIG.SERVE_DELAY) {
        this.ball.reset();
        this.state = 'serving';
        this.stateTimer = 0;
      }
    }
  }, {
    key: "updateGameOver",
    value: function updateGameOver() {
      this.stateTimer += CONFIG.FRAME_TIME;
      if (this.stateTimer >= CONFIG.GAME_OVER_DELAY) {
        this.state = 'attract';
        this.stateTimer = 0;
      }
    }
  }]);
}();
var canvas = document.getElementById('gameCanvas');
canvas.width = CONFIG.WIDTH;
canvas.height = CONFIG.HEIGHT;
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
