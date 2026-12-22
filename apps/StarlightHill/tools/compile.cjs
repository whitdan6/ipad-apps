// Compile the supplied TypeScript simulation for iOS 9 JavaScriptCore. Drop
// WebGL and DOM plumbing at build time. The native renderer consumes the same
// transforms, in the same traversal order as bake.cjs.
const { bundle, cut, dependency, web } = require("./source.cjs"),
  fs = require("fs");
const ts = dependency("typescript");
// Replace a source fragment, and fail loudly when the web source has moved on.
// Riders look up the same places many times in a step. Keep the latest answer
// for each, and never hand it to anything that writes to it.
function keep(name, args) {
  const names = args.map((a) => a.split(/[?:=]/)[0].trim());
  return `const ${name}Seen: any[] = [];
export function ${name}(${args.join(", ")}) {
  const slot = ((${names[0]} * 8191 + ${names[1]} * 127) | 0) & 511,
    old = ${name}Seen[slot];
  if (old && ${names.map((n) => `old.${n} === ${n}`).join(" && ")}) return old.value as ReturnType<typeof ${name}New>;
  const value = ${name}New(${names.join(", ")});
  ${name}Seen[slot] = { ${names.join(", ")}, value };
  return value;
}
function ${name}New(`;
}
// The same pair of riders is checked by the items and by every driver.
const sight = (name, plain) => `const ${name}Seen: any[] = [];
export function ${name}(a: Location, b: Location) {
  const slot = ((a.s * 8191 + b.s * 1021) | 0) & 255,
    old = ${name}Seen[slot];
  if (
    old && old.s === a.s && old.t === b.s && old.l === a.lane && old.m === b.lane &&
    old.r === a.route && old.q === b.route && old.a === a.lap && old.b === b.lap
  )
    return old.value as boolean;
  const value = ${plain}(a, b);
  ${name}Seen[slot] = { s: a.s, t: b.s, l: a.lane, m: b.lane, r: a.route, q: b.route, a: a.lap, b: b.lap, value };
  return value;
}
function ${plain}(a: Location, b: Location) {`;
function swap(text, from, to, all = false) {
  if (!text.includes(from)) throw Error("Web source changed near " + from);
  return all ? text.split(from).join(to) : text.replace(from, () => to);
}
const transforms = {
  engine(s) {
    s = cut(
      s,
      "  const renderer =",
      "  const scene =",
      `
  const renderer={setViewport(){},setScissor(){},setScissorTest(){},render(active,lens){
    const race=active===circuit,peak=!race&&active!==scene;
    bridge.render(active,lens,race?2:peak?4:+wild,t,peak?active.fog:fog,id,snow,hill,particles,alpha)
  },compile(){}};
  let watercolorEnabled=false;
  function paintFrame(){
    const lodge=phase==='lodge'&&room;
    const active=lodge?room.scene:prix?(summit?.scene??circuit):scene,peak=!lodge&&!!prix&&!!summit;
    bridge.render(active,camera,lodge?3:peak?4:prix?2:+wild,t,lodge||peak?active.fog:fog,id,snow,hill,particles,alpha)
  }
`,
    );
    s = cut(
      s,
      "  const palette =",
      "  const transport",
      `
  const paintMat=new T.MeshBasicMaterial(),glow=new T.SpriteMaterial(),
    sky=bridge.heavens(), hill=bridge.hill(scene,paintMat,glow);
  `,
    );
    // Allocate only the active ghost, on demand. The native joint indices
    // identify the classic rig and its translucent material variant.
    s = cut(
      s,
      "  const ghostMaterial",
      "  const pivot =",
      `
  const rival=new T.Group(),ghosts=[],ghostJoints=[];
  rival.visible=false;scene.add(rival);
  function loadGhost(i){
    if(ghosts[i])return;
    const copy=models[i].root.clone(),joints=[],pairs=[];
    bridge.tag(copy,200+i);
    models[i].root.traverse(o=>joints.push(o));
    copy.traverse(o=>{
      if(o.isSprite||o.name==='Headlight pool')o.visible=false;
      pairs.push({joint:joints[pairs.length],copy:o});
    });
    ghosts[i]=copy;ghostJoints[i]=pairs;rival.add(copy);
  }
`,
    );
    s = cut(
      s,
      "  const flakes =",
      "  const { mesh: particles",
      `
  const flakes=[],skyTime={value:0}, snow=new T.Group();snow.material={};snow.geometry={attributes:{position:{}}};
`,
    );
    s = cut(
      s,
      "  let resolution =",
      "  const warm =",
      `
  const adapt=bridge.noop;let lodgeOffset=.92;
  function resize(){camera.aspect=4/3;camera.fov=phase==='lodge'?63:56;camera.updateProjectionMatrix()}
  resize();choose(id);
`,
    );
    s = cut(s, "  const events = new AbortController", "  let seatPress:", "  const opts={};\n");
    s = cut(s, "    dispose() {", null, "  };\n}\n");
    const edits = [
      ["rival.visible = true;", "rival.visible = true;loadGhost(i);"],
      ["ghosts[j].visible = i === j;", "if(ghosts[j])ghosts[j].visible = i === j;"],
      ["scene.add(shadow);", "scene.add(bridge.tag(shadow,3));"],
      ["new Multiplayer()", "new bridge.Multiplayer()"],
      ["heavens(circuit, glow)", "bridge.heavens()"],
      ["new Sounds()", "new bridge.Sounds()"],
      ['new Intl.NumberFormat("en-US")', "{format:String}"],
      ['window.matchMedia?.("(prefers-reduced-motion: reduce)").matches', "false"],
      // The iPad always takes the web app's low-detail summit.
      ["      options.low,\n    );", "      true,\n    );"],
      // One full-screen camera takes turns around the riders.
      [
        "    // Keep the rig attached to its rider across pane moves and resizes.",
        `    const shot=feed.shots[Math.floor(t/9)%feed.shots.length];feed.shots=[{...shot,pane:{x:0,y:0,w:1,h:1}}];`,
      ],
      [
        "} else dummy.scale.setScalar(0);",
        "} else {particles.instanceMatrix.array[i*16]=0;return}",
      ],
    ];
    for (const [from, to] of edits) s = swap(s, from, to, true);
    return s;
  },
  // A race that falls back to the iPad's own room keeps the track and the AI
  // switch the rider picked.
  cupPrix: (s) =>
    swap(
      swap(
        s,
        "const { mode, token, ready } = this.session;",
        "const { mode, token, ready, track, bots } = this.session;",
      ),
      'this.session.select(mode, "summit", token + 1);',
      "this.session.select(mode, track, token + 1, bots);",
    ),
  // iOS 9 JavaScriptCore has no Intl.
  units: (s) =>
    swap(
      swap(
        s,
        `ft.toLocaleString("en-US", {
      minimumFractionDigits: digits,
      maximumFractionDigits: digits,
    })`,
        "grouped(ft, digits)",
      ),
      'Math.abs(ft).toLocaleString("en-US")',
      "grouped(Math.abs(ft))",
    ) +
    `
function grouped(n: number, digits = 0) {
  const [whole, part] = n.toFixed(digits).split(".");
  return whole.replace(/\\B(?=(\\d{3})+$)/g, ",") + (part ? "." + part : "");
}`,
  raceMesh: (s) => {
    // Models are baked, so nothing is built from these at run time.
    for (const [from, to] of [
      ["export function oval(", "export function sweep("],
      ["export function sweep(", "export function facets("],
      ["export function facets(", "export function mount("],
    ])
      s = cut(s, from, to, from.replace("(", "(...args: unknown[]) {}\n"));
    return cut(
      s,
      "export function pisteMaterial()",
      "export function ribbon(",
      "export const drum=(...args: unknown[]) => {};\n",
    );
  },
  racePodium: (s) =>
    swap(
      swap(
        swap(swap(s, "i < 320;", "i < 56;", true), "    320,\n", "    56,\n"),
        "podium.add(confetti);",
        "confetti.userData.batch=25;podium.add(confetti);",
      ),
      // showStandings: always docks the results beside the podium.
      "beside = camera.aspect >= besidePodium;",
      "beside = true;",
    ),
  summitWorld: () => `
export function summitWorld(scene, paint, glow, low) {
  return bridge.summitWorld(scene, paint);
}`,
  summitLighting: (s) =>
    cut(
      cut(s, "  const key = new T.DirectionalLight(),", "  scene.fog = fog;", "  const fog = new T.Fog(0xffffff);\n"),
      "  scene.background = fog.color;",
      null,
      `
  return (camera, s, phase, ms) => {
    const f = summitLight(s, phase, ms);
    fog.color.copy(f.fog);
    fog.near = f.near;
    fog.far = f.far;
    bridge.summitSky(f.sky);
    return f;
  };
}
`,
    ),
  summitView(s) {
    for (const [from, to] of [
      ["    90,\n  );", "    45,\n  );"],
      ["i < 90;", "i < 45;"],
      ["* 2 * Math.PI) / 30;", "* 2 * Math.PI) / 15;"],
      ["  podium.add(stars);", "  stars.userData.batch=74;podium.add(stars);"],
      ["  balls.frustumCulled = false;", "  balls.frustumCulled = false;balls.userData.batch=7;"],
      ["    dummy.scale.setScalar(size);", "    dummy.scale.setScalar(size*.31);"],
      ["  steam.rotation.x = Math.PI / 2;", "  steam.rotation.x = Math.PI / 2;bridge.tag(steam,86);"],
      // Draw the nearest few riders, and cap remote peer carriers to the closest active peer per carrier type.
      [
        "            .map(presentHeat);",
        "            .sort((a,b)=>Math.hypot(a.x-p.x,a.y-p.y,a.d-p.d)-Math.hypot(b.x-p.x,b.y-p.y,b.d-p.d)).slice(0,bridge.riderCap).map(presentHeat);",
      ],
      [
        "    let steamShown = false;",
        "    let steamShown = false, peerPlane = false, peerSleigh = false;",
      ],
      [
        "      if (onPlane) {",
        "      if (onPlane && (isPrimary || !peerPlane)) { if (!isPrimary) peerPlane = true;",
      ],
      [
        "      if (a.rescue && (lifting || a.since < 650)) {",
        "      if (a.rescue && (lifting || a.since < 650) && (isPrimary || !peerSleigh)) { if (!isPrimary) peerSleigh = true;",
      ],
    ])
      s = swap(s, from, to, true);
    return s;
  },
  summitSanta: (s) =>
    swap(s, '  root.name = "Santa catch cradle";', '  root.name = "Santa catch cradle";bridge.tag(root,75);'),
  summitYeti: (s) => swap(s, '  root.name = "Yeti";', '  root.name = "Yeti";bridge.tag(root,76);'),
  summitBiplane: (s) =>
    swap(s, '  root.name = "Royal red mail";', '  root.name = "Royal red mail";bridge.tag(root,77);'),
  // Only the parts that move are posed here. bake.cjs draws the rest.
  summitWildlife(s) {
    for (const [from, to] of [
      ["  root.add(bats, wings);", "  bats.userData.batch=79;wings.userData.batch=80;root.add(bats, wings);"],
      ['  eyes.position.y = 1.92;', "  eyes.position.y = 1.92;bridge.tag(animal,78);"],
    ])
      s = swap(s, from, to);
    return s;
  },
  summitMonastery(s) {
    for (const [from, to] of [
      ["      wheel.position.set(", "      bridge.tag(wheel,81);wheel.position.set("],
      ["      arm.position.set(", "      bridge.tag(arm,82);arm.position.set("],
    ])
      s = swap(s, from, to);
    return s;
  },
  mountain: () => 'export * from "./course";',
  models(s) {
    s = cut(
      s,
      "export function paint()",
      "export function piece(",
      `
  export class Parts {box(){}ball(){}add(){}drift(){}finish(){return new T.BufferGeometry()}}
  `,
    ).replace("  build(parts);", "");
    s = cut(
      s,
      '  if (id === "toboggan") steamBent',
      "  const steering =",
      `
  const root=new T.Mesh(p.finish(),material);root.name=id;
`,
    );
    s = cut(
      s,
      "export function prop(",
      null,
      `
  export function wardrobe(rig){bridge.dress(rig);return i=>{rig.root.userData.outfit=i}}
  `,
    );
    return s;
  },
  costumeModels: (s) =>
    s.replace(
      '  if (id === "classic") return;',
      '  bridge.dress(rig,id); if (id === "classic") return;',
    ),
  replay: (s) =>
    cut(s, "export class Postcard", null, 'export class Postcard {capture(){}url(){return ""}}'),
  effects: (s) =>
    cut(
      s,
      "export function tracks(",
      "export function plumes(",
      `
 export function tracks(scene,ground){return {mesh:new T.Group(),tick(){},mark(x,d,id,on,drift){
  if(scene.isScene){if(on)nativeTrack(x,ground(x,d),-d,+drift);else nativeTrack(0,0,0,-2)}
 }, reset(){nativeTrack(0,0,0,-1)}}}
 export function rings(){return {tick(){},burst(){}}}
 `,
    ),
  activityArt(s) {
    s = cut(
      s,
      "export function sign(",
      "export function steam(",
      "export function sign(){return new T.Group()}\n",
    );
    return s
      .replace(
        "      dress(outfit);",
        "      dress(outfit);bridge.tag(root,160+bridge.costumeIds.indexOf(id));rig.root.userData.kind=0;",
      )
      .replace(
        "suit = fitCostume(rig, id, paint);",
        "suit = fitCostume(rig,id,paint);rig.root.userData.kind=0;",
      );
  },
  fishingView: (s) =>
    `import {species} from './iceFishing';\n` +
    s.replace(
      "fish = piece(game, paint, last.name, (p) => prize(p, f.catch!));",
      "fish = bridge.tag(piece(game,paint,last.name),31+species.findIndex(a=>a[0]===last.name));",
    ),
  lodgeView(s) {
    // Keep the camera, kettle and the original hearth and light animation.
    s = cut(
      s,
      "  scene.add(new T.HemisphereLight",
      "  const kettle =",
      "  const fire={},shine=new T.MeshBasicMaterial();\n",
    );
    s = cut(s, '  piece(scene, wood, "Christmas fir"', "  const flames =", "  \n");
    s = cut(
      s,
      '  piece(scene, wood, "Snowy pines"',
      "  const focus =",
      `
    flames.forEach((f,i)=>bridge.tag(f,16+i%2));
    sparks.forEach(s=>bridge.tag(s,19));
    bridge.tag(kettle.root,18);
  `,
    );
    return cut(s, "      for (let i = 0; i < flakes.count;", "    },\n  };");
  },
  lodgeCrowd: (s) =>
    cut(
      s,
      "function nameplate(",
      "type Entry =",
      "function nameplate(n){return bridge.label(n)}\n",
    ).replace("scene.add(mesh);", "scene.add(bridge.tag(mesh,1));"),
  multiplayerVisuals(s) {
    s = cut(
      s,
      "function nameplate(",
      "export type SurfaceHint",
      "function nameplate(n){return bridge.label(n)}\n",
    );
    for (const [from, to] of [
      ["group.add(contact);", "group.add(bridge.tag(contact,3));"],
      ["const segments = 32;", "const segments = 12;"],
      ['mesh.name = "Tow rope ', 'mesh.userData.batch=6;mesh.name = "Tow rope '],
      [
        "  let current = p,",
        "  let animTick = 0, current = p,",
      ],
      [
        "      contact.visible = onSnow;",
        "      contact.visible = onSnow && distance < 65;",
      ],
      [
        "      body.visible = !flying || seated < 0.96;",
        "      body.userData.far = distance > 40;\n      body.visible = !flying || seated < 0.96;",
      ],
      [
        "      animate(rig, pose);\n      suit?.update(\n        pose,\n        lastTime === undefined ? 1 / 60 : time - lastTime,\n        state.vy,\n      );\n      lastTime = time;",
        "      if (lastTime === undefined || (distance <= 50 && ((animTick++ & 1) === 0))) {\n        animate(rig, pose);\n        suit?.update(pose, lastTime === undefined ? 1 / 60 : time - lastTime, state.vy);\n        lastTime = time;\n      }",
      ],
      [
        "      spray.mesh.visible =\n        !state.air &&\n        !state.tumble &&\n        travel.kind === \"none\" &&\n        state.speed > (state.towedBy ? 5 : 12) &&\n        Math.abs(state.steer) > 0.2 &&\n        distance < 90;",
        "      spray.mesh.visible = false;",
      ],
      [
        "    for (const p of players) {\n      if (\n        p.viewer ||\n        p.mountain !== (wild === \"race\" ? \"race\" : wild ? \"aurora\" : \"resort\")\n      )\n        continue;\n      const distance = Math.hypot(\n        p.x - camera.position.x,\n        p.y - camera.position.y,\n        p.d + camera.position.z,\n      );\n      let model = models.get(p.id);\n      if (distance > horizon + (model ? 20 : 0)) continue;",
        "    const cap = wild === \"race\" ? bridge.riderCap : Math.min(bridge.riderCap, 3);\n    const maxDist = hints ? 240 : 118;\n    const margin = hints ? 22 : 12;\n    const ranked = [];\n    for (const p of players) {\n      if (\n        p.viewer ||\n        p.lodge ||\n        p.mountain !== (wild === \"race\" ? \"race\" : wild ? \"aurora\" : \"resort\")\n      )\n        continue;\n      const distance = Math.hypot(\n        p.x - camera.position.x,\n        p.y - camera.position.y,\n        p.d + camera.position.z,\n      );\n      const carrierNear = hints && distance < 160 && p.race && p.race.phase && p.race.phase !== \"drive\";\n      if (distance > maxDist || (!carrierNear && !bridge.inView(camera, p.x, p.y, p.d, margin))) continue;\n      ranked.push([distance, p]);\n    }\n    ranked.sort((a, b) => a[0] - b[0]);\n    for (const [distance, p] of ranked) {\n      if (visible.size >= cap) break;\n      let model = models.get(p.id);",
      ],
      // The icosahedron under kind 7 has a radius of one.
      ["pivot.add(snowball);", "snowball.scale.setScalar(.275);pivot.add(bridge.tag(snowball,7));"],
    ])
      s = swap(s, from, to);
    return s;
  },
  landmarks(s) {
    const a = s.slice(
      s.indexOf("    wildlife.forEach("),
      s.indexOf("    });", s.indexOf("    wildlife.forEach(")) + 7,
    );
    s = cut(
      s,
      "function snowman()",
      "  function animate(",
      `
   export function wildlifeView(root,paint){
    const actors=[],has=()=>true;
    const men=new T.InstancedMesh(new T.BufferGeometry(),paint,snowmen.length);
    men.userData.batch=15;root.add(men);
    const standing=snowmen.map(({x,d})=>new T.Matrix4().makeTranslation(x,ground(x,d),-d));
    const hidden=new T.Matrix4().makeScale(0,0,0);let previous=-1;
    ${a}
    actors.forEach((a,i)=>bridge.tag(a.mesh,20+i));
    const ball=bridge.tag(new T.Mesh(),13),handles=new T.InstancedMesh(new T.BufferGeometry(),paint,10),matrix=new T.Matrix4(),curtain=new T.Mesh();
    handles.userData.batch=14;root.add(handles,ball);
`,
    );
    s = s.replace(
      "    if (previous !== down)",
      "    men.visible=Math.abs(z-snowmen[0].d)<135;ball.visible=Math.abs(z-snowball.d)<125;if (previous !== down)",
    );
    return s
      .replace("return { build, animate };", "return animate;")
      .replace(
        "if (z < a.d - horizon - 24 || z > a.d + horizon + 24) continue;",
        "mesh.visible=Math.abs(z-a.d)<160;if(!mesh.visible)continue;",
      );
  },
  transit(s) {
    s = cut(
      s,
      "  platform(resort",
      "  return (\n    wild: boolean",
      `
    const seats=new T.InstancedMesh(new T.BufferGeometry(),paint,chairCount),dummy=new T.Object3D();
    seats.userData.batch=10;resort.add(seats);
`,
    );
    s = cut(s, "    wheelLocations.forEach", "    let count = 0;");
    return s.replace(
      "  return { ship, rotor, tail };",
      "  bridge.tag(ship,11);return { ship, rotor, tail };",
    );
  },
  snowcat: (s) => s.replace("  return {\n    root,", "  bridge.tag(root,12);return {\n    root,"),
  powerArt: (s) =>
    s.replace(
      "    batches.push(mesh);",
      "    mesh.userData.batch=40+batches.length;batches.push(mesh);",
    ),
  raceView: (s) =>
    swap(
      swap(s, "raceWorld(scene, paint, glow)", "bridge.raceWorld(scene,paint)"),
      "scene.add(flakes);",
      "scene.add(flakes);flakes.userData.batch=7;",
    ),
  // iPad performance: the terrain height is ported to C (SHCourse.c, verified by the
  // ground parity test). Route plain ground(x, d) calls to the native callback when the
  // host provides one; calls that pass a precomputed section stay in JavaScript.
  course: (s) => {
    const from = "export function ground(x: number, d: number, row: Section = section(local(d))) {";
    if (!s.includes(from)) throw Error("Web source changed near ground()");
    return s.replace(
      from,
      "declare const nativeGround: ((x: number, d: number) => number) | undefined;\n" +
        "export function ground(x: number, d: number, row?: Section) {\n" +
        "  if (row === undefined) {\n" +
        "    if (typeof nativeGround === \"function\") return nativeGround(x, d);\n" +
        "    row = section(local(d));\n" +
        "  }",
    );
  },
  // The AI riders run on the iPad when nobody hosts them. JavaScriptCore has no
  // JIT inside an app, so trim the hottest geometry without changing a result.
  raceCourse: (s) =>
    swap(
      swap(
        swap(
          swap(
            swap(
              s,
              "export function sampleRaceTrack(",
              keep("sampleRaceTrack", ["s: number", "lateral = 0", "upper = false"]),
            ),
            "export function raceWidth(s: number) {\n  return (",
            "let widthFor = NaN,\n  widthOf = 0;\nexport function raceWidth(s: number) {\n  if (s === widthFor) return widthOf;\n  widthFor = s;\n  return (widthOf =",
          ),
          "    (Math.min(\n      ...chutes.map(([a, b]) => Math.min(Math.abs(s - a), Math.abs(s - b))),\n    ) -",
          "    (Math.min(Math.abs(s - 554), Math.abs(s - 747), Math.abs(s - 2068), Math.abs(s - 2235)) -",
        ),
        "  for (const [lip, rise] of jumps) {\n    const d = s - lip;",
        "  for (let i = 0; i < jumps.length; i++) {\n    const lip = jumps[i][0], rise = jumps[i][1], d = s - lip;",
      ),
      "function berm(s: number, l: number) {",
      'if (JSON.stringify(chutes) !== "[[554,747,-1],[2068,2235,-1]]") throw Error("Chutes moved");\nfunction berm(s: number, l: number) {',
    ),
  raceCourseAdapter(s) {
    // Sight lines need a position and a width, but not the slopes.
    const at = s.indexOf("export function classicVisible("),
      end = s.indexOf("export class ClassicDriver");
    if (at < 0 || end < 0) throw Error("Web source changed near classicVisible");
    return (
      s.slice(0, at) +
      `function spot(s: number, lane: number, route: ClassicRoute) {
  const c = cutFor(route);
  const p = c ? c.sample(s, lane) : sampleRaceTrack(s, lane, route === "roof");
  return { x: p.x, y: p.y, d: -p.z, heading: p.heading, width: p.width };
}
` +
      swap(
        s.slice(at, end).replace(/\bsample\(/g, "spot("),
        "export function classicVisible(a: Location, b: Location) {",
        sight("classicVisible", "classicSees"),
      ) +
      s.slice(end)
    );
  },
  summitCourse: (s) =>
    swap(
      s,
      "export function sampleSummit(",
      `// A place on the snow, without the slopes.
export function spotSummit(s: number, lane: number, route: SummitRoute, lap: Lap) {
  const f = summitFrame(s, route, lap);
  if (!lane) return f;
  const t = clamp((Math.abs(lane) / f.width - 0.82) / 0.18);
  return {
    ...f,
    x: f.x + lane * Math.cos(f.heading),
    d: f.d - lane * Math.sin(f.heading),
    y: f.y + lane * f.bank + shoulderHeight(f, lane) * H(t),
  };
}
` + keep("sampleSummit", ["s: number", "lane = 0", 'route: SummitRoute = "main"', "lap: Lap = 1"]),
    ),
  summitPhysics(s) {
    const at = s.indexOf("export function summitVisible("),
      end = s.indexOf("type Contact = {");
    if (at < 0 || end < at) throw Error("Web source changed near summitVisible");
    return (
      'import { spotSummit } from "./summitCourse";\n' +
      s.slice(0, at) +
      swap(
        swap(
          s.slice(at, end).replace(/\bsampleSummit\(/g, "spotSummit("),
          'f.support === "none"',
          '(inGap(f.s) || (f.s > G.split && f.s < G.merge && route === "main"))',
        ),
        "export function summitVisible(a: Location, b: Location) {",
        sight("summitVisible", "summitSees"),
      ) +
      s.slice(end)
    );
  },
  resort: (s) =>
    swap(
      s,
      "Math.max(min, Math.min(max, x))",
      "x > max ? (max > min ? max : min) : x > min || x !== x ? x : min",
    ),
  scoreFilters: (s) => s.replace("/[\\p{Cc}\\p{Cf}<>]/gu", "/[\\x00-\\x1f\\x7f-\\x9f<>]/g"),
};
(async () => {
  const input = fs.readFileSync(__dirname + "/bridge.ts", "utf8");
  const js = await bundle(input, transforms, true);
  const lowered = ts.transpileModule(js, {
    compilerOptions: { target: ts.ScriptTarget.ES5, downlevelIteration: true, removeComments: true },
  }).outputText;
  // Reading [a, b] out of an array needs no iterator.
  const helper = "function (o, n) {\n    var m = typeof Symbol",
    out = swap(lowered, helper, "function (o, n) {\n    if (Array.isArray(o)) return o;\n    var m = typeof Symbol");
  const indexed = require("./indexloops.cjs").indexArrayLoops(out);
  console.log("Indexed " + indexed.count + " lowered for-of array loops");
  // iOS 9 ships an early ES2015 runtime. Supply iterators and collections
  // together so downlevelIteration can consume Map.values() on that runtime.
  // Everything below is missing from, or unreliable in, the iOS 9.3.5 JavaScriptCore
  // JSContext (Safari 9 era). core-js only installs a polyfill when the native
  // method is absent or broken, so listing methods that iOS 9 already has is harmless.
  const features = [
    "global-this",
    "symbol",
    "symbol/iterator",
    "array/from",
    "array/of",
    "array/iterator",
    "array/includes",
    "array/at",
    "array/flat",
    "array/flat-map",
    "array/find",
    "array/find-last",
    "array/find-last-index",
    "array/find-index",
    "array/fill",
    "array/copy-within",
    "object/assign",
    "object/entries",
    "object/values",
    "object/from-entries",
    "object/has-own",
    "object/get-own-property-descriptors",
    "object/set-prototype-of",
    "string/starts-with",
    "string/includes",
    "string/ends-with",
    "string/repeat",
    "string/pad-start",
    "string/pad-end",
    "string/trim-start",
    "string/trim-end",
    "string/code-point-at",
    "string/from-code-point",
    "map",
    "set",
    "weak-map",
    "math/sign",
    "math/imul",
    "math/hypot",
    "math/trunc",
    "math/cbrt",
    "math/clz32",
    "math/log2",
    "math/log10",
    "math/fround",
    "math/expm1",
    "number/is-finite",
    "number/is-nan",
    "number/is-integer",
    "number/epsilon",
    "number/max-safe-integer",
    "typed-array/from",
    "typed-array/of",
    "typed-array/at",
    "typed-array/copy-within",
    "typed-array/entries",
    "typed-array/every",
    "typed-array/fill",
    "typed-array/filter",
    "typed-array/find",
    "typed-array/find-index",
    "typed-array/for-each",
    "typed-array/includes",
    "typed-array/index-of",
    "typed-array/iterator",
    "typed-array/join",
    "typed-array/keys",
    "typed-array/last-index-of",
    "typed-array/map",
    "typed-array/reduce",
    "typed-array/reduce-right",
    "typed-array/reverse",
    "typed-array/set",
    "typed-array/slice",
    "typed-array/some",
    "typed-array/sort",
    "typed-array/values",
  ];
  // structuredClone arrives with snapshots of items, contacts and AI hits. Those
  // are plain data, so a small copy does without core-js's much larger version.
  const clone =
    "if(typeof structuredClone!=='function')host.structuredClone=function c(v){" +
    "if(!v||typeof v!=='object')return v;" +
    "if(Array.isArray(v)){for(var a=[],i=0;i<v.length;i++)a.push(c(v[i]));return a}" +
    "if(v instanceof Map){var m=new Map();v.forEach(function(x,k){m.set(c(k),c(x))});return m}" +
    "if(v instanceof Set){var s=new Set();v.forEach(function(x){s.add(c(x))});return s}" +
    "for(var o={},k=Object.keys(v),j=0;j<k.length;j++)o[k[j]]=c(v[k[j]]);return o};\n";
  const polyfills = dependency("esbuild").buildSync({
    stdin: {
      resolveDir: __dirname,
      contents: features.map((f) => "require('core-js/es/" + f + "')").join("\n"),
    },
    write: false,
    bundle: true,
    target: "es5",
    minify: true,
  }).outputFiles[0].text;
  fs.copyFileSync(
    require.resolve("core-js/LICENSE"),
    __dirname + "/../Resources/Art/core-js-LICENSE.txt",
  );
  const outIndexed = indexed.code;
  const idxBuf = fs.readFileSync(__dirname + "/../Resources/Art/Mountain.idx");
  const lodBits = {};
  for (let off = 0; off < idxBuf.length; off += 56) {
    const indices = idxBuf.readUInt32LE(off + 12);
    const kind = idxBuf.readUInt32LE(off + 16);
    const joint = idxBuf.readUInt32LE(off + 20);
    if (kind >= 100 && kind < 200 && (indices >= 1800 || joint === 0)) {
      const m = lodBits[kind] || (lodBits[kind] = [0, 0]);
      if (joint < 32) m[0] = (m[0] | (1 << joint)) >>> 0;
      else m[1] = (m[1] | (1 << (joint - 32))) >>> 0;
    }
  }
  const lodTable = "var lodMask=" + JSON.stringify(lodBits) + ";\n";
  const prefix =
    "// Generated by tools/compile.cjs. See Three-LICENSE.txt and core-js-LICENSE.txt.\nvar host=this;\n" +
    polyfills +
    clone +
    lodTable;
  const compact = dependency("esbuild").transformSync(outIndexed, {
    target: "es5",
    minifyIdentifiers: true,
    minifyWhitespace: true,
    charset: "ascii",
  }).code;
  fs.writeFileSync(__dirname + "/../Resources/Art/Simulation.js", prefix + compact);
  fs.copyFileSync(
    web + "/node_modules/three/LICENSE",
    __dirname + "/../Resources/Art/Three-LICENSE.txt",
  );
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
