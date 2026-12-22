// The Hollow Summit (world 4). The web app shades its trail and rock in a GLSL
// material. The iPad draws unlit textures, so run the same shader here, one
// small texture per piece of mountain, with the light baked in.
const { createCanvas } = require("@napi-rs/canvas");

// ---- summitGround.ts, in JavaScript -------------------------------------
const floor = Math.floor,
  fract = (x) => x - Math.floor(x);
const clamp = (x, a = 0, b = 1) => (x < a ? a : x > b ? b : x);
const smooth = (a, b, x) => {
  const t = clamp((x - a) / (b - a));
  return t * t * (3 - 2 * t);
};
const mix = (a, b, t) => a + (b - a) * t;
const mix3 = (a, b, t) => [mix(a[0], b[0], t), mix(a[1], b[1], t), mix(a[2], b[2], t)];
const times = (a, k) => [a[0] * k, a[1] * k, a[2] * k];
const mul = (a, b) => [a[0] * b[0], a[1] * b[1], a[2] * b[2]];
function hash21(x, y) {
  x = fract(x * 123.34);
  y = fract(y * 456.21);
  const d = x * (x + 45.32) + y * (y + 45.32);
  return fract((x + d) * (y + d));
}
function value(x, y) {
  const i = floor(x),
    j = floor(y);
  let u = x - i,
    v = y - j;
  u = u * u * (3 - 2 * u);
  v = v * v * (3 - 2 * v);
  return mix(
    mix(hash21(i, j), hash21(i + 1, j), u),
    mix(hash21(i, j + 1), hash21(i + 1, j + 1), u),
    v,
  );
}
const fbm = (x, y) =>
  0.55 * value(x, y) + 0.28 * value(x * 2.13 + 7.1, y * 2.13 + 7.1) + 0.17 * value(x * 4.41 + 3.7, y * 4.41 + 3.7);
