// Games shelf for the iPad. Each game runs in the browser; this just serves it.
//   /         -> game picker
//   /hole     -> black hole
//   /dragon   -> baby dragon
//   /unicorn  -> unicorn roundup

const http = require('http');
const fs = require('fs');
const os = require('os');
const path = require('path');

const PORT = process.env.PORT || 8084;
const PUBLIC = path.join(__dirname, 'public');
const server = http.createServer((req, res) => {
  if (req.method !== 'GET') {
    res.writeHead(404);
    return res.end('not found');
  }
  const urlPath = decodeURIComponent(req.url.split('?')[0]);
  const base = urlPath === '/' ? 'index' : path.basename(urlPath).replace(/\.html$/i, '');
  if (!/^[a-z0-9_-]+$/i.test(base)) {
    res.writeHead(404);
    return res.end('not found');
  }
  const file = base + '.html';
  fs.readFile(path.join(PUBLIC, file), (err, data) => {
    if (err) {
      res.writeHead(500);
      return res.end('missing page');
    }
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-cache' });
    res.end(data);
  });
});

server.listen(PORT, '0.0.0.0', () => {
  const ips = Object.values(os.networkInterfaces())
    .flat()
    .filter((i) => i && i.family === 'IPv4' && !i.internal)
    .map((i) => i.address);
  console.log(`\nGames preview: http://localhost:${PORT}/`);
  for (const ip of ips) console.log(`iPad games:    http://${ip}:${PORT}/`);
  console.log('');
});
