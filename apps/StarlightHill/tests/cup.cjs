// The Grand Prix Cup and the Hollow Summit without a room: the AI switch, both
// tracks, the points, all three carriers, the units and a clean way out.
const assert = require("node:assert/strict");
const { device, carriers, reach } = require("./harness.cjs");
const own = (d) => [...d.poses].flatMap(([kind, at]) => (kind >= 100 && kind < 200 ? at : []))[0];
const rigs = (d) => new Set([...d.poses.keys()].filter((k) => k >= 100 && k < 200)).size;

// 1. The race picker.
const solo = device("Solo");
assert.deepEqual(
  solo.races.map((r) => r.id),
  ["cup", "classic", "summit"],
);
assert(solo.races.every((r) => !/\bkm\b|\bm\b|meters/.test(r.title + r.about)));

// 2. AI racers are off unless asked for, and the first track keeps its race.
solo.act("enterRace", "classic");
solo.step(5);
assert.equal(solo.hud.prix.cup, undefined);
assert.equal(solo.hud.race.title, "Race Mountain");
solo.act("enterRace", "summit");
solo.step(5);
assert.equal(solo.world, 4);
assert.equal(solo.hud.race.gate, true);
assert.equal(solo.hud.prix.total, 1);
solo.act("readyRace");
solo.until((h) => h.prix.phase === "drive" && !h.prix.locked);
assert.deepEqual(solo.hud.prix.cup.series.roster.map((r) => !!r.cpu), [false]);
assert.equal(rigs(solo), 1);

// 3. Off a cliff on every lap, then the Yeti and the plane. The rider is
// never in the air without the rig that carries them.
// Each lift lets go of the reins, so take them up again on every lap.
let steering = 0,
  fastest = 0,
  top = -Infinity,
  low = Infinity;
const met = {};
solo.until((h) => {
  const { prix, race } = h,
    { phase, lap } = prix;
  fastest = Math.max(fastest, h.speed * 0.621371);
  assert.match(race.left, /\d\sft left$/);
  if (phase === "drive" && lap !== steering) {
    steering = lap;
    solo.drag(512, 772);
  }
  if (/drive|lava/.test(phase)) {
    const me = own(solo);
    if (me) (top = Math.max(top, me[1])), (low = Math.min(low, me[1]));
    assert.match(race.score, /^\d+ mph   •   1st   •   Lap [123]\/3   •   \d:\d\d\.\d{3}$/);
  }
  const kind = carriers[phase];
  if (kind) {
    met[phase] = (met[phase] || new Set()).add(lap);
    if (kind === 75) {
      const far = reach(own(solo), solo.poses.get(75));
      assert(far < 6, phase + " on lap " + lap + " without Santa: " + far);
    } else if (kind === 77 && solo.poses.has(77))
      met.hooked = Math.min(met.hooked ?? 99, reach(own(solo), solo.poses.get(77)));
    else if (solo.poses.has(76))
      met.thrown = Math.min(met.thrown ?? 99, reach(own(solo), solo.poses.get(76)));
  }
  return race.results?.stage === "awards";
}, 12000);
for (const lap of [1, 2, 3]) assert(met.carry.has(lap), "no rescue on lap " + lap);
assert.deepEqual([[...met.yeti], [...met.plane]], [[1], [2]]);
assert(met.thrown < 12 && met.hooked < 12, "carriers too far away: " + met.thrown + ", " + met.hooked);
assert(fastest > 85, "too slow: " + fastest);
const drop = (top - low) * 3.28084;
assert(drop > 1700 && drop < 2100, "vertical drop " + drop + " ft");
for (const cue of ["fall", "catch", "carry", "setDown", "yeti", "throw", "plane", "hook", "snap", "lap", "finish"])
  assert(solo.sounds.includes("summit." + cue), "never heard " + cue);
