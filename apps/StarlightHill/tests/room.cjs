// Two iPads in the web app's own Cloudflare room. The Durable Object and its
// Cup rules run as they are; only its sockets, storage and clock are ours.
const assert = require("node:assert/strict"),
  path = require("node:path");
const { web, dependency } = require("../tools/source.cjs");
const { device, carriers, reach } = require("./harness.cjs");

async function loadRoom(clock) {
  const result = await dependency("esbuild").build({
    entryPoints: [path.join(web, "workers/starlight-hill-rooms/src/index.ts")],
    bundle: true,
    write: false,
    platform: "node",
    format: "cjs",
    logLevel: "error",
    plugins: [
      {
        name: "cloudflare",
        setup(build) {
          build.onResolve({ filter: /^cloudflare:workers$/ }, () => ({ path: "cf", namespace: "cf" }));
          build.onLoad({ filter: /.*/, namespace: "cf" }, () => ({
            contents: "export class DurableObject{constructor(ctx,env){this.ctx=ctx;this.env=env}}",
          }));
          build.onLoad({ filter: /cupStore\.ts$/ }, () => ({
            contents: `import {emptyBook} from "../../../src/lib/sled/cupBook";
import {reduceCup} from "../../../src/lib/sled/cupRoom";
export class CupStore { async restore() { return emptyBook() } async commit(book, entry) { return reduceCup(book, entry) } }`,
            loader: "ts",
            resolveDir: path.join(web, "workers/starlight-hill-rooms/src"),
          }));
        },
      },
    ],
  });
  const lib = { exports: {} };
  class Clock extends Date {
    static now() {
      return Math.round(clock.now);
    }
  }
  const timers = [];
  new Function("module", "exports", "require", "Date", "setTimeout", result.outputFiles[0].text)(
    lib,
    lib.exports,
    require,
    Clock,
    (fn, ms) => timers.push({ fn, at: clock.now + ms }),
  );
  const room = new lib.exports.StarlightRoom(
    {
      storage: {},
      blockConcurrencyWhile: (fn) => fn(),
      waitUntil() {},
      getWebSockets: () => [],
      acceptWebSocket() {},
    },
    {},
  );
  const settle = () => new Promise(setImmediate);
  await settle();
  return {
    settle,
    // The alarm of the Durable Object, about ten times a second.
    async tick() {
      for (const t of timers.splice(0)) t.at <= clock.now ? t.fn() : timers.push(t);
      await room.alarm();
      await settle();
    },
    connect(id, receive) {
      let note = { id };
      const ws = {
        serializeAttachment: (n) => (note = n),
        deserializeAttachment: () => note,
        send: (text) => receive(JSON.parse(text)),
        close() {},
      };
      room.sockets.set(id, ws);
      room.core.hello(id, false, false);
      ws.send(JSON.stringify(room.core.welcome(id, Clock.now())));
      return {
        send: (message) => room.webSocketMessage(ws, JSON.stringify(message)),
        drop: () => room.webSocketClose(ws),
      };
    },
  };
}
// The bookkeeping of SHMultiplayer.m around one device.
class Player {
  constructor(name, ride, clock, room) {
    Object.assign(this, { id: "ipad_" + name, clock, room, packets: new Map(), replies: [] });
    this.d = device(name, clock);
    this.d.act("choose", ride);
  }
  connect() {
    this.fresh = true;
    this.ws = this.room.connect(this.id, (m) => this.hear(m));
  }
  hear(m) {
    if (m.type === "welcome" || m.type === "race") {
      const { peers, ...reply } = m;
      this.replies.push(reply);
      for (const { packet } of peers || []) if (packet.id !== this.id) this.packets.set(packet.id, packet);
    } else if (m.type === "peer") this.packets.set(m.packet.id, m.packet);
    else if (m.type === "leave") this.packets.delete(m.id);
  }
  async frame(publish) {
    if (publish) {
      this.d.sim.receive({
        id: this.id,
        live: !!this.ws,
        peers: [...this.packets.values()],
        offset: 0,
        replies: this.replies.splice(0),
      });
      const m = this.d.message();
      if (m && this.ws) {
        if (this.fresh || m.hello) await this.ws.send({ type: "hello", raceVersions: [2] });
        this.fresh = false;
        if (!m.hold)
          await this.ws.send({
            type: "state",
            packet: { ...m.packet, id: this.id, ts: Math.round(this.clock.now) },
            ...(m.cup ? { cup: m.cup } : {}),
          });
      }
    }
    this.d.frame();
  }
}
async function party() {
  const clock = { now: 1766280000000 },
    room = await loadRoom(clock),
    a = new Player("Juniper", "toboggan", clock, room),
    b = new Player("Maple", "penguin", clock, room);
  a.connect();
  b.connect();
  let n = 0;
  const step = async (frames = 1) => {
    for (let i = 0; i < frames; i++) {
      clock.now += 1000 / 30;
      const publish = ++n % 2 === 0;
      await a.frame(publish);
      await b.frame(publish);
      if (n % 3 === 0) await room.tick();
    }
  };
  const until = async (what, done, limit = 9000) => {
    for (let i = 0; i < limit; i++) {
      await step();
      if (done(a.d.hud, b.d.hud)) return;
    }
    const at = (p) => JSON.stringify([p.d.hud.prix?.phase, p.d.hud.prix?.cup?.stage, p.d.hud.race?.notice]);
    assert.fail("never " + what + ": " + at(a) + " and " + at(b));
  };
  return { clock, a, b, step, until };
}
// The rig that one device draws for the other rider.
const guest = (p, ride) => [...p.d.poses].flatMap(([k, at]) => (k >= ride && k < ride + 10 ? at : []))[0];

