// Check every mesh, including cells the camera smoke test never visits.
const fs = require("node:fs"),
  assert = require("node:assert/strict"),
  zlib = require("node:zlib");
const art = __dirname + "/../Resources/Art/";
const index = fs.readFileSync(art + "Mountain.idx");
const file = fs.openSync(art + "Mountain.bin", "r");
const length = fs.fstatSync(file).size;
const joints = new Set(),
  textures = new Set();
assert.equal(index.length % 56, 0);
for (let offset = 0; offset < index.length; offset += 56) {
  const [pos, len, n, k, kind, joint, tex, flags] = Array.from({ length: 8 }, (_, j) =>
    index.readUInt32LE(offset + j * 4),
  );
  assert(n > 0 && n < 65536 && k > 0 && k <= 1500000 && k % 3 === 0);
  assert(pos + len <= length && len < 8000000);
  assert((flags & 7) <= 4 && kind < 200 && joint < 64);
  if (kind) {
    const key = kind * 1000 + joint;
    assert(!joints.has(key), "duplicate joint " + key);
    joints.add(key);
  }
  if (tex) textures.add(tex);
  const bytes = Buffer.allocUnsafe(len);
  assert.equal(fs.readSync(file, bytes, 0, len, pos), len);
  const raw = zlib.inflateSync(bytes);
  assert.equal(raw.length, n * 24 + k * 2);
  for (let at = n * 24; at < raw.length; at += 2)
    if (raw.readUInt16LE(at) >= n) throw Error("invalid index at " + pos);
  for (let at = 0; at < n * 24; at += 4)
    if (at % 24 !== 12 && !Number.isFinite(raw.readFloatLE(at))) throw Error("invalid vertex at " + pos);
}
fs.closeSync(file);
for (const tex of textures) assert(fs.existsSync(art + "t" + tex + ".png") || fs.existsSync(art + "t" + tex + ".jpg"));
for (let i = 0; i < 6; i++)
  for (const name of ["card", "suits"]) assert(fs.existsSync(art + name + i + ".png"));
console.log(
  "ART:",
  index.length / 56,
  "batches,",
  joints.size,
  "moving joints,",
  textures.size,
  "textures verified",
);
