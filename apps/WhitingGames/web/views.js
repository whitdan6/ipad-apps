(function (root) {
  'use strict';

  var E = root.WhitingEngine;

  function esc(str) {
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }

  function findPlayerName(room, pid) {
    if (!room) return pid;
    var i, ps = room.lobby.players;
    for (i = 0; i < ps.length; i++) {
      if (ps[i].id === pid) return ps[i].name;
    }
    return pid;
  }

  function flyloColorClass(num) {
    if (num === 'm2' || num === 'm1') return 'flylo-dark-blue';
    if (num === 'z') return 'flylo-green';
    var v = E.FLYLO_VALUES[num];
    if (v >= 1 && v <= 4) return 'flylo-light-blue';
    if (v >= 5 && v <= 8) return 'flylo-yellow';
    return 'flylo-red';
  }

  function renderFlylo(state, actorId) {
    var g = state.room.state;
    var lobby = state.room.lobby;
    var ownIdx = g.playerIds.indexOf(actorId);
    var ownPlayer = ownIdx >= 0 ? g.flyloPlayers[ownIdx] : null;
    var curPid = g.playerIds[g.currentPlayerIndex];
    var setupDone = E.flyloSetupDone(g);
    var roundOver = E.isRoundOverFlylo(g);
    var gameOver = E.isGameOverFlylo(g, lobby.config);
    var topDiscard = g.discardPile.cards.length > 0 ? g.discardPile.cards[g.discardPile.cards.length - 1] : null;

    var html = '<div class="panel">';
    html += '<div class="row-inline">';
    html += '<span class="pill">Flylo · Round ' + g.round + '</span>';
    html += '<span class="pill pill-accent">Turn: ' + esc(findPlayerName(state.room, curPid)) + '</span>';
    if (state.mode === 'offline' && !setupDone) {
      html += '<span class="pill">Active Setup: ' + esc(findPlayerName(state.room, actorId)) + '</span>';
    }
    html += '</div>';

    html += '<div class="flylo-piles">';
    html += '<div class="pile-box"><span class="pile-label">Draw (' + g.drawPile.cards.length + ')</span>';
    var canDraw = !roundOver && setupDone && curPid === actorId && ownPlayer && !ownPlayer.card && !ownPlayer.discardToFlip;
    html += '<button class="flylo-card face-down" data-action="flylo-draw" ' + (canDraw ? '' : 'disabled') + '>?</button></div>';

    html += '<div class="pile-box"><span class="pile-label">' + (ownPlayer && ownPlayer.card && !ownPlayer.fromDiscard ? 'Tap to Discard' : 'Discard') + '</span>';
    if (topDiscard) {
      var canDiscardAction = !roundOver && setupDone && curPid === actorId && ownPlayer && !ownPlayer.discardToFlip && (!ownPlayer.card || !ownPlayer.fromDiscard);
      html += '<button class="flylo-card ' + flyloColorClass(topDiscard.number) + '" data-action="flylo-discard-pile" ' + (canDiscardAction ? '' : 'disabled') + '>' + E.FLYLO_VALUES[topDiscard.number] + '</button>';
    } else {
      html += '<div class="flylo-card face-down">--</div>';
    }
    html += '</div>';

    if (ownPlayer && ownPlayer.card) {
      html += '<div class="pile-box"><span class="pile-label">Held Card</span>';
      html += '<div class="flylo-card ' + flyloColorClass(ownPlayer.card.number) + '">' + E.FLYLO_VALUES[ownPlayer.card.number] + '</div></div>';
    }
    html += '</div>';

    var help = 'Flip 2 cards to start';
    if (gameOver) help = 'Game Over!';
    else if (roundOver) help = 'Round Over!';
    else if (setupDone) {
      if (ownPlayer && ownPlayer.discardToFlip) help = 'Tap a face-down card to flip it';
      else if (ownPlayer && ownPlayer.card) help = 'Tap any card in your grid to replace it, or tap Discard';
      else if (curPid === actorId) help = 'Draw from Draw or Discard pile';
      else help = 'Waiting for ' + esc(findPlayerName(state.room, curPid)) + '...';
    }
    html += '<p style="text-align:center;font-weight:600;margin:6px 0 0 0;">' + help + '</p>';
    html += '</div>';

    var i;
    if (roundOver) {
      html += '<div class="panel"><h3>' + (gameOver ? 'Game Over!' : 'Round ' + g.round + ' Complete') + '</h3>';
      for (i = 0; i < lobby.players.length; i++) {
        var fp = g.flyloPlayers[i];
        html += '<div class="player-chip">' + esc(lobby.players[i].name) + ': Round ' + E.flyloVisibleTotal(fp.deck.cards) + ' · Total ' + fp.currentScore + '</div>';
      }
      if (!gameOver) {
        html += '<div style="margin-top:8px;"><button class="btn-success" data-action="next-round">Next Round</button></div>';
      }
      html += '</div>';
    }

    var viewIdx = state.mode === 'offline' ? ownIdx : (state.flyloViewIdx % lobby.players.length);
    if (viewIdx < 0) viewIdx = 0;
    var viewedPlayer = lobby.players[viewIdx];
    var viewedFp = g.flyloPlayers[viewIdx];
    var isSelf = (viewedPlayer.id === actorId);

    html += '<div class="panel"><div class="row-inline">';
    for (i = 0; i < lobby.players.length; i++) {
      var p = lobby.players[i];
      html += '<button class="' + (i === viewIdx ? '' : 'btn-secondary') + '" data-action="flylo-view" data-idx="' + i + '">' + esc(p.name) + ' (' + g.flyloPlayers[i].currentScore + ')</button>';
    }
    html += '</div><table class="flylo-table"><tbody>';
    var colIdx, rowIdx, cardIdx;
    var numCols = Math.ceil(viewedFp.deck.cards.length / 3);
    for (rowIdx = 0; rowIdx < 3; rowIdx++) {
      html += '<tr>';
      for (colIdx = 0; colIdx < numCols; colIdx++) {
        cardIdx = colIdx * 3 + rowIdx;
        html += '<td>';
        if (cardIdx < viewedFp.deck.cards.length) {
          var c = viewedFp.deck.cards[cardIdx];
          var label = c.flipped ? E.FLYLO_VALUES[c.number] : '?';
          var cCls = 'flylo-card ' + (c.flipped ? flyloColorClass(c.number) : 'face-down');
          if (isSelf && !roundOver) {
            html += '<button class="' + cCls + '" data-action="flylo-card" data-idx="' + cardIdx + '">' + label + '</button>';
          } else {
            html += '<div class="' + cCls + '">' + label + '</div>';
          }
        }
        html += '</td>';
      }
      html += '</tr>';
    }
    html += '</tbody></table></div>';
    return html;
  }

  var FLIXX_HEX = { red: '#c62828', yellow: '#f9a825', green: '#2e7d32', blue: '#0288d1', purple: '#7b1fa2' };

  function renderFlixx(state, actorId) {
    var g = state.room.state;
    var lobby = state.room.lobby;
    var curPid = g.playerIds[g.currentPlayerIndex];
    var isCurrent = (actorId === curPid);
    var gameOver = E.isRoundOverFlixx(g);
    var roll = g.currentRoll;
    var wSum = roll.white1.value + roll.white2.value;

    var html = '<div class="panel"><div class="row-inline">';
    html += '<span class="pill">Flixx</span>';
    html += '<span class="pill pill-accent">Roller: ' + esc(findPlayerName(state.room, curPid)) + '</span>';
    if (state.mode === 'offline') {
      html += '<span class="pill">Acting: ' + esc(findPlayerName(state.room, actorId)) + '</span>';
    }
    html += '<span class="pill">White Sum: ' + wSum + '</span></div>';

    html += '<div class="dice-row"><span class="die die-white">' + roll.white1.value + '</span><span class="die die-white">' + roll.white2.value + '</span>';
    var ci;
    for (ci = 0; ci < E.FLIXX_COLORS.length; ci++) {
      var col = E.FLIXX_COLORS[ci];
      html += '<span class="die die-' + col + '">' + roll.coloredRolls[col].value + '</span>';
    }
    html += '</div><div class="row-inline">';
    html += '<button data-action="flixx-roll" ' + (!isCurrent || g.rolled || gameOver ? 'disabled' : '') + '>Roll Dice</button>';
    html += '<button class="btn-danger" data-action="flixx-penalty" ' + (!isCurrent || !g.rolled || gameOver ? 'disabled' : '') + '>Take Penalty (-5)</button>';
    var alreadyPassed = g.playersSubmittedForRound.indexOf(actorId) !== -1;
    html += '<button class="btn-success" data-action="flixx-pass" ' + (!g.rolled || alreadyPassed || gameOver ? 'disabled' : '') + '>Done / Pass</button>';
    html += '</div>';

    var pi;
    if (state.mode === 'offline' && lobby.players.length > 1) {
      html += '<div class="row-inline">';
      for (pi = 0; pi < lobby.players.length; pi++) {
        var lp = lobby.players[pi];
        var passed = g.playersSubmittedForRound.indexOf(lp.id) !== -1;
        html += '<button class="' + (lp.id === actorId ? '' : 'btn-secondary') + '" data-action="switch-local" data-pid="' + esc(lp.id) + '">' + esc(lp.name) + (passed ? ' ✓' : '') + '</button>';
      }
      html += '</div>';
    }
    html += '</div>';

    html += '<div class="panel">';
    for (pi = 0; pi < lobby.players.length; pi++) {
      var p = lobby.players[pi];
      var fp = g.flixxPlayers[p.id];
      html += '<span class="player-chip' + (p.id === actorId ? ' self' : '') + '">' + esc(p.name) + ': ' + E.flixxPlayerScore(fp) + ' pts (Pen: ' + fp.card.numPenalties + '/4)</span>';
    }
    if (gameOver) html += '<p style="font-weight:700;color:#fbbf24;margin:8px 0 0 0;">Game Over!</p>';
    html += '</div>';

    var ownFp = g.flixxPlayers[actorId];
    if (ownFp) {
      html += '<div class="panel"><h3>' + esc(findPlayerName(state.room, actorId)) + '\'s Card</h3><div class="flixx-table-wrap"><table class="flixx-table"><tbody>';
      for (ci = 0; ci < E.FLIXX_COLORS.length; ci++) {
        var c = E.FLIXX_COLORS[ci];
        var row = ownFp.card.rows[c];
        html += '<tr><th class="flixx-row-label" style="background:' + FLIXX_HEX[c] + ';">' + (row.locked ? '🔒 ' : '') + c.toUpperCase() + '</th>';
        var ri;
        for (ri = 0; ri < 11; ri++) {
          var numVal = E.FLIXX_LOW_TO_HIGH[c] ? (ri + 2) : (12 - ri);
          var marked = row.row[ri];
          var canClick = g.rolled && !gameOver && !row.locked && !marked && E.flixxCanMoveRow(row, ri);
          html += '<td><button class="flixx-cell' + (marked ? ' marked' : '') + '" data-action="flixx-mark" data-color="' + c + '" data-num="' + numVal + '" ' + (canClick ? '' : 'disabled') + '>' + (marked ? 'X' : numVal) + '</button></td>';
        }
        html += '</tr>';
      }
      html += '</tbody></table></div></div>';
    }
    return html;
  }

  var FW_HEX = { red: '#c62828', green: '#2e7d32', blue: '#0288d1', white: '#cbd5e1', yellow: '#f9a825' };
  var FW_TXT = { red: '#fff', green: '#fff', blue: '#fff', white: '#0f172a', yellow: '#111' };

  function renderFireworks(state, actorId) {
    var g = state.room.state;
    var lobby = state.room.lobby;
    var ownIdx = g.playerIds.indexOf(actorId);
    var curPid = g.currentPlayerIndex >= 0 ? g.playerIds[g.currentPlayerIndex] : '';
    var isMyTurn = (curPid === actorId);
    var isHintPending = (g.hintForPlayer !== null);
    var isHintForMe = (g.hintForPlayer === actorId);
    var gameOver = E.isRoundOverFireworks(g);
    var score = E.fwScore(g);

    var html = '<div class="panel"><div class="row-inline">';
    html += '<span class="pill">Fireworks · Score ' + score + '/25</span>';
    html += '<span class="pill">Deck: ' + g.drawPile.cards.length + '</span>';
    html += '<span class="pill">Clocks: ' + g.numClocks + '/8</span>';
    html += '<span class="pill">Fuses: ' + g.numFuses + '/3</span></div>';

    html += '<div class="fw-board">';
    var ci;
    for (ci = 0; ci < E.FW_COLORS.length; ci++) {
      var col = E.FW_COLORS[ci];
      html += '<div class="fw-col" style="background:' + FW_HEX[col] + ';color:' + FW_TXT[col] + ';"><div>' + col.toUpperCase() + '</div><div class="fw-col-val">' + (g.fireworks[col] || 0) + '</div></div>';
    }
    html += '</div>';

    if (gameOver) {
      html += '<div class="info-banner">' + (g.numFuses <= 0 ? 'Boom! Out of fuses.' : 'Game Complete!') + ' Final Score: ' + score + ' / 25</div>';
    } else if (isHintPending) {
      if (isHintForMe) {
        var hText = g.showColor ? ('Color: ' + g.showColor.toUpperCase()) : ('Number: ' + g.showNumber);
        html += '<div class="info-banner">Hint for you: <strong>' + hText + '</strong> <button class="btn-success" style="margin-left:10px;" data-action="fw-saw-hint">Acknowledge</button></div>';
      } else {
        html += '<p class="muted">Waiting for ' + esc(findPlayerName(state.room, g.hintForPlayer)) + ' to acknowledge hint...</p>';
      }
    } else {
      html += '<p style="font-weight:600;margin:6px 0 0 0;">' + (isMyTurn ? 'Your turn: Play, Discard, or Give a Hint' : ('Waiting for ' + esc(findPlayerName(state.room, curPid)))) + '</p>';
    }
    html += '</div>';

    var i, p;
    if (isMyTurn && !isHintPending && !gameOver) {
      html += '<div class="panel"><h3>Give Hint (' + g.numClocks + ' clocks)</h3><div class="row-inline">';
      for (i = 0; i < lobby.players.length; i++) {
        p = lobby.players[i];
        if (p.id === actorId) continue;
        html += '<button class="' + (state.fwHintTarget === p.id ? '' : 'btn-secondary') + '" data-action="fw-hint-target" data-pid="' + esc(p.id) + '">' + esc(p.name) + '</button>';
      }
      html += '</div><div class="row-inline">';
      for (ci = 0; ci < E.FW_COLORS.length; ci++) {
        var c = E.FW_COLORS[ci];
        html += '<button class="' + (state.fwHintColor === c ? '' : 'btn-secondary') + '" data-action="fw-hint-color" data-color="' + c + '">' + c + '</button>';
      }
      html += '<button class="btn-success" data-action="fw-send-color-hint" ' + (!state.fwHintTarget || g.numClocks <= 0 ? 'disabled' : '') + '>Hint Color</button>';
      html += '</div><div class="row-inline">';
      var n;
      for (n = 1; n <= 5; n++) {
        html += '<button class="' + (state.fwHintNumber === n ? '' : 'btn-secondary') + '" data-action="fw-hint-num" data-num="' + n + '">' + n + '</button>';
      }
      html += '<button class="btn-success" data-action="fw-send-num-hint" ' + (!state.fwHintTarget || g.numClocks <= 0 ? 'disabled' : '') + '>Hint Number</button>';
      html += '</div></div>';
    }

    if (ownIdx >= 0) {
      var myCards = g.fireworksPlayers[ownIdx].cards;
      html += '<div class="panel"><h3>Your Hand (Hidden)</h3><div>';
      for (i = 0; i < myCards.length; i++) {
        var mc = myCards[i];
        var isHighlighted = isHintForMe && ((g.showColor && mc.color === g.showColor) || (g.showNumber && mc.number === g.showNumber));
        html += '<div class="fw-card' + (isHighlighted ? ' highlighted' : '') + '"><div style="font-size:24px;font-weight:800;">?</div>';
        if (mc.hintedColor) html += '<span class="fw-hint-badge">' + mc.hintedColor + '</span>';
        if (mc.hintedNumber) html += '<span class="fw-hint-badge">#' + mc.hintedNumber + '</span>';
        html += '<div style="margin-top:6px;">';
        html += '<button style="padding:4px 8px;min-height:30px;font-size:13px;margin-right:4px;" data-action="fw-play" data-idx="' + i + '" ' + (!isMyTurn || isHintPending || gameOver ? 'disabled' : '') + '>Play</button>';
        html += '<button class="btn-secondary" style="padding:4px 8px;min-height:30px;font-size:13px;" data-action="fw-discard" data-idx="' + i + '" ' + (!isMyTurn || isHintPending || gameOver ? 'disabled' : '') + '>Discard</button>';
        html += '</div></div>';
      }
      html += '</div></div>';
    }

    for (i = 0; i < lobby.players.length; i++) {
      if (i === ownIdx) continue;
      var tp = lobby.players[i];
      var tCards = g.fireworksPlayers[i].cards;
      html += '<div class="panel"><h3>' + esc(tp.name) + '\'s Hand</h3><div>';
      var k;
      for (k = 0; k < tCards.length; k++) {
        var tc = tCards[k];
        html += '<div class="fw-card" style="background:' + FW_HEX[tc.color] + ';color:' + FW_TXT[tc.color] + ';"><div style="font-size:24px;font-weight:800;">' + tc.number + '</div><div style="font-size:12px;">' + tc.color.toUpperCase() + '</div></div>';
      }
      html += '</div></div>';
    }
    return html;
  }

  var GLUM_DISP = { two: '2', three: '3', four: '4', five: '5', six: '6', seven: '7', eight: '8', nine: '9', ten: '10', jack: 'J', queen: 'Q', king: 'K', ace: 'A' };
  var GLUM_SUIT = { clubs: '♣', spades: '♠', hearts: '♥', diamonds: '♦' };

  function glumSortedHand(cards) {
    return cards.slice().sort(function (a, b) { return E.glumCardValue(a) - E.glumCardValue(b); });
  }

  function glumCardText(c) {
    if (c.kind === 'joker') return 'JKR';
    return (GLUM_SUIT[c.suit] || '') + (GLUM_DISP[c.value] || '?');
  }

  function renderGlum(state, actorId) {
    var g = state.room.state;
    var lobby = state.room.lobby;
    var ownIdx = g.playerIds.indexOf(actorId);
    var ownPlayer = ownIdx >= 0 ? g.glumPlayers[ownIdx] : null;
    var curPid = g.playerIds[g.currentPlayerIndex];
    var isMyTurn = (curPid === actorId);
    var roundOver = E.isRoundOverGlum(g);
    var topSet = g.pile.sets.length > 0 ? g.pile.sets[g.pile.sets.length - 1] : null;

    var html = '<div class="panel"><div class="row-inline">';
    html += '<span class="pill">Glum · Round ' + g.round + '</span>';
    html += '<span class="pill pill-accent">Turn: ' + esc(findPlayerName(state.room, curPid)) + '</span></div>';

    html += '<div><strong>Top of Pile:</strong> ';
    var i;
    if (topSet) {
      for (i = 0; i < topSet.cards.length; i++) {
        var tc = topSet.cards[i];
        var isRed = tc.kind === 'normal' && (tc.suit === 'hearts' || tc.suit === 'diamonds');
        html += '<span class="glum-card' + (isRed ? ' red' : '') + '">' + esc(glumCardText(tc)) + '</span>';
      }
    } else {
      html += '<span class="muted">Empty — lead with any set</span>';
    }
    html += '</div></div>';

    if (roundOver) {
      html += '<div class="panel"><h3>Round Over!</h3>';
      for (i = 0; i < lobby.players.length; i++) {
        html += '<span class="player-chip">' + esc(lobby.players[i].name) + ': ' + g.glumPlayers[i].deck.length + ' left · Total ' + (g.rewards[i] || 0) + '</span>';
      }
      html += '<div style="margin-top:8px;"><button class="btn-success" data-action="next-round">Next Round</button></div></div>';
    }

    if (ownPlayer) {
      var sorted = glumSortedHand(ownPlayer.deck);
      var selCount = 0, k;
      for (k in state.glumSelected) if (state.glumSelected.hasOwnProperty(k) && state.glumSelected[k]) selCount++;

      html += '<div class="panel"><h3>Your Hand (' + sorted.length + ' cards)</h3><div class="row-inline">';
      html += '<button class="btn-success" data-action="glum-play" ' + (!isMyTurn || selCount === 0 || roundOver ? 'disabled' : '') + '>Play Selected (' + selCount + ')</button>';
      html += '<button class="btn-secondary" data-action="glum-pass" ' + (!isMyTurn || !topSet || roundOver ? 'disabled' : '') + '>Pass</button></div><div>';
      for (i = 0; i < sorted.length; i++) {
        var c = sorted[i];
        var red = c.kind === 'normal' && (c.suit === 'hearts' || c.suit === 'diamonds');
        var sel = !!state.glumSelected[i];
        html += '<button class="glum-card' + (red ? ' red' : '') + (sel ? ' selected' : '') + '" data-action="glum-toggle" data-idx="' + i + '" ' + (roundOver ? 'disabled' : '') + '>' + esc(glumCardText(c)) + '</button>';
      }
      html += '</div></div>';
    }

    html += '<div class="panel"><h3>Players</h3>';
    for (i = 0; i < lobby.players.length; i++) {
      var p = lobby.players[i];
      var gp = g.glumPlayers[i];
      html += '<span class="player-chip' + (p.id === curPid ? ' current' : '') + '">' + esc(p.name) + ': ' + gp.deck.length + ' cards' + (gp.passed ? ' (Passed)' : '') + '</span>';
    }
    html += '</div>';
    return html;
  }

  root.WhitingViews = {
    esc: esc,
    findPlayerName: findPlayerName,
    glumSortedHand: glumSortedHand,
    renderFlylo: renderFlylo,
    renderFlixx: renderFlixx,
    renderFireworks: renderFireworks,
    renderGlum: renderGlum
  };
})(window);
