// Drive the supplied web game independently of the native scene adapter.
// Only the GPU, browser events, canvas drawing and clock are stubbed.
const { bundle } = require("../tools/source.cjs");
const assert = require("node:assert/strict"),
  fs = require("fs"),
  vm = require("vm");
const { env, packets } = require("./simulation.cjs");
(async () => {
  const lib = {};
  const src = await bundle(
    'export {startEngine} from "./engine";export {conditions} from "./daily";export {sanitizePacket} from "./multiplayerProtocol";export {ids} from "./rides";',
    { engine: (s) => s.replace("new T.WebGLRenderer(", "new StubRenderer(") },
  );
  new Function("module", "exports", "StubRenderer", src)(
    lib,
    {},
    class {
      setPixelRatio() {}
      setSize() {}
      render() {}
      dispose() {}
    },
  );
  const { startEngine, conditions, sanitizePacket, ids } = lib.exports;
  for (const p of packets) {
    const clean = sanitizePacket(p);
    assert(clean, JSON.stringify(p));
    assert.equal(clean.mountain, p.mountain);
  }
  console.log("RUNTIME PACKETS:", packets.length, "accepted by VisualPlanning sanitizePacket()");
  let draw,
    time = 0,
    web,
    local;
  global.performance = { now: () => time };
  global.window = Object.assign(new EventTarget(), { devicePixelRatio: 1 });
  global.document = {
    createElement: () => ({
      toDataURL() {
        return "";
      },
      getContext: () =>
        new Proxy(
          {
            createImageData: (w, h) => ({ data: new Uint8ClampedArray(w * h * 4) }),
            measureText: () => ({ width: 100 }),
            createRadialGradient: () => ({ addColorStop() {} }),
          },
          { get: (o, k) => o[k] || (() => {}) },
        ),
    }),
  };
  global.ResizeObserver = class {
    observe() {}
    disconnect() {}
  };
  global.requestAnimationFrame = (f) => {
    draw = f;
    return 1;
  };
  global.cancelAnimationFrame = () => {};
  const canvas = Object.assign(new EventTarget(), {
    width: 1024,
    height: 768,
    clientWidth: 1024,
    clientHeight: 768,
    setPointerCapture() {},
    getBoundingClientRect: () => ({ left: 0, top: 0, width: 1024, height: 768 }),
  });
  const game = startEngine(canvas, (h) => (web = h));
  const port = {
    ...env,
    Date: class extends Date {
      static now() {
        return time;
      }
    },
  };
  vm.runInNewContext(fs.readFileSync(__dirname + "/../Resources/Art/Simulation.js", "utf8"), port);
  const sim = port.simulation;
  sim.init("Snowflake");
  function both(method, ...args) {
    game[method](...args);
    sim.action(method, ...args);
  }
  function touch(type, x) {
    canvas.dispatchEvent(
      Object.assign(new Event("pointer" + type), { pointerId: 1, clientX: x, clientY: 400, button: 0 }),
    );
    sim.action("pointer", type, 1, x, 400);
  }
  let n = 0,
    max = 0;
  for (const [i, id] of ids.entries()) {
    both("choose", id);
    const weather = conditions(i);
    both("reset", true, false, { weather, challenge: weather.challenge, trailhead: "summit" });
    for (let j = 0; j < 150; j++) {
      if (j === 10) touch("down", 450);
      if (j === 14) touch("move", 485);
      if (j === 26) touch("up", 485);
      if (j === 39) both("jump");
      if (j === 42) both("grab", true);
      if (j === 46) both("signature");
      if (j === 72) both("grab", false);
      if (j === 100) both("brake", true);
      if (j === 122) both("brake", false);
      draw((time += 1000 / 30));
      const data = sim.step(time);
      if (data) local = JSON.parse(data);
      for (const key of [
        "x",
        "d",
        "speed",
        "yaw",
        "points",
        "pickups",
        "combo",
        "tricks",
        "pending",
        "fuel",
      ]) {
        const err = Math.abs(local[key] - web[key]);
        max = Math.max(max, err);
        assert(err < 1e-6, id + " frame " + j + " " + key + " local " + local[key] + " web " + web[key]);
      }
      n++;
    }
    both("reset", false);
  }
  both("choose", "toboggan");
  both("reset", true);
  for (let j = 0; j < 4140; j++) {
    draw((time += 1000 / 30));
    const data = sim.step(time);
    if (data) local = JSON.parse(data);
    for (const key of ["x", "d", "speed", "yaw", "points", "pickups", "combo", "tricks", "pending"]) {
      const err = Math.abs(local[key] - web[key]);
      max = Math.max(max, err);
      assert(
        err < 1e-6,
        "Full descent frame " + j + " " + key + " local " + local[key] + " web " + web[key],
      );
    }
    n++;
  }
  assert.equal(local.run, "village");
  both("finish");
  assert.equal(web.points, JSON.parse(sim.step(time + 33)).points);
  console.log("FULL DESCENT:", web.d, "m,", web.pickups, "pickups,", web.points, "points");
  console.log("ENGINE PARITY:", n, "frame comparisons across six rides, max difference", max);
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