const wrap = (i, n) => (n ? ((i % n) + n) % n : i);
// [distance to the nearest seam, that cell's own number]. Repeats every n cells.
function cells(x, y, jitter, n = 0) {
  const i = floor(x),
    j = floor(y),
    u = x - i,
    v = y - j;
  let a = 9,
    b = 9,
    id = 0;
  for (let q = -1; q <= 1; q++)
    for (let p = -1; p <= 1; p++) {
      const gx = wrap(i + p, n),
        gy = wrap(j + q, n),
        h = hash21(gx, gy),
        k = hash21(gx + h + 17.3, gy + h + 17.3);
      const ox = p + 0.5 + jitter * (h - 0.5) - u,
        oy = q + 0.5 + jitter * (k - 0.5) - v,
        d = ox * ox + oy * oy;
      if (d < a) {
        b = a;
        a = d;
        id = hash21(gx + 3.1, gy + 3.1);
      } else if (d < b) b = d;
    }
  return [Math.sqrt(b) - Math.sqrt(a), id];
}
const band = (s, a, b, w) => smooth(a - w, a + w, s) * (1 - smooth(b - w, b + w, s));
// Returns { base, glow, sheen }, all in linear light.
function shade(s, lane, edge, wall, X, Y, Z, up, tint) {
  const q = wall ? [X + Z * 0.73, Y * 0.8 + Z * 0.2] : [lane, s];
  const [qx, qy] = q;
  let glow = [0, 0, 0],
    sheen = 0;
  const shine = (c, k) => {
    glow[0] += c[0] * k;
    glow[1] += c[1] * k;
    glow[2] += c[2] * k;
  };
  const broad = fbm(qx * 0.085 + 11, qy * 0.085 + 11);
  const at = s + (broad - 0.5) * 44 + (value(qx * 0.55, qy * 0.55) - 0.5) * 7;
  const ice = band(at, 786, 990, 5),
    bone = band(at, 990, 1104, 3),
    basalt = band(at, 1104, 1402, 5),
    lime = band(at, 1402, 1806, 9),
    earth = band(at, 1806, 2022, 9),
    stone = band(at, 2150, 2452, 5),
    cave = band(s, 268, 2024, 12);
  if (!wall) {
    const drift = fbm(lane * 0.24 + broad * 3, s * 0.075);
    let snow = mix3([0.7, 0.8, 0.93], [0.985, 0.992, 1], smooth(0.26, 0.62, drift));
    snow = times(snow, 0.95 + 0.09 * value(lane * 1.9, s * 0.34));
    let ground = mix3(snow, mul(snow, [0.72, 0.78, 0.98]), cave * 0.75);
    if (ice > 0.004) {
      const depth = fbm(qx * 0.19 + 4, qy * 0.19 + 4);
      let blue = mix3([0.16, 0.5, 0.72], [0.66, 0.93, 1], smooth(0.25, 0.75, depth));
      const c = cells(lane * 0.16 + depth * 0.7, s * 0.11, 0.95),
        crack = 1 - smooth(0, 0.035, c[0]),
        fine = 1 - smooth(0, 0.05, Math.abs(value(qx * 0.52 + 9, qy * 0.52 + 9) - 0.5));
      blue = mix3(blue, [0.93, 1, 1], crack * 0.8 + fine * 0.16);
      const shoulder = smooth(0.7, 0.93, edge + (value(qx * 0.4, qy * 0.4) - 0.5) * 0.34);
      ground = mix3(ground, mix3(blue, mul(snow, [0.86, 0.95, 1]), shoulder), ice);
      sheen += ice * (1 - shoulder) * 0.95;
      shine([0.02, 0.1, 0.14], ice * (1 - shoulder) * (0.5 + 0.7 * depth));
    }
    if (bone > 0.004) {
      const plate = fract(s / 5.4 + 0.05 * lane * lane * 0.18),
        seam = smooth(0, 0.05, plate) * smooth(0, 0.05, 1 - plate);
      const grain = value(lane * 2.2, s * 0.22) * 0.6 + value(lane * 5, s * 0.5) * 0.4;
      let b = mix3([0.8, 0.66, 0.45], [1, 0.94, 0.77], 0.35 + 0.65 * grain);
      b = mix3(b, [0.99, 0.96, 0.86], (1 - smooth(0.1, 0.55, edge)) * 0.5);
      b = mul(b, mix3([0.46, 0.33, 0.32], [1, 1, 1], seam));
      b = times(b, 1 - 0.22 * (1 - smooth(0, 0.085, Math.abs(edge - 0.055))));
      const pit = smooth(0.72, 0.78, value(qx * 1.35 + 31, qy * 1.35 + 31)) * smooth(0.45, 0.8, edge);
      b = mix3(b, [0.42, 0.3, 0.31], pit * 0.75);
      ground = mix3(ground, b, bone);
      sheen += bone * 0.38 * seam;
    }
    if (basalt > 0.004) {
      const c = cells(lane * 0.42 + (((floor(s * 0.4) % 2) + 2) % 2) * 0.5, s * 0.4, 0.34),
        seam = 1 - smooth(0.02, 0.115, c[0]);
      let b = mix3([0.135, 0.118, 0.155], [0.3, 0.265, 0.3], c[1] * 0.65 + 0.35 * value(qx * 1.3, qy * 1.3));
      b = mix3(b, [0.42, 0.34, 0.33], smooth(0.1, 0.42, c[0]) * 0.22);
      let heat = smooth(0.47, 0.7, fbm(qx * 0.075, qy * 0.075)) * (0.72 + 0.28 * Math.sin(c[1] * 19));
      heat *= 1 - smooth(60, 230, Math.abs(s - 1210));
      ground = mix3(ground, mix3(b, times(b, 0.45), seam), basalt);
      shine([1.5, 0.42, 0.06], basalt * seam * heat);
      shine([0.16, 0.035, 0.005], basalt * heat);
      sheen += basalt * 0.16 * (1 - seam);
    }
    if (lime > 0.004) {
      const flow = fbm(lane * 0.18, s * 0.1),
        rim = Math.abs(fract(flow * 9) - 0.5);
      let b = mix3([0.37, 0.32, 0.45], [0.68, 0.6, 0.67], flow);
      b = mix3(b, [0.86, 0.78, 0.76], (1 - smooth(0, 0.09, rim)) * 0.55);
      const pool = smooth(0.6, 0.66, fbm(qx * 0.13 + 41, qy * 0.13 + 41));
      b = mix3(b, [0.17, 0.25, 0.38], pool * 0.8);
      ground = mix3(ground, b, lime);
      sheen += lime * (0.18 + 0.7 * pool);
    }
    if (earth > 0.004) {
      const clod = fbm(qx * 0.46, qy * 0.46),
        patchy = smooth(0.46, 0.6, fbm(qx * 0.105 + 3, qy * 0.105 + 3) + edge * 0.1);
      let b = mix3([0.31, 0.195, 0.13], [0.62, 0.42, 0.27], clod);
      b = mix3(b, [0.34, 0.43, 0.22], smooth(0.6, 0.72, value(qx * 0.8 + 5, qy * 0.8 + 5)) * 0.6);
      ground = mix3(ground, mix3(b, [0.93, 0.95, 1], patchy * 0.88), earth);
    }
    if (stone > 0.004) {
      const row = floor(s / 1.55),
        bx = lane / 2.1 + 0.5 * (((row % 2) + 2) % 2) + 0.21 * hash21(row, 2),
        by = s / 1.55;
      const fx = fract(bx),
        fy = fract(by),
        dx = Math.min(fx, 1 - fx) * 2.1,
        dy = Math.min(fy, 1 - fy) * 1.55;
      const joint = 1 - smooth(0.03, 0.11, Math.min(dx, dy)),
        tone = hash21(floor(bx), floor(by));
      let flag = times(
        mix3([0.6, 0.52, 0.47], [0.83, 0.74, 0.65], tone),
        0.88 + 0.2 * value(qx * 2.4, qy * 2.4),
      );
      const my = fract(s / 42) * 42 - 21,
        r = Math.hypot(lane, my),
        petal = 0.5 + 0.5 * Math.cos(Math.atan2(lane, my) * 8);
      const ring =
        1 -
        smooth(0.08, 0.16, Math.abs(r - 3.5)) +
        (1 - smooth(0.05, 0.25, Math.abs(r - 1.2 - 1.5 * petal))) * (r <= 3.4 ? 1 : 0);
      flag = mix3(flag, [0.62, 0.16, 0.17], clamp(ring) * 0.8);
      const snowy = smooth(0.52, 0.7, fbm(qx * 0.12 + 19, qy * 0.12 + 19) + 0.12 * edge);
      flag = mix3(flag, [0.95, 0.97, 1], Math.max(joint * 0.62, snowy * 0.9));
      ground = mix3(ground, flag, stone);
    }
    const carpet = smooth(2386, 2392, s) * (1 - smooth(2530, 2536, s));
    if (carpet > 0) {
      const w = Math.abs(lane),
        on =
          carpet *
          (1 - smooth(4.95, 5.05, w)) *
          (1 - 0.75 * smooth(0.62, 0.74, fbm(qx * 0.2 + 8, qy * 0.2 + 8)));
      const c = mix3(
        [0.64, 0.075, 0.12],
        [0.98, 0.69, 0.2],
        1 -
          smooth(0.1, 0.2, Math.abs(w - 4.35)) +
          (1 - smooth(0, 0.35, Math.abs(fract(s / 6) - 0.5) * 6 - 1.2)) * (1 - smooth(1.1, 1.3, w)),
      );
      ground = mix3(ground, c, on);
    }
    return { base: mul(ground, tint), glow, sheen };
  }
  const warp = fbm(qx * 0.05, qy * 0.05) * 5,
    strata = fbm(Y * 0.36 + warp, (X - Z) * 0.022),
    grit = fbm(qx * 0.34, qy * 0.34);
  let rock = times(tint, 0.58 + 0.62 * strata + 0.26 * grit);
  if (ice > 0.004) {
    const d = fbm(qx * 0.11 + 2, qy * 0.11 + 2);
    const b = mix3([0.05, 0.23, 0.42], [0.36, 0.76, 0.92], smooth(0.28, 0.8, d));
    const rib = 1 - smooth(0, 0.07, Math.abs(value((X + Z) * 0.3, Y * 0.07) - 0.5));
    rock = mix3(rock, mix3(b, [0.86, 0.98, 1], rib * 0.4), ice);
    shine([0, 0.07, 0.12], ice * d);
    sheen += ice * 0.6;
  }
  if (basalt > 0.004) {
    const col = (X - Z) * 0.55,
      c = fract(col),
      n = hash21(floor(col), floor(Y * 0.09 + hash21(floor(col), 4) * 6)),
      groove = smooth(0, 0.14, c) * smooth(0, 0.14, 1 - c);
    const b = times(
      mix3([0.12, 0.095, 0.135], [0.33, 0.24, 0.27], n),
      (0.4 + 0.6 * groove) * (0.8 + 0.4 * grit),
    );
    rock = mix3(rock, b, basalt);
    const low = Math.exp(-Math.max(0, Y + 345) * 0.055);
    shine([0.85, 0.2, 0.03], basalt * low * (0.55 + 0.45 * groove) * (0.86 + 0.14 * Math.sin(n * 6)));
    const vein = 1 - smooth(0, 0.022, Math.abs(fbm(qx * 0.052 + 3, qy * 0.052 + 3) - 0.5));
    shine([1.1, 0.28, 0.03], basalt * vein * groove * 0.7);
  }
  if (lime > 0.004) {
    const drip = value((X + Z) * 0.62, Y * 0.09);
    rock = mix3(rock, mul(tint, mix3([0.62, 0.58, 0.76], [1.32, 1.16, 1.12], drip * 0.7 + strata * 0.4)), lime);
    sheen += lime * 0.12;
  }
  const settle = (1 - cave) * smooth(0.4, 0.66, up + (grit - 0.5) * 0.5);
  return { base: mix3(rock, mix3([0.8, 0.87, 0.97], [0.985, 0.99, 1], strata + 0.3), settle), glow, sheen };
}
const encode = (x) => {
  x = clamp(x);
  return Math.round(255 * (x < 0.0031308 ? x * 12.92 : 1.055 * x ** (1 / 2.4) - 0.055));
};
function picture(width, height, draw) {
  const canvas = createCanvas(width, height),
    ctx = canvas.getContext("2d"),
    data = ctx.createImageData(width, height);
  for (let y = 0, k = 0; y < height; y++)
    for (let x = 0; x < width; x++) {
      const c = draw(x, y);
      data.data[k++] = encode(c[0]);
      data.data[k++] = encode(c[1]);
      data.data[k++] = encode(c[2]);
      data.data[k++] = c.length > 3 ? Math.round(255 * clamp(c[3])) : 255;
    }
  ctx.putImageData(data, 0, 0);
  return canvas;
}

