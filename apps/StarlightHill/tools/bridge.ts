// JSCore has no DOM, WebGL, or RAF. Keep the engine's input handling and use
// CADisplayLink for its timebase. All callbacks are synchronous on the main thread.
import * as T from "three";
import { validPath } from "./ghost";
import { startEngine } from "./engine";
import { ids, padDirection } from "./rides";
import { costumeIds } from "./costumes";
import { dailyMountain, conditions, progress, progressKey } from "./daily";
import { center, ground } from "./course";
import { BotBuffers, RiderBuffer, HillClock } from "./multiplayer";
import { sanitizePacket } from "./multiplayerProtocol";
import { capable } from "./cupProtocol";
import { mergeSeries } from "./cupSession";
import { points } from "./cupRules";
import { fishingSpot } from "./fishingView";
import { wildlifeView } from "./landmarks";
import { raceHazardArt } from "./raceHazardArt";
import { crossings } from "./hazards";
import { ordinal, startSignal } from "./raceRules";
import { raceTracks } from "./raceTracks";
import { formatRaceTime, phaseStatusLabel, trackMapPoint, trailRemainingText } from "./raceMap";
import { mph } from "./units";
import { lava, sampleSummit, summitCourse } from "./summitCourse";
import { summitCrossings, summitFeatures, summitPickups } from "./summitFeatures";
import { burrow, flock } from "./summitWildlife";
import { monastery } from "./summitMonastery";
import { grain } from "./summitGround";
import { piles, gifts, raceLength, sampleRaceTrack } from "./raceCourse";

let now = 0,
  callback,
  game,
  latest,
  reportDirty = false,
  network,
  socket,
  packet;
const actions = {},
  canvas = {
    clientWidth: 1024,
    clientHeight: 768,
    setPointerCapture() {},
    getBoundingClientRect: () => ({ left: 0, top: 0, width: 1024, height: 768 }),
    addEventListener(name, fn) {
      actions[name] = fn;
    },
  };
