// Rasterize the supplied vector and CSS artwork at iPad mini scale. Touch
// targets are native UIKit controls, including the carousel and costume row.
const { web, dependency } = require("./source.cjs"),
  fs = require("fs"),
  path = require("path");
const out = path.join(__dirname, "../Resources/Art");
(async () => {
  const bundle = await dependency("esbuild").build({
    absWorkingDir: web,
    stdin: {
      resolveDir: web,
      loader: "tsx",
      contents: `
 import "./src/app/globals.css";import "./src/app/sled/sled.css";
 import {createRoot} from 'react-dom/client';import {flushSync} from 'react-dom';
 import {Lodge,CostumePicker} from './src/app/sled/Lodge';
 import {ids} from './src/lib/sled/rides';import {costumeIds} from './src/lib/sled/costumes';
 import {RaceTrail} from './src/app/sled/RaceHud';
 import {Chart} from './src/app/sled/TrailMap';import {HillIcon} from './src/app/sled/HillIcon';
 const root=createRoot(document.body);
 window.show=(i,c,icon)=>flushSync(()=>root.render(<main className='hill picker'>
 {i===7?<svg id='course' width='332' height='376' viewBox='0 0 166 188'><RaceTrail track={c?'summit':'classic'} returning={c<2}/></svg>:icon?<div id='glyph' style={{color:"white"}}><HillIcon name={icon} size={22}/></div>:i===6?<svg width='400' height='352' viewBox='0 0 200 176'><Chart selected={['summit','aurora','park','cruiser','pines','glacier','village'][c]}/></svg>:
 <Lodge ready ride={ids[i]}><CostumePicker ready costume={costumeIds[c]}/>
 <button className='hillDrop'><HillIcon name='sparkle' size={15}/>Drop In<HillIcon name='sparkle' size={15}/></button>
 <div className='hillLiveLinks'><button className="raceEntry"><HillIcon name="flag" size={17}/>Race Mountain</button>
 <button className="watchEntry"><HillIcon name="tv" size={18}/>Watch Live</button></div>
 <div className="hillLinks"><button><HillIcon name='map' size={18}/><span id='trail'>Summit Peak</span></button><button><HillIcon name="tune" size={18}/>Run setup</button></div>
 </Lodge>}</main>));
 `,
    },
    alias: { "@": web + "/src" },
    bundle: true,
    write: false,
    outfile: "ui.js",
    jsx: "automatic",
    external: ["/*.svg", "/sled/*.webp"],
    define: { "process.env.NODE_ENV": '"production"' },
  });
  const server = require("http")
    .createServer((q, r) => {
      const a = q.url.slice(1);
      if (!a)
        return r.end(
          '<!DOCTYPE html><meta charset="utf-8"><link rel=stylesheet href="ui.css"><body><script src="ui.js"></script>',
        );
      r.setHeader(
        "Content-Type",
        { svg: "image/svg+xml", webp: "image/webp", css: "text/css", js: "application/javascript" }[
          a.split(".").pop()
        ] || "text/plain",
      );
      if (["sled/rides.webp", "paper.svg", "holly.svg", "wash.svg"].includes(a))
        return r.end(fs.readFileSync(web + "/public/" + a));
      r.end(bundle.outputFiles.find((o) => path.basename(o.path) === a)?.contents);
    })
    .listen(0, "127.0.0.1");
  const browser = await require("playwright-core").chromium.launch({ channel: "chrome" });
  try {
    const page = await browser.newPage({ viewport: { width: 1024, height: 768 }, hasTouch: true });
    await page.goto("http://127.0.0.1:" + server.address().port);
    await page.addStyleTag({
      content:
        "body,.hill{background:transparent!important}*{transition:none!important;animation:none!important}#trail{visibility:hidden}#glyph{width:22px;height:22px}",
    });
    async function capture(i, c, icon, name, clip) {
      await page.evaluate((args) => show(...args), [i, c, icon]);
      await page.evaluate(() => document.fonts.ready);
      await page.screenshot({ path: out + "/" + name + ".png", clip, omitBackground: true });
    }
    for (let i = 0; i < 6; i++) {
      await capture(i, 0, null, "card" + i, { x: 550, y: 122, width: 436, height: 530 });
      await capture(0, i, null, "suits" + i, { x: 598, y: 382, width: 340, height: 62 });
    }
    for (let c = 0; c < 7; c++)
      await capture(6, c, null, "map" + c, { x: 0, y: 0, width: 400, height: 352 });
    await page.addStyleTag({ content: "#course{position:absolute;top:0;left:0}" });
    // Classic, the Hollow Summit, and its last lap without the flight home.
    for (let c = 0; c < 3; c++)
      await capture(7, c, null, "map" + (7 + c), { x: 0, y: 0, width: 332, height: 376 });
    for (const glyph of "trophy book menu sound mute brake drift tuck jump flip spin grab swap lean push bounce wheel boost skip rope flag cocoa fish peak snowball shield turbo slick pulse".split(
      " ",
    ))
      await capture(0, 0, glyph, "icon-" + glyph, { x: 0, y: 0, width: 22, height: 22 });
  } finally {
    await browser.close();
    server.close();
  }
})().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
