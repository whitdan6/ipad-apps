(function (root) {
  'use strict';

  var E = root.WhitingEngine;

  function isBotId(pid) {
    return typeof pid === 'string' && pid.indexOf('bot-') === 0;
  }

  function nextFlyloBotMove(state, botId) {
    var pIdx = state.playerIds.indexOf(botId);
    if (pIdx === -1) return null;
    var fp = state.flyloPlayers[pIdx];
    var cards = fp.deck.cards;
    var i;

    if (!E.flyloSetupDone(state)) {
      var faceDown = [];
      for (i = 0; i < cards.length; i++) {
        if (!cards[i].flipped) faceDown.push(i);
      }
      if (faceDown.length > 0) {
        return { kind: 'flip', index: faceDown[Math.floor(Math.random() * faceDown.length)] };
      }
      return null;
    }

    if (fp.discardToFlip) {
      var fd = [];
      for (i = 0; i < cards.length; i++) {
        if (!cards[i].flipped) fd.push(i);
      }
      if (fd.length > 0) {
        return { kind: 'flip', index: fd[Math.floor(Math.random() * fd.length)] };
      }
      return null;
    }

    if (fp.card) {
      var heldVal = E.FLYLO_VALUES[fp.card.number];
      var col, r, base, matchCount, targetIdx;
      for (col = 0; col < Math.floor(cards.length / 3); col++) {
        base = col * 3;
        matchCount = 0;
        targetIdx = -1;
        for (r = 0; r < 3; r++) {
          var c = cards[base + r];
          if (c.flipped && c.number === fp.card.number) matchCount++;
          else targetIdx = base + r;
        }
        if (matchCount === 2 && targetIdx !== -1) {
          return { kind: 'replace', index: targetIdx };
        }
      }

      var maxIdx = -1, maxVal = -99;
      for (i = 0; i < cards.length; i++) {
        if (cards[i].flipped && E.FLYLO_VALUES[cards[i].number] > maxVal) {
          maxVal = E.FLYLO_VALUES[cards[i].number];
          maxIdx = i;
        }
      }
      if (maxIdx !== -1 && heldVal < maxVal && (maxVal - heldVal >= 2 || heldVal <= 3)) {
        return { kind: 'replace', index: maxIdx };
      }
      if (heldVal <= 4) {
        var fd2 = [];
        for (i = 0; i < cards.length; i++) {
          if (!cards[i].flipped) fd2.push(i);
        }
        if (fd2.length > 0) {
          return { kind: 'replace', index: fd2[Math.floor(Math.random() * fd2.length)] };
        }
      }
      if (!fp.fromDiscard) {
        return { kind: 'discard' };
      }
      if (maxIdx !== -1) return { kind: 'replace', index: maxIdx };
      return { kind: 'replace', index: 0 };
    }

    var topDisc = state.discardPile.cards.length > 0 ? state.discardPile.cards[state.discardPile.cards.length - 1] : null;
    if (topDisc && E.FLYLO_VALUES[topDisc.number] <= 4) {
      return { kind: 'draw', fromDiscard: true };
    }
    return { kind: 'draw', fromDiscard: false };
  }

  function nextFlixxBotMove(state, botId) {
    var pIdx = state.playerIds.indexOf(botId);
    if (pIdx === -1) return null;
    var isCurrent = (pIdx === state.currentPlayerIndex);

    if (!state.rolled) {
      return isCurrent ? { kind: 'roll' } : null;
    }

    var fp = state.flixxPlayers[botId];
    var roll = state.currentRoll;
    var wSum = roll.white1.value + roll.white2.value;
    var best = null;
    var bestGap = 999;
    var ci, c, row, candidates, k, num, rowIdx, lastIdx, gap;

    for (ci = 0; ci < E.FLIXX_COLORS.length; ci++) {
      c = E.FLIXX_COLORS[ci];
      row = fp.card.rows[c];
      if (row.locked) continue;
      candidates = [wSum];
      if (isCurrent) {
        candidates.push(roll.coloredRolls[c].value + roll.white1.value);
        candidates.push(roll.coloredRolls[c].value + roll.white2.value);
      }
      lastIdx = -1;
      if (E.FLIXX_LOW_TO_HIGH[c]) {
        for (k = 10; k >= 0; k--) { if (row.row[k]) { lastIdx = k; break; } }
      } else {
        lastIdx = 11;
        for (k = 0; k < 11; k++) { if (row.row[k]) { lastIdx = k; break; } }
      }
      for (k = 0; k < candidates.length; k++) {
        num = candidates[k];
        if (num < 2 || num > 12) continue;
        rowIdx = E.FLIXX_LOW_TO_HIGH[c] ? (num - 2) : (12 - num);
        if (!E.flixxCanMoveRow(row, rowIdx) || row.row[rowIdx]) continue;
        gap = E.FLIXX_LOW_TO_HIGH[c] ? (rowIdx - lastIdx) : (lastIdx - rowIdx);
        if (gap <= 3 && gap < bestGap) {
          bestGap = gap;
          best = { kind: 'takeRoll', color: c, index: num };
        }
      }
    }

    if (best) return best;
    return { kind: 'pass' };
  }

  function nextFireworksBotMove(state, botId) {
    if (state.hintForPlayer === botId) {
      return { kind: 'fw_sawHint' };
    }
    var pIdx = state.playerIds.indexOf(botId);
    if (pIdx === -1 || state.currentPlayerIndex !== pIdx || state.hintForPlayer !== null) return null;

    var hand = state.fireworksPlayers[pIdx].cards;
    var i, c;

    for (i = 0; i < hand.length; i++) {
      c = hand[i];
      if (c.hintedColor && c.hintedNumber && (state.fireworks[c.hintedColor] || 0) + 1 === c.hintedNumber) {
        return { kind: 'fw_play', cardIndex: i };
      }
    }

    if (state.numClocks > 0) {
      var p, k, targetId, tCards;
      for (p = 0; p < state.playerIds.length; p++) {
        if (p === pIdx) continue;
        targetId = state.playerIds[p];
        tCards = state.fireworksPlayers[p].cards;
        for (k = 0; k < tCards.length; k++) {
          c = tCards[k];
          if ((state.fireworks[c.color] || 0) + 1 === c.number) {
            if (!c.hintedNumber) return { kind: 'fw_infoNumber', number: c.number, hintFor: targetId };
            if (!c.hintedColor) return { kind: 'fw_infoColor', color: c.color, hintFor: targetId };
          }
        }
      }
    }

    for (i = 0; i < hand.length; i++) {
      if (!hand[i].hintedColor && !hand[i].hintedNumber) {
        return { kind: 'fw_discard', cardIndex: i };
      }
    }
    return { kind: 'fw_discard', cardIndex: 0 };
  }

  function nextGlumBotMove(state, botId) {
    var pIdx = state.playerIds.indexOf(botId);
    if (pIdx === -1 || state.currentPlayerIndex !== pIdx) return null;

    var hand = state.glumPlayers[pIdx].deck;
    var groups = {};
    var jokers = [];
    var i, c;
    for (i = 0; i < hand.length; i++) {
      c = hand[i];
      if (c.kind === 'joker') jokers.push(c);
      else {
        if (!groups[c.value]) groups[c.value] = [];
        groups[c.value].push(c);
      }
    }

    var topSet = state.pile.sets.length > 0 ? state.pile.sets[state.pile.sets.length - 1] : null;
    var reqLen = topSet ? topSet.cards.length : 0;
    var topVal = topSet ? (function () {
      var k;
      for (k = 0; k < topSet.cards.length; k++) {
        if (topSet.cards[k].kind === 'normal') return E.glumCardValue(topSet.cards[k]);
      }
      return 100;
    })() : 0;

    var candidates = [];
    var valKey;
    for (valKey in groups) {
      if (groups.hasOwnProperty(valKey)) {
        var grp = groups[valKey];
        var v = E.glumCardValue(grp[0]);
        if (!topSet) {
          candidates.push({ val: v, cards: grp });
        } else if (v > topVal && grp.length >= reqLen) {
          candidates.push({ val: v, cards: grp.slice(0, reqLen) });
        }
      }
    }
    candidates.sort(function (a, b) { return a.val - b.val; });

    if (candidates.length > 0) {
      return { kind: 'glum_playSet', glumSet: { cards: candidates[0].cards, declaredValue: null } };
    }
    if (topSet) {
      if (jokers.length >= reqLen && topVal < 100) {
        return { kind: 'glum_playSet', glumSet: { cards: jokers.slice(0, reqLen), declaredValue: null } };
      }
      return { kind: 'glum_pass' };
    }
    if (jokers.length > 0) {
      return { kind: 'glum_playSet', glumSet: { cards: jokers, declaredValue: null } };
    }
    return null;
  }

  function nextMove(room, botId) {
    if (!room || !room.state) return null;
    var s = room.state;
    if (s.type === 'Flylo') return nextFlyloBotMove(s, botId);
    if (s.type === 'Flixx') return nextFlixxBotMove(s, botId);
    if (s.type === 'Fireworks') return nextFireworksBotMove(s, botId);
    if (s.type === 'Glum') return nextGlumBotMove(s, botId);
    return null;
  }

  root.WhitingBots = {
    isBotId: isBotId,
    nextMove: nextMove
  };
})(typeof window !== 'undefined' ? window : this);
