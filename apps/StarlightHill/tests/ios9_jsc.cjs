
// Strict iOS 9.3.5 JavaScriptCore simulation.
// Removes built-ins that the iOS 9 JSContext does not have, evaluates Simulation.js,
// checks the removed built-ins came back, then runs the full simulation scenario
// (boot, all rides/costumes, trails, lodge, fishing, Grand Prix, viewer, packets,
// chair interception) inside that stripped environment.
const fs = require("fs"),
  vm = require("vm"),
  path = require("path"),
  Module = require("module"),
  assert = require("node:assert/strict");

const simPath = path.resolve(process.argv[2] || __dirname + "/../Resources/Art/Simulation.js");
const source = fs.readFileSync(simPath, "utf8");

const TA = ["Int8Array","Uint8Array","Uint8ClampedArray","Int16Array","Uint16Array","Int32Array","Uint32Array","Float32Array","Float64Array"];
const typedMethods = ["fill","copyWithin","slice","indexOf","lastIndexOf","includes","forEach","map",
  "filter","some","every","reduce","reduceRight","find","findIndex","reverse","sort","join","keys","values","entries","at"];
// Each entry: [kind, owner, method]
const removals = [];
for (const m of typedMethods) removals.push(["shared", "", m]);
for (const n of TA) for (const m of ["from", "of"]) removals.push(["static", n, m]);
for (const m of ["from", "of"]) removals.push(["sharedctor", "", m]);
for (const m of ["includes","fill","find","findIndex","flat","flatMap","at","copyWithin"]) removals.push(["proto", "Array", m]);
for (const m of ["from", "of"]) removals.push(["static", "Array", m]);
for (const m of ["values","entries","fromEntries","assign","hasOwn"]) removals.push(["static", "Object", m]);
for (const m of ["padStart","padEnd","includes","startsWith","endsWith","repeat","codePointAt"]) removals.push(["proto", "String", m]);
for (const m of ["hypot","sign","trunc","cbrt","clz32","imul","log2","log10"]) removals.push(["static", "Math", m]);
for (const m of ["isFinite","isNaN","isInteger"]) removals.push(["static", "Number", m]);
// Symbol itself exists in iOS 9 JavaScriptCore (Safari 9), so it is kept. Removing it makes the
// chair context, which inherits the first context's globals through object spread, fail to iterate
// core-js Map iterators. Map, Set and WeakMap are removed to match the original simulation test.
for (const g of ["globalThis","Map","Set","WeakMap"]) removals.push(["global", g, ""]);

const helpers = "(function () { var shared = Object.getPrototypeOf(Float32Array.prototype); var list = " + JSON.stringify(removals) + ";" +
  " function ownerOf(e) { if (e[0] === 'shared') return shared; if (e[0] === 'sharedctor') return shared.constructor; if (e[0] === 'proto') return this[e[1]] && this[e[1]].prototype;" +
  " if (e[0] === 'static') return this[e[1]]; return this; } return { list: list, ownerOf: ownerOf }; }).call(this)";

const strip = "(function () { var h = " + helpers + "; for (var i = 0; i < h.list.length; i++) { var e = h.list[i];" +
  " if (e[0] === 'global') { try { delete this[e[1]]; } catch (x) {} try { this[e[1]] = undefined; } catch (x) {} continue; }" +
  " var o = h.ownerOf.call(this, e); if (o) { try { delete o[e[2]]; } catch (x) {} } } }).call(this);";

const probe = "(function () { var h = " + helpers + "; var missing = []; for (var i = 0; i < h.list.length; i++) { var e = h.list[i];" +
  " var v = e[0] === 'global' ? this[e[1]] : (h.ownerOf.call(this, e) || {})[e[2]];" +
  " if (typeof v === 'undefined') missing.push(e[0] === 'shared' ? '%TypedArray%.prototype.' + e[2] : e[0] === 'sharedctor' ? '%TypedArray%.' + e[2] : e[1] + (e[0] === 'proto' ? '.prototype.' : '.') + e[2]); }" +
  " return missing.join(','); }).call(this);";

const expose = "this.Map=Map;this.Set=Set;this.WeakMap=WeakMap;this.Symbol=Symbol;this.Array=Array;this.Object=Object;" +
  "this.String=String;this.Math=Math;this.Number=Number;" + TA.map((n) => "this." + n + "=" + n + ";").join("");

const natives = "this.console=console;this.nativeWeather=function(){};this.nativeRead=function(){};this.nativeWrite=function(){};this.nativeLabel=function(){};this.nativeTrack=function(){};this.nativeCollect=function(){};this.nativeSound=function(){};this.nativeReset=function(){};this.nativeStar=function(){};this.nativePuff=function(){};this.nativeFrame=function(){};this.nativePose=function(){};this.nativeFeatures=function(){return [];};";
function strippedContext() {
  const ctx = {};
  vm.createContext(ctx);
  vm.runInContext(natives, ctx);
  vm.runInContext(strip, ctx);
  return ctx;
}

const before = vm.runInContext(probe, strippedContext()).split(",").filter(Boolean);
assert(before.includes("%TypedArray%.prototype.fill"), "strip failed to remove TypedArray fill");

const loadCtx = strippedContext();
try {
  vm.runInContext(source, loadCtx, { filename: "Simulation.js" });
} catch (e) {
  console.error("IOS9 JSC: Simulation.js threw while loading: " + (e && e.message));
  process.exit(1);
}
try { vm.runInContext("simulation.init('Snowflake'); simulation.step(33);", loadCtx); } catch (e) { console.error("IOS9 JSC: Simulation.js threw during boot: " + (e && e.message)); process.exit(1); }
const after = vm.runInContext(probe, loadCtx).split(",").filter(Boolean);

// Run the full scenario; every vm context is stripped before Simulation.js is evaluated.
const origCreate = vm.createContext;
let evaluated = 0;
vm.createContext = function (obj, opts) {
  const ctx = origCreate.call(vm, obj, opts);
  vm.runInContext(strip, ctx);
  return ctx;
};
const origRun = vm.runInContext;
vm.runInContext = function (code, ctx, opts) {
  if (code === source) evaluated++;
  return origRun.call(vm, code, ctx, opts);
};
const simTest = path.resolve(__dirname, "simulation.cjs");
const wrapper = new Module(simTest, module);
wrapper.filename = simTest;
wrapper.paths = Module._nodeModulePaths(path.dirname(simTest));
const scenario = fs.readFileSync(simTest, "utf8").split('fs.readFileSync(art + "Simulation.js", "utf8")').join(JSON.stringify(source));
try {
  wrapper._compile(scenario, simTest);
} catch (e) {
  console.error("IOS9 JSC: scenario failed: " + (e && (e.stack || e.message)));
  process.exit(1);
}
assert(evaluated >= 1, "simulation.cjs did not evaluate Simulation.js through vm.runInContext");
const notRestored = after.filter((x) => before.includes(x));
console.log("IOS9 JSC: stripped " + before.length + " built-ins before load; not restored after load: " +
  (notRestored.length ? notRestored.join(", ") : "none") + "; stripped-context evaluations: " + evaluated);
if (notRestored.length) {
  console.error("IOS9 JSC: polyfills did not restore: " + notRestored.join(", "));
  process.exit(1);
}
console.log("IOS9 JSC: boot, rides, lodge, fishing, Grand Prix, viewer and packets passed without iOS 9-missing built-ins");
