const fs = require("fs"),
  vm = require("vm"),
  assert = require("node:assert/strict");
const art = __dirname + "/../Resources/Art/";
const features = fs.readFileSync(art + "Features.bin"),
  data = fs.readFileSync(art + "Mountain.idx");
const assets = new Set();
for (let i = 0; i < data.length; i += 56)
  assets.add(data.readUInt32LE(i + 16) * 1000 + data.readUInt32LE(i + 20));
const drawn = new Set(),
  missing = new Set();
const env = {
  console,
  nativeWeather() {},
  nativeRead() {},
  nativeWrite() {},
  nativeLabel() {},
  nativeTrack() {},
  nativeCollect() {},
  nativeSound() {},
  nativeReset() {},
  nativeStar() {},
  nativePuff() {},
  nativeFrame(w) {
    drawn.clear();
  },
  nativePose(kind, i, ...m) {
    drawn.add(kind);
    if (kind && kind < 200 && !assets.has(kind * 1000 + i)) missing.add(kind * 1000 + i);
    assert(m.every(Number.isFinite));
  },
  nativeFeatures(x, d, w) {
    const a = [];
    for (let i = 0; i < features.length; i += 20) {
      const f = (k) => features.readFloatLE(i + k),
        t = features.readUInt32LE(i);
      if (t >> 3 === +w && Math.abs(f(4) - x) < 50 && Math.abs(f(8) - d) < 42)
        a.push(i / 20, t & 7, f(4), f(8), f(12), f(16));
    }
    return a;
  },
};
vm.createContext(env);
vm.runInContext(
  "Map=WeakMap=Set=Symbol=Array.from=Object.hasOwn=Object.entries=Object.values=Array.prototype.at=Array.prototype.flatMap=Array.prototype.includes=undefined",
  env,
);
vm.runInContext(fs.readFileSync(art + "Simulation.js", "utf8"), env, { filename: "Simulation.js" });
const sim = env.simulation;
let t = 0,
  hud;
function step(n = 1) {
  for (let i = 0; i < n; i++) {
    const s = sim.step((t += 1000 / 30));
    if (s) hud = JSON.parse(s);
  }
  return hud;
}
const act = (...args) => sim.action(...args);
sim.init("Snowflake");
step();
const packets = [];
function capture() {
  const raw = JSON.parse(sim.send());
  const p = { ...(raw.packet || raw), id: "ipad_test", ts: Date.now() };
  packets.push(p);
  return p;
}
capture();
for (const [i, id] of ["toboggan", "snowboard", "skis", "tube", "snowmobile", "penguin"].entries()) {
  act("choose", id);
  act("setCostume", "classic");
  for (let outfit = 1; outfit <= 5; outfit++) {
    act("outfit", outfit);
    step(2);
    assert(drawn.has(170 + i * 5 + outfit - 1));
  }
  act("outfit", 0);
  for (const [j, s] of ["classic", "santa", "duck", "dino", "princess", "bunny"].entries()) {
    act("setCostume", s);
    step(2);
    assert(drawn.has(100 + i * 10 + j), id + " " + s);
  }
  act("start", "summit", 0, true);
  step(60);
  assert(hud.d > 10);
  if (id === "snowmobile") {
    act("toggleRope");
    step(2);
    assert(capture().ropeOut);
  } else capture();
  act("jump");
  act("grab", true);
  step(4);
  act("signature");
  step(40);
  act("reset", false);
}
act("setCostume", "classic");
act("start", "summit", 0, true, true);
step(5);
assert(drawn.has(205));
act("setCostume", "bunny");
for (const trail of ["park", "pines", "cruiser", "glacier", "aurora"]) {
  act("start", trail, 0, true);
  step(3);
  if (trail === "aurora") {
    assert.equal(hud.travel, "aurora");
    act("skipTravel");
  }
  step(60);
  assert.equal(hud.phase, "running");
  capture();
}
act("visit", "lodge");
step(2);
assert.equal(hud.phase, "lodge");
const visitor = capture();
assert.equal(typeof visitor.lodge, "object");
sim.receive({ id: "local", live: true, peers: [visitor] });
step(12);
assert.equal(hud.lodge.visitors, 2);
sim.receive({ id: "local", live: false, peers: [] });
act("walk", 0, -1);
step(60);
act("walk", 0, 0);
act("activityAction");
step(10);
assert(hud.lodge.mug);
const friend = capture();
friend.name = "Juniper";
friend.lodge.x += 1;
friend.ts += 3000;
sim.receive({ id: "local", live: true, peers: [friend] });
step(10);
assert.equal(hud.lodge.cheersWith, "Juniper");
act("cheers");
step(2);
assert.equal(capture().lodge.cheers, 1);
act("activityAction");
step(10);
assert(hud.warmth);
sim.receive({ id: "local", live: false, peers: [] });
act("stepOutside");
step(2);
act("travel", "lift");
step(30);
assert.equal(hud.travel, "lift");
capture();
act("skipTravel");
step(4);
assert(!hud.travel);
act("visit", "fishing");
step(5);
act("activityAction");
step(70);
capture();
for (let j = 0; j < 200 && hud.fishing.stage !== "bite"; j++) step();
assert.equal(hud.fishing.stage, "bite");
act("activityAction");
step(3);
for (let j = 0; j < 320 && hud.fishing.stage === "reeling"; j++) {
  if (hud.fishing.tension > 0.59) act("releaseLine");
  if (hud.fishing.tension < 0.43) act("activityAction");
  step();
}
assert.equal(hud.fishing.stage, "caught");
assert(hud.fishing.best > 0);
step(15);
act("stepOutside");
step();
act("enterRace");
step(5);
act("readyRace");
step(5);
assert(hud.prix.ready);
capture();
for (let i = 0; i < 5400 && !hud.prix.time; i++) step();
assert(hud.prix.time, "solo race should finish");
step(50);
assert.equal(hud.prix.winners[0].ride, "penguin");
assert(drawn.has(155));
capture();
act("reset", false);
act("watchLive");
step(5);
capture();
act("reset", false);
step();
// The ski rig has an intentionally empty chassis, including when used by a guest.
for (const k of missing)
  assert(k % 1000 === 0 && [12, 16, 18].includes(Math.floor(k / 10000)), "unmapped joint " + k);
// Match the chair interception sequence in engine.test.ts with a fixed lift clock.
const chair = { ...env };
vm.createContext(chair);
vm.runInContext("Date.now=()=>0", chair);
vm.runInContext(fs.readFileSync(art + "Simulation.js", "utf8"), chair);
const g = chair.simulation;
g.init("Snowflake");
let time = 0,
  last;
const frame = (n) => {
  for (let i = 0; i < n; i++) {
    let s = g.step((time += 1000 / 30));
    if (s) last = JSON.parse(s);
  }
};
frame(30);
g.action("choose", "snowboard");
g.action("reset", true);
g.action("jump");
g.action("jump");
g.action("signature");
g.action("grab", true, 0);
frame(9);
g.action("grab", false);
frame(107);
assert.equal(last.travel, "lift");
assert(last.d > 60 && last.d < 130);
for (let j = 0; j < 3; j++) {
  for (const type of ["down", "up"]) g.action("pointer", type, 7, 512, 384);
  frame(1);
}
assert(!last.travel && last.airborne);
frame(78);
assert(!last.airborne);
g.action("finish");
frame(2);
assert.equal(last.phase, "finish");
console.log(
  "SIMULATION: 36 ride / costume combinations, outfits, trails, cocoa, Cheers, lift catch & drop, fish caught, GP finish and viewer passed",
);
module.exports = { env, packets };