const noop = () => {};
function label(name) {
  const o = new T.Sprite();
  o.userData.label = name;
  return o;
}
function tag(root, kind) {
  root.userData.kind = kind;
  return root;
}
function dress(rig, costume = "classic") {
  tag(rig.root, 100 + ids.indexOf(rig.id) * 10 + costumeIds.indexOf(costume));
}
const hex = (n) => {
  let id = "";
  while (id.length < n) id += Math.floor(Math.random() * 16).toString(16);
  return id;
};
// The room protocol of multiplayer.ts. SHMultiplayer.m owns the sockets and
// hands over each reply in order. Everything the room says about a Cup or a
// Hollow Summit heat is merged here, by the web app's own CupSession.
class Multiplayer {
  constructor() {
    socket = this;
  }
  race = {};
  tv = [];
  lodgeX = (Math.random() < 0.5 ? -1 : 1) * (2.5 + Math.random() * 2);
  clock = new HillClock();
  buffers = new Map();
  bots = new BotBuffers();
  session;
  withdrawal;
  key = "";
  hello = false;
  supported = true;
  waiting = false;
  latestTv = 0;
  get offline() {
    return !network?.live;
  }
  get reconnecting() {
    return !!this.session && (!network?.live || !this.supported || this.waiting);
  }
  get selfId() {
    return network?.id || "local";
  }
  useCup(session) {
    this.session = session;
    this.waiting = false;
    this.key ||= hex(32);
  }
  withdrawCup() {
    if (!this.session) return;
    this.session.quit();
    this.withdrawal = this.session.control(this.key);
    this.session = undefined;
    this.race = {};
  }
  control() {
    if (this.withdrawal) return this.withdrawal;
    if (this.session && packet?.race?.v === 2) return this.session.control(this.key);
  }
  update(p) {
    if (packet?.race?.v === 2 && p.race?.v !== 2) this.withdrawCup();
    packet = p;
  }
  // The next message for the room. A tap can land after the last frame, and
  // a join has to match its sequence number.
  message() {
    if (!packet) return;
    let { race } = packet;
    if (race?.v === 2 && race.kind === "join") {
      const latest = this.session?.packet();
      if (latest?.v === 2 && latest.kind === "join") race = latest;
    }
    const cup = this.control(),
      { hello } = this;
    this.hello = false;
    // A room without the Cup protocol never sees one of its packets.
    const hold = (race?.v === 2 || !!cup) && (!cup || !this.supported);
    return { packet: { ...packet, race }, cup, hello, hold };
  }
  // The last word before the socket closes.
  farewell() {
    const cup = this.control();
    if (!cup || this.withdrawal) return cup;
    return { ...cup, action: "quit", seq: cup.seq + 1 };
  }
  riders(time) {
    const riders = [],
      official = this.clock.milliseconds(time, this.session?.series?.go ?? packet?.race?.go);
    for (const buffer of this.buffers.values()) {
      const p = buffer.sample(time, official);
      if (p && !p.viewer && !(packet?.viewer && p.lodge)) riders.push(p);
    }
    const sessions = packet?.viewer ? this.tv : this.session?.series ? [this.session.series] : [];
    return riders.concat(this.bots.sample(sessions, time, official, !!packet?.viewer));
  }
  merge(reply) {
    const at = reply.serverTime ?? 0;
    // Only a whole reply names the versions. A room that omits them is an old one.
    if (reply.selfId) this.supported = capable(reply.raceVersions);
    if (reply.withdrawn && reply.withdrawn === this.withdrawal?.seq) this.withdrawal = undefined;
    if (reply.tvDeltas && at >= this.latestTv) {
      for (const delta of reply.tvDeltas) {
        const i = this.tv.findIndex((s) => s.seriesId === delta.seriesId),
          next = mergeSeries(this.tv[i], { delta });
        if (!next) {
          this.hello = true;
          break;
        }
        this.tv[i] = next;
      }
      this.latestTv = at;
    }
    if (reply.tv && at >= this.latestTv) {
      this.latestTv = at;
      this.tv = reply.tv.map(
        (s) => this.tv.find((t) => s.seriesId === t.seriesId && t.revision > s.revision) ?? s,
      );
    }
    const { race } = packet ?? {},
      { grid, results } = reply;
    // Replies to a race without a series still follow the first protocol.
    if (race && !race.v && !grid?.seriesId && (!grid || grid.token === race.token) && (grid || results))
      this.race = { grid, results };
    const { session } = this;
    if (!session) return;
    if (reply.reconnecting) {
      this.waiting = true;
      return;
    }
    if (reply.withdrawn && session.accept(reply, at)) {
      this.session = undefined;
      this.race = {};
      return;
    }
    if (!reply.series && !reply.delta) return;
    if (!session.accept(reply, this.clock.milliseconds(now))) return;
    this.waiting = false;
    this.race = { grid, series: session.series, entrantId: reply.entrantId, ack: reply.ack };
  }
  receive(n) {
    const active = new Set();
    for (const p of n.peers || []) {
      if (p.id === n.id) continue;
      const prev = this.buffers.get(p.id);
      if (prev?.latest?.packet.ts === p.ts) {
        active.add(p.id);
        continue;
      }
      const clean = sanitizePacket(p);
      if (!clean) continue;
      active.add(p.id);
      const buffer = this.buffers.get(p.id) || new RiderBuffer();
      buffer.push(clean, now);
      this.buffers.set(p.id, buffer);
    }
    for (const id of this.buffers.keys()) if (!active.has(id)) this.buffers.delete(id);
    if (n.offset !== undefined) {
      const server = Date.now() + n.offset;
      // An alert or the app switcher stops the game clock. Catch up at once,
      // because drift correction alone would take minutes.
      if (Math.abs(server - this.clock.milliseconds(now)) > 400) this.clock = new HillClock();
      this.clock.observe(now, now, server);
    }
    if (network?.id !== n.id) {
      // A new connection has a new name, so nothing from the old one applies.
      this.withdrawal = undefined;
      this.latestTv = 0;
      this.tv = [];
    }
    network = n;
    for (const reply of n.replies || []) this.merge(reply);
  }
}
// The one-shot cues of audio.ts, in the order a rider meets them.
const stations = [
  [488, "bells"],
  [672, "bells"],
  [804, "glacier"],
  [1152, "ramp"],
  [1611, "bat"],
  [1680, "bat"],
  [1746, "bat"],
  [1820, "pop"],
  [1905, "pop"],
  [1970, "pop"],
  [2142, "court"],
];
const clips = { catch: 420, carry: 680, setDown: 1880 };
class Sounds {
  seq = -1;
  age = 0;
  s = 0;
  heat;
  next = 0;
  stopSummit() {
    this.heat = undefined;
  }
  active = {
    effect: (s, n) => nativeSound(s, n || 0),
    chirp: () => nativeSound("chirp", 0),
    update: (a, b, c, d, e, f, g, h, i, info) => this.summit(info?.summit),
  };
  summit(info) {
    if (!info) return this.stopSummit();
    const { heat, rider, lap, seq, s, phase, age } = info,
      play = (cue) => nativeSound("summit." + cue, 0);
    if (this.heat !== heat + rider) {
      this.heat = heat + rider;
      this.seq = seq;
      this.age = age;
      this.s = s;
    }
    const changed = seq !== this.seq,
      from = clips[phase] ?? 0;
    if (changed && age >= from && age - from < 300) {
      if (phase === "drive" && lap > 1 && s < 9) play("lap");
      else if (phase !== "drive") play(phase);
    }
    const crossing = (at, cue) => {
      if ((changed || this.age < at) && age >= at && age - at < 270) play(cue);
    };
    if (phase === "yeti") crossing(800, "throw");
    if (phase === "plane") {
      crossing(800, "hook");
      crossing(8800, "snap");
    }
    if (phase === "drive")
      for (const [at, cue] of stations) if (this.s < at && s >= at && s - at < 12) play(cue);
    if (now >= this.next) {
      this.next = now + 520;
      if (phase === "plane" && age < 9050) {
        play("engine");
        this.next = now + 300;
      } else if (phase === "drive" || phase === "lava") {
        if (s > 975 && s < 1110) play("bone");
        else if (s > 1110 && s < 1360) play("rumble");
        else if (s > 1360 && s < 1600) {
          play("drip");
          this.next = now + 1050;
        } else if (s > 2240 && s < 2310) play("wheel");
      }
    }
    this.seq = seq;
    this.age = age;
    this.s = s;
  }
}
function hill(scene, paint, glow) {
  const fishing = fishingSpot(scene, paint, glow);
  tag(fishing.game, 30);
  const wildlife = wildlifeView(scene, paint);
  let previousD = Infinity,
    previousX = Infinity,
    previousWild = false,
    rows = [],
    seed = 0;
  const picked = new Set();
  const kinds = ["pine", "rock", "log", "arch", "star"];
  function nearby(x, d, wild) {
    if (Math.abs(previousD - d) < 30 && Math.abs(x - previousX) < 30 && previousWild === wild) return;
    previousX = x;
    previousD = d;
    previousWild = wild;
    const raw = nativeFeatures(x, d, +wild);
    rows = [];
    for (let i = 0; i < raw.length; i += 6)
      rows.push({
        index: raw[i],
        kind: kinds[raw[i + 1]],
        x: raw[i + 2],
        d: raw[i + 3],
        y: raw[i + 4],
        size: raw[i + 5],
      });
    if (!wild)
      for (let i = 0; i < 15; i++) {
        const z = 552 + i * 4,
          u = center("cruiser", z) + (seed % 13) - 6 + Math.sin(seed + i);
        rows.push({ index: -i - 1, kind: "star", x: u, d: z, y: ground(u, z) + 1.25, size: 0.52 });
      }
  }
  function contacts(d, visit, x, wild) {
    nearby(x, d, wild);
    for (let i = 0; i < rows.length; i++) {
      const v = rows[i];
      if (
        Math.abs(v.d - d) < 4 &&
        Math.abs(v.x - x) < 12 &&
        !picked.has(v.index) &&
        visit(v, v.d) &&
        v.kind === "star"
      ) {
        picked.add(v.index);
        nativeCollect(v.index);
      }
    }
  }
  return {
    fishing,
    contacts,
    update: noop,
    pickups: noop,
    animate: wildlife,
    reset(s = 0) {
      seed = s;
      previousD = Infinity;
      picked.clear();
      nativeReset(seed);
    },
    daily(camera) {
      for (let i = rows.length - 15; i < rows.length; i++) {
        const v = rows[i];
        if (v && v.index < 0 && !picked.has(v.index) && Math.abs(camera.position.z + v.d) < 130)
          nativeStar(v.x, v.y, -v.d, v.size);
      }
    },
  };
}
function startingGate(scene, at, height) {
  const gate = new T.Group();
  gate.position.set(at.x, at.y, at.z);
  gate.rotation.y = -at.heading;
  scene.add(gate);
  const bar = tag(new T.Mesh(), 93);
  gate.add(bar);
  const lamps = [94, 95, 96].map((k, i) => {
    const lamp = tag(new T.Mesh(), k),
      halo = new T.Sprite();
    lamp.position.set((i - 1) * 1.52, height - 1.89, 0.58);
    halo.position.z = 0.6;
    halo.scale.setScalar(i === 2 ? 6 : 4);
    lamp.add(halo);
    gate.add(lamp);
    return lamp;
  });
  return {
    gate,
    light(signal) {
      bar.position.y = signal.green ? -2 : 0;
      lamps[0].visible = signal.red;
      lamps[1].visible = signal.amber;
      lamps[2].visible = signal.green;
    },
  };
}
function raceWorld(scene, paint) {
  const podium = new T.Group(),
    at = sampleRaceTrack(raceLength + 24);
  podium.position.copy(at);
  scene.add(podium);
  const hazards = new T.Group();
  scene.add(hazards);
  const moving = raceHazardArt(hazards, paint);
  hazards.children.forEach((root, i) => tag(root, 50 + i));
  const start = sampleRaceTrack(12),
    { gate, light } = startingGate(scene, start, 6.65);
  const heaps = [...piles, ...gifts].map(([s, l, item], i) => {
    const mesh = tag(new T.Mesh(), 68 + ["turbo", "shield", "slick", "pulse"].indexOf(item)),
      star = new T.Sprite();
    mesh.position.copy(sampleRaceTrack(s, l, true));
    mesh.rotation.y = -sampleRaceTrack(s).heading + 0.25;
    star.position.y = i >= piles.length ? 2.16 : 1.66;
    mesh.add(star);
    scene.add(mesh);
    return mesh;
  });
  return {
    podium,
    update(now, go, cooldown, focus, signal = startSignal(go, now)) {
      gate.visible = Math.abs(focus.z - start.z) < 160;
      light(signal);
      moving(go ? now - go : now, focus);
      for (let i = 0; i < heaps.length; i++) {
        const m = heaps[i];
        m.visible =
          (cooldown[i] ?? 0) <= now &&
          Math.abs(m.position.z - focus.z) < 170 &&
          Math.abs(m.position.x - focus.x) < 170;
        if (m.visible)
          m.children[0].scale.setScalar((i >= piles.length ? 3.7 : 1.55) + Math.sin(now * 0.006 + i));
      }
    },
  };
}
function specks(root, batch, count) {
  const mesh = new T.InstancedMesh(new T.BufferGeometry(), undefined, count);
  mesh.userData.batch = batch;
  root.add(mesh);
  return mesh;
}
// The Hollow Summit without its scenery, which is baked into world 4. This
// poses what moves, by the formulas of summitWorld.ts and the art modules it
// calls, and tells the renderer which groups of scenery the rider can see.
const range = 0.012; // The distant range fits inside the fog.
let summitState;
function summitWorld(scene, paint) {
  const root = new T.Group();
  scene.add(root);
  const hazards = new T.Group();
  root.add(hazards);
  const crossing = raceHazardArt(hazards, paint, summitCourse, summitCrossings);
  hazards.children.forEach((o, i) =>
    tag(o, 50 + crossings.findIndex((c) => c.kind === summitCrossings[i].kind)),
  );
  const { gate, light } = startingGate(root, sampleSummit(12), 11);
  const actors = [];
  for (const { s, side, kind } of summitFeatures.landmarks) {
    if (!["bats", "burrow", "hall", "wheels"].includes(kind)) continue;
    const group = new T.Group();
    root.add(group);
    const tick =
      kind === "bats"
        ? flock(group, paint, s, true)
        : kind === "burrow"
          ? burrow(group, paint, s, side)
          : monastery(group, paint, s, kind, side, true);
    actors.push({ s, group, tick, reach: kind === "burrow" ? 90 : kind === "bats" ? 120 : 190 });
  }
  const dummy = new T.Object3D(),
    lip = sampleSummit(lava.lip);
  const dust = specks(root, 85, 24),
    embers = specks(root, 83, 26),
    blobs = specks(root, 84, 18);
  function place(mesh, i) {
    dummy.updateMatrix();
    mesh.setMatrixAt(i, dummy.matrix);
  }
  function crystals(s, t) {
    dust.visible = s > 236 && s < 824;
    if (!dust.visible) return;
    dummy.rotation.set(0, 0, 0);
    for (let i = 0; i < 24; i++) {
      const u = (i * 0.127 + t * 0.05) % 1,
        at = sampleSummit(Math.max(330, Math.min(790, s + ((i * 37) % 130) - 20)));
      dummy.position.set(
        at.x + 22 * Math.sin(i * 2.4 + u * 3),
        at.y + 26 - 54 * u,
        at.z + 5 * Math.cos(i + 7 * u),
      );
      dummy.scale.setScalar(1.3 * Math.sin(Math.PI * u));
      place(dust, i);
    }
  }
  function magma(t) {
    for (let i = 0; i < 26; i++) {
      const life = 5 + 4 * grain(i * 1.9),
        u = (t / life + grain(i * 6.1)) % 1;
      dummy.position.set(
        lip.x + 62 * (grain(i * 3.7) * 2 - 1) + 5 * Math.sin(u * 7 + i),
        lava.riverY + 2 + 58 * u,
        -(lip.d - 80 + 220 * grain(i * 8.3)) + 3 * Math.cos(u * 6 + i),
      );
      dummy.rotation.set(0, 0, 0);
      dummy.scale.setScalar((1 - u) * (0.7 + 1.2 * grain(i)));
      dummy.scale.y *= 1.9;
      place(embers, i);
    }
    for (let i = 0; i < 18; i++) {
      const vent = i % 6,
        side = vent % 2 ? 1 : -1,
        beat = (t * 0.42 + vent * 0.29) % 1,
        u = Math.max(0, Math.min(1.1, (beat - (i / 6) * 0.045) * 2.38)),
        n = grain(i * 2.9);
      dummy.position.set(
        lip.x + side * (21 + 7 * (vent >> 1)) + (n - 0.5) * 9 * u,
        lava.riverY + (31 + 9 * n) * u - 36 * u * u,
        -(lip.d + 12 + 15 * (vent >> 1)) + (grain(i * 5) - 0.5) * 8 * u,
      );
      dummy.rotation.set(t * 3 + i, i, 0);
      dummy.scale.setScalar(u > 0 && u < 1.05 ? 1.25 * (1 - 0.6 * u) : 0);
      place(blobs, i);
    }
  }
  const items = ["snowball", "shield", "turbo", "slick", "pulse"];
  const gifts = summitPickups.map((g) => {
    const mesh = tag(new T.Mesh(), 87 + items.indexOf(g.item));
    mesh.position.copy(sampleSummit(g.s, g.lane, g.route));
    root.add(mesh);
    return { mesh, g };
  });
  const base = sampleSummit(0),
    peaks = [0, 1, 2].map(() => new T.Mesh()),
    clouds = tag(new T.Mesh(), 97),
    dome = tag(new T.Mesh(), 98),
    skyline = tag(new T.Group(), 92);
  skyline.add(...peaks);
  skyline.rotation.y = -base.heading;
  root.add(dome, skyline, clouds);
  for (const o of [dome, skyline, clouds]) o.scale.setScalar(range);
  return {
    update(s, lap, t, driver, signal = startSignal(0, 0), flight = 0, camera, watched) {
      const rider = watched ?? driver,
        // Race 2 is built, and updated once, before it has a camera.
        eye = camera?.position ?? new T.Vector3();
      const aloft = flight > 0.32,
        returning = rider?.phase === "plane" || rider?.phase === "yeti";
      if (returning && rider.pose.d < 120) s = 0;
      const at = sampleSummit(s),
        level = returning ? rider.pose.y : at.y;
      skyline.visible = clouds.visible = aloft || s < 290 || s > 1980;
      skyline.position.set(
        eye.x + (base.x - eye.x) * range,
        eye.y + (level * 0.86 - 26 - eye.y) * range,
        eye.z + ((returning ? -rider.pose.d : -at.d) - eye.z) * range,
      );
      clouds.position.set(
        eye.x,
        eye.y + (Math.min(-118, level - (s < 300 ? 92 : 74)) - eye.y) * range,
        eye.z,
      );
      dome.position.copy(eye);
      dome.visible = sky.summit > 0;
      const hall = !aloft && !returning && s > 960 && s < 1420;
      embers.visible = blobs.visible = hall && s > 1040 && s < 1330;
      if (embers.visible) magma(t);
      crystals(returning ? 0 : s, t);
      gate.visible = s < 90 && !aloft;
      light(signal);
      // The bits of a scenery group. See "group" in bake.cjs.
      let groups = 0;
      const show = (bit, on) => {
        if (on) groups |= 1 << bit;
      };
      show(0, true);
      show(1, !aloft);
      show(2, !returning && s > 236 && s < 824);
      show(3, hall);
      show(4, s < 244 || aloft);
      show(5, !returning && s > 2190 && flight < 0.55);
      show(6, !returning && s >= 120 && s <= 350);
      show(7, gate.visible);
      show(8, s > 2320 && lap === 3);
      summitState = { s, lap, aloft, groups };
      for (const { s: from, group, tick, reach } of actors) {
        group.visible = !aloft && from > s - 40 && from < s + reach;
        if (group.visible) tick(t);
      }
      const elapsed = driver ? driver.progress.sampledAt : t * 1000;
      crossing(elapsed, { ...at, s: aloft ? -500 : s });
      for (const { mesh, g } of gifts) {
        mesh.visible =
          !aloft &&
          Math.abs(s - g.s) < 160 &&
          (!driver ||
            driver.balls.available(g.index, driver.go + elapsed, {
              ...driver.location,
              route: g.route,
            }));
        if (mesh.visible) mesh.rotation.y = t * 1.61;
      }
    },
    dispose() {},
  };
}
const sky = { dusk: 0, strength: 1, preview: false, summit: 0 };
function heavens() {
  return (camera, t, dusk, preview, strength = 1, wild = false) => {
    sky.dusk = dusk;
    sky.preview = preview;
    sky.strength = (preview ? 1 : strength) * (1 - 0.7 * dusk);
  };
}
function joint(kind, i, m) {
  const a = m.elements;
  nativePose(kind, i, a[0], a[1], a[2], a[4], a[5], a[6], a[8], a[9], a[10], a[12], a[13], a[14]);
}
declare const lodMask: Record<number, [number, number]> | undefined;
function lodKeep(kind, i) {
  const m = typeof lodMask !== "undefined" ? lodMask[kind] : undefined;
  if (!m) return true;
  return i < 32 ? Boolean((m[0] >>> i) & 1) : Boolean((m[1] >>> (i - 32)) & 1);
}
function inView(camera, x, y, d, margin = 10) {
  camera?.updateMatrixWorld?.();
  const e = camera?.matrixWorld?.elements;
  const p = camera?.projectionMatrix?.elements;
  if (!e || !p || (e[0] === 0 && e[5] === 0 && e[10] === 0) || p[0] <= 0.01 || p[5] <= 0.01)
    return true;
  const dx = x - camera.position.x,
    dy = y - camera.position.y,
    dz = -d - camera.position.z;
  if (dx * dx + dy * dy + dz * dz <= margin * margin) return true;
  const fwd = -(dx * e[8] + dy * e[9] + dz * e[10]);
  if (fwd < -margin) return false;
  const right = Math.abs(dx * e[0] + dy * e[1] + dz * e[2]);
  const up = Math.abs(dx * e[4] + dy * e[5] + dz * e[6]);
  const depth = fwd > 0 ? fwd : 0;
  return right <= depth / p[0] + margin * 1.4 && up <= depth / p[5] + margin * 1.4;
}
let lens;
function sendTree(o, kind = 0, i = 0, visible = true, far = false) {
  const data = o.userData;
  if (data.far !== undefined) far = Boolean(data.far);
  if (data.kind) {
    if (!o.visible) return i;
    i = 0;
  }
  if (data.kind) kind = data.kind;
  if (data.outfit && kind >= 100 && kind <= 150 && kind % 10 === 0)
    kind = 170 + (kind - 100) / 2 + data.outfit - 1;
  visible = visible && o.visible;
  if (!visible && !kind) return i;
  if (visible && data.label)
    nativeLabel(
      data.label,
      o.matrixWorld.elements[12],
      o.matrixWorld.elements[13],
      o.matrixWorld.elements[14],
    );
  if (visible && o.isInstancedMesh && data.batch) {
    for (let j = 0; j < o.count && j < 64; j++) {
      o.getMatrixAt(j, instance);
      const e = instance.elements;
      if (Math.abs(e[0]) + Math.abs(e[1]) + Math.abs(e[2]) < 0.001) continue;
      if (data.batch === 10 && Math.abs(lens.position.z - e[14]) > 170) continue;
      instance.premultiply(o.matrixWorld);
      if (data.batch === 25) joint(25 + (j % 5), 0, instance);
      else joint(data.batch, data.batch === 74 ? j % 3 : 0, instance);
    }
  } else if (kind && (o.isMesh || o.isSprite)) {
    if (visible && o.material.visible && o.geometry.drawRange.count !== 0 && (!far || lodKeep(kind, i)))
      joint(kind, i, o.matrixWorld);
    i++;
  }
  for (let j = 0; j < o.children.length; j++)
    if (o.children[j].userData.kind) {
      if (visible) sendTree(o.children[j], 0, 0, true, far);
    } else i = sendTree(o.children[j], kind, i, visible, far);
  return i;
}
const instance = new T.Matrix4();
function render(scene, camera, world, t, fog, id, snow, hill, particles, alpha) {
  camera.updateMatrixWorld();
  lens = camera;
  const p = camera.projectionMatrix.elements;
  nativeFrame(world, t, p[0], p[5], p[8], p[9], fog.color.getHex(), fog.near, fog.far);
  nativeWeather(
    sky.dusk,
    sky.strength,
    +sky.preview,
    +(id === "penguin"),
    snow.visible ? snow.material.opacity : 0,
  );
  if (world === 4 && summitState) {
    const { s, lap, aloft, groups } = summitState,
      podium = scene.children.find((o) => o.name === "Winners podium"),
      cup = podium?.children.find((o) => o.name === "Frost cup");
    nativeSummit(
      s,
      lap,
      +aloft,
      groups | (podium?.visible ? 512 : 0) | (podium?.visible && cup?.visible ? 1024 : 0),
      sky.summit,
    );
  }
  joint(0, 0, camera.matrixWorld);
  // Hidden vehicles and remote meshes are skipped before traversing joints.
  for (const o of scene.children)
    if (o.visible) {
      o.updateMatrixWorld(true);
      sendTree(o);
    }
  if (!world) hill.daily(camera);
  if (particles.visible && world < 2) {
    const arr = particles.instanceMatrix.array;
    for (let i = 0, sent = 0; i < particles.count && sent < 42; i++) {
      const k = i * 16;
      if (arr[k] <= 0) continue;
      sent++;
      nativePuff(
        arr[k + 12],
        arr[k + 13],
        arr[k + 14],
        arr[k],
        alpha.array[i],
        particles.instanceColor?.array[i * 3 + 2] ?? 1,
      );
    }
  }
}
// What RacePicker.tsx, RaceHud.tsx and CupResults.tsx say, ready for UIKit.
const races = [
  { id: "cup", title: "Grand Prix Cup · 2 races", about: "Race both tracks for points" },
  { id: "classic", title: "Race 1 · Classic", about: "One run, " + trailRemainingText("classic", 0) },
  {
    id: "summit",
    title: "Race 2 · The Hollow Summit · 3 laps",
    about:
      trailRemainingText("summit", 0, 3) + " a lap, " + trailRemainingText("summit", 0) + " in all",
  },
];
let told = false;
const seconds = (ms) => Math.ceil(ms / 1000);
function resultsTitle({ rank, time, winners, cup }) {
  if (!cup) return time === undefined ? undefined : ordinal(rank) + " place · " + formatRaceTime(time);
  const { stage, mode, selfId, series } = cup;
  if (stage === "waiting")
    return time === undefined
      ? "Did not finish"
      : ordinal(rank) + " place · " + formatRaceTime(time);
  if (stage === "intermission") return "Race 1 results";
  if (stage === "retired") return "This race has closed";
  if (stage !== "awards") return;
  if (!winners.length) return "No finishers";
  const [first] = winners,
    prize = mode === "cup" ? "the Cup" : "the race";
  if (first.id === selfId) return "You win " + prize + "!";
  const place = (mode === "cup" ? series.standings : series.closed[0].table).find(
    (p) => p.id === selfId,
  )?.place;
  return first.name + " wins " + prize + (place ? " · You’re " + ordinal(place) : "");
}
function standings(series, selfId, race) {
  const heat = race === undefined ? undefined : series.closed[race],
    final = series.closed.length > 1,
    cup = series.mode === "cup";
  const row = (id, place, cells) => ({
    place: place ? ordinal(place) : "–",
    name: series.roster.find((p) => p.id === id)?.name + (id === selfId ? " (you)" : ""),
    self: id === selfId,
    cells: cells.map(String),
  });
  if (heat)
    return {
      title: "Race " + (race + 1),
      heads: ["Time", ...(cup ? ["Points"] : [])],
      rows: heat.table.map(({ id, time, place }) =>
        row(id, place, [
          time === undefined ? "DNF" : formatRaceTime(time),
          ...(cup ? [points(place)] : []),
        ]),
      ),
    };
  return {
    title: "Cup standings",
    heads: final ? ["Race 1", "Race 2", "Total"] : ["Points"],
    rows: series.standings.map(({ id, place, race1, race2, total }) =>
      row(id, place, final ? [race1, race2, total] : [total]),
    ),
    note: series.standings.some((p, i, all) => final && p.place && i && p.total === all[i - 1].total)
      ? "Ties go to most finishes, then the better Race 2 place, then the faster total time."
      : undefined,
  };
}
function raceResults(g, title) {
  const { cup } = g;
  if (!cup)
    return {
      title,
      tables: [
        {
          title: "Race 1",
          heads: ["Time"],
          rows: g.winners.map((p, i) => ({
            place: ordinal(i + 1),
            name: p.name,
            cells: [formatRaceTime(p.time)],
          })),
        },
      ],
      again: "Race Again",
      choice: "classic",
    };
  const { stage, mode, selfId, series } = cup,
    over = stage === "awards" || stage === "retired";
  const views =
    !series?.closed[0] || stage === "waiting" || stage === "retired"
      ? []
      : mode !== "cup"
        ? [0]
        : stage === "awards"
          ? [undefined, 0, 1]
          : [0, undefined];
  const all = !!series?.roster.every((p) => p.cpu || !p.connected || series.votes.includes(p.id));
  return {
    title,
    stage,
    trophy: stage === "awards" && g.winners.length > 0,
    wait:
      stage === "waiting"
        ? "Waiting for " +
          cup.waiting +
          (cup.waiting === 1 ? " rider" : " riders") +
          (cup.cutoff === undefined ? "" : " · Race closes in " + seconds(cup.cutoff) + " s")
        : undefined,
    tables: views.map((race) => standings(series, selfId, race)),
    next:
      stage === "intermission"
        ? (!cup.voted ? "Next Race" : all ? "Get ready" : "Waiting") +
          " · " +
          seconds(all ? cup.voteIn : cup.advanceIn) +
          " s"
        : undefined,
    voted: cup.voted,
    again: over ? (mode === "cup" ? "Play Cup Again" : "Race Again") : undefined,
    choice: mode === "cup" ? "cup" : g.track,
  };
}
function raceCard(h) {
  const g = h.prix,
    { cup, track = "classic", lap, route, phase, flight } = g,
    stage = cup?.stage,
    series = cup?.mode === "cup";
  const status = g.locked ? undefined : phaseStatusLabel(phase),
    heading = resultsTitle(g);
  const riders =
    cup?.riders ??
    (h.peers ?? []).flatMap(({ id, name, race }) =>
      race && race.go === g.go ? [{ id, name, s: race.s }] : [],
    );
  const mark = (r, kind) => {
    const { x, y } = trackMapPoint(track, r);
    return [x, y, kind];
  };
  return {
    track,
    title: series ? "Grand Prix Cup" : track === "summit" ? raceTracks.summit.title : "Race Mountain",
    badge: series && heading === undefined ? "Race " + cup.round + " of 2" : undefined,
    notice:
      cup?.series && cup.reconnecting
        ? "Reconnecting…"
        : stage === "grid"
          ? "Waiting for riders"
          : status,
    gate: heading === undefined && (cup ? stage === "preview" || stage === "ready" : !g.go),
    ready: (g.ready ? "Ready!" : "Ready") + " · " + g.readyCount + "/" + g.total,
    score: [
      ...(status ? [] : [mph(h.speed) + " mph"]),
      ordinal(g.rank),
      ...(lap ? ["Lap " + lap + "/3"] : []),
      formatRaceTime(g.elapsed),
    ].join("   •   "),
    left: (lap ? "Lap " + lap + "/3 · " : "") + trailRemainingText(track, g.progress, lap) + " left",
    item: g.item && !g.locked && !status ? g.item : undefined,
    online: !!cup && !cup.offline,
    lastLap: lap === 3,
    // Kind 0 is this rider, 1 a rival and 2 a rival on another lap.
    markers: [
      mark({ s: g.progress, lap, route, phase, flight }, 0),
      ...riders.map((r) => mark(r, lap && r.lap !== lap ? 2 : 1)),
    ],
    results: heading === undefined ? undefined : raceResults(g, heading),
  };
}
const api = {
  init(name) {
    let book = progress(nativeRead(progressKey)),
      award;
    game = startEngine(canvas, (h) => {
      if (h.phase !== "finish") award = undefined;
      else if (h.stamp && !book.stamps.includes(h.stamp)) {
        const next = progress(JSON.stringify(book), h.stamp);
        if (next.unlocked.length > book.unlocked.length) award = next.unlocked.at(-1);
        book = next;
        nativeWrite(progressKey, JSON.stringify(book));
      }
      if (h.prix) h.race = raceCard(h);
      if (!told) {
        told = true;
        h.races = races;
      }
      latest = h;
      latest.book = book;
      latest.award = award;
      reportDirty = true;
    });
    game.join(name);
    game.reset(false);
  },
  step(time) {
    now = time;
    callback(time);
    if (reportDirty) {
      reportDirty = false;
      return JSON.stringify(latest);
    }
  },
  send() {
    const message = socket?.message();
    if (message) return JSON.stringify(message);
  },
  // Tells the room this rider has left for good.
  leave() {
    const cup = socket?.farewell();
    if (cup) return JSON.stringify(cup);
  },
  path() {
    const p = game.path();
    return validPath(p) ? JSON.stringify({ path: p }) : undefined;
  },
  receive(n) {
    socket.receive(n);
  },
  action(method, ...args) {
    if (method === "start") {
      const [trailhead, mode, daily, ghost] = args,
        day = dailyMountain(),
        weather = daily ? day : conditions(Math.floor(Math.random() * 2147483647));
      game.reset(true, mode === 1, {
        weather,
        challenge: day.challenge,
        trailhead,
        ghost,
        avalanche: mode === 2,
      });
    } else if (method === "pointer") {
      const [event, pointerId, clientX, clientY] = args;
      actions["pointer" + event]({ pointerId, clientX, clientY, button: 0 });
    } else if (method === "pad") game.grab(true, padDirection(...args));
    else game[method](...args);
  },
};
Object.assign(host, {
  simulation: api,
  performance: { now: () => now },
  requestAnimationFrame: (fn) => {
    callback = fn;
    return 1;
  },
  localStorage: { getItem: nativeRead, setItem: (key, value) => nativeWrite(key, String(value)) },
  bridge: {
    hill,
    noop,
    label,
    dress,
    tag,
    Multiplayer,
    Sounds,
    raceWorld,
    summitWorld,
    summitSky(strength) {
      sky.summit = strength;
    },
    riderCap: 4,
    inView,
    heavens,
    render,
    ids,
    costumeIds,
  },
});
