// Rasterize the three mountain.ts aurora curtains once, animate on separate
// additive planes. The SGX fragment stage then needs only a texture lookup.
const { createCanvas } = require("@napi-rs/canvas"),
  fs = require("fs");
function smooth(a, b, x) {
  let u = Math.max(0, Math.min(1, (x - a) / (b - a)));
  return u * u * (3 - 2 * u);
}
function texture(name, w, h, fn) {
  const canvas = createCanvas(w, h),
    ctx = canvas.getContext("2d"),
    p = ctx.createImageData(w, h);
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) p.data.set(fn(x / w, y / h), 4 * (y * w + x));
  ctx.putImageData(p, 0, 0);
  fs.writeFileSync(__dirname + "/../Resources/Art/" + name + ".png", canvas.toBuffer("image/png"));
}
texture("flake", 32, 32, (x, y) => [
  255,
  255,
  255,
  255 * (1 - smooth(0.065, 0.5, Math.hypot(x - 0.5, y - 0.5))),
]);
for (let k = 0; k < 3; k++)
  texture("veil" + k, 512, 128, (x, y) => {
    const u = Math.atan(((x - 0.5) * 25) / 11),
      v = (0.5 - y) * 0.44 - 0.06 - 0.046 * Math.sin(u * 7 + k) - 0.017 * Math.cos(u * 17);
    const veil = smooth(-0.016, 0.008, v) * (1 - smooth(0.003, 0.135, v)),
      shimmer = 0.73 + 0.14 * Math.sin(u * 75 + k) + 0.09 * Math.sin(u * 162);
    const mix = Math.max(0, k * 0.31 + 0.18 * Math.sin(u * 9));
    return [
      (0.06 + 0.41 * mix) * 255,
      (0.94 - 0.72 * mix) * 255,
      (0.64 + 0.24 * mix) * 255,
      veil * shimmer * 144,
    ];
  });
// Precompute the mountain.ts sky shader's height-dependent color and fog
// terms at the landscape aspect. UV.y maps to (direction.y + .295) * 1.53.
async function panorama() {
  const { web, dependency } = require("./source.cjs"),
    sharp = dependency("sharp");
  const width = 2048,
    height = 1024;
  const pixels = await sharp(web + "/public/sled/alpenglow.webp")
    .resize(width, height, { fit: "fill" })
    .removeAlpha()
    .raw()
    .toBuffer();
  const mix = (a, b, k) => a + (b - a) * k;
  for (const glacier of [false, true]) {
    const sky = Buffer.alloc(pixels.length);
    for (let y = 0; y < height; y++) {
      const uv = 1 - y / height,
        h = uv / 1.53 - 0.295,
        night = smooth(0.93, 1.08, uv),
        mist = 0.83 * (1 - smooth(0, 0.21, uv)),
        depth = smooth(-0.2, 0.1, h);
      for (let i = y * width * 3; i < (y + 1) * width * 3; i++) {
        const k = i % 3;
        let c = mix(pixels[i], [17, 25, 65][k], night);
        c = mix(c, [196, 201, 222][k], mist);
        if (glacier) c = c * [0.54, 0.89, 1][k] + [3, 18, 33][k];
        sky[i] = Math.min(
          255,
          Math.round(mix((glacier ? [149, 189, 218] : [186, 193, 215])[k], c, depth)),
        );
      }
    }
    await sharp(sky, { raw: { width, height, channels: 3 } })
      .jpeg({ quality: 94 })
      .toFile(__dirname + "/../Resources/Art/" + (glacier ? "Aurora" : "Alpenglow") + ".jpg");
  }
}
panorama().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