assert.equal(solo.hud.race.results.title, "You win the race!");
solo.step(200);
assert(solo.summit[3] & 512 && solo.summit[3] & 1024, "no podium or trophy");
assert(solo.seen.has(74) && [78, 79, 80, 81, 82, 83, 84, 85].every((k) => solo.seen.has(k)));

// 4. Back on the hill, the rider steers and the camera follows as if the race
// had never been. Two devices agree frame by frame: one raced and one did not.
solo.drop(772);
solo.act("reset", false);
solo.step(3);
assert.equal(solo.hud.phase, "picker");
assert.equal(solo.hud.prix, undefined);
const fresh = device("Fresh");
const ride = (d) => {
  d.sim.action("setGhost", false);
  d.act("start", "summit", 0, true);
  const path = [];
  for (let i = 0; i < 240; i++) {
    if (i === 20) d.drag(512, 580);
    if (i === 60) d.drop(580);
    if (i === 90) d.drag(512, 440);
    if (i === 130) d.drop(440);
    const h = d.step(),
      eye = d.poses.get(0)[0];
    path.push([h.x, h.d, h.speed, h.yaw, eye[0] - own(d)[0], eye[2] - own(d)[2]]);
  }
  return path;
};
const after = ride(solo),
  plain = ride(fresh);
assert(Math.max(...after.map((p) => p[0])) - Math.min(...after.map((p) => p[0])) > 2, "steering is dead");
let worst = 0;
after.forEach((p, i) => p.forEach((v, j) => (worst = Math.max(worst, Math.abs(v - plain[i][j])))));
assert(worst < 0.35, "the race changed the ride home by " + worst);

// 5. The Cup with AI racers. The points of both races add up.
const cup = device("Cup");
cup.act("enterRace", "cup", true);
cup.step(5);
assert.equal(cup.hud.prix.track, "classic");
cup.act("readyRace");
cup.until((h) => !h.prix.locked);
const { roster } = cup.hud.prix.cup.series;
assert.equal(roster.length, 6);
assert.equal(roster.filter((r) => r.cpu).length, 5);
assert.equal(cup.hud.race.badge, "Race 1 of 2");
cup.until((h) => h.race.results?.stage === "intermission");
const [heat, table] = cup.hud.race.results.tables;
assert.deepEqual([heat.title, table.title], ["Race 1", "Cup standings"]);
assert.equal(heat.rows.length, 6);
assert.match(cup.hud.race.results.next, /^Next Race · \d+ s$/);
cup.act("nextRace");
cup.until((h) => h.prix.track === "summit" && !h.prix.locked);
assert.equal(cup.hud.race.badge, "Race 2 of 2");
let crowd = 0,
  lifted = 0;
cup.until((h) => {
  crowd = Math.max(crowd, rigs(cup));
  // Riders in the arms of the Yeti or behind the plane may share a moment.
  lifted = Math.max(lifted, (cup.poses.get(76) || []).length + (cup.poses.get(77) || []).length);
  return h.race.results?.stage === "awards";
}, 12000);
assert(crowd > 1, "no AI racers were drawn");
assert(lifted > 0);
const awards = cup.hud.race.results;
assert.deepEqual(
  awards.tables.map((t) => t.title),
  ["Cup standings", "Race 1", "Race 2"],
);
for (const { cells } of awards.tables[0].rows) assert.equal(+cells[0] + +cells[1], +cells[2]);
const sums = awards.tables[0].rows.map((r) => +r.cells[2]);
assert.deepEqual(sums, [...sums].sort((a, b) => b - a));
assert.equal(awards.again, "Play Cup Again");
cup.act("enterRace", "cup", false);
cup.step(5);
assert.equal(cup.hud.prix.total, 1);
assert.equal(cup.hud.race.gate, true);
console.log(
  "CUP: AI off by default, 2-race points, rescues on 3 laps, Yeti, plane, podium,",
  Math.round(fastest) + " mph,",
  Math.round(drop) + " ft drop; the ride home differs by",
  worst.toFixed(4),
);
