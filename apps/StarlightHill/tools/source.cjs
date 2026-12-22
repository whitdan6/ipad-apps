// Build tools only. Read the owner's supplied sources in place without running Next.
const path = require("node:path"),
  fs = require("node:fs");
const web =
  process.env.VP_DIR || path.join(require("os").homedir(), "Work/christmas-canvas/VisualPlanning");
const sled = path.join(web, "src/lib/sled");
const dependency = (id) => require(path.join(web, "node_modules", id));
const read = (id) => fs.readFileSync(path.join(sled, id + ".ts"), "utf8");
function cut(text, start, end, replacement = "") {
  const i = text.indexOf(start),
    j = end ? text.indexOf(end, i + start.length) : text.length;
  if (i < 0 || j < 0) throw Error("Web source changed near " + start + " ... " + end);
  return text.slice(0, i) + replacement + text.slice(j);
}
async function bundle(source, transforms = {}, browser = false) {
  const result = await dependency("esbuild").build({
    stdin: { contents: source, loader: "ts", resolveDir: sled },
    bundle: true,
    write: false,
    platform: browser ? "browser" : "node",
    format: browser ? "iife" : "cjs",
    target: "es2018",
    treeShaking: true,
    plugins: [
      {
        name: "port",
        setup(build) {
          if (browser)
            build.onResolve({ filter: /^three$/ }, () => ({
              path: path.join(web, "node_modules/three/src/Three.Core.js"),
            }));
          build.onLoad({ filter: /\.ts$/ }, ({ path: file }) => {
            const transform = transforms[path.basename(file, ".ts")];
            if (typeof transform === "function")
              return { contents: transform(fs.readFileSync(file, "utf8")), loader: "ts" };
          });
        },
      },
    ],
  });
  return result.outputFiles[0].text;
}
module.exports = { web, sled, dependency, read, bundle, cut };