// Web transforms: hand over the strips to be textured, and leave out what moves.
const transforms = (swap) => ({
  summitTerrain(s) {
    for (const [from, to] of [
      [
        "      deck.userData = { a, b, route, lap };",
        "      deck.userData = { a, b, route, lap, cols: 12, pad: 0 };",
      ],
      [
        "  if (cave)\n    for (const side of sides)\n      faces.push(",
        "  const walls: T.BufferGeometry[] = [];\n  root.userData.walls = walls;\n  if (cave)\n    for (const side of sides)\n      walls.push(",
      ],
      ["  else\n    for (const side of sides)\n      faces.push(", "  else\n    for (const side of sides)\n      walls.push("],
    ])
      s = swap(s, from, to);
    return s;
  },
  summitView(s) {
    const head = 'const trophy = piece(podium, paint, "Frost cup", ',
      from = s.indexOf(head),
      to = s.indexOf("  const stars = new T.InstancedMesh(");
    if (from < 0 || to < from) throw Error("Web source changed near Frost cup");
    return (
      s +
      '\nexport function trophy(paint: T.Material) {\n  const podium = new T.Group();\n  ' +
      s.slice(from, to) +
      "\n  return trophy;\n}"
    );
  },
  summitWorld: (s) =>
    s +
    "\nexport { details, cuts, terrain, portal, skyline, cloudSea, braidChamber, lavaHall, festival, flags };\nexport const crossings = summitCrossings;",
});