async function summit() {
  const { a, b, step, until } = await party();
  await step(10);
  for (const p of [a, b]) p.d.act("enterRace", "summit", false);
  await until("a grid of two", (x, y) => x.prix?.total === 2 && y.prix?.total === 2, 300);
  for (const p of [a, b]) p.d.act("readyRace");
  await until("a start", (x, y) => !x.prix.locked && !y.prix.locked, 900);
  for (const p of [a, b]) {
    assert(p.d.hud.race.online);
    assert.deepEqual(
      p.d.hud.prix.cup.series.roster.map(({ name, cpu }) => name + !!cpu).sort(),
      ["Juniperfalse", "Maplefalse"],
      "AI racers joined a room that switched them off",
    );
  }
  // Maple rides off a cliff. Juniper must see Santa carry them.
  b.d.drag(512, 772);
  const seen = {},
    drawn = {};
  let gap = false,
    markers = 0;
  await until(
    "a finish",
    (x, y) => {
      const { phase } = y.prix,
        kind = carriers[phase];
      markers = Math.max(markers, x.race.markers.length);
      if (kind) {
        const rider = guest(a, 150);
        seen[phase] = (seen[phase] || 0) + 1;
        if (a.d.poses.has(kind) && (phase === "yeti" || (rider && reach(rider, a.d.poses.get(kind)) < 16)))
          drawn[phase] = (drawn[phase] || 0) + 1;
      }
      // Halfway, Maple's connection drops for two seconds.
      if (!gap && y.prix.lap === 2 && y.prix.progress > 300 && phase === "drive") {
        gap = true;
        b.ws.drop();
        b.ws = undefined;
        b.back = 60;
      }
      if (b.back && !--b.back) b.connect();
      if (b.back === 10) assert.equal(y.race.notice, "Reconnecting…");
      return x.race.results?.stage === "awards" && y.race.results?.stage === "awards";
    },
    12000,
  );
  assert(gap && markers === 2);
  for (const phase of ["carry", "yeti", "plane"])
    assert((drawn[phase] || 0) >= (phase === "carry" ? seen[phase] * 0.4 : 1), "Maple floats in " + phase + ": " + drawn[phase] + "/" + seen[phase]);
  const rows = (p) => p.d.hud.race.results.tables[0].rows.map((r) => r.place + r.name.replace(" (you)", "") + r.cells);
  assert.deepEqual(rows(a), rows(b), "the devices disagree about the result");
  assert(rows(a).every((r) => !/DNF/.test(r)));
  // Maple says goodbye. Juniper stays in the room.
  const cup = JSON.parse(b.d.sim.leave());
  assert.equal(cup.action, "quit");
  await b.ws.send({ type: "leave", cup });
  b.ws = undefined;
  await step(30);
  assert(!a.packets.has(b.id));
  return "summit " + rows(a).join(" / ") + ", carriers " + JSON.stringify(drawn);
}
async function cupWithAI() {
  const { a, b, step, until } = await party();
  await step(10);
  for (const p of [a, b]) p.d.act("enterRace", "cup", true);
  await until("a grid of two", (x, y) => x.prix?.total === 2 && y.prix?.total === 2, 300);
  for (const p of [a, b]) p.d.act("readyRace");
  await until("a start", (x, y) => !x.prix.locked && !y.prix.locked, 900);
  const roster = (p) => p.d.hud.prix.cup.series.roster.map((r) => r.id + !!r.cpu);
  assert.equal(roster(a).filter((r) => /true$/.test(r)).length, 4);
  assert.deepEqual(roster(a), roster(b));
  await until("an interval", (x, y) => [x, y].every((h) => h.race.results?.stage === "intermission"));
  for (const p of [a, b]) p.d.act("nextRace");
  await until("race 2", (x, y) => [x, y].every((h) => h.prix.track === "summit" && !h.prix.locked), 1200);
  assert.equal(a.d.hud.race.badge, "Race 2 of 2");
  await step(300);
  assert(a.d.hud.prix.progress > 100 && b.d.hud.prix.progress > 100);
  // Two riders in one race see the same one ahead.
  const rank = (p) => p.d.hud.prix.rank;
  assert.notEqual(rank(a), rank(b));
  // Someone who goes back to the resort leaves their seat.
  b.d.act("reset", false);
  await step(60);
  assert.equal(b.d.hud.phase, "picker");
  assert.equal(b.d.message().cup, undefined, "the room never confirmed the withdrawal");
  assert(!a.d.hud.prix.cup.series.roster.find((r) => !r.cpu && r.name === "Maple").connected);
  assert(a.d.hud.race.online && a.d.hud.prix.phase !== "finish");
  return "cup with 4 AI racers, both tracks, one rider left early";
}
(async () => {
  const done = await Promise.all([summit(), cupWithAI()]);
  console.log("ROOM:", done.join("; "));
})().catch((e) => {
  console.error(String(e.stack).slice(0, 3000));
  process.exitCode = 1;
});
