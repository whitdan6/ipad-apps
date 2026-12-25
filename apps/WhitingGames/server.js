var http = require('http');
var fs = require('fs');
var os = require('os');
var path = require('path');
var child = require('child_process');
var E = require('./web/engine.js');

var PORT = process.env.PORT || 8085;
var WEB = path.join(__dirname, 'web');
var MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8'
};

function makeQrPng(text) {
  var src = path.join(__dirname, 'tools', 'make_qr_png.m');
  var bin = path.join(__dirname, 'tools', 'make_qr_png');
  try {
    if (!fs.existsSync(bin) || fs.statSync(bin).mtime < fs.statSync(src).mtime) {
      child.execFileSync('clang', ['-fobjc-arc', '-framework', 'Foundation', '-framework', 'AppKit', '-framework', 'CoreImage', '-framework', 'CoreGraphics', '-o', bin, src]);
    }
    return child.execFileSync(bin, [text], { encoding: null, maxBuffer: 1024 * 1024 });
  } catch (e) {
    return null;
  }
}

function getLanIp() {
  var ifaces = os.networkInterfaces();
  var k, i, list;
  for (k in ifaces) {
    list = ifaces[k];
    for (i = 0; i < list.length; i++) {
      if (list[i] && list[i].family === 'IPv4' && !list[i].internal) return list[i].address;
    }
  }
  return '127.0.0.1';
}

function sendJson(res, status, obj) {
  var body = JSON.stringify(obj);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Cache-Control': 'no-cache'
  });
  res.end(body);
}

var server = http.createServer(function (req, res) {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, { 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Headers': 'Content-Type' });
    return res.end();
  }
  var urlPath = req.url.split('?')[0];
  if (req.method === 'GET' && urlPath === '/api/info') {
    var ip = getLanIp();
    return sendJson(res, 200, { hostIp: ip, port: PORT, joinUrl: 'http://' + ip + ':' + PORT + '/' });
  }
  if (req.method === 'GET' && urlPath === '/api/qr.png') {
    var q = req.url.split('?')[1] || '';
    var cm = q.match(/code=([A-Za-z0-9]{4})/);
    var join = 'http://' + getLanIp() + ':' + PORT + '/';
    if (cm) join += '?code=' + cm[1].toUpperCase();
    var png = makeQrPng(join);
    if (!png) { res.writeHead(500); return res.end('QR unavailable'); }
    res.writeHead(200, { 'Content-Type': 'image/png', 'Cache-Control': 'no-cache' });
    return res.end(png);
  }
  if (req.method === 'GET' && urlPath === '/api/rooms') {
    return sendJson(res, 200, { ok: true, rooms: E.listRooms() });
  }
  if (req.method === 'GET' && urlPath === '/api/room') {
    var q = req.url.split('?')[1] || '';
    var m = q.match(/code=([A-Za-z0-9]+)/);
    var code = m ? m[1].toUpperCase() : '';
    var r = E.getRoom(code);
    return sendJson(res, r ? 200 : 404, r ? { ok: true, state: r } : { ok: false, error: 'Room not found' });
  }
  if (req.method === 'POST' && urlPath.indexOf('/api/room/') === 0) {
    var chunks = [];
    req.on('data', function (c) { chunks.push(c); });
    req.on('end', function () {
      var bodyStr = Buffer.concat(chunks).toString('utf8');
      var outStr;
      try {
        if (urlPath === '/api/room/create') outStr = E.rpcCreateRoom(bodyStr);
        else if (urlPath === '/api/room/join') outStr = E.rpcJoinRoom(bodyStr);
        else if (urlPath === '/api/room/start') outStr = E.rpcStartRoom(bodyStr);
        else if (urlPath === '/api/room/event') outStr = E.rpcApplyEvent(bodyStr);
        else if (urlPath === '/api/room/nextRound') outStr = E.rpcNextRound(bodyStr);
        else return sendJson(res, 404, { ok: false, error: 'Not found' });
        var parsed = JSON.parse(outStr);
        return sendJson(res, parsed.ok ? 200 : 400, parsed);
      } catch (e) {
        return sendJson(res, 400, { ok: false, error: String(e) });
      }
    });
    return;
  }
  if (req.method !== 'GET') { res.writeHead(404); return res.end('not found'); }
  var rel = (urlPath === '/') ? 'index.html' : urlPath.replace(/^\/+/, '');
  var fp = path.join(WEB, rel);
  if (fp.indexOf(WEB) !== 0) { res.writeHead(403); return res.end('forbidden'); }
  fs.readFile(fp, function (err, data) {
    if (err) { res.writeHead(404); return res.end('not found'); }
    var ext = path.extname(fp);
    res.writeHead(200, { 'Content-Type': MIME[ext] || 'application/octet-stream', 'Cache-Control': 'no-cache' });
    res.end(data);
  });
});

server.listen(PORT, '0.0.0.0', function () {
  console.log('WhitingGames server running at http://' + getLanIp() + ':' + PORT + '/');
});
