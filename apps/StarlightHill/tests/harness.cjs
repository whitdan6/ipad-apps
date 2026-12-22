// One iPad without a screen: Simulation.js, the native calls it makes, and
// what those calls would have drawn and played.
const fs = require("fs"),
  vm = require("vm"),
  assert = require("node:assert/strict");
const art = __dirname + "/../Resources/Art/";
const features = fs.readFileSync(art + "Features.bin"),
  data = fs.readFileSync(art + "Mountain.idx");
const assets = new Set();
for (let i = 0; i < data.length; i += 56)
  assets.add(data.readUInt32LE(i + 16) * 1000 + data.readUInt32LE(i + 20));
// The ski rig has an intentionally empty chassis.
const bare = (key) => key % 1000 === 0 && [12, 16, 18].includes(Math.floor(key / 10000));
const carriers = { catch: 75, carry: 75, setDown: 75, yeti: 76, plane: 77 };

// clock.now is the wall clock that every device and the room share.
function device(name, clock = { now: 1766280000000 }) {
  const sounds = [],
    labels = [],
    poses = new Map(),
    seen = new Set(),
    noop = () => {};
  const env = {
    console,
    nativeWeather: noop,
    nativeRead: noop,
    nativeWrite: noop,
    nativeTrack: noop,
    nativeCollect: noop,
    nativeReset: noop,
    nativeStar: noop,
    nativePuff: noop,
    nativeLabel: (text) => labels.push(text),
    nativeSound: (cue) => sounds.push(cue),
    nativeFrame(world) {
      poses.clear();
      labels.length = 0;
      self.world = world;
      self.summit = undefined;
    },
    nativeSummit(...state) {
      assert(state.length === 5 && state.every(Number.isFinite), "nativeSummit " + state);
      self.summit = state;
    },
    nativePose(kind, joint, ...m) {
      assert(m.length === 12 && m.every(Number.isFinite), "pose of " + kind);
      const key = kind * 1000 + joint;
      assert(!kind || kind >= 200 || assets.has(key) || bare(key), "unmapped joint " + key);
      seen.add(kind);
      if (!poses.has(kind)) poses.set(kind, []);
      if (!joint) poses.get(kind).push(m.slice(9));
    },
    nativeFeatures(x, d, wild) {
      const a = [];
      for (let i = 0; i < features.length; i += 20) {
        const f = (k) => features.readFloatLE(i + k),
          t = features.readUInt32LE(i);
        if (t >> 3 === +wild && Math.abs(f(4) - x) < 50 && Math.abs(f(8) - d) < 42)
          a.push(i / 20, t & 7, f(4), f(8), f(12), f(16));
      }
      return a;
    },
  };
  vm.createContext(env);
  env.wallClock = () => Math.round(clock.now);
  vm.runInContext("Date.now = function () { return wallClock(); }", env);
  vm.runInContext(fs.readFileSync(art + "Simulation.js", "utf8"), env, { filename: "Simulation.js" });
  const sim = env.simulation;
  let time = 0;
  const self = {
    sim,
    sounds,
    labels,
    poses,
    seen,
    hud: undefined,
    act: (...args) => sim.action(...args),
    frame() {
      const s = sim.step((time += 1000 / 30));
      if (s) self.hud = JSON.parse(s);
      return self.hud;
    },
    step(n = 1) {
      for (let i = 0; i < n; i++) {
        clock.now += 1000 / 30;
        self.frame();
      }
      return self.hud;
    },
    until(done, limit = 9000) {
      for (let i = 0; i < limit; i++) if (done(self.step())) return self.hud;
      const { prix, race } = self.hud;
      assert.fail("never happened: " + done + " at " + JSON.stringify([prix?.phase, prix?.progress, race?.results?.stage]));
    },
    drag(from, to) {
      sim.action("pointer", "down", 1, from, 384);
      sim.action("pointer", "move", 1, to, 384);
    },
    drop: (x) => sim.action("pointer", "up", 1, x, 384),
    message() {
      const s = sim.send();
      return s && JSON.parse(s);
    },
  };
  sim.init(name);
  self.races = self.step().races;
  return self;
}
// How far the nearest rig of one kind is from a rider.
function reach(rider, rigs = []) {
  return Math.min(...rigs.map((r) => Math.hypot(r[0] - rider[0], r[1] - rider[1], r[2] - rider[2])));
}
module.exports = { device, carriers, reach };
