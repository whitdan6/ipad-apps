(function (root) {
  'use strict';

  // =========================================================================
  // ES5 Helpers
  // =========================================================================
  function clone(obj) {
    return JSON.parse(JSON.stringify(obj));
  }

  function shuffleArray(arr) {
    var copy = arr.slice();
    var i, j, tmp;
    for (i = copy.length - 1; i > 0; i--) {
      j = Math.floor(Math.random() * (i + 1));
      tmp = copy[i];
      copy[i] = copy[j];
      copy[j] = tmp;
    }
    return copy;
  }

  function indexOfVal(arr, val) {
    var i;
    for (i = 0; i < arr.length; i++) {
      if (arr[i] === val) return i;
    }
    return -1;
  }

  function makeCode() {
    var chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    var out = '';
    var i;
    for (i = 0; i < 4; i++) {
      out += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return out;
  }

  function ok(state) {
    return { ok: true, state: state };
  }

  function fail(msg) {
    return { ok: false, error: msg };
  }

  // =========================================================================
  // 1. FLYLO (Skyjo-style card grid game)
  // =========================================================================
  var FLYLO_VALUES = {
    m2: -2, m1: -1, z: 0,
    p1: 1, p2: 2, p3: 3, p4: 4, p5: 5, p6: 6,
    p7: 7, p8: 8, p9: 9, p10: 10, p11: 11, p12: 12
  };
  var FLYLO_QUANTITIES = {
    m2: 5, m1: 10, z: 15,
    p1: 10, p2: 10, p3: 10, p4: 10, p5: 10, p6: 10,
    p7: 10, p8: 10, p9: 10, p10: 10, p11: 10, p12: 10
  };
  var FLYLO_NUMS = ['m2', 'm1', 'z', 'p1', 'p2', 'p3', 'p4', 'p5', 'p6', 'p7', 'p8', 'p9', 'p10', 'p11', 'p12'];

  function flyloAllCards() {
    var cards = [];
    var i, q, num;
    for (i = 0; i < FLYLO_NUMS.length; i++) {
      num = FLYLO_NUMS[i];
      for (q = 0; q < FLYLO_QUANTITIES[num]; q++) {
        cards.push({ number: num, flipped: false });
      }
    }
    return cards;
  }

  function flyloVisibleTotal(cards) {
    var sum = 0, i;
    for (i = 0; i < cards.length; i++) {
      if (cards[i].flipped) {
        sum += FLYLO_VALUES[cards[i].number];
      }
    }
    return sum;
  }

  function flyloPlayerReady(fp) {
    var flipped = 0, i;
    for (i = 0; i < fp.deck.cards.length; i++) {
      if (fp.deck.cards[i].flipped) flipped++;
    }
    return (flipped >= 2 && fp.deck.cards.length === 12) || fp.deck.cards.length < 12;
  }

  function flyloSetupDone(state) {
    var i;
    for (i = 0; i < state.flyloPlayers.length; i++) {
      if (!flyloPlayerReady(state.flyloPlayers[i])) return false;
    }
    return true;
  }

  function flyloAllFlipped(fp) {
    var i;
    for (i = 0; i < fp.deck.cards.length; i++) {
      if (!fp.deck.cards[i].flipped) return false;
    }
    return true;
  }

  function isRoundOverFlylo(state) {
    var i;
    if (state.firstPlayerOutIndex === null) return false;
    for (i = 0; i < state.flyloPlayers.length; i++) {
      if (!flyloAllFlipped(state.flyloPlayers[i])) return false;
    }
    return true;
  }

  function isGameOverFlylo(state, config) {
    var threshold = (config && config.winThreshold) ? config.winThreshold : 100;
    var i;
    for (i = 0; i < state.flyloPlayers.length; i++) {
      if (state.flyloPlayers[i].currentScore >= threshold) return true;
    }
    return false;
  }

  function initFlylo(players) {
    var drawPile = shuffleArray(flyloAllCards());
    var flyloPlayers = [];
    var p, c, card, topCard;
    var playerIds = [];

    for (p = 0; p < players.length; p++) {
      playerIds.push(players[p].id);
      flyloPlayers.push({
        deck: { cards: [] },
        currentScore: 0,
        discardToFlip: false,
        fromDiscard: false,
        card: null
      });
    }

    for (c = 0; c < 12; c++) {
      for (p = 0; p < players.length; p++) {
        card = drawPile.shift();
        flyloPlayers[p].deck.cards.push({ number: card.number, flipped: false });
      }
    }

    topCard = drawPile.shift();
    return {
      type: 'Flylo',
      round: 1,
      playerIds: playerIds,
      flyloPlayers: flyloPlayers,
      discardPile: { cards: [{ number: topCard.number, flipped: true }] },
      drawPile: { cards: drawPile },
      currentPlayerIndex: 0,
      firstPlayerOutIndex: null
    };
  }

  function flyloCheckThreesomes(state) {
    var changed = true;
    var p, i, cards, a, b, c, removed, r;
    while (changed) {
      changed = false;
      for (p = 0; p < state.flyloPlayers.length; p++) {
        cards = state.flyloPlayers[p].deck.cards;
        for (i = 0; i <= cards.length - 3; i += 3) {
          a = cards[i]; b = cards[i + 1]; c = cards[i + 2];
          if (a.flipped && b.flipped && c.flipped && a.number === b.number && a.number === c.number) {
            removed = cards.splice(i, 3);
            for (r = 0; r < removed.length; r++) {
              state.discardPile.cards.push({ number: removed[r].number, flipped: true });
            }
            changed = true;
            break;
          }
        }
      }
    }
  }

  function flyloCheckReshuffle(state) {
    if (state.drawPile.cards.length === 0 && state.discardPile.cards.length > 1) {
      var top = state.discardPile.cards.pop();
      var rest = state.discardPile.cards.slice();
      var i;
      for (i = 0; i < rest.length; i++) {
        rest[i] = { number: rest[i].number, flipped: false };
      }
      state.drawPile.cards = shuffleArray(rest);
      state.discardPile.cards = [top];
    }
  }

  function flyloScoreRound(state) {
    var fpoIdx = state.firstPlayerOutIndex;
    var i, p, j;
    for (p = 0; p < state.flyloPlayers.length; p++) {
      for (j = 0; j < state.flyloPlayers[p].deck.cards.length; j++) {
        state.flyloPlayers[p].deck.cards[j].flipped = true;
      }
    }
    var fpoVis = flyloVisibleTotal(state.flyloPlayers[fpoIdx].deck.cards);
    var lowest = Infinity;
    for (i = 0; i < state.flyloPlayers.length; i++) {
      var v = flyloVisibleTotal(state.flyloPlayers[i].deck.cards);
      if (v < lowest) lowest = v;
    }
    var fpoIsLowest = (fpoVis <= lowest);
    for (i = 0; i < state.flyloPlayers.length; i++) {
      var vis = flyloVisibleTotal(state.flyloPlayers[i].deck.cards);
      if (i === fpoIdx && !fpoIsLowest && vis > 0) {
        state.flyloPlayers[i].currentScore += vis * 2;
      } else {
        state.flyloPlayers[i].currentScore += vis;
      }
    }
  }

  function flyloFinishMove(state, playerIdx) {
    flyloCheckThreesomes(state);
    flyloCheckReshuffle(state);

    var cur = state.flyloPlayers[playerIdx];
    if (flyloAllFlipped(cur) && state.firstPlayerOutIndex === null) {
      state.firstPlayerOutIndex = playerIdx;
    }

    var nextIdx = (playerIdx + 1) % state.flyloPlayers.length;
    if (state.firstPlayerOutIndex !== null && nextIdx === state.firstPlayerOutIndex) {
      flyloScoreRound(state);
      return;
    }
    state.currentPlayerIndex = nextIdx;
  }

  function nextFlylo(prevState, config, playerId, event) {
    var state = clone(prevState);
    if (isRoundOverFlylo(state)) return fail('Round is over');

    var playerIdx = indexOfVal(state.playerIds, playerId);
    if (playerIdx === -1) return fail('Player not found');

    var inSetup = !flyloSetupDone(state);
    if (!(inSetup && event.kind === 'flip') && state.currentPlayerIndex !== playerIdx) {
      return fail('Not your turn');
    }

    var player = state.flyloPlayers[playerIdx];
    var card, idx, replaced;

    if (event.kind === 'draw') {
      if (inSetup) return fail('Flip 2 starting cards first');
      if (player.card !== null || player.discardToFlip) return fail('Finish your current turn first');
      if (event.fromDiscard) {
        if (state.discardPile.cards.length === 0) return fail('Discard pile is empty');
        card = state.discardPile.cards.pop();
        player.card = { number: card.number, flipped: true };
        player.fromDiscard = true;
      } else {
        flyloCheckReshuffle(state);
        if (state.drawPile.cards.length === 0) return fail('Draw pile is empty');
        card = state.drawPile.cards.shift();
        player.card = { number: card.number, flipped: true };
        player.fromDiscard = false;
      }
      return ok(state);
    }

    if (event.kind === 'flip') {
      idx = event.index;
      if (idx < 0 || idx >= player.deck.cards.length) return fail('Card index out of range');
      if (player.deck.cards[idx].flipped) return fail('Card is already face-up');
      if (!inSetup && !player.discardToFlip) return fail('Draw a card first');
      if (inSetup && flyloPlayerReady(player)) return fail('Already flipped 2 starting cards');

      player.deck.cards[idx].flipped = true;
      if (player.discardToFlip) {
        player.discardToFlip = false;
        flyloFinishMove(state, playerIdx);
        return ok(state);
      }
      if (flyloSetupDone(state)) {
        var minTotal = Infinity, minIdx = 0, p, tot;
        for (p = 0; p < state.flyloPlayers.length; p++) {
          tot = flyloVisibleTotal(state.flyloPlayers[p].deck.cards);
          if (tot < minTotal) {
            minTotal = tot;
            minIdx = p;
          }
        }
        state.currentPlayerIndex = minIdx;
        state.firstPlayerOutIndex = null;
      }
      return ok(state);
    }

    if (event.kind === 'discard') {
      if (inSetup) return fail('Flip 2 starting cards first');
      if (!player.card) return fail('Draw a card first');
      if (player.fromDiscard) return fail('Cannot discard a card taken from discard');
      state.discardPile.cards.push({ number: player.card.number, flipped: true });
      player.card = null;
      player.discardToFlip = true;
      return ok(state);
    }

    if (event.kind === 'replace') {
      if (inSetup) return fail('Flip 2 starting cards first');
      if (!player.card) return fail('Draw a card first');
      idx = event.index;
      if (idx < 0 || idx >= player.deck.cards.length) return fail('Card index out of range');
      replaced = player.deck.cards[idx];
      player.deck.cards[idx] = { number: player.card.number, flipped: true };
      player.card = null;
      player.fromDiscard = false;
      state.discardPile.cards.push({ number: replaced.number, flipped: true });
      flyloFinishMove(state, playerIdx);
      return ok(state);
    }

    return fail('Unknown Flylo event');
  }

  function nextRoundFlylo(prevState) {
    var state = clone(prevState);
    var drawPile = shuffleArray(flyloAllCards());
    var p, c, card, topCard;

    for (p = 0; p < state.flyloPlayers.length; p++) {
      state.flyloPlayers[p].deck = { cards: [] };
      state.flyloPlayers[p].card = null;
      state.flyloPlayers[p].discardToFlip = false;
      state.flyloPlayers[p].fromDiscard = false;
    }
    for (c = 0; c < 12; c++) {
      for (p = 0; p < state.flyloPlayers.length; p++) {
        card = drawPile.shift();
        state.flyloPlayers[p].deck.cards.push({ number: card.number, flipped: false });
      }
    }
    topCard = drawPile.shift();
    state.discardPile = { cards: [{ number: topCard.number, flipped: true }] };
    state.drawPile = { cards: drawPile };
    state.currentPlayerIndex = state.firstPlayerOutIndex !== null ? state.firstPlayerOutIndex : 0;
    state.firstPlayerOutIndex = null;
    state.round = (state.round || 1) + 1;
    return state;
  }

  // =========================================================================
  // 2. FLIXX (Qwixx-style dice game)
  // =========================================================================
  var FLIXX_SCORE_MAP = [0, 1, 3, 6, 10, 15, 21, 28, 36, 45, 55, 66, 78];
  var FLIXX_COLORS = ['red', 'yellow', 'green', 'blue', 'purple'];
  var FLIXX_LOW_TO_HIGH = { red: true, yellow: true, green: false, blue: false, purple: false };

  function flixxNewCard() {
    var rows = {}, i, j, arr;
    for (i = 0; i < FLIXX_COLORS.length; i++) {
      arr = [];
      for (j = 0; j < 11; j++) arr.push(false);
      rows[FLIXX_COLORS[i]] = { color: FLIXX_COLORS[i], row: arr, locked: false, didLock: false };
    }
    return { rows: rows, numPenalties: 0 };
  }

  function flixxRollDie() {
    return { value: Math.floor(Math.random() * 6) + 1 };
  }

  function flixxRollDice() {
    var colored = {}, i;
    for (i = 0; i < FLIXX_COLORS.length; i++) {
      colored[FLIXX_COLORS[i]] = flixxRollDie();
    }
    return { white1: flixxRollDie(), white2: flixxRollDie(), coloredRolls: colored };
  }

  function flixxLastSelected(row) {
    var i;
    if (FLIXX_LOW_TO_HIGH[row.color]) {
      for (i = row.row.length - 1; i >= 0; i--) {
        if (row.row[i]) return i;
      }
      return -1;
    } else {
      for (i = 0; i < row.row.length; i++) {
        if (row.row[i]) return i;
      }
      return 11;
    }
  }

  function flixxCanMoveRow(row, rowIdx) {
    if (row.locked) return false;
    var last = flixxLastSelected(row);
    return FLIXX_LOW_TO_HIGH[row.color] ? (rowIdx > last) : (rowIdx < last);
  }

  function flixxRowPoints(row) {
    var count = 0, i;
    for (i = 0; i < row.row.length; i++) {
      if (row.row[i]) count++;
    }
    if (row.didLock) count++;
    return FLIXX_SCORE_MAP[count] || 0;
  }

  function flixxPlayerScore(fp) {
    var sum = 0, i;
    for (i = 0; i < FLIXX_COLORS.length; i++) {
      sum += flixxRowPoints(fp.card.rows[FLIXX_COLORS[i]]);
    }
    return sum - fp.card.numPenalties * 5;
  }

  function flixxIsPlayerOver(fp) {
    var locked = 0, i;
    for (i = 0; i < FLIXX_COLORS.length; i++) {
      if (fp.card.rows[FLIXX_COLORS[i]].locked) locked++;
    }
    return locked >= 2 || fp.card.numPenalties >= 4;
  }

  function isRoundOverFlixx(state) {
    var anyOver = false, i, pid;
    for (i = 0; i < state.playerIds.length; i++) {
      pid = state.playerIds[i];
      if (flixxIsPlayerOver(state.flixxPlayers[pid])) {
        anyOver = true;
        break;
      }
    }
    return anyOver && state.playersSubmittedForRound.length >= state.playerIds.length;
  }

  function initFlixx(players) {
    var fp = {}, playerIds = [], i;
    for (i = 0; i < players.length; i++) {
      playerIds.push(players[i].id);
      fp[players[i].id] = { card: flixxNewCard() };
    }
    return {
      type: 'Flixx',
      round: 1,
      playerIds: playerIds,
      flixxPlayers: fp,
      playersSubmittedForRound: [],
      currentRoll: flixxRollDice(),
      rolled: false,
      currentPlayerIndex: 0
    };
  }

  function nextFlixx(prevState, config, playerId, event) {
    var state = clone(prevState);
    if (isRoundOverFlixx(state)) return fail('Game is over');

    var playerIdx = indexOfVal(state.playerIds, playerId);
    if (playerIdx === -1) return fail('Player not found');
    var isCurrent = (playerIdx === state.currentPlayerIndex);

    if (event.kind === 'roll') {
      if (!isCurrent) return fail('Not your turn to roll');
      if (state.rolled) return fail('Already rolled this turn');
      state.currentRoll = flixxRollDice();
      state.rolled = true;
      return ok(state);
    }

    if (event.kind === 'takePenalty') {
      if (!isCurrent) return fail('Only the active roller takes a penalty');
      if (!state.rolled) return fail('Roll first');
      state.flixxPlayers[playerId].card.numPenalties += 1;
      return ok(state);
    }

    if (event.kind === 'takeRoll') {
      if (!state.rolled) return fail('Must roll first');
      var color = event.color;
      var num = event.index;
      var row = state.flixxPlayers[playerId].card.rows[color];
      if (!row) return fail('Invalid color');
      var rowIdx = FLIXX_LOW_TO_HIGH[color] ? (num - 2) : (12 - num);
      if (rowIdx < 0 || rowIdx > 10) return fail('Number out of range');
      if (!flixxCanMoveRow(row, rowIdx) || row.row[rowIdx]) {
        return fail('Cannot mark ' + color + ' ' + num);
      }

      var roll = state.currentRoll;
      var whiteSum = roll.white1.value + roll.white2.value;
      var cDie = roll.coloredRolls[color].value;
      if (isCurrent) {
        if (num !== whiteSum && num !== (cDie + roll.white1.value) && num !== (cDie + roll.white2.value)) {
          return fail(num + ' does not match the dice');
        }
      } else {
        if (num !== whiteSum) {
          return fail('Other players may only use white sum (' + whiteSum + ')');
        }
      }

      row.row[rowIdx] = true;
      var isLockPos = FLIXX_LOW_TO_HIGH[color] ? (rowIdx === 10) : (rowIdx === 0);
      var count = 0, k;
      for (k = 0; k < row.row.length; k++) if (row.row[k]) count++;
      if (isLockPos && count >= 5) {
        row.locked = true;
        row.didLock = true;
      }
      return ok(state);
    }

    if (event.kind === 'pass') {
      if (!state.rolled) return fail('Roll first');
      if (indexOfVal(state.playersSubmittedForRound, playerId) !== -1) {
        return fail('Already passed this roll');
      }
      state.playersSubmittedForRound.push(playerId);
      if (state.playersSubmittedForRound.length >= state.playerIds.length && !isRoundOverFlixx(state)) {
        state.rolled = false;
        state.playersSubmittedForRound = [];
        state.currentPlayerIndex = (state.currentPlayerIndex + 1) % state.playerIds.length;
      }
      return ok(state);
    }

    return fail('Unknown Flixx event');
  }

  // =========================================================================
  // 3. FIREWORKS (Hanabi-style co-op card game)
  // =========================================================================
  var FW_COLORS = ['red', 'green', 'blue', 'white', 'yellow'];

  function fwMakeDeck() {
    var cards = [], i, c, n, k;
    for (i = 0; i < FW_COLORS.length; i++) {
      c = FW_COLORS[i];
      for (k = 0; k < 3; k++) cards.push({ color: c, number: 1, hintedColor: null, hintedNumber: null });
      for (n = 2; n <= 4; n++) {
        for (k = 0; k < 2; k++) cards.push({ color: c, number: n, hintedColor: null, hintedNumber: null });
      }
      cards.push({ color: c, number: 5, hintedColor: null, hintedNumber: null });
    }
    return shuffleArray(cards);
  }

  function fwHandSize(count) {
    if (count <= 3) return 5;
    if (count <= 5) return 4;
    return 3;
  }

  function fwScore(state) {
    var sum = 0, i;
    for (i = 0; i < FW_COLORS.length; i++) {
      sum += (state.fireworks[FW_COLORS[i]] || 0);
    }
    return sum;
  }

  function isRoundOverFireworks(state) {
    if (state.numFuses <= 0) return true;
    if (fwScore(state) >= 25) return true;
    if (state.playerOut !== null && state.currentPlayerIndex === state.playerOut) return true;
    return false;
  }

  function initFireworks(players) {
    var deck = fwMakeDeck();
    var hs = fwHandSize(players.length);
    var fwPlayers = [], playerIds = [], i;
    var drawIdx = 0;
    for (i = 0; i < players.length; i++) {
      playerIds.push(players[i].id);
      fwPlayers.push({ cards: deck.slice(drawIdx, drawIdx + hs) });
      drawIdx += hs;
    }
    var fw = {};
    for (i = 0; i < FW_COLORS.length; i++) fw[FW_COLORS[i]] = 0;

    return {
      type: 'Fireworks',
      round: 1,
      playerIds: playerIds,
      fireworksPlayers: fwPlayers,
      fireworks: fw,
      drawPile: { cards: deck.slice(drawIdx) },
      discardPile: { cards: [] },
      currentPlayerIndex: 0,
      nextPlayerIndex: null,
      playerOut: null,
      hintForPlayer: null,
      showColor: null,
      showNumber: null,
      numClocks: 8,
      numFuses: 3
    };
  }

  function fwFindCardIdx(cards, event) {
    if (typeof event.cardIndex === 'number') {
      return (event.cardIndex >= 0 && event.cardIndex < cards.length) ? event.cardIndex : -1;
    }
    if (event.card) {
      var i;
      for (i = 0; i < cards.length; i++) {
        if (cards[i].color === event.card.color && cards[i].number === event.card.number) return i;
      }
    }
    return -1;
  }

  function nextFireworks(prevState, config, playerId, event) {
    var state = clone(prevState);
    if (isRoundOverFireworks(state)) return fail('Game is over');

    var playerIdx = indexOfVal(state.playerIds, playerId);
    if (playerIdx === -1) return fail('Player not found');

    if (event.kind === 'fw_sawHint') {
      if (state.hintForPlayer !== playerId) return fail('No hint pending for you');
      state.showColor = null;
      state.showNumber = null;
      state.hintForPlayer = null;
      state.currentPlayerIndex = state.nextPlayerIndex;
      state.nextPlayerIndex = null;
      return ok(state);
    }

    if (state.hintForPlayer !== null) return fail('Waiting for hint acknowledgment');
    if (state.currentPlayerIndex !== playerIdx) return fail('Not your turn');

    var hand = state.fireworksPlayers[playerIdx].cards;
    var cIdx, card, curVal, drawn, wasEmptyBefore;

    if (event.kind === 'fw_play') {
      cIdx = fwFindCardIdx(hand, event);
      if (cIdx === -1) return fail('Card not in hand');
      card = hand.splice(cIdx, 1)[0];
      curVal = state.fireworks[card.color] || 0;
      if (card.number === curVal + 1) {
        state.fireworks[card.color] = curVal + 1;
        if (curVal + 1 === 5 && state.numClocks < 8) state.numClocks += 1;
      } else {
        state.numFuses -= 1;
        state.discardPile.cards.push(card);
      }
      wasEmptyBefore = (state.drawPile.cards.length === 0);
      if (!wasEmptyBefore) {
        drawn = state.drawPile.cards.shift();
        hand.push(drawn);
        if (state.drawPile.cards.length === 0 && state.playerOut === null) {
          // Fixed: set playerOut to current playerIdx so everyone else gets 1 final turn!
          state.playerOut = playerIdx;
        }
      }
      state.currentPlayerIndex = (playerIdx + 1) % state.playerIds.length;
      return ok(state);
    }

    if (event.kind === 'fw_discard') {
      cIdx = fwFindCardIdx(hand, event);
      if (cIdx === -1) return fail('Card not in hand');
      card = hand.splice(cIdx, 1)[0];
      state.discardPile.cards.push(card);
      if (state.numClocks < 8) state.numClocks += 1;
      wasEmptyBefore = (state.drawPile.cards.length === 0);
      if (!wasEmptyBefore) {
        drawn = state.drawPile.cards.shift();
        hand.push(drawn);
        if (state.drawPile.cards.length === 0 && state.playerOut === null) {
          state.playerOut = playerIdx;
        }
      }
      state.currentPlayerIndex = (playerIdx + 1) % state.playerIds.length;
      return ok(state);
    }

    if (event.kind === 'fw_infoColor' || event.kind === 'fw_infoNumber') {
      if (state.numClocks <= 0) return fail('No clocks left');
      if (event.hintFor === playerId) return fail('Cannot hint yourself');
      var targetIdx = indexOfVal(state.playerIds, event.hintFor);
      if (targetIdx === -1) return fail('Target player not found');

      state.numClocks -= 1;
      state.hintForPlayer = event.hintFor;
      state.nextPlayerIndex = (playerIdx + 1) % state.playerIds.length;
      state.currentPlayerIndex = -1;

      var targetHand = state.fireworksPlayers[targetIdx].cards;
      var k;
      if (event.kind === 'fw_infoColor') {
        state.showColor = event.color;
        state.showNumber = null;
        for (k = 0; k < targetHand.length; k++) {
          if (targetHand[k].color === event.color) targetHand[k].hintedColor = event.color;
        }
      } else {
        state.showNumber = event.number;
        state.showColor = null;
        for (k = 0; k < targetHand.length; k++) {
          if (targetHand[k].number === event.number) targetHand[k].hintedNumber = event.number;
        }
      }
      return ok(state);
    }

    return fail('Unknown Fireworks event');
  }

  // =========================================================================
  // 4. GLUM (President / Scum card shedding game)
  // =========================================================================
  var GLUM_FACE_MAP = {
    two: 2, three: 3, four: 4, five: 5, six: 6, seven: 7,
    eight: 8, nine: 9, ten: 10, jack: 11, queen: 12, king: 13, ace: 14
  };
  var GLUM_SUITS = ['clubs', 'spades', 'hearts', 'diamonds'];
  var GLUM_VALUES = ['ace', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten', 'jack', 'queen', 'king'];

  function glumCardValue(card) {
    if (card.kind === 'joker') return 100;
    return GLUM_FACE_MAP[card.value] || 0;
  }

  function glumSetValue(set) {
    if (set.declaredValue) return glumCardValue(set.declaredValue);
    var i;
    for (i = 0; i < set.cards.length; i++) {
      if (set.cards[i].kind === 'normal') return glumCardValue(set.cards[i]);
    }
    return 100;
  }

  function glumIsValidSet(set) {
    if (!set || !set.cards || set.cards.length === 0) return false;
    var firstVal = null, i;
    for (i = 0; i < set.cards.length; i++) {
      if (set.cards[i].kind === 'normal') {
        if (firstVal === null) firstVal = set.cards[i].value;
        else if (set.cards[i].value !== firstVal) return false;
      }
    }
    // All-joker sets are valid (value 100 if no declaredValue, or declaredValue)
    return true;
  }

  function glumCardsEqual(a, b) {
    if (a.kind === 'joker' && b.kind === 'joker') return true;
    if (a.kind === 'normal' && b.kind === 'normal') {
      return a.suit === b.suit && a.value === b.value;
    }
    return false;
  }

  function glumMakeDeck(numDecks) {
    var cards = [], d, s, v;
    for (d = 0; d < numDecks; d++) {
      for (s = 0; s < GLUM_SUITS.length; s++) {
        for (v = 0; v < GLUM_VALUES.length; v++) {
          cards.push({ kind: 'normal', suit: GLUM_SUITS[s], value: GLUM_VALUES[v] });
        }
      }
      cards.push({ kind: 'joker' });
      cards.push({ kind: 'joker' });
    }
    return cards;
  }

  function isRoundOverGlum(state) {
    var withCards = 0, i;
    for (i = 0; i < state.glumPlayers.length; i++) {
      if (state.glumPlayers[i].deck.length > 0) withCards++;
    }
    var limit = Math.min(2, state.glumPlayers.length - 1);
    return withCards <= limit;
  }

  function isGameOverGlum(state, config) {
    var totalRounds = (config && config.rounds) ? config.rounds : 4;
    return state.round >= totalRounds && isRoundOverGlum(state);
  }

  function glumIsActive(state, idx) {
    return !state.glumPlayers[idx].passed && indexOfVal(state.outIndex, idx) === -1;
  }

  function glumNextActive(state, fromIdx) {
    var n = state.glumPlayers.length;
    var next = (fromIdx + 1) % n;
    var count = 0;
    while (!glumIsActive(state, next) && count < n) {
      next = (next + 1) % n;
      count++;
    }
    return next;
  }

  function glumShouldReset(state) {
    var active = 0, i;
    for (i = 0; i < state.glumPlayers.length; i++) {
      if (glumIsActive(state, i)) active++;
    }
    return active <= 1;
  }

  function glumFindLastActive(state) {
    var i;
    for (i = 0; i < state.glumPlayers.length; i++) {
      if (glumIsActive(state, i)) return i;
    }
    return state.currentPlayerIndex;
  }

  function glumResetPlayRound(state, leaderIdx) {
    var i;
    for (i = 0; i < state.glumPlayers.length; i++) {
      state.glumPlayers[i].passed = false;
    }
    var leader = leaderIdx;
    if (indexOfVal(state.outIndex, leaderIdx) !== -1) {
      leader = glumNextActive(state, leaderIdx);
    }
    state.pile = { sets: [] };
    state.currentPlayerIndex = leader;
  }

  function initGlum(players) {
    var numDecks = players.length >= 5 ? 2 : 1;
    var deck = shuffleArray(glumMakeDeck(numDecks));
    var perPlayer = Math.floor(deck.length / players.length);
    var glumPlayers = [], playerIds = [], rewards = [], i;
    for (i = 0; i < players.length; i++) {
      playerIds.push(players[i].id);
      rewards.push(0);
      glumPlayers.push({
        deck: deck.slice(i * perPlayer, (i + 1) * perPlayer),
        passed: false
      });
    }
    return {
      type: 'Glum',
      round: 1,
      playerIds: playerIds,
      glumPlayers: glumPlayers,
      pile: { sets: [] },
      currentPlayerIndex: 0,
      outIndex: [],
      rewards: rewards
    };
  }

  function nextGlum(prevState, config, playerId, event) {
    var state = clone(prevState);
    if (isRoundOverGlum(state)) return fail('Round is over');

    var playerIdx = indexOfVal(state.playerIds, playerId);
    if (playerIdx === -1) return fail('Player not found');
    if (state.currentPlayerIndex !== playerIdx) return fail('Not your turn');

    var player = state.glumPlayers[playerIdx];

    if (event.kind === 'glum_playSet') {
      var glumSet = event.glumSet;
      if (!glumIsValidSet(glumSet)) return fail('Cards must all be the same value (jokers are wild)');
      var topSet = state.pile.sets.length > 0 ? state.pile.sets[state.pile.sets.length - 1] : null;
      if (topSet) {
        if (glumSet.cards.length !== topSet.cards.length) {
          return fail('Must play ' + topSet.cards.length + ' card(s) to match pile');
        }
        if (glumSetValue(glumSet) <= glumSetValue(topSet)) {
          return fail('Must play a higher value than top of pile');
        }
      }

      // Match cards in hand
      var used = {}, indices = [], i, j, found;
      for (i = 0; i < glumSet.cards.length; i++) {
        found = false;
        for (j = 0; j < player.deck.length; j++) {
          if (!used[j] && glumCardsEqual(player.deck[j], glumSet.cards[i])) {
            used[j] = true;
            indices.push(j);
            found = true;
            break;
          }
        }
        if (!found) return fail('You do not have those cards');
      }

      var newHand = [];
      for (j = 0; j < player.deck.length; j++) {
        if (!used[j]) newHand.push(player.deck[j]);
      }
      player.deck = newHand;
      player.passed = false;
      state.pile.sets.push(glumSet);
      if (newHand.length === 0) {
        state.outIndex.push(playerIdx);
      }
      if (glumShouldReset(state)) {
        glumResetPlayRound(state, playerIdx);
      } else {
        state.currentPlayerIndex = glumNextActive(state, playerIdx);
      }
      return ok(state);
    }

    if (event.kind === 'glum_pass') {
      if (state.pile.sets.length === 0) return fail('Cannot pass on an empty pile');
      player.passed = true;
      var lastActive = glumFindLastActive(state);
      if (glumShouldReset(state)) {
        glumResetPlayRound(state, lastActive);
      } else {
        state.currentPlayerIndex = glumNextActive(state, playerIdx);
      }
      return ok(state);
    }

    return fail('Unknown Glum event');
  }

  function nextRoundGlum(prevState) {
    var state = clone(prevState);
    var i;
    for (i = 0; i < state.glumPlayers.length; i++) {
      state.rewards[i] = (state.rewards[i] || 0) - state.glumPlayers[i].deck.length;
    }
    var numDecks = state.playerIds.length >= 5 ? 2 : 1;
    var deck = shuffleArray(glumMakeDeck(numDecks));
    var perPlayer = Math.floor(deck.length / state.playerIds.length);
    for (i = 0; i < state.playerIds.length; i++) {
      state.glumPlayers[i] = {
        deck: deck.slice(i * perPlayer, (i + 1) * perPlayer),
        passed: false
      };
    }
    state.pile = { sets: [] };
    state.currentPlayerIndex = 0;
    state.outIndex = [];
    state.round = (state.round || 1) + 1;
    return state;
  }

  // =========================================================================
  // 5. AZUL (tile drafting, pattern lines, wall, floor line, scoring)
  // =========================================================================
  var AZUL_COLORS = ['blue', 'yellow', 'red', 'black', 'teal'];
  var AZUL_FLOOR_PENALTY = [1, 1, 2, 2, 2, 3, 3];

  function azulWallColor(row, col) {
    return AZUL_COLORS[(col - row + 5) % 5];
  }

  function azulWallCol(row, color) {
    var c;
    for (c = 0; c < 5; c++) {
      if (azulWallColor(row, c) === color) return c;
    }
    return -1;
  }

  function azulFactoryCount(playerCount) {
    if (playerCount <= 2) return 5;
    if (playerCount === 3) return 7;
    return 9;
  }

  function azulEmptyWall() {
    var wall = [];
    var r, c, row;
    for (r = 0; r < 5; r++) {
      row = [];
      for (c = 0; c < 5; c++) row.push(null);
      wall.push(row);
    }
    return wall;
  }

  function azulMakePlayer() {
    return {
      score: 0,
      patternLines: [[], [], [], [], []],
      wall: azulEmptyWall(),
      floor: [],
      hasMarker: false,
      lastFloorLoss: 0,
      bonusRows: 0,
      bonusCols: 0,
      bonusColors: 0
    };
  }

  function azulMakeBag() {
    var bag = [];
    var i, n;
    for (i = 0; i < AZUL_COLORS.length; i++) {
      for (n = 0; n < 20; n++) bag.push(AZUL_COLORS[i]);
    }
    return shuffleArray(bag);
  }

  function azulDrawTile(state) {
    if (state.bag.length === 0) {
      if (state.lid.length === 0) return null;
      state.bag = shuffleArray(state.lid);
      state.lid = [];
    }
    return state.bag.pop();
  }

  function azulFillFactories(state) {
    var f, t, tile, count;
    count = state.factories.length;
    state.factories = [];
    for (f = 0; f < count; f++) {
      var factory = [];
      for (t = 0; t < 4; t++) {
        tile = azulDrawTile(state);
        if (tile) factory.push(tile);
      }
      state.factories.push(factory);
    }
    state.center = { tiles: [], firstPlayer: true };
  }

  function azulTilesRemain(state) {
    var i;
    for (i = 0; i < state.factories.length; i++) {
      if (state.factories[i].length > 0) return true;
    }
    return state.center.tiles.length > 0;
  }

  function azulLineComplete(player, lineIdx) {
    return player.patternLines[lineIdx].length === lineIdx + 1;
  }

  function azulWallHasColor(player, row, color) {
    var c;
    for (c = 0; c < 5; c++) {
      if (player.wall[row][c] === color) return true;
    }
    return false;
  }

  function azulCanPlaceOnLine(player, lineIdx, color) {
    var line;
    if (lineIdx < 0 || lineIdx > 4) return false;
    line = player.patternLines[lineIdx];
    if (line.length >= lineIdx + 1) return false;
    if (line.length > 0 && line[0] !== color) return false;
    if (azulWallHasColor(player, lineIdx, color)) return false;
    return true;
  }

  function azulScorePlacement(wall, row, col) {
    var h = 1, v = 1, c, r;
    c = col - 1;
    while (c >= 0 && wall[row][c]) { h += 1; c -= 1; }
    c = col + 1;
    while (c < 5 && wall[row][c]) { h += 1; c += 1; }
    r = row - 1;
    while (r >= 0 && wall[r][col]) { v += 1; r -= 1; }
    r = row + 1;
    while (r < 5 && wall[r][col]) { v += 1; r += 1; }
    if (h === 1 && v === 1) return 1;
    return (h > 1 ? h : 0) + (v > 1 ? v : 0);
  }

  function azulFloorLoss(floorCount) {
    var n = floorCount;
    var loss = 0;
    var i;
    if (n > 7) n = 7;
    for (i = 0; i < n; i++) loss += AZUL_FLOOR_PENALTY[i];
    return loss;
  }

  function azulHasCompleteRow(player) {
    var r, c, full;
    for (r = 0; r < 5; r++) {
      full = true;
      for (c = 0; c < 5; c++) {
        if (!player.wall[r][c]) full = false;
      }
      if (full) return true;
    }
    return false;
  }

  function azulCompleteRowCount(player) {
    var r, c, full, n = 0;
    for (r = 0; r < 5; r++) {
      full = true;
      for (c = 0; c < 5; c++) {
        if (!player.wall[r][c]) full = false;
      }
      if (full) n += 1;
    }
    return n;
  }

  function azulAddToFloor(state, player, item) {
    if (player.floor.length < 7) {
      player.floor.push(item);
    } else if (item !== 'first') {
      state.lid.push(item);
    }
  }

  function azulWallTilePlayer(state, player) {
    var lineIdx, line, color, col, leftover, i;
    for (lineIdx = 0; lineIdx < 5; lineIdx++) {
      line = player.patternLines[lineIdx];
      if (line.length !== lineIdx + 1) continue;
      color = line[0];
      col = azulWallCol(lineIdx, color);
      if (col < 0 || player.wall[lineIdx][col]) {
        for (i = 0; i < line.length; i++) state.lid.push(line[i]);
        player.patternLines[lineIdx] = [];
        continue;
      }
      player.wall[lineIdx][col] = color;
      player.score += azulScorePlacement(player.wall, lineIdx, col);
      leftover = line.length - 1;
      for (i = 0; i < leftover; i++) state.lid.push(color);
      player.patternLines[lineIdx] = [];
    }
    player.lastFloorLoss = azulFloorLoss(player.floor.length);
    if (player.score < player.lastFloorLoss) player.score = 0;
    else player.score -= player.lastFloorLoss;
    for (i = 0; i < player.floor.length; i++) {
      if (player.floor[i] === 'first') player.hasMarker = true;
      else state.lid.push(player.floor[i]);
    }
    player.floor = [];
  }

  function azulApplyEndBonuses(player) {
    var rows = 0, cols = 0, colors = 0;
    var r, c, full, n, i, color;
    for (r = 0; r < 5; r++) {
      full = true;
      for (c = 0; c < 5; c++) if (!player.wall[r][c]) full = false;
      if (full) rows += 1;
    }
    for (c = 0; c < 5; c++) {
      full = true;
      for (r = 0; r < 5; r++) if (!player.wall[r][c]) full = false;
      if (full) cols += 1;
    }
    for (i = 0; i < AZUL_COLORS.length; i++) {
      color = AZUL_COLORS[i];
      n = 0;
      for (r = 0; r < 5; r++) {
        for (c = 0; c < 5; c++) {
          if (player.wall[r][c] === color) n += 1;
        }
      }
      if (n === 5) colors += 1;
    }
    player.bonusRows = rows;
    player.bonusCols = cols;
    player.bonusColors = colors;
    player.score += rows * 2 + cols * 7 + colors * 10;
  }

  function azulFinishGame(state) {
    var i, best = -1, bestRows = -1, winners = [];
    var p, rows;
    for (i = 0; i < state.azulPlayers.length; i++) {
      azulApplyEndBonuses(state.azulPlayers[i]);
    }
    for (i = 0; i < state.azulPlayers.length; i++) {
      p = state.azulPlayers[i];
      rows = azulCompleteRowCount(p);
      if (p.score > best || (p.score === best && rows > bestRows)) {
        best = p.score;
        bestRows = rows;
        winners = [state.playerIds[i]];
      } else if (p.score === best && rows === bestRows) {
        winners.push(state.playerIds[i]);
      }
    }
    state.winners = winners;
    state.phase = 'over';
    state.gameOver = true;
  }

  function azulStartNextRound(state) {
    var i, markerIdx = 0;
    for (i = 0; i < state.azulPlayers.length; i++) {
      if (state.azulPlayers[i].hasMarker) {
        markerIdx = i;
        state.azulPlayers[i].hasMarker = false;
      }
    }
    state.round += 1;
    state.currentPlayerIndex = markerIdx;
    state.firstPlayerId = state.playerIds[markerIdx];
    azulFillFactories(state);
    state.phase = 'offer';
  }

  function azulResolveWallPhase(state) {
    var i, ended = false;
    state.phase = 'wall';
    for (i = 0; i < state.azulPlayers.length; i++) {
      azulWallTilePlayer(state, state.azulPlayers[i]);
    }
    for (i = 0; i < state.azulPlayers.length; i++) {
      if (azulHasCompleteRow(state.azulPlayers[i])) ended = true;
    }
    if (ended) azulFinishGame(state);
    else azulStartNextRound(state);
  }

  function initAzul(players) {
    var ids = [];
    var azulPlayers = [];
    var i, nFact;
    for (i = 0; i < players.length; i++) {
      ids.push(players[i].id);
      azulPlayers.push(azulMakePlayer());
    }
    nFact = azulFactoryCount(ids.length);
    var state = {
      type: 'Azul',
      playerIds: ids,
      currentPlayerIndex: 0,
      firstPlayerId: ids[0],
      round: 1,
      phase: 'offer',
      gameOver: false,
      bag: azulMakeBag(),
      lid: [],
      factories: [],
      center: { tiles: [], firstPlayer: true },
      azulPlayers: azulPlayers,
      winners: [],
      lastMove: ''
    };
    for (i = 0; i < nFact; i++) state.factories.push([]);
    azulFillFactories(state);
    return state;
  }

  function isRoundOverAzul(state) {
    return !!(state && (state.gameOver || state.phase === 'over'));
  }

  function nextAzul(prevState, config, playerId, event) {
    var state = clone(prevState);
    var playerIdx, player, taken, rest, srcTiles, i, lineIdx, color;
    var takeFirst, placed, overflow, fromFactory, factoryIndex;

    if (isRoundOverAzul(state)) return fail('Game is over');
    if (state.phase !== 'offer') return fail('Not in the factory offer');
    playerIdx = indexOfVal(state.playerIds, playerId);
    if (playerIdx === -1) return fail('Player not in game');
    if (playerIdx !== state.currentPlayerIndex) return fail('Not your turn');
    if (!event || event.kind !== 'azul_take') return fail('Unknown Azul event');

    color = event.color;
    if (indexOfVal(AZUL_COLORS, color) === -1) return fail('Pick a tile color');
    lineIdx = event.line;
    if (typeof lineIdx !== 'number') lineIdx = parseInt(lineIdx, 10);
    if (isNaN(lineIdx) || lineIdx < -1 || lineIdx > 4) return fail('Pick a pattern line or the floor');

    player = state.azulPlayers[playerIdx];
    fromFactory = event.from === 'factory';
    factoryIndex = event.factoryIndex;
    if (fromFactory) {
      if (factoryIndex < 0 || factoryIndex >= state.factories.length) return fail('No such factory');
      srcTiles = state.factories[factoryIndex];
    } else if (event.from === 'center') {
      srcTiles = state.center.tiles;
    } else {
      return fail('Pick tiles from a factory or the center');
    }
    if (indexOfVal(srcTiles, color) === -1) return fail('That color is not there');

    if (lineIdx >= 0 && !azulCanPlaceOnLine(player, lineIdx, color)) {
      return fail('Those tiles cannot go on that pattern line');
    }

    taken = [];
    rest = [];
    for (i = 0; i < srcTiles.length; i++) {
      if (srcTiles[i] === color) taken.push(srcTiles[i]);
      else rest.push(srcTiles[i]);
    }

    takeFirst = false;
    if (fromFactory) {
      state.factories[factoryIndex] = [];
      for (i = 0; i < rest.length; i++) state.center.tiles.push(rest[i]);
    } else {
      state.center.tiles = rest;
      if (state.center.firstPlayer) {
        takeFirst = true;
        state.center.firstPlayer = false;
      }
    }

    if (takeFirst) azulAddToFloor(state, player, 'first');

    overflow = [];
    if (lineIdx < 0) {
      overflow = taken.slice();
    } else {
      placed = player.patternLines[lineIdx].slice();
      for (i = 0; i < taken.length; i++) {
        if (placed.length < lineIdx + 1) placed.push(color);
        else overflow.push(color);
      }
      player.patternLines[lineIdx] = placed;
    }
    for (i = 0; i < overflow.length; i++) azulAddToFloor(state, player, overflow[i]);

    state.lastMove = playerId + ' took ' + taken.length + ' ' + color;
    state.currentPlayerIndex = (playerIdx + 1) % state.playerIds.length;
    if (!azulTilesRemain(state)) azulResolveWallPhase(state);
    return ok(state);
  }

  // =========================================================================
  // Room & Multiplayer State Manager (used in-memory OR in JSContext server)
  // =========================================================================
  var rooms = {};

  function createRoom(gameType, adminId, adminName, config) {
    var code = makeCode();
    while (rooms[code]) code = makeCode();
    var room = {
      lobby: {
        code: code,
        gameType: gameType,
        adminId: adminId,
        gameStatus: 'lobby',
        players: [{ id: adminId, name: adminName || 'Player 1' }],
        config: config || {}
      },
      state: null,
      version: 1
    };
    rooms[code] = room;
    return room;
  }

  function joinRoom(code, playerId, playerName) {
    var room = rooms[code];
    if (!room) return fail('Room not found: ' + code);
    if (room.lobby.gameStatus !== 'lobby') {
      // Allow reconnect if player already in lobby
      var k;
      for (k = 0; k < room.lobby.players.length; k++) {
        if (room.lobby.players[k].id === playerId) return ok(room);
      }
      return fail('Game already started');
    }
    var i;
    for (i = 0; i < room.lobby.players.length; i++) {
      if (room.lobby.players[i].id === playerId) {
        room.lobby.players[i].name = playerName || room.lobby.players[i].name;
        room.version += 1;
        return ok(room);
      }
    }
    var maxPlayers = (room.lobby.gameType === 'Azul') ? 4 : 8;
    if (room.lobby.players.length >= maxPlayers) return fail(room.lobby.gameType === 'Azul' ? 'Azul is for 2-4 players' : 'Room is full');
    room.lobby.players.push({ id: playerId, name: playerName || ('Player ' + (room.lobby.players.length + 1)) });
    room.version += 1;
    return ok(room);
  }

  function startRoom(code, playerId) {
    var room = rooms[code];
    if (!room) return fail('Room not found');
    if (room.lobby.adminId !== playerId) return fail('Only host can start');
    var minPlayers = (room.lobby.gameType === 'Flixx') ? 1 : 2;
    if (room.lobby.players.length < minPlayers) {
      return fail(room.lobby.gameType + ' needs at least ' + minPlayers + ' players');
    }
    if (room.lobby.gameType === 'Azul' && room.lobby.players.length > 4) {
      return fail('Azul is for 2-4 players');
    }
    var gt = room.lobby.gameType;
    var players = room.lobby.players;
    if (gt === 'Flylo') room.state = initFlylo(players);
    else if (gt === 'Flixx') room.state = initFlixx(players);
    else if (gt === 'Fireworks') room.state = initFireworks(players);
    else if (gt === 'Glum') room.state = initGlum(players);
    else if (gt === 'Azul') room.state = initAzul(players);
    else return fail('Unknown game type: ' + gt);

    room.lobby.gameStatus = 'started';
    room.version += 1;
    return ok(room);
  }

  function applyRoomEvent(code, playerId, event) {
    var room = rooms[code];
    if (!room || !room.state) return fail('Game not started');
    var gt = room.state.type;
    var res;
    if (gt === 'Flylo') res = nextFlylo(room.state, room.lobby.config, playerId, event);
    else if (gt === 'Flixx') res = nextFlixx(room.state, room.lobby.config, playerId, event);
    else if (gt === 'Fireworks') res = nextFireworks(room.state, room.lobby.config, playerId, event);
    else if (gt === 'Glum') res = nextGlum(room.state, room.lobby.config, playerId, event);
    else if (gt === 'Azul') res = nextAzul(room.state, room.lobby.config, playerId, event);
    else return fail('Unknown game type');

    if (!res.ok) return res;
    room.state = res.state;
    room.version += 1;
    return ok(room);
  }

  function nextRoundRoom(code, playerId) {
    var room = rooms[code];
    if (!room || !room.state) return fail('Game not started');
    var gt = room.state.type;
    if (gt === 'Flylo') room.state = nextRoundFlylo(room.state);
    else if (gt === 'Glum') room.state = nextRoundGlum(room.state);
    else return fail('Next round not supported for ' + gt);
    room.version += 1;
    return ok(room);
  }

  function getRoom(code) {
    return rooms[code] || null;
  }

  function listRooms() {
    var out = [], k;
    for (k in rooms) {
      if (rooms.hasOwnProperty(k)) {
        out.push({
          code: rooms[k].lobby.code,
          gameType: rooms[k].lobby.gameType,
          gameStatus: rooms[k].lobby.gameStatus,
          playerCount: rooms[k].lobby.players.length
        });
      }
    }
    return out;
  }

  var WhitingEngine = {
    FLYLO_VALUES: FLYLO_VALUES,
    FLIXX_SCORE_MAP: FLIXX_SCORE_MAP,
    FLIXX_COLORS: FLIXX_COLORS,
    FLIXX_LOW_TO_HIGH: FLIXX_LOW_TO_HIGH,
    FW_COLORS: FW_COLORS,
    GLUM_FACE_MAP: GLUM_FACE_MAP,
    AZUL_COLORS: AZUL_COLORS,
    AZUL_FLOOR_PENALTY: AZUL_FLOOR_PENALTY,
    azulWallColor: azulWallColor,
    azulCanPlaceOnLine: azulCanPlaceOnLine,
    azulScorePlacement: azulScorePlacement,
    azulFloorLoss: azulFloorLoss,
    azulHasCompleteRow: azulHasCompleteRow,
    azulCompleteRowCount: azulCompleteRowCount,
    flyloVisibleTotal: flyloVisibleTotal,
    flyloSetupDone: flyloSetupDone,
    flyloPlayerReady: flyloPlayerReady,
    isRoundOverFlylo: isRoundOverFlylo,
    isGameOverFlylo: isGameOverFlylo,
    flixxPlayerScore: flixxPlayerScore,
    flixxCanMoveRow: flixxCanMoveRow,
    isRoundOverFlixx: isRoundOverFlixx,
    fwScore: fwScore,
    isRoundOverFireworks: isRoundOverFireworks,
    glumCardValue: glumCardValue,
    isRoundOverGlum: isRoundOverGlum,
    isGameOverGlum: isGameOverGlum,
    isRoundOverAzul: isRoundOverAzul,
    initFlylo: initFlylo,
    nextFlylo: nextFlylo,
    nextRoundFlylo: nextRoundFlylo,
    initFlixx: initFlixx,
    nextFlixx: nextFlixx,
    initFireworks: initFireworks,
    nextFireworks: nextFireworks,
    initGlum: initGlum,
    nextGlum: nextGlum,
    nextRoundGlum: nextRoundGlum,
    initAzul: initAzul,
    nextAzul: nextAzul,
    createRoom: createRoom,
    joinRoom: joinRoom,
    startRoom: startRoom,
    applyRoomEvent: applyRoomEvent,
    nextRoundRoom: nextRoundRoom,
    getRoom: getRoom,
    listRooms: listRooms,
    // JSON string wrappers for Objective-C JSContext
    rpcCreateRoom: function (jsonStr) {
      var p = JSON.parse(jsonStr);
      return JSON.stringify(ok(createRoom(p.gameType, p.playerId, p.playerName, p.config)));
    },
    rpcJoinRoom: function (jsonStr) {
      var p = JSON.parse(jsonStr);
      return JSON.stringify(joinRoom(p.code, p.playerId, p.playerName));
    },
    rpcStartRoom: function (jsonStr) {
      var p = JSON.parse(jsonStr);
      return JSON.stringify(startRoom(p.code, p.playerId));
    },
    rpcApplyEvent: function (jsonStr) {
      var p = JSON.parse(jsonStr);
      return JSON.stringify(applyRoomEvent(p.code, p.playerId, p.event));
    },
    rpcNextRound: function (jsonStr) {
      var p = JSON.parse(jsonStr);
      return JSON.stringify(nextRoundRoom(p.code, p.playerId));
    },
    rpcGetRoom: function (code) {
      var r = getRoom(code);
      return r ? JSON.stringify(ok(r)) : JSON.stringify(fail('Room not found'));
    },
    rpcListRooms: function () {
      return JSON.stringify({ ok: true, rooms: listRooms() });
    }
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = WhitingEngine;
  } else {
    root.WhitingEngine = WhitingEngine;
  }
})(typeof window !== 'undefined' ? window : this);
