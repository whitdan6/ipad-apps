(function () {
  'use strict';

  var E = window.WhitingEngine;
  var B = window.WhitingBots;
  var V = window.WhitingViews;
  var esc = V.esc;
  var rootEl = document.getElementById('app');

  var isHttpOrigin = (window.location.protocol === 'http:' || window.location.protocol === 'https:');
  var isNativeApp = !isHttpOrigin || /(?:\?|&)native=1(?:&|$)/.test(window.location.search || '');
  var defaultHostUrl = isHttpOrigin ? (window.location.protocol + '//' + window.location.host) : 'http://127.0.0.1:8085';

  function readQueryCode() {
    var q = window.location.search || '';
    var m = q.match(/[?&]code=([A-Za-z0-9]{4})/i);
    return m ? m[1].toUpperCase() : '';
  }

  function applyViewport() {
    var meta = document.querySelector('meta[name="viewport"]');
    var w = window.__wgNativeWidth || window.innerWidth || document.documentElement.clientWidth || 768;
    var h = window.__wgNativeHeight || window.innerHeight || document.documentElement.clientHeight || 0;
    if (meta) {
      meta.setAttribute('content', 'width=' + w + ', initial-scale=1.0, maximum-scale=1.0, user-scalable=no');
    }
    if (document.documentElement) {
      document.documentElement.style.width = '100%';
      document.documentElement.className = (h && w > h) ? 'wg-landscape' : 'wg-portrait';
    }
    if (document.body) {
      document.body.style.width = '100%';
    }
  }

  window.__wgApplyViewport = applyViewport;

  var state = {
    mode: isNativeApp ? 'solo' : 'join',
    selectedGame: 'Flylo',
    botCount: 2,
    localPlayers: [
      { id: 'local-1', name: 'Player 1' },
      { id: 'local-2', name: 'Player 2' }
    ],
    activeLocalPlayerId: 'local-1',
    curtainForPlayerId: null,
    lastTurnKey: '',
    myPlayerId: loadOrCreatePlayerId(),
    myPlayerName: loadPlayerName(),
    hostUrl: defaultHostUrl,
    localSubnetPrefix: '',
    joinIpInput: isNativeApp ? loadSavedHostIp() : window.location.host,
    joinCodeInput: isNativeApp ? '' : readQueryCode(),
    hostInfo: null,
    discoveredHosts: [],
    remoteRooms: [],
    room: null,
    errorMsg: '',
    theme: loadTheme(),
    flyloViewIdx: 0,
    azulViewIdx: 0,
    azulPick: null,
    fwHintTarget: '',
    fwHintColor: 'red',
    fwHintNumber: 1,
    glumSelected: {},
    wasMyTurn: false,
    pollTimer: null,
    discoverTimer: null,
    botTimer: null
  };

  function loadTheme() {
    try {
      var t = window.localStorage.getItem('wg_theme');
      if (t === 'light' || t === 'dark') return t;
    } catch (e) {}
    return 'dark';
  }

  function toggleTheme() {
    state.theme = (state.theme === 'light') ? 'dark' : 'light';
    try { window.localStorage.setItem('wg_theme', state.theme); } catch (e) {}
    applyTheme();
    render();
  }

  function applyTheme() {
    if (document.body) {
      document.body.className = (state.theme === 'light') ? 'light' : '';
    }
  }

  function apiOrigin() {
    if (isHttpOrigin) return window.location.protocol + '//' + window.location.host;
    return 'http://127.0.0.1:8085';
  }

  function joinPageUrl() {
    var ip = (state.hostInfo && state.hostInfo.hostIp) ? state.hostInfo.hostIp : '';
    var port = (state.hostInfo && state.hostInfo.port) ? state.hostInfo.port : 8085;
    var url = ip ? ('http://' + ip + ':' + port + '/') : (apiOrigin() + '/');
    if (state.room && state.room.lobby && state.room.lobby.code) {
      url += '?code=' + encodeURIComponent(state.room.lobby.code);
    }
    return url;
  }

  function renderJoinCard() {
    var url = joinPageUrl();
    var qr = apiOrigin() + '/api/qr.png';
    if (state.room && state.room.lobby && state.room.lobby.code) {
      qr += '?code=' + encodeURIComponent(state.room.lobby.code);
    }
    var html = '<div class="join-card">';
    html += '<img class="join-qr" src="' + esc(qr) + '" width="112" height="112" alt="Scan to join">';
    html += '<div class="join-copy">';
    html += '<p class="join-kicker">PHONES &amp; COMPUTERS — SCAN QR OR OPEN:</p>';
    html += '<p class="join-url">' + esc(url) + '</p>';
    html += '<p class="join-help">Same Wi-Fi or Hotspot. iPads can also use Join Wi-Fi in this app.</p>';
    html += '</div></div>';
    return html;
  }

  function loadOrCreatePlayerId() {
    var key = 'wg_player_id';
    var existing = null;
    try { existing = window.localStorage.getItem(key); } catch (e) {}
    if (existing) return existing;
    var id = 'p-' + Math.floor(Math.random() * 100000000).toString(36) + '-' + (new Date().getTime() % 100000).toString(36);
    try { window.localStorage.setItem(key, id); } catch (e) {}
    return id;
  }

  function loadPlayerName() {
    try {
      var n = window.localStorage.getItem('wg_player_name');
      if (n) return n;
    } catch (e) {}
    return 'iPad Player';
  }

  function savePlayerName(n) {
    state.myPlayerName = n;
    try { window.localStorage.setItem('wg_player_name', n); } catch (e) {}
  }

  function loadSavedHostIp() {
    try {
      var ip = window.localStorage.getItem('wg_host_ip');
      if (ip) return ip;
    } catch (e) {}
    return '';
  }

  function saveHostIp(ip) {
    state.joinIpInput = ip;
    try { window.localStorage.setItem('wg_host_ip', ip); } catch (e) {}
  }

  function normalizeBaseUrl(raw) {
    var s = (raw || '').replace(/^\s+|\s+$/g, '');
    if (!s) return 'http://localhost:8085';
    // Allow typing just the last IP octet (e.g. "217" or ".217")
    if (/^\.?\d{1,3}$/.test(s) && state.localSubnetPrefix) {
      s = state.localSubnetPrefix + s.replace(/^\./, '');
    }
    if (s.indexOf('http://') !== 0 && s.indexOf('https://') !== 0) s = 'http://' + s;
    if (s.indexOf(':', 7) === -1) s = s + ':8085';
    return s;
  }

  function xhrJson(method, url, bodyObj, cb) {
    var req = new XMLHttpRequest();
    req.open(method, url, true);
    req.timeout = 5000;
    if (bodyObj !== null) req.setRequestHeader('Content-Type', 'application/json');
    req.onreadystatechange = function () {
      if (req.readyState !== 4) return;
      if (req.status >= 200 && req.status < 300) {
        try { cb(null, JSON.parse(req.responseText)); } catch (e) { cb('Invalid JSON from server'); }
      } else {
        var msg = 'HTTP ' + req.status;
        try {
          var parsed = JSON.parse(req.responseText);
          if (parsed && parsed.error) msg = parsed.error;
        } catch (e) {}
        cb(msg);
      }
    };
    req.onerror = function () { cb('Could not reach server at ' + url); };
    req.ontimeout = function () { cb('Request timed out'); };
    req.send(bodyObj !== null ? JSON.stringify(bodyObj) : null);
  }

  function activeBaseUrl() {
    return state.mode === 'host' ? state.hostUrl : normalizeBaseUrl(state.joinIpInput);
  }

  function setError(msg) {
    state.errorMsg = msg || '';
    render();
  }

  function isCurrentlyMyTurn(room) {
    if (!room || !room.state || room.lobby.gameStatus !== 'started') return false;
    var s = room.state;
    var myId = state.myPlayerId;
    if (s.type === 'Flylo') {
      if (E.isRoundOverFlylo(s)) return false;
      if (!E.flyloSetupDone(s)) {
        var idx = s.playerIds.indexOf(myId);
        return idx >= 0 && !E.flyloPlayerReady(s.flyloPlayers[idx]);
      }
      return s.playerIds[s.currentPlayerIndex] === myId;
    }
    if (s.type === 'Flixx') {
      if (E.isRoundOverFlixx(s)) return false;
      if (!s.rolled) return s.playerIds[s.currentPlayerIndex] === myId;
      return s.playersSubmittedForRound.indexOf(myId) === -1;
    }
    if (s.type === 'Fireworks') {
      if (E.isRoundOverFireworks(s)) return false;
      if (s.hintForPlayer) return s.hintForPlayer === myId;
      return s.playerIds[s.currentPlayerIndex] === myId;
    }
    if (s.type === 'Glum') {
      if (E.isRoundOverGlum(s)) return false;
      return s.playerIds[s.currentPlayerIndex] === myId;
    }
    if (s.type === 'Azul') {
      if (E.isRoundOverAzul(s)) return false;
      return s.playerIds[s.currentPlayerIndex] === myId;
    }
    return false;
  }

  function notifyMyTurnIfNeeded(newRoom) {
    var myTurn = isCurrentlyMyTurn(newRoom);
    if (myTurn && !state.wasMyTurn) {
      xhrJson('GET', state.hostUrl + '/api/notifyTurn', null, function () {});
    }
    state.wasMyTurn = myTurn;
  }

  function startPolling() {
    stopPolling();
    if (state.mode === 'offline' || !state.room) return;
    state.pollTimer = window.setInterval(function () {
      if (!state.room || state.mode === 'offline') return;
      var code = state.room.lobby.code;
      xhrJson('GET', activeBaseUrl() + '/api/room?code=' + encodeURIComponent(code), null, function (err, res) {
        if (!err && res && res.ok && res.state) {
          if (!state.room || res.state.version !== state.room.version) {
            state.room = res.state;
            state.azulPick = null;
            notifyMyTurnIfNeeded(state.room);
            render();
          }
        }
      });
    }, 650);
  }

  function stopPolling() {
    if (state.pollTimer) {
      window.clearInterval(state.pollTimer);
      state.pollTimer = null;
    }
  }

  function startDiscoveryPolling() {
    stopDiscoveryPolling();
    fetchDiscoveredHosts();
    state.discoverTimer = window.setInterval(function () {
      if (state.mode === 'join' && !state.room) {
        fetchDiscoveredHosts();
      } else {
        stopDiscoveryPolling();
      }
    }, 2000);
  }

  function stopDiscoveryPolling() {
    if (state.discoverTimer) {
      window.clearInterval(state.discoverTimer);
      state.discoverTimer = null;
    }
  }

  function fetchHostInfo() {
    xhrJson('GET', state.hostUrl + '/api/info', null, function (err, res) {
      if (!err && res && res.hostIp) {
        state.hostInfo = res;
        var parts = res.hostIp.split('.');
        if (parts.length === 4) {
          state.localSubnetPrefix = parts[0] + '.' + parts[1] + '.' + parts[2] + '.';
        }
        render();
      }
    });
  }

  function fetchDiscoveredHosts() {
    xhrJson('GET', state.hostUrl + '/api/discover', null, function (err, res) {
      if (!err && res && res.ok) {
        state.discoveredHosts = res.hosts || [];
        render();
      }
    });
  }

  function fetchRemoteRooms() {
    xhrJson('GET', activeBaseUrl() + '/api/rooms', null, function (err, res) {
      if (!err && res && res.ok) {
        state.remoteRooms = res.rooms || [];
        render();
      } else if (err) {
        setError(err);
      }
    });
  }

  function currentActorId() {
    if (state.mode === 'offline') return state.activeLocalPlayerId;
    if (state.mode === 'solo') return 'human-1';
    return state.myPlayerId;
  }

  function getSuggestedLocalPlayerId(room) {
    if (!room || !room.state) return state.localPlayers[0].id;
    var s = room.state;
    if (s.type === 'Flylo') {
      if (!E.flyloSetupDone(s)) {
        var i;
        for (i = 0; i < s.flyloPlayers.length; i++) {
          if (!E.flyloPlayerReady(s.flyloPlayers[i])) return s.playerIds[i];
        }
      }
      return s.playerIds[s.currentPlayerIndex] || s.playerIds[0];
    }
    if (s.type === 'Flixx') {
      if (!s.rolled) return s.playerIds[s.currentPlayerIndex];
      var n = s.playerIds.length, k, idx, pid;
      for (k = 0; k < n; k++) {
        idx = (s.currentPlayerIndex + k) % n;
        pid = s.playerIds[idx];
        if (s.playersSubmittedForRound.indexOf(pid) === -1) return pid;
      }
      return s.playerIds[s.currentPlayerIndex];
    }
    if (s.type === 'Fireworks') {
      return s.hintForPlayer ? s.hintForPlayer : (s.playerIds[s.currentPlayerIndex] || s.playerIds[0]);
    }
    if (s.type === 'Glum') return s.playerIds[s.currentPlayerIndex] || s.playerIds[0];
    if (s.type === 'Azul') return s.playerIds[s.currentPlayerIndex] || s.playerIds[0];
    return s.playerIds[0];
  }

  function checkPrivacyCurtain() {
    if (state.mode !== 'offline' || !state.room || !state.room.state) {
      state.curtainForPlayerId = null;
      return;
    }
    var s = state.room.state;
    if (s.type !== 'Fireworks' && s.type !== 'Glum') {
      state.curtainForPlayerId = null;
      return;
    }
    if ((s.type === 'Fireworks' && E.isRoundOverFireworks(s)) || (s.type === 'Glum' && E.isRoundOverGlum(s))) {
      state.curtainForPlayerId = null;
      return;
    }
    var target = state.activeLocalPlayerId;
    var key = s.type + ':' + s.round + ':' + target + ':' + (s.hintForPlayer || '');
    if (key !== state.lastTurnKey) {
      state.lastTurnKey = key;
      state.curtainForPlayerId = target;
      state.glumSelected = {};
    }
  }

  function createSoloGame() {
    var gt = state.selectedGame;
    var bots = state.botCount;
    if (gt === 'Glum' && bots < 2) bots = 2;
    if (gt === 'Azul' && bots > 3) bots = 3;
    if (bots < 1) bots = 1;
    var humanName = state.myPlayerName || 'You';
    var room = E.createRoom(gt, 'human-1', humanName, {});
    var i;
    for (i = 1; i <= bots; i++) {
      E.joinRoom(room.lobby.code, 'bot-' + i, 'Computer ' + i);
    }
    var res = E.startRoom(room.lobby.code, 'human-1');
    if (!res.ok) { setError(res.error); return; }
    state.room = res.state;
    state.curtainForPlayerId = null;
    state.flyloViewIdx = 0;
    state.azulViewIdx = 0;
    state.azulPick = null;
    setError('');
    scheduleBotTurnIfNeeded();
  }

  function scheduleBotTurnIfNeeded() {
    if (state.botTimer) { window.clearTimeout(state.botTimer); state.botTimer = null; }
    if (state.mode !== 'solo' || !state.room || !state.room.state) return;
    var s = state.room.state;
    if ((s.type === 'Flylo' && E.isRoundOverFlylo(s)) ||
        (s.type === 'Flixx' && E.isRoundOverFlixx(s)) ||
        (s.type === 'Fireworks' && E.isRoundOverFireworks(s)) ||
        (s.type === 'Glum' && E.isRoundOverGlum(s)) ||
        (s.type === 'Azul' && E.isRoundOverAzul(s))) {
      return;
    }
    var botId = getSuggestedLocalPlayerId(state.room);
    if (!B.isBotId(botId)) return;
    state.botTimer = window.setTimeout(function () {
      state.botTimer = null;
      if (state.mode !== 'solo' || !state.room) return;
      var nextPid = getSuggestedLocalPlayerId(state.room);
      if (!B.isBotId(nextPid)) return;
      var ev = B.nextMove(state.room, nextPid);
      if (!ev) return;
      var res = E.applyRoomEvent(state.room.lobby.code, nextPid, ev);
      if (res.ok) {
        state.room = res.state;
        render();
        scheduleBotTurnIfNeeded();
      }
    }, 650);
  }

  function createOfflineGame() {
    var gt = state.selectedGame;
    var minP = (gt === 'Flixx') ? 1 : 2;
    if (state.localPlayers.length < minP) { setError(gt + ' requires at least ' + minP + ' players.'); return; }
    if (gt === 'Azul' && state.localPlayers.length > 4) { setError('Azul is for 2-4 players.'); return; }
    var p0 = state.localPlayers[0];
    var room = E.createRoom(gt, p0.id, p0.name, {});
    var i;
    for (i = 1; i < state.localPlayers.length; i++) {
      E.joinRoom(room.lobby.code, state.localPlayers[i].id, state.localPlayers[i].name);
    }
    var res = E.startRoom(room.lobby.code, p0.id);
    if (!res.ok) { setError(res.error); return; }
    state.room = res.state;
    state.activeLocalPlayerId = getSuggestedLocalPlayerId(state.room);
    state.lastTurnKey = '';
    checkPrivacyCurtain();
    setError('');
  }

  function createWifiGame() {
    xhrJson('POST', state.hostUrl + '/api/room/create', {
      gameType: state.selectedGame,
      playerId: state.myPlayerId,
      playerName: state.myPlayerName || 'Host'
    }, function (err, res) {
      if (err || !res || !res.ok) { setError(err || (res && res.error) || 'Failed to create Wi-Fi room'); return; }
      state.room = res.state;
      state.errorMsg = '';
      state.wasMyTurn = false;
      fetchHostInfo();
      startPolling();
      render();
    });
  }

  function joinWifiRoom(codeOverride, ipOverride) {
    if (ipOverride) saveHostIp(ipOverride);
    var code = (codeOverride || state.joinCodeInput || '').replace(/^\s+|\s+$/g, '').toUpperCase();
    if (code.length !== 4) { setError('Enter a 4-character room code'); return; }
    xhrJson('POST', activeBaseUrl() + '/api/room/join', {
      code: code,
      playerId: state.myPlayerId,
      playerName: state.myPlayerName || 'iPad Player'
    }, function (err, res) {
      if (err || !res || !res.ok) { setError(err || (res && res.error) || 'Could not join room'); return; }
      stopDiscoveryPolling();
      state.room = res.state;
      state.errorMsg = '';
      state.wasMyTurn = false;
      startPolling();
      render();
    });
  }

  function startWifiRoom() {
    if (!state.room) return;
    xhrJson('POST', activeBaseUrl() + '/api/room/start', {
      code: state.room.lobby.code,
      playerId: state.myPlayerId
    }, function (err, res) {
      if (err || !res || !res.ok) { setError(err || (res && res.error) || 'Could not start game'); return; }
      state.room = res.state;
      notifyMyTurnIfNeeded(state.room);
      setError('');
    });
  }

  function sendGameEvent(eventObj, playerIdOverride) {
    if (!state.room) return;
    var pid = playerIdOverride || currentActorId();
    if (state.mode === 'offline' || state.mode === 'solo') {
      var res = E.applyRoomEvent(state.room.lobby.code, pid, eventObj);
      if (!res.ok) { setError(res.error); return; }
      state.room = res.state;
      if (state.mode === 'offline') {
        state.activeLocalPlayerId = getSuggestedLocalPlayerId(state.room);
        checkPrivacyCurtain();
      }
      state.azulPick = null;
      setError('');
      if (state.mode === 'solo') scheduleBotTurnIfNeeded();
    } else {
      xhrJson('POST', activeBaseUrl() + '/api/room/event', {
        code: state.room.lobby.code,
        playerId: pid,
        event: eventObj
      }, function (err, res) {
        if (err || !res || !res.ok) { setError(err || (res && res.error) || 'Move rejected'); return; }
        state.room = res.state;
        state.azulPick = null;
        notifyMyTurnIfNeeded(state.room);
        setError('');
      });
    }
  }

  function triggerNextRound() {
    if (!state.room) return;
    if (state.mode === 'offline' || state.mode === 'solo') {
      var res = E.nextRoundRoom(state.room.lobby.code, currentActorId());
      if (!res.ok) { setError(res.error); return; }
      state.room = res.state;
      if (state.mode === 'offline') {
        state.activeLocalPlayerId = getSuggestedLocalPlayerId(state.room);
        state.lastTurnKey = '';
        checkPrivacyCurtain();
      }
      setError('');
      if (state.mode === 'solo') scheduleBotTurnIfNeeded();
    } else {
      xhrJson('POST', activeBaseUrl() + '/api/room/nextRound', {
        code: state.room.lobby.code,
        playerId: state.myPlayerId
      }, function (err, res) {
        if (err || !res || !res.ok) { setError(err || (res && res.error)); return; }
        state.room = res.state;
        notifyMyTurnIfNeeded(state.room);
        setError('');
      });
    }
  }

  function leaveRoom() {
    stopPolling();
    if (state.botTimer) { window.clearTimeout(state.botTimer); state.botTimer = null; }
    state.room = null;
    state.curtainForPlayerId = null;
    state.lastTurnKey = '';
    state.glumSelected = {};
    state.azulPick = null;
    state.wasMyTurn = false;
    if (state.mode === 'join') startDiscoveryPolling();
    setError('');
  }

  function isRoundOverForState(s) {
    if (!s) return false;
    if (s.type === 'Flylo') return E.isRoundOverFlylo(s);
    if (s.type === 'Flixx') return E.isRoundOverFlixx(s);
    if (s.type === 'Fireworks') return E.isRoundOverFireworks(s);
    if (s.type === 'Glum') return E.isRoundOverGlum(s);
    if (s.type === 'Azul') return E.isRoundOverAzul(s);
    return false;
  }

  function render() {
    window.__wgGameInProgress = Boolean(state.room && state.room.lobby && state.room.lobby.gameStatus === 'started' && !isRoundOverForState(state.room.state));
    applyViewport();
    applyTheme();
    var html = '<div class="shell">';
    var modeLabel = state.mode === 'solo' ? 'vs. Computer (Offline)' : (state.mode === 'offline' ? 'Pass & Play (Offline)' : (state.mode === 'host' ? 'Wi-Fi Host' : 'Wi-Fi Client'));
    html += '<div class="topbar"><div class="topbar-title">Whiting Games</div><div class="topbar-right">';
    html += '<span class="pill pill-accent">' + esc(modeLabel) + '</span>';
    html += '<button class="btn-secondary" style="margin-right:6px;padding:6px 10px;min-height:32px;font-size:13px;" data-action="toggle-theme">' + (state.theme === 'light' ? 'Dark' : 'Light') + '</button>';
    if (state.room) html += '<button class="btn-danger" data-action="leave-room">Leave</button>';
    html += '</div></div>';

    if (state.errorMsg) html += '<div class="error-banner">' + esc(state.errorMsg) + '</div>';

    if (!state.room) {
      html += renderHome();
    } else if (state.room.lobby.gameStatus === 'lobby') {
      html += renderLobby();
    } else if (state.curtainForPlayerId) {
      var name = V.findPlayerName(state.room, state.curtainForPlayerId);
      html += '<div class="curtain"><h2>Pass iPad to ' + esc(name) + '</h2><p class="muted">Keep other players\' cards hidden.</p>';
      html += '<button class="btn-success" style="margin-top:14px;padding:14px 28px;font-size:18px;" data-action="dismiss-curtain">I am ' + esc(name) + ' — Ready</button></div>';
    } else if (state.room.state) {
      var gt = state.room.state.type;
      var actorId = currentActorId();
      if (gt === 'Flylo') html += V.renderFlylo(state, actorId);
      else if (gt === 'Flixx') html += V.renderFlixx(state, actorId);
      else if (gt === 'Fireworks') html += V.renderFireworks(state, actorId);
      else if (gt === 'Glum') html += V.renderGlum(state, actorId);
      else if (gt === 'Azul') html += V.renderAzul(state, actorId);
    }

    html += '</div>';
    rootEl.innerHTML = html;
    bindEvents();
  }

  function renderHome() {
    var html = '';
    if (isNativeApp) {
      html += '<div class="mode-tabs">';
      html += '<button class="' + (state.mode === 'solo' ? '' : 'btn-secondary') + '" data-action="set-mode" data-mode="solo">vs. Computer</button>';
      html += '<button class="' + (state.mode === 'offline' ? '' : 'btn-secondary') + '" data-action="set-mode" data-mode="offline">Pass &amp; Play</button>';
      html += '<button class="' + (state.mode === 'host' ? '' : 'btn-secondary') + '" data-action="set-mode" data-mode="host">Host Wi-Fi</button>';
      html += '<button class="' + (state.mode === 'join' ? '' : 'btn-secondary') + '" data-action="set-mode" data-mode="join">Join Wi-Fi</button></div>';
    }

    if (state.mode === 'host') {
      html += renderJoinCard();
    }

    if (state.mode === 'solo' || state.mode === 'offline' || state.mode === 'host') {
      html += '<div class="panel"><h2>Choose Game</h2><div class="game-grid">';
      var games = [
        { id: 'Flylo', desc: 'Card grid · 2-6 players · Lowest score wins' },
        { id: 'Flixx', desc: 'Dice &amp; rows · 1-6 players · Highest score wins' },
        { id: 'Fireworks', desc: 'Co-op cards · 2-6 players · Build 1-5 stacks' },
        { id: 'Glum', desc: 'Card shedding · 3-8 players · Beat the pile' },
        { id: 'Azul', desc: 'Tile drafting · 2-4 players · Highest score wins' }
      ];
      var i, g;
      for (i = 0; i < games.length; i++) {
        g = games[i];
        html += '<button class="game-tile' + (state.selectedGame === g.id ? ' selected' : '') + '" data-action="select-game" data-game="' + g.id + '">';
        html += '<span class="game-tile-title">' + g.id + '</span><span class="game-tile-desc">' + g.desc + '</span></button>';
      }
      html += '</div></div>';
    }

    if (state.mode === 'solo') {
      var minBots = (state.selectedGame === 'Glum') ? 2 : 1;
      var maxBots = (state.selectedGame === 'Azul') ? 3 : 5;
      var dispBots = state.botCount < minBots ? minBots : state.botCount;
      if (dispBots > maxBots) dispBots = maxBots;
      html += '<div class="panel"><h2>vs. Computer (Offline)</h2><div class="row-inline">';
      html += '<input type="text" id="wifi-name-input" value="' + esc(state.myPlayerName) + '" placeholder="Your name">';
      html += '<span class="pill">Opponents: ' + dispBots + '</span>';
      html += '<button class="btn-secondary" data-action="bot-dec">-</button>';
      html += '<button class="btn-secondary" data-action="bot-inc">+</button>';
      html += '<button class="btn-success" data-action="start-solo">Play ' + esc(state.selectedGame) + '</button></div></div>';
    } else if (state.mode === 'offline') {
      html += '<div class="panel"><h2>Players (Pass &amp; Play)</h2>';
      var p;
      for (p = 0; p < state.localPlayers.length; p++) {
        html += '<div class="row-inline"><input type="text" data-local-player-idx="' + p + '" value="' + esc(state.localPlayers[p].name) + '">';
        if (state.localPlayers.length > 1) html += '<button class="btn-secondary" data-action="remove-local-player" data-idx="' + p + '">Remove</button>';
        html += '</div>';
      }
      html += '<div class="row-inline" style="margin-top:8px;">';
      var maxLocal = (state.selectedGame === 'Azul') ? 4 : 8;
      if (state.localPlayers.length < maxLocal) html += '<button class="btn-secondary" data-action="add-local-player">+ Add Player</button>';
      html += '<button class="btn-success" data-action="start-offline">Start ' + esc(state.selectedGame) + '</button></div></div>';
    } else if (state.mode === 'host') {
      html += '<div class="panel"><h2>Your Host Name</h2><div class="row-inline">';
      html += '<input type="text" id="wifi-name-input" value="' + esc(state.myPlayerName) + '" placeholder="Your name">';
      html += '<button class="btn-success" data-action="create-wifi">Host ' + esc(state.selectedGame) + ' Room</button></div></div>';
    } else {
      if (!isNativeApp) {
        html += '<div class="info-banner">You are joining this iPad. Enter your name, then join the room.</div>';
      }
      html += '<div class="panel"><h2>Your Name</h2><div class="row-inline">';
      html += '<input type="text" id="wifi-name-input" value="' + esc(state.myPlayerName) + '" placeholder="Your name"></div></div>';

      html += '<div class="panel"><h2>Nearby Wi-Fi Games (1-Tap Join)</h2>';
      if (state.discoveredHosts.length === 0) {
        html += '<p class="muted">Scanning Wi-Fi for hosting iPads... (Make sure host tapped "Host Room")</p>';
      } else {
        var h, j;
        for (h = 0; h < state.discoveredHosts.length; h++) {
          var host = state.discoveredHosts[h];
          var rooms = host.rooms || [];
          for (j = 0; j < rooms.length; j++) {
            var drm = rooms[j];
            html += '<button class="btn-success" style="margin:0 8px 8px 0;" data-action="join-discovered" data-ip="' + esc(host.ip) + '" data-code="' + esc(drm.code) + '">';
            html += 'Join ' + esc(drm.gameType) + ' (' + esc(drm.code) + ') · Host ' + esc(host.ip.split('.').pop()) + ' · ' + drm.playerCount + 'p</button>';
          }
        }
      }
      html += '</div>';

      html += '<div class="panel"><h2>Manual Connect (Last IP Number or Full IP)</h2><div class="row-inline">';
      html += '<input type="text" id="join-ip-input" value="' + esc(state.joinIpInput) + '" placeholder="Last number (e.g. 217) or IP">';
      html += '<button class="btn-secondary" data-action="scan-rooms">Find Rooms</button></div><div class="row-inline">';
      html += '<input type="text" id="join-code-input" maxlength="4" value="' + esc(state.joinCodeInput) + '" placeholder="4-letter code">';
      html += '<button class="btn-success" data-action="join-wifi">Join Room</button></div>';
      if (state.remoteRooms.length > 0) {
        html += '<div style="margin-top:10px;"><span class="muted">Rooms on ' + esc(activeBaseUrl()) + ':</span><br>';
        var r;
        for (r = 0; r < state.remoteRooms.length; r++) {
          var rm = state.remoteRooms[r];
          html += '<button class="btn-secondary" style="margin:6px 6px 0 0;" data-action="join-listed-room" data-code="' + esc(rm.code) + '">' + esc(rm.gameType) + ' (' + esc(rm.code) + ' · ' + rm.playerCount + 'p)</button>';
        }
        html += '</div>';
      }
      html += '</div>';
    }
    return html;
  }

  function renderLobby() {
    var lobby = state.room.lobby;
    var isHost = (lobby.adminId === state.myPlayerId);
    var html = '';
    if (state.mode === 'host') {
      html += renderJoinCard();
      html += '<div class="info-banner">Room code <strong>' + esc(lobby.code) + '</strong>. Phones and computers scan the QR or open the address above. Other iPads can use Join Wi-Fi.</div>';
    }
    html += '<div class="panel"><h2>' + esc(lobby.gameType) + ' Lobby · Code: <span class="pill pill-accent">' + esc(lobby.code) + '</span></h2><div style="margin:10px 0;">';
    var i, p;
    for (i = 0; i < lobby.players.length; i++) {
      p = lobby.players[i];
      html += '<span class="player-chip' + (p.id === state.myPlayerId ? ' self' : '') + '">' + esc(p.name) + (p.id === lobby.adminId ? ' (Host)' : '') + '</span>';
    }
    html += '</div>';
    if (isHost) {
      var minP = (lobby.gameType === 'Flixx') ? 1 : 2;
      var maxP = (lobby.gameType === 'Azul') ? 4 : 8;
      var canStart = lobby.players.length >= minP && lobby.players.length <= maxP;
      html += '<button class="btn-success" data-action="start-wifi" ' + (canStart ? '' : 'disabled') + '>Start Game (' + lobby.players.length + ' players)</button>';
      if (lobby.gameType === 'Azul' && lobby.players.length > 4) html += '<p class="muted">Azul is for 2-4 players.</p>';
    } else {
      html += '<p class="muted">Waiting for host to start the game...</p>';
    }
    html += '</div>';
    return html;
  }

  function bindEvents() {
    var nameInput = document.getElementById('wifi-name-input');
    if (nameInput) nameInput.onchange = function () { savePlayerName(nameInput.value); };
    var ipInput = document.getElementById('join-ip-input');
    if (ipInput) ipInput.onchange = function () { saveHostIp(ipInput.value); };
    var codeInput = document.getElementById('join-code-input');
    if (codeInput) codeInput.oninput = function () { state.joinCodeInput = codeInput.value.toUpperCase(); };
    var lpInputs = rootEl.querySelectorAll('input[data-local-player-idx]');
    var i;
    for (i = 0; i < lpInputs.length; i++) {
      (function (inp) {
        inp.onchange = function () {
          var idx = parseInt(inp.getAttribute('data-local-player-idx'), 10);
          if (state.localPlayers[idx]) state.localPlayers[idx].name = inp.value || ('Player ' + (idx + 1));
        };
      })(lpInputs[i]);
    }
    var btns = rootEl.querySelectorAll('button[data-action]');
    for (i = 0; i < btns.length; i++) {
      (function (btn) {
        btn.onclick = function () { handleAction(btn.getAttribute('data-action'), btn); };
      })(btns[i]);
    }
  }

  function handleAction(act, btn) {
    if (act === 'set-mode') {
      state.mode = btn.getAttribute('data-mode');
      state.errorMsg = '';
      if (state.mode === 'host') { stopDiscoveryPolling(); fetchHostInfo(); }
      else if (state.mode === 'join') { fetchHostInfo(); startDiscoveryPolling(); }
      else { stopDiscoveryPolling(); }
      render();
      return;
    }
    if (act === 'select-game') { state.selectedGame = btn.getAttribute('data-game'); render(); return; }
    if (act === 'add-local-player') {
      var addMax = (state.selectedGame === 'Azul') ? 4 : 8;
      if (state.localPlayers.length < addMax) state.localPlayers.push({ id: 'local-' + (state.localPlayers.length + 1) + '-' + Math.floor(Math.random() * 999), name: 'Player ' + (state.localPlayers.length + 1) });
      render();
      return;
    }
    if (act === 'remove-local-player') { state.localPlayers.splice(parseInt(btn.getAttribute('data-idx'), 10), 1); render(); return; }
    if (act === 'bot-dec') { if (state.botCount > 1) state.botCount--; render(); return; }
    if (act === 'bot-inc') { var botMax = (state.selectedGame === 'Azul') ? 3 : 5; if (state.botCount < botMax) state.botCount++; render(); return; }
    if (act === 'start-solo') { var ni0 = document.getElementById('wifi-name-input'); if (ni0) savePlayerName(ni0.value); createSoloGame(); return; }
    if (act === 'start-offline') { createOfflineGame(); return; }
    if (act === 'create-wifi') { var ni = document.getElementById('wifi-name-input'); if (ni) savePlayerName(ni.value); createWifiGame(); return; }
    if (act === 'scan-rooms') { var ii = document.getElementById('join-ip-input'); if (ii) saveHostIp(ii.value); fetchRemoteRooms(); return; }
    if (act === 'join-wifi') { var ii2 = document.getElementById('join-ip-input'); if (ii2) saveHostIp(ii2.value); var ni2 = document.getElementById('wifi-name-input'); if (ni2) savePlayerName(ni2.value); joinWifiRoom(); return; }
    if (act === 'join-listed-room') { joinWifiRoom(btn.getAttribute('data-code')); return; }
    if (act === 'join-discovered') {
      var ni3 = document.getElementById('wifi-name-input');
      if (ni3) savePlayerName(ni3.value);
      joinWifiRoom(btn.getAttribute('data-code'), btn.getAttribute('data-ip'));
      return;
    }
    if (act === 'toggle-theme') { toggleTheme(); return; }
    if (act === 'start-wifi') { startWifiRoom(); return; }
    if (act === 'leave-room') { leaveRoom(); return; }
    if (act === 'azul-view') { state.azulViewIdx = parseInt(btn.getAttribute('data-idx'), 10); render(); return; }
    if (act === 'azul-pick-factory') {
      state.azulPick = { from: 'factory', factoryIndex: parseInt(btn.getAttribute('data-idx'), 10), color: btn.getAttribute('data-color') };
      render();
      return;
    }
    if (act === 'azul-pick-center') {
      state.azulPick = { from: 'center', factoryIndex: -1, color: btn.getAttribute('data-color') };
      render();
      return;
    }
    if (act === 'azul-cancel') { state.azulPick = null; render(); return; }
    if (act === 'azul-place') {
      if (!state.azulPick) return;
      sendGameEvent({
        kind: 'azul_take',
        from: state.azulPick.from,
        factoryIndex: state.azulPick.factoryIndex,
        color: state.azulPick.color,
        line: parseInt(btn.getAttribute('data-line'), 10)
      });
      return;
    }
    if (act === 'dismiss-curtain') { state.curtainForPlayerId = null; render(); return; }
    if (act === 'next-round') { triggerNextRound(); return; }
    if (act === 'switch-local') { state.activeLocalPlayerId = btn.getAttribute('data-pid'); render(); return; }

    if (act === 'flylo-view') {
      state.flyloViewIdx = parseInt(btn.getAttribute('data-idx'), 10);
      if (state.mode === 'offline' && !E.flyloSetupDone(state.room.state)) state.activeLocalPlayerId = state.room.lobby.players[state.flyloViewIdx].id;
      render();
      return;
    }
    if (act === 'flylo-draw') { sendGameEvent({ kind: 'draw', fromDiscard: false }); return; }
    if (act === 'flylo-discard-pile') {
      var fg = state.room.state;
      var fp = fg.flyloPlayers[fg.playerIds.indexOf(currentActorId())];
      if (fp && fp.card && !fp.fromDiscard) sendGameEvent({ kind: 'discard' });
      else sendGameEvent({ kind: 'draw', fromDiscard: true });
      return;
    }
    if (act === 'flylo-card') {
      var cIdx = parseInt(btn.getAttribute('data-idx'), 10);
      var fg2 = state.room.state;
      var fp2 = fg2.flyloPlayers[fg2.playerIds.indexOf(currentActorId())];
      if (!E.flyloSetupDone(fg2) || (fp2 && fp2.discardToFlip)) sendGameEvent({ kind: 'flip', index: cIdx });
      else if (fp2 && fp2.card) sendGameEvent({ kind: 'replace', index: cIdx });
      return;
    }

    if (act === 'flixx-roll') { sendGameEvent({ kind: 'roll' }); return; }
    if (act === 'flixx-penalty') { sendGameEvent({ kind: 'takePenalty' }); return; }
    if (act === 'flixx-pass') { sendGameEvent({ kind: 'pass' }); return; }
    if (act === 'flixx-mark') { sendGameEvent({ kind: 'takeRoll', color: btn.getAttribute('data-color'), index: parseInt(btn.getAttribute('data-num'), 10) }); return; }

    if (act === 'fw-saw-hint') { sendGameEvent({ kind: 'fw_sawHint' }); return; }
    if (act === 'fw-hint-target') { state.fwHintTarget = btn.getAttribute('data-pid'); render(); return; }
    if (act === 'fw-hint-color') { state.fwHintColor = btn.getAttribute('data-color'); render(); return; }
    if (act === 'fw-hint-num') { state.fwHintNumber = parseInt(btn.getAttribute('data-num'), 10); render(); return; }
    if (act === 'fw-send-color-hint') { sendGameEvent({ kind: 'fw_infoColor', color: state.fwHintColor, hintFor: state.fwHintTarget }); return; }
    if (act === 'fw-send-num-hint') { sendGameEvent({ kind: 'fw_infoNumber', number: state.fwHintNumber, hintFor: state.fwHintTarget }); return; }
    if (act === 'fw-play') { sendGameEvent({ kind: 'fw_play', cardIndex: parseInt(btn.getAttribute('data-idx'), 10) }); return; }
    if (act === 'fw-discard') { sendGameEvent({ kind: 'fw_discard', cardIndex: parseInt(btn.getAttribute('data-idx'), 10) }); return; }

    if (act === 'glum-toggle') { var gIdx = parseInt(btn.getAttribute('data-idx'), 10); state.glumSelected[gIdx] = !state.glumSelected[gIdx]; render(); return; }
    if (act === 'glum-pass') { sendGameEvent({ kind: 'glum_pass' }); return; }
    if (act === 'glum-play') {
      var gs = state.room.state;
      var gp = gs.glumPlayers[gs.playerIds.indexOf(currentActorId())];
      var sorted = V.glumSortedHand(gp.deck);
      var cards = [], k;
      for (k in state.glumSelected) if (state.glumSelected.hasOwnProperty(k) && state.glumSelected[k]) cards.push(sorted[parseInt(k, 10)]);
      state.glumSelected = {};
      sendGameEvent({ kind: 'glum_playSet', glumSet: { cards: cards, declaredValue: null } });
      return;
    }
  }

  if (window.addEventListener) {
    window.addEventListener('resize', applyViewport, false);
    window.addEventListener('orientationchange', function () {
      window.setTimeout(applyViewport, 250);
    }, false);
  } else if (window.attachEvent) {
    window.attachEvent('onresize', applyViewport);
  }

  fetchHostInfo();
  if (!isNativeApp) {
    fetchRemoteRooms();
  }
  render();
})();
