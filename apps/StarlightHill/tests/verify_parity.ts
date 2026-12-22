import fs from "fs";
import path from "path";
import { pathToFileURL } from "url";

const root = process.env.STARLIGHT_REF;
if (!root) {
  throw new Error("Set STARLIGHT_REF to a local VisualPlanning checkout before running the parity check.");
}

const course = await import(pathToFileURL(path.join(root, "src/lib/sled/course.ts")).href);
const protocol = await import(pathToFileURL(path.join(root, "src/lib/sled/multiplayerProtocol.ts")).href);
const { ground, surfaceAt } = course;
const { sanitizePacket } = protocol;

const [groundFile, pktFile] = process.argv.slice(2);
const samples = JSON.parse(fs.readFileSync(groundFile, "utf8"));
let maxErr = 0, surfMatches = 0;
const surfNames = ["powder", "ice", "packed"];
for (const s of samples) {
  const err = Math.abs(ground(s.x, s.d) - s.y);
  if (err > maxErr) maxErr = err;
  if (surfaceAt(s.x, s.d) === surfNames[s.surface]) surfMatches++;
}
console.log("GROUND_PARITY:", samples.length, "points, maxErr=" + maxErr.toExponential(3) + ", surfaceMatches=" + surfMatches + "/" + samples.length);
if (maxErr >= 0.02) throw new Error("ground parity exceeded 0.02: " + maxErr);
if (surfMatches !== samples.length) throw new Error("surfaceAt mismatch: " + surfMatches + "/" + samples.length);
const pkts = JSON.parse(fs.readFileSync(pktFile, "utf8"));
let ok = 0;
for (const p of pkts) {
  if (!sanitizePacket(p)) throw new Error("sanitizePacket rejected: " + JSON.stringify(p));
  ok++;
}
console.log("PACKET_COMPAT:", ok + "/" + pkts.length, "PlayerPackets accepted by VisualPlanning sanitizePacket()");
