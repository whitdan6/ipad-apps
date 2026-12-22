// Convert Three's procedural meshes into independently deflated SceneKit batches.
// The per-mesh traversal order also identifies moving joints in the ES5 simulation.
const { bundle, web, dependency } = require("./source.cjs"),
  fs = require("fs"),
  path = require("path");
const { createCanvas } = require("@napi-rs/canvas"),
  { deflateSync } = require("zlib"),
  summit = require("./summitbake.cjs");
const out = path.join(__dirname, "../Resources/Art");
const modules = [
  "models",
  "mountain",
  "terrain",
  "landmarks",
  "transit",
  "raceWorld",
  "lodgeView",
  "fishingView",
  "activityArt",
  "costumeModels",
  "rides",
  "costumes",
  "watercolor",
  "raceHazardArt",
  "powerArt",
  "iceFishing",
  "fish",
  "snowcat",
  "raceMesh",
  "racePodium",
  "summitCourse",
  "summitGround",
  "summitWorld",
  "summitLighting",
  "summitView",
  "summitSanta",
  "summitYeti",
  "summitBiplane",
  "summitWildlife",
  "summitMonastery",
];
const swap = (text, from, to) => {
  if (!text.includes(from)) throw Error("Web source changed near " + from);
  return text.replace(from, () => to);
};
const expose = {
  mountain: "",
  terrain: "tile, fill",
  landmarks: "animal",
  transit: "chair",
  fishingView: "prize",
};
const fonts = require("@napi-rs/canvas").GlobalFonts;
fonts.registerFromPath("/System/Library/Fonts/Apple Symbols.ttf", "HillSymbols");
// The system text rasterizer lacks the four-point ornament on some Macs.
global.ornament = (context, x, y, r) => {
  context.beginPath();
  for (let i = 0; i < 8; i++) {
    const angle = (i * Math.PI) / 4,
      scale = i % 2 ? 0.31 * r : r;
    context.lineTo(x + scale * Math.cos(angle), y + scale * Math.sin(angle));
  }
  context.closePath();
  context.fill();
};
global.document = { createElement: () => createCanvas(4, 4) };
(async () => {
  const code = await bundle(
    'export * as T from "three";' +
      modules.map((m) => "export * as " + m + ' from "./' + m + '";').join("\n"),
    {
      ...Object.fromEntries(
        Object.entries(expose).map(([id, names]) => [
          id,
          (s) => (names ? s + "\nexport {" + names + "};" : s),
        ]),
      ),
      mountain: (s) =>
        s
          .replace("return { levels: models[kind]", "return { kind, levels: models[kind]")
          .replace(
            "    fishing,",
            "    strips, landmarks, lodge, cabin, items, wildItems, scenery, fishing,",
          ),
      landmarks: (s) =>
        s
          .replace(
            "ctx.fillText(label, run ? 432 : 384, 93, run ? 600 : 730);",
            `
        if(label.includes("✦")){
          const middle=label.replaceAll('✦','').trim();
          ctx.fillText(middle,384,93,544);
          ctx.font="78px HillSymbols";
          if(label.startsWith("✦"))ornament(ctx,66,64,37);
          ornament(ctx,middle==="←"?490:702,64,37);
        }else ctx.fillText(label,run?432:384,93,run?600:730);
      `,
          )
          .replace("Georgia, serif", "Georgia, HillSymbols, serif")
          .replace(
            "ctx.fillText(trails[run]",
            'ctx.save();ctx.font="80px HillSymbols";ctx.fillText(trails[run]',
          )
          .replace("64, 92, 85);", "64, 92, 85);ctx.restore();")
          .replace("return { build, animate }", "return { build, animate, actors, ball, handles, men }"),
      transit: (s) =>
        s.replace(
          "  return (\n    wild: boolean,",
          "  globalThis.transportParts = {cat,aircraft,seats,resort,aurora}; return (\n    wild: boolean,",
        ),
      activityArt: (s) =>
        s.replace(
          'c.fillText("✦   " + subtitle + "   ✦", 512, 123, 900);',
          'c.fillText(subtitle,512,123,680);c.font="46px HillSymbols";ornament(c,148,105,24);ornament(c,876,105,24);',
        ),
      lodgeView: (s) =>
        s.replace("    scene,\n    reset()", "    scene,flames,sparks,bulbs,kettle,\n    reset()"),
      raceWorld: (s) =>
        s
          .replace("return { mesh, star };", "return { mesh, star, item };")
          .replace("const moving = raceHazardArt(scene, paint);", "const moving = () => {};")
          .replace("    podium,\n    update(", "    podium,heaps,\n    update("),
      raceMesh(s) {
        for (const [from, to] of [
          [
            "ctx.fillText(text, 512, 133, 950);",
            `
    if(text.includes('✦')){
      ctx.fillText(text.replaceAll('✦','').trim(),512,133,710);
      ctx.font="104px HillSymbols";ornament(ctx,88,95,52);ornament(ctx,936,95,52)
    }else ctx.fillText(text,512,133,950)
  `,
          ],
          ["  root.add(bar);", "  if(!finish)globalThis.bar=bar;"],
          ["    if (!finish) root.add(lamp);", "    lamp.material.color.set(color);globalThis.lamps.push(lamp);"],
        ])
          s = swap(s, from, to);
        return s;
      },
      ...summit.transforms(swap),
    },
  );
  const lib = {};
  new Function("module", "exports", code)(lib, {});
  const {
    T,
    models,
    mountain,
    terrain,
    transit,
    raceWorld,
    lodgeView,
    activityArt,
    costumeModels,
    rides,
    costumes,
    watercolor,
    raceHazardArt,
    fishingView,
    iceFishing,
    fish,
  } = lib.exports;
  const paint = models.paint(),
    glow = mountain.halo(),
    palette = watercolor.watercolor();
  const archive = fs.openSync(out + "/Mountain.bin.tmp", "w"),
    index = [];
  let offset = 0,
    world = 0,
    level = 0,
    texNum = 0;
  const written = new Set(),
    // The Hollow Summit files its batches by station, lap and scenery group.
    zone = { joint: 0 },
    textureIds = new Map(),
    hashes = new Map();
  function texture(map) {
    if (!map?.image?.toBuffer) return 0;
    if (!textureIds.has(map)) {
      const data = map.photo ? map.image.toBuffer() : map.image.toBuffer("image/png"),
        hash = require("crypto").createHash("sha256").update(data).digest("hex");
      if (!hashes.has(hash)) {
        hashes.set(hash, ++texNum);
        // Large sheets are photographs. The iPad looks for either.
        fs.writeFileSync(out + "/t" + texNum + (map.photo ? ".jpg" : ".png"), data);
        written.add("t" + texNum + (map.photo ? ".jpg" : ".png"));
      }
      textureIds.set(map, hashes.get(hash));
    }
    return textureIds.get(map);
  }
  const snowMap = palette.get("snow"),
    snowId = texture(snowMap),
    haloId = texture(glow.map);
  const settings = { snowId, haloId };
  const blank = new T.Matrix4(),
    v = new T.Vector3(),
    n = new T.Vector3(),
    normal = new T.Matrix3(),
    c = new T.Color(),
    light = new T.Vector3(-6, 9, 3).normalize();
  const batches = new Map();
  function flush(b) {
    if (!b.ii.length) return;
    const raw = Buffer.concat([
      b.data.subarray(0, b.count * 24),
      Buffer.from(Uint16Array.from(b.ii).buffer),
    ]);
    const hash = b.kind ? require("crypto").createHash("sha256").update(raw).digest("hex") : null;
    let rec = hash && hashes.get(hash);
    if (!rec) {
      const zip = deflateSync(raw, { level: 4 });
      fs.writeSync(archive, zip);
      rec = [offset, zip.length];
      offset += zip.length;
      if (hash) hashes.set(hash, rec);
    }
    // See SHBatch in SHModels.m. Floats are only used for the bounding box.
    const entry = Buffer.alloc(56);
    [...rec, b.count, b.ii.length, b.kind, b.joint, b.tex, b.flags].forEach((k, i) =>
      entry.writeUInt32LE(k, i * 4),
    );
    [b.minX, b.maxX, b.minD, b.maxD, b.near, b.far].forEach((k, i) => entry.writeFloatLE(k, 32 + i * 4));
    index.push(entry);
  }
  function end() {
    for (const b of batches.values()) flush(b);
    batches.clear();
  }
  function batch(key, kind, joint, tex, flags, near, far) {
    let b = batches.get(key);
    if (!b || b.count >= 59996) {
      if (b) flush(b);
      b = {
        kind,
        joint,
        tex,
        flags,
        near,
        far,
        data: Buffer.allocUnsafe(24 * (kind ? 60000 : 1024)),
        count: 0,
        ii: [],
        minX: 1e8,
        minD: 1e8,
        maxX: -1e8,
        maxD: -1e8,
      };
      batches.set(key, b);
    }
    return b;
  }
  const byte = (x) => Math.min(255, Math.max(0, Math.round(255 * x)));
  function mesh(
    obj,
    matrix = blank,
    kind = 0,
    joint = 0,
    tint = null,
    near = 0,
    far = 248,
    ground = false,
  ) {
    const mat = obj.material,
      g = obj.geometry,
      att = g.attributes,
      p = att.position;
    if (!p || !p.count || !mat.visible) return;
    const tex = ground ? snowId : mat.map?.name?.startsWith("Watercolor") ? 0 : texture(mat.map);
    const add = mat.blending === T.AdditiveBlending,
      alpha = mat.transparent || add;
    const flags =
      world | (add ? 8 : alpha ? 16 : 0) | (ground || (zone.repeat && tex) ? 32 : 0) | (world === 4 ? zone.flags : 0);
    if (world === 4) {
      near = zone.near;
      far = zone.far;
    }
    const strata = world === 4 && att.trail;
    const per = mat.vertexColors && att.color,
      lit = !mat.isMeshBasicMaterial && !obj.isSprite;
    const base = tint || mat.color || new T.Color(0xffffff);
    const points = [],
      uv = att.uv;
    normal.getNormalMatrix(matrix);
    for (let i = 0; i < p.count; i++) {
      v.fromBufferAttribute(p, i).applyMatrix4(matrix);
      if (per) c.fromBufferAttribute(per, i).multiply(base);
      else c.copy(base);
      if (lit && att.normal) n.fromBufferAttribute(att.normal, i).applyNormalMatrix(normal);
      if (lit && strata) zone.ground(v, n, strata.array.slice(i * 4, i * 4 + 4), c);
      else if (lit && world === 4) {
        const k = zone.light(mat, v, n);
        c.setRGB(c.r * k[0], c.g * k[1], c.b * k[2]);
      } else if (lit && att.normal) {
        const u = Math.max(0, n.dot(light)),
          sun = u > 0.5 ? 1 : u > 0 ? 0.865 : 0.54;
        const h = 0.5 + 0.5 * n.y;
        const k = world === 3 ? 0.98 : 0.78;
        c.r *= k * (0.45 + 0.29 * h + 0.52 * sun);
        c.g *= k * (0.55 + 0.22 * h + 0.55 * sun);
        c.b *= k * (0.86 + 0.12 * h + 0.68 * sun);
        if (world === 3) {
          c.r *= 1.15;
          c.g *= 0.86;
          c.b *= 0.54;
        }
      }
      if (ground) {
        const ice = att.snowType?.getY(i);
        // Cooler shadows on the packed surface. Valley snow warms at dawn.
        const dawn = Math.max(0, Math.min(1, -v.z / 2600)) ** 3;
        c.r *= 0.58 + 0.14 * dawn;
        c.g *= 0.555 + 0.036 * dawn;
        c.b *= 0.59 - 0.068 * dawn;
        if (ice) {
          c.r += 0.14;
          c.g += 0.18;
          c.b += 0.22;
        }
      }
      c.convertLinearToSRGB();
      points.push([
        v.x,
        v.y,
        v.z,
        byte(c.r),
        byte(c.g),
        byte(c.b),
        byte(alpha ? mat.opacity : 1),
        uv ? uv.getX(i) * (ground ? 6 : 1) : 0,
        uv ? 1 - uv.getY(i) * (ground ? 4 : 1) : 0,
      ]);
    }
    let last,
      used = new Map();
    const idx = g.index?.array,
      count = idx?.length || points.length;
    for (let i = 0; i < count; i += 3) {
      const a = points[idx ? idx[i] : i];
      if (!a) continue;
      const size = world === 4 ? 130 : 56;
      const cell = kind || (world === 4 && zone.whole) ? 0 : ground ? level : Math.floor(a[0] / size) + Math.floor(-a[2] / size) * 1000;
      const key = [kind, joint, cell, tex, flags, near, far].join("/");
      const b = batch(key, kind, joint, tex, flags, near, far);
      if (last !== b) {
        used = new Map();
        last = b;
      }
      for (let j = i; j < i + 3; j++) {
        const id = idx ? idx[j] : j,
          pt = points[id];
        if (!pt) throw Error("incomplete triangle");
        const k = idx ? id : pt.join("/");
        let num = used.get(k);
        if (num === undefined) {
          num = b.count++;
          used.set(k, num);
          const off = num * 24;
          if (b.data.length < off + 24) {
            const bigger = Buffer.allocUnsafe(b.data.length * 2);
            b.data.copy(bigger);
            b.data = bigger;
          }
          b.minX = Math.min(b.minX, pt[0]);
          b.maxX = Math.max(b.maxX, pt[0]);
          b.minD = Math.min(b.minD, -pt[2]);
          b.maxD = Math.max(b.maxD, -pt[2]);
          for (let l = 0; l < 3; l++) b.data.writeFloatLE(pt[l], off + l * 4);
          for (let l = 0; l < 4; l++) b.data[off + 12 + l] = pt[3 + l];
          b.data.writeFloatLE(pt[7], off + 16);
          b.data.writeFloatLE(pt[8], off + 20);
        }
        b.ii.push(num);
      }
    }
  }
  const panel = new T.PlaneGeometry();
  function moving(root, kind) {
    let i = zone.joint;
    root.traverse((o) => {
      if (o.isMesh || o.isSprite) mesh(o.isSprite ? new T.Mesh(panel, o.material) : o, blank, kind, i++);
    });
    end();
  }
  function fixed(root) {
    root.updateMatrixWorld(true);
    root.traverse((o) => {
      if (o.isInstancedMesh) {
        if (o.geometry === star || o.userData.omit) return;
        const m = new T.Matrix4(),
          tint = new T.Color();
        for (let i = 0; i < o.count; i++) {
          o.getMatrixAt(i, m);
          if (o.instanceColor) o.getColorAt(i, tint);
          mesh(o, m.premultiply(o.matrixWorld), 0, 0, o.instanceColor ? tint : null);
        }
      } else if (o.isMesh || o.isSprite)
        mesh(o.isSprite ? new T.Mesh(panel, o.material) : o, o.matrixWorld);
      else if (o.isLineLoop) {
        const p = o.geometry.attributes.position;
        for (let i = 0; i < p.count; i++) {
          const a = new T.Vector3().fromBufferAttribute(p, i),
            b = new T.Vector3().fromBufferAttribute(p, (i + 1) % p.count);
          const wire = new T.Mesh(
            new T.CylinderGeometry(0.033, 0.033, a.distanceTo(b), 4),
            new T.MeshBasicMaterial({ color: 0x34455a }),
          );
          wire.position.lerpVectors(a, b, 0.5);
          wire.quaternion.setFromUnitVectors(new T.Vector3(0, 1, 0), b.sub(a).normalize());
          wire.updateMatrix();
          mesh(wire, wire.matrix);
        }
      }
    });
  }
  const star = mountain.starGeometry();
  moving(new T.Mesh(star, new T.MeshBasicMaterial({ color: 0xffba24 })), 1);
  moving(new T.Mesh(fish.alpineFish().geometry, paint), 2);
  moving(
    new T.Mesh(
      new T.CircleGeometry(1, 24),
      new T.MeshBasicMaterial({ color: 0x36456c, transparent: true, opacity: 0.26 }),
    ),
    3,
  );
  moving(new T.Mesh(star, new T.MeshBasicMaterial({ color: 0xffdf78 })), 4);
  moving(new T.Mesh(panel, glow), 5);
  moving(
    new T.Mesh(new T.CylinderGeometry(1, 1, 1, 6), new T.MeshBasicMaterial({ color: 0xda5633 })),
    6,
  );
  moving(new T.Mesh(new T.IcosahedronGeometry(1, 1), new T.MeshBasicMaterial({ color: 0xf5fbff })), 7);
  const powers = new T.Scene();
  lib.exports.powerArt.powerArt(powers);
  powers.children.forEach((o, i) => {
    if (i === 2) o.material.opacity = 0.08;
    moving(new T.Mesh(o.geometry, o.material), 40 + i);
  });
  [0xffc137, 0xf84157, 0x39ebc7, 0xfefaff, 0x45afff].forEach((color, i) =>
    moving(
      new T.Mesh(new T.BoxGeometry(0.125, 0.19, 0.032), new T.MeshBasicMaterial({ color })),
      25 + i,
    ),
  );
  for (const [i, id] of rides.ids.entries()) {
    for (let j = 1; j < 6; j++) {
      const rig = models.vehicle(id, paint, glow);
      models.wardrobe(rig)(j);
      moving(rig.root, 170 + i * 5 + j - 1);
    }
    for (const [j, suit] of costumes.costumeIds.entries()) {
      const rig = models.vehicle(id, paint, glow);
      models.wardrobe(rig)(0);
      const fit = costumeModels.fitCostume(rig, suit, paint);
      const rest = { time: 0, speed: 0, turn: 0, air: 0, crouch: 0, roll: 0, glide: 0, finishTime: 0 };
      fit?.update(rest, 1 / 30, 0);
      moving(rig.root, 100 + i * 10 + j);
      if (i === 0) {
        const guest = activityArt.visitor(paint, glow);
        guest.dress(suit, 0);
        guest.update(0, 1 / 30, { stride: 0, pace: 0, sip: 0, mug: false });
        moving(guest.root, 160 + j);
      }
    }
  }
  console.log("Riders", offset);
  const scene = new T.Scene(),
    hill = mountain.mountain(scene, paint, glow, palette);
  const flow = transit.transit(scene, paint);
  flow(false, 0, 0, 0);
  const { aircraft, cat, seats, resort, aurora } = global.transportParts;
  moving(new T.Mesh(seats.geometry, paint), 10);
  seats.removeFromParent();
  moving(aircraft.ship, 11);
  moving(cat.root, 12);
  cat.root.removeFromParent();
  moving(new T.Mesh(hill.scenery.men.geometry, paint), 15);
  hill.scenery.men.removeFromParent();
  const actors = hill.scenery.actors;
  for (const [i, a] of actors.entries()) {
    moving(a.mesh, 20 + i);
    a.mesh.removeFromParent();
  }
  settings.actors = actors.map((a) => [a.index, a.side]);
  moving(hill.scenery.ball, 13);
  hill.scenery.ball.removeFromParent();
  hill.scenery.handles.removeFromParent();
  moving(new T.Mesh(hill.scenery.handles.geometry, paint), 14);
  hill.scenery.animate(0, 0, 0, 0);
  moving(hill.fishing.game, 30);
  hill.fishing.game.removeFromParent();
  for (const [i, row] of iceFishing.species.entries()) {
    const parts = new models.Parts();
    fishingView.prize(parts, { name: row[0], body: row[7], trim: row[8] });
    moving(new T.Mesh(parts.finish(), paint), 31 + i);
  }
  const templates = {};
  function grove(entries) {
    for (const p of entries) {
      const model = p.kind === "lightFir" ? "pine" : p.kind;
      const full = model === "house" || model === "arch" || -p.matrix.elements[14] < 12;
      for (const tier of full ? [0] : [1, 2]) {
        const key = p.kind + tier;
        const object = (templates[key] ??= new T.Mesh(
          models.prop(model, p.kind === "lightFir" ? 0.53 : 1, tier),
          paint,
        ));
        mesh(object, p.matrix, 0, 0, null, tier === 2 ? 72 : 0, tier === 1 ? 72 : full ? 226 : 190);
      }
      if (p.shadow) mesh(shade, p.shadow, 0, 0, null, 0, 60);
    }
  }
  const shade = new T.Mesh(
    new T.CircleGeometry(1, 8).rotateX(-Math.PI / 2),
    new T.MeshBasicMaterial({ color: 0x465d92, transparent: true, opacity: 0.17 }),
  );
  const features = [];
  for (const strip of hill.strips) {
    world = +strip.wild;
    for (const cell of strip.cells) {
      cell.cell.removeFromParent();
      for (const v of cell.features) features.push([world, v.kind, v.x, v.d, v.y, v.size]);
    }
    fixed(strip.root);
    grove(strip.props);
    end();
  }
  world = 0;
  grove(hill.lodge);
  fixed(hill.cabin);
  fixed(hill.fishing.root);
  for (const l of hill.landmarks) fixed(l.root);
  fixed(resort);
  end();
  world = 1;
  fixed(aurora);
  end();
  console.log("Mountains", offset);
  const packed = Buffer.alloc(features.length * 20);
  features.forEach(([w, k, x, d, y, s], i) => {
    const a = i * 20;
    packed.writeUInt32LE(w * 8 + ["pine", "rock", "log", "arch", "star"].indexOf(k), a);
    [x, d, y, s].forEach((f, j) => packed.writeFloatLE(f, a + 4 + j * 4));
  });
  fs.writeFileSync(out + "/Features.bin", packed);
  world = 3;
  const room = lodgeView.lodgeView(glow);
  room.draw({ x: 0, z: 2.25 }, new T.PerspectiveCamera(), 1, 1 / 30);
  for (const [i, f] of room.flames.entries()) {
    if (i < 2) moving(f, 16 + i);
    f.removeFromParent();
  }
  for (const b of [...room.sparks]) b.removeFromParent();
  moving(new T.Mesh(panel, glow), 19);
  moving(room.kettle.root, 18);
  room.kettle.root.removeFromParent();
  fixed(room.scene);
  end();
  world = 2;
  const circuit = new T.Scene();
  global.lamps = [];
  const track = raceWorld.raceWorld(circuit, paint, glow);
  moving(global.bar, 93);
  global.lamps.forEach((o, i) => moving(o, 94 + i));
  // Crossing hazards use 50..66. Every pickup type shares a single rig.
  const baked = new Set();
  for (const h of track.heaps) {
    const kind = 68 + ["turbo", "shield", "slick", "pulse"].indexOf(h.item);
    if (!baked.has(kind)) {
      moving(h.mesh, kind);
      baked.add(kind);
    }
    h.mesh.removeFromParent();
  }
  if (baked.size !== 5) throw Error("Missing race pickup art");
  fixed(circuit);
  end();
  const hazards = new T.Group();
  raceHazardArt.raceHazardArt(hazards, paint);
  hazards.children.forEach((o, i) => moving(o, 50 + i));
  console.log("Race and lodge", offset);
  const paths = summit.bake({
    lib: lib.exports,
    paint,
    glow,
    texture,
    mesh,
    moving,
    end,
    zone,
    setWorld: (n) => (world = n),
    clear: () => Object.assign(zone, { flags: 0, whole: false, repeat: false }),
    log: (...a) => console.log(...a, offset),
  });
  Object.assign(settings, paths);

  for (world = 0; world < 2; world++) {
    for (const tier of [0, 2]) {
      const tile = terrain.tile(tier, paint);
      for (let j = -1; j <= 52; j++)
        for (let i = -4; i < 4; i++) {
          terrain.fill(tile, i, j, false, !!world);
          // Keep the same perimeter vertices at both tiers to avoid cracks.
          if (!tier) {
            const pos = tile.pos;
            for (let r = 0; r <= 40; r++)
              for (let q = 0; q <= 64; q++) {
                const stride = !r || r === 40 ? 1 : !q || q === 64 ? 65 : 0;
                if (!stride) continue;
                const f = (stride === 1 ? q : r) % 4,
                  k = r * 65 + q;
                if (f)
                  pos.setY(
                    k,
                    (pos.getY(k - f * stride) * (4 - f) + pos.getY(k + (4 - f) * stride) * f) / 4,
                  );
              }
          }
          mesh(tile.mesh, blank, 0, 0, null, tier ? 52 : 0, tier ? 224 : 52, true);
          end();
        }
    }
    console.log("Terrain", world, offset);
  }
  fs.closeSync(archive);
  fs.renameSync(out + "/Mountain.bin.tmp", out + "/Mountain.bin");
  for (const file of fs.readdirSync(out))
    if (/^t\d+\.(png|jpg)$/.test(file) && !written.has(file)) fs.unlinkSync(out + "/" + file);
  fs.writeFileSync(out + "/Mountain.idx", Buffer.concat(index));
  fs.writeFileSync(out + "/Settings.json", JSON.stringify(settings));

  console.log(index.length, "batches", texNum, "textures", settings);
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