function bake({ lib, paint, glow, texture, mesh, moving, end, zone, setWorld, clear, log }) {
  const { T, summitWorld: web, summitCourse, summitLighting, summitGround, raceMesh, racePodium, summitView } = lib;
  const { sampleSummit, summitLength } = summitCourse;
  setWorld(4);
  const neon = new T.MeshBasicMaterial({ vertexColors: true, side: T.DoubleSide }),
    ground = new T.MeshLambertMaterial({ vertexColors: true }),
    glass = new T.MeshLambertMaterial({ transparent: true });
  const sun = new T.Vector3(-7, 9, 5).normalize(),
    lights = new Map();
  // The web app fades its lights along the trail. Bake that fade in.
  function light(s, nx, ny, nz, toon = false) {
    const key = Math.round(s / 2) * 2;
    let l = lights.get(key);
    if (!l) {
      const f = summitLighting.summitLight(Math.min(2520, key));
      l = {
        key: [f.sun.r, f.sun.g, f.sun.b].map((v) => (v * f.key) / Math.PI),
        fill: f.fill / Math.PI,
        low: [f.ground.r, f.ground.g, f.ground.b],
      };
      lights.set(key, l);
    }
    const d = nx * sun.x + ny * sun.y + nz * sun.z,
      k = toon ? (d > 0.5 ? 1 : d > 0 ? 0.865 : d > -0.5 ? 0.667 : 0.467) : Math.max(0, d),
      h = 0.5 + 0.5 * ny;
    return [0, 1, 2].map((i) => l.key[i] * k + mix(l.low[i], 1, h) * l.fill);
  }
  let a0 = 0,
    b0 = 0,
    pa,
    axis,
    span;
  const stationOf = (v) =>
    clamp(a0 + ((b0 - a0) * ((v.x - pa.x) * axis.x + (v.z - pa.z) * axis.z)) / span, a0, b0);
  function between(a, b) {
    a0 = a;
    b0 = b;
    pa = sampleSummit(a);
    const pb = sampleSummit(b);
    axis = { x: pb.x - pa.x, z: pb.z - pa.z };
    span = Math.max(1, axis.x ** 2 + axis.z ** 2);
  }
  between(0, summitLength);
  zone.light = (mat, v, n, trail) => light(trail ?? stationOf(v), n.x, n.y, n.z, !!mat.isMeshToonMaterial);
  // Strata, launch ramps and banks: the ground shader at each vertex.
  zone.ground = (v, n, trail, c) => {
    const [s, lane, edge, wall] = trail,
      q = shade(s, lane, edge, wall > 0.5, v.x, v.y, v.z, n.y, [c.r, c.g, c.b]),
      k = light(s, n.x, n.y, n.z);
    c.setRGB(...finish(q, k, wall));
  };
  const finish = (q, k, wall) =>
    [0, 1, 2].map((i) => q.base[i] * k[i] + q.glow[i] + q.sheen * (wall ? 0.06 : 0.17) * [0.55, 0.8, 0.95][i]);
  // Read a strip's grid between its vertices.
  function reader(g, cols, pad) {
    const n = cols + 1,
      at = g.attributes,
      total = at.position.count / n,
      rows = total - 1 - 2 * pad;
    const lanes = [at.position, at.color, at.trail, at.normal].map((a) => [a.array, a.itemSize]);
    const read = (u, v) => {
      const x = clamp(u * cols, 0, cols - 1e-6),
        y = clamp(v * rows, 0, rows - 1e-6),
        i = floor(x),
        j = floor(y) + pad,
        p = x - i,
        q = y + pad - j,
        k = j * n + i,
        out = [];
      for (const [arr, m] of lanes)
        for (let c = 0; c < m; c++)
          out.push(
            mix(
              mix(arr[k * m + c], arr[(k + 1) * m + c], p),
              mix(arr[(k + n) * m + c], arr[(k + n + 1) * m + c], p),
              q,
            ),
          );
      return out;
    };
    return { read, rows, n };
  }
  // Sample on the edge texels, so neighbouring pieces meet without a seam.
  const spread = (i, n) => i / (n - 1),
    inset = (u, n) => (0.5 + u * (n - 1)) / n;
  function draped(g, cols, pad, width, height, left, sheet) {
    const { rows, n } = reader(g, cols, pad),
      uv = [];
    for (let i = -pad; i <= rows + pad; i++)
      for (let j = 0; j < n; j++)
        uv.push(
          (left + inset(j / cols, width)) / sheet,
          1 - inset(clamp(i / rows), height),
        );
    g.setAttribute("uv", new T.Float32BufferAttribute(uv, 2));
  }
  let sheets = 0;
  function drape(strips, cols, pad, width, height, draw, options = {}) {
    const readers = strips.map((g) => reader(g, cols, pad).read);
    const canvas = picture(width * strips.length, height, (x, y) =>
      draw(readers[floor(x / width)](spread(x % width, width), spread(y, height))),
    );
    sheets++;
    const map = { image: { toBuffer: () => canvas.toBuffer(...(options.alpha ? ["image/png"] : ["image/jpeg", 90])) } };
    const material = new T.MeshBasicMaterial({ transparent: !!options.alpha });
    material.map = Object.assign(new T.Texture(), map);
    material.map.photo = !options.alpha;
    strips.forEach((g, i) => {
      draped(g, cols, pad, width, height, i, strips.length);
      const o = new T.Mesh(g, material);
      g.deleteAttribute("color");
      mesh(o);
    });
  }
  function floorAt(p) {
    const [X, Y, Z, r, g, b, s, lane, edge, , nx, ny, nz] = p,
      len = Math.hypot(nx, ny, nz) || 1;
    const q = shade(s, lane, edge, false, X, Y, Z, ny, [r, g, b]);
    return finish(q, light(s, nx / len, ny / len, nz / len), 0);
  }
  const cloud = [0.80, 0.88, 0.98];
  function wallAt(p) {
    const [X, Y, Z, r, g, b, s, , , , nx, ny, nz] = p,
      len = Math.hypot(nx, ny, nz) || 1;
    const q = shade(s, p[7], p[8], true, X, Y, Z, ny / len, [r, g, b]);
    const c = finish(q, light(s, nx / len, ny / len, nz / len), 1);
    // Where the mountain falls away it sinks into the sea of cloud.
    if (s > 262 && s < 2028) return c;
    return mix3(c, cloud, smooth(46, 92, sampleSummit(s).y - Y));
  }
  // Clear glacier ice, seen at the slant a rider sees it.
  function paneAt(p) {
    const s = p[6],
      v = p[7],
      qx = s,
      qy = v * 7;
    const warp = fbm(qx * 0.12, qy * 0.12) * 1.4,
      c = cells(qx * 0.13 + warp, qy * 0.12, 0.95),
      crack = 1 - smooth(0, 0.022, c[0]),
      frost = smooth(0.56, 0.8, fbm(qx * 0.22 + 3, qy * 0.22 + 3));
    const foot = 1 - smooth(0, 0.22, v + 0.1 * value(qx, qy)),
      streak = smooth(0.86, 1, value(qx * 0.5 + qy * 0.42, 2)),
      head = smooth(0.72, 1, v),
      rim = 0.26;
    const len = Math.hypot(p[10], p[11], p[12]) || 1,
      k = light(clamp(s, 790, 984), p[10] / len, p[11] / len, p[12] / len),
      base = mix3([0.42, 0.8, 0.96], [0.94, 1, 1], clamp(crack + frost * 0.6 + foot + streak * 0.5)),
      glow = [0.05 + rim * 0.18, 0.17 + rim * 0.34, 0.23 + rim * 0.4];
    return [
      ...[0, 1, 2].map((i) => base[i] * k[i] + glow[i] + streak * 0.12),
      clamp(0.13 + rim * 0.5 + crack * 0.42 + frost * 0.22 + foot * 0.8 + streak * 0.17 + head * 0.34, 0, 0.93),
    ];
  }
  const skip = /^(Gopher|Blink|Prayer wheel|Waving sleeve|Crystal dust|Embers|Lava fountains|Magma surface|Lava falls)$/;
  function place(root) {
    root.updateWorldMatrix(true, true);
    const visit = (o) => {
      if (skip.test(o.name) || o.isInstancedMesh || o.isSprite) return;
      if (o.isMesh) mesh(o, o.matrixWorld);
      o.children.forEach(visit);
    };
    visit(root);
  }
  const group = (id, near = -1e5, far = 1e5, variant = 0) => {
    zone.flags = (variant << 6) | (id << 8);
    zone.near = near;
    zone.far = far;
    // The two great caverns are long enough to be worth culling in parts.
    zone.whole = id !== 2 && id !== 3;
  };
  const kit = { paint, neon, glass, glow, low: true },
    { cuts } = web;
  for (let i = 1; i < cuts.length; i++) {
    const a = cuts[i - 1],
      b = cuts[i];
    for (const variant of a >= 2520 ? [3] : a >= 2496 ? [1, 2, 3] : [0]) {
      between(a, b);
      group(0, a, b, variant);
      const holder = new T.Group(),
        base = web.terrain(a, b, variant || 1, paint, ground, neon);
      holder.add(base);
      const tall = b - a > 40 ? 512 : b - a > 20 ? 256 : 128;
      for (const deck of base.children.filter((o) => o.userData.cols)) {
        drape([deck.geometry], 12, 0, deck.userData.route === "main" ? 256 : 128, tall, floorAt);
        deck.removeFromParent();
      }
      const { walls } = base.userData;
      if (walls.length)
        drape(walls, a >= 260 && a < 2030 ? 14 : 7, 1, 128, Math.max(64, tall / 2), wallAt);
      if (a === 260 || a === 2030) web.portal(base, paint, a, neon);
      place(holder);
      end();
      group(1, a, b, variant);
      const art = web.details(a, b, kit);
      const panes = [];
      art.root.traverse((o) => o.material === glass && panes.push(o));
      for (const pane of panes) {
        // Both sides of the gallery were merged. Take them apart again.
        const g = pane.geometry,
          half = g.attributes.position.count / 2,
          index = Array.from(g.index.array);
        const parts = [0, 1].map((k) => {
          const h = new T.BufferGeometry();
          for (const [name, at] of Object.entries(g.attributes))
            h.setAttribute(
              name,
              new T.Float32BufferAttribute(
                at.array.slice(k * half * at.itemSize, (k + 1) * half * at.itemSize),
                at.itemSize,
              ),
            );
          h.setIndex(index.slice((k * index.length) / 2, ((k + 1) * index.length) / 2).map((v) => v - k * half));
          return h;
        });
        drape(parts, 7, 1, 64, 256, paneAt, { alpha: true });
        pane.removeFromParent();
      }
      place(art.root);
      end();
    }
  }
  log("Hollow Summit trail", sheets + " sheets");
  between(260, 780);
  const wide = (id, build, near, far) => {
    group(id, near, far);
    const root = new T.Group();
    build(root);
    place(root);
    end();
  };
  wide(2, (r) => web.braidChamber(r, paint, neon));
  between(1100, 1360);
  group(3);
  const hall = new T.Group();
  web.lavaHall(hall, paint, neon, true);
  place(hall);
  end();
  // Molten rock repeats every 80 m, so the iPad can slide it downstream.
  const tile = 80,
    loop = (x, y, n) => {
      const i = floor(x),
        j = floor(y),
        h = (p, q) => hash21(wrap(i + p, n), wrap(j + q, n));
      let u = x - i,
        v = y - j;
      u = u * u * (3 - 2 * u);
      v = v * v * (3 - 2 * v);
      return mix(mix(h(0, 0), h(1, 0), u), mix(h(0, 1), h(1, 1), u), v);
    };
  const swirl = (u, v, n) =>
    0.55 * loop(u * n, v * n, n) + 0.28 * loop(u * n * 2, v * n * 2, n * 2) + 0.17 * loop(u * n * 4, v * n * 4, n * 4);
  const lavaCanvas = picture(512, 512, (x, y) => {
    const u = x / 512,
      v = y / 512,
      warp = swirl(u, v, 4),
      c = cells(u * 6 + warp * 1.7, v * 6 + warp * 1.7, 0.95, 6);
    const crust =
        smooth(0.06, 0.34, c[0] + (loop(u * 32, v * 32, 32) - 0.5) * 0.16) * smooth(0.3, 0.52, swirl(u, v, 3) + 0.12),
      heat = 1 - crust;
    const hot = mix3([0.95, 0.16, 0.02], [1, 0.8, 0.24], smooth(0.2, 0.95, heat * (0.55 + 0.75 * loop(u * 13, v * 13, 13)))),
      cold = [0.17, 0.045, 0.05].map((k) => k + 0.1 * loop(u * 56, v * 56, 56));
    return mix3(cold, times(hot, 1.22), smooth(0.15, 0.7, heat));
  });
  const magma = new T.MeshBasicMaterial();
  magma.map = Object.assign(new T.Texture(), {
    image: { toBuffer: () => lavaCanvas.toBuffer("image/jpeg", 90) },
    photo: true,
  });
  zone.repeat = true;
  hall.updateWorldMatrix(true, true);
  hall.traverse((o) => {
    if (o.name !== "Magma surface" && o.name !== "Lava falls") return;
    let g = o.geometry;
    if (o.name === "Magma surface") {
      // Quarter the river so that it is lost in the haze by degrees.
      const p = g.attributes.position.array,
        [x0, , z0, x1] = p,
        z1 = p[8];
      g = new T.PlaneGeometry(x1 - x0, z1 - z0, 6, 6)
        .rotateX(-Math.PI / 2)
        .translate((x0 + x1) / 2, 0, (z0 + z1) / 2);
      const at = g.attributes.position;
      for (let i = 0; i < at.count; i++) g.attributes.uv.setXY(i, at.getX(i), -at.getZ(i));
    }
    const uv = g.attributes.uv;
    for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) / tile, uv.getY(i) / tile);
    mesh(new T.Mesh(g, magma), o.matrixWorld);
  });
  end();
  const magmaSheet = texture(magma.map);
  zone.repeat = false;
  between(0, 244);
  // The rest of the scenery is whatever summitWorld adds straight to its root.
  const scene = new T.Scene(),
    world = web.summitWorld(scene, paint, glow, true),
    named = (name) => world.root.children.filter((o) => o.name === name);
  const all = [...world.root.children],
    chunks = new Set(world.chunks.map((c) => c.base));
  wide(4, (r) => r.add(...named("Distant prayer flags")));
  between(2320, 2520);
  for (const lap of [1, 2, 3]) {
    group(5, -1e5, 1e5, lap);
    const g = new T.Group();
    web.festival(g, paint, lap);
    place(g);
    end();
  }
  between(200, 330);
  const signs = all.find((o) => o.children.some((c) => c.name === "Choose a deck"));
  wide(6, (r) => r.add(signs));
  between(0, 60);
  wide(7, (r) => r.add(...named("Frostbite starting gate")));
  between(2400, 2560);
  wide(8, (r) => r.add(...named("Checkered finish arch")));
  const podium = racePodium.plaza(paint, sampleSummit(2544, 0, "main", 3));
  podium.rotation.y = Math.PI;
  wide(9, (r) => r.add(podium));
  const cup = new T.Group();
  cup.position.copy(podium.position);
  cup.rotation.y = Math.PI;
  cup.add(summitView.trophy(paint));
  wide(10, (r) => r.add(cup));
  log("Hollow Summit scenery");

  // What moves. These kinds are posed by summitWorld and summitView in bridge.ts.
  setWorld(2);
  clear();
  const plain = (color, geometry, kind, extra = {}) =>
    moving(new T.Mesh(geometry, new T.MeshBasicMaterial({ color, ...extra })), kind);
  [0xffb82c, 0xff564e, 0x47ebff].forEach((color, i) => {
    zone.joint = i;
    plain(color, new T.OctahedronGeometry(0.15), 74);
  });
  zone.joint = 0;
  moving(lib.summitSanta.santa(paint, true).root, 75);
  moving(lib.summitYeti.yeti(paint).root, 76);
  moving(lib.summitBiplane.biplane(paint).root, 77);
  const den = new T.Group();
  lib.summitWildlife.burrow(den, paint, 1900, 1);
  moving(den.getObjectByName("Gopher"), 78);
  const cavern = new T.Group();
  lib.summitWildlife.flock(cavern, paint, 1600, true);
  const bats = [];
  cavern.traverse((o) => o.isInstancedMesh && bats.push(o));
  if (bats.length !== 2) throw Error("Bats changed");
  bats.forEach((o, i) => moving(new T.Mesh(o.geometry, paint), 79 + i));
  const temple = new T.Group();
  lib.summitMonastery.monastery(temple, paint, 2300, "wheels", -1, true);
  lib.summitMonastery.monastery(temple, paint, 2300, "hall", 1, true);
  moving(temple.getObjectByName("Prayer wheel"), 81);
  moving(temple.getObjectByName("Waving sleeve"), 82);
  plain(0xffc24a, new T.OctahedronGeometry(0.17), 83);
  plain(0xff8a26, new T.IcosahedronGeometry(1), 84);
  plain(0xcffff8, new T.OctahedronGeometry(0.12), 85);
  plain(0xffeda9, new T.TorusGeometry(1, 0.1, 5, 28), 86, { transparent: true, opacity: 0.6 });
  ["snowball", "shield", "turbo", "slick", "pulse"].forEach((item, i) => {
    const gift = named(item)[0];
    if (!gift) throw Error("Missing " + item);
    moving(gift, 87 + i);
  });
  const rows = named("Himalayan range")[0].children;
  rows.forEach((o, i) => {
    // No depth buffer is used this far out. Paint each layer from the back.
    const p = o.geometry.attributes.position,
      order = Array.from({ length: p.count / 3 }, (_, k) => k);
    const far = order.map((k) => Math.hypot(p.getX(3 * k) - 60, p.getZ(3 * k)));
    order.sort((a, b) => far[b] - far[a]);
    o.geometry.setIndex(order.flatMap((k) => [3 * k, 3 * k + 1, 3 * k + 2]));
    zone.joint = i;
    moving(o, 92);
  });
  zone.joint = 0;
  // A slow sea of cloud far below the open edges.
  const puff = (x, y) => 0.5 * value(x, y) + 0.27 * value(x * 2.1 + 3, y * 2.1 + 3) + 0.15 * value(x * 4.3 + 7, y * 4.3 + 7) + 0.08 * value(x * 8.6, y * 8.6);
  const sea = picture(512, 512, (x, y) => {
    const px = ((x + 0.5) / 256 - 1) * 540,
      py = ((y + 0.5) / 256 - 1) * 540,
      r = Math.hypot(px, py) / 540,
      a = puff(px * 0.011, py * 0.011),
      b = puff(px * 0.011 + 0.1, py * 0.011 - 0.07);
    return [
      ...mix3([0.62, 0.73, 0.9], [1, 0.985, 0.95], clamp(0.5 + (a - b) * 4.6 + (a - 0.5) * 0.9)),
      smooth(0.3, 0.56, a) * (1 - smooth(0.62, 1, r)) * 0.97,
    ];
  });
  const clouds = new T.MeshBasicMaterial({ transparent: true });
  clouds.map = Object.assign(new T.Texture(), { image: { toBuffer: () => sea.toBuffer("image/png") } });
  moving(new T.Mesh(new T.CircleGeometry(540, 48).rotateX(-Math.PI / 2), clouds), 97);
  const above = new T.Scene();
  summitLighting.summitLighting(above);
  const dome = above.getObjectByName("Himalayan sky");
  dome.material.transparent = false;
  moving(dome, 98);
  log("Hollow Summit cast");
  return { magma: magmaSheet };
}
module.exports = { bake, transforms, shade, picture };
