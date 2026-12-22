var assert = require('assert');
var E = require('./engine.js');

// 1. Flylo: setup, draw, replace, threesome, nextRound
var r1 = E.createRoom('Flylo', 'p1', 'Alice');
assert.strictEqual(E.joinRoom(r1.lobby.code, 'p2', 'Bob').ok, true);
assert.strictEqual(E.startRoom(r1.lobby.code, 'p1').ok, true);
var room = E.getRoom(r1.lobby.code);
assert.strictEqual(room.state.flyloPlayers[0].deck.cards.length, 12);
assert.strictEqual(E.applyRoomEvent(r1.lobby.code, 'p1', { kind: 'flip', index: 0 }).ok, true);
assert.strictEqual(E.applyRoomEvent(r1.lobby.code, 'p1', { kind: 'flip', index: 1 }).ok, true);
assert.strictEqual(E.applyRoomEvent(r1.lobby.code, 'p2', { kind: 'flip', index: 0 }).ok, true);
assert.strictEqual(E.applyRoomEvent(r1.lobby.code, 'p2', { kind: 'flip', index: 1 }).ok, true);
assert.strictEqual(E.flyloSetupDone(E.getRoom(r1.lobby.code).state), true);
var curPid = E.getRoom(r1.lobby.code).state.playerIds[E.getRoom(r1.lobby.code).state.currentPlayerIndex];
assert.strictEqual(E.applyRoomEvent(r1.lobby.code, curPid, { kind: 'draw', fromDiscard: false }).ok, true);
assert.strictEqual(E.applyRoomEvent(r1.lobby.code, curPid, { kind: 'replace', index: 2 }).ok, true);
// Verify 3-match column clear (indices 0,1,2)
var fRoom = E.getRoom(r1.lobby.code);
fRoom.state.flyloPlayers[0].deck.cards[0] = { number: 'p5', flipped: true };
fRoom.state.flyloPlayers[0].deck.cards[1] = { number: 'p5', flipped: true };
fRoom.state.flyloPlayers[0].deck.cards[2] = { number: 'p9', flipped: false };
fRoom.state.currentPlayerIndex = 0;
fRoom.state.flyloPlayers[0].card = { number: 'p5', flipped: true };
fRoom.state.flyloPlayers[0].fromDiscard = false;
assert.strictEqual(E.applyRoomEvent(r1.lobby.code, 'p1', { kind: 'replace', index: 2 }).ok, true);
assert.strictEqual(E.getRoom(r1.lobby.code).state.flyloPlayers[0].deck.cards.length, 9, 'Matching column of 3 must clear');
var nr = E.nextRoundFlylo(E.getRoom(r1.lobby.code).state);
assert.strictEqual(nr.round, 2);

// 2. Flixx: solo roll, mark white sum, pass
var r2 = E.createRoom('Flixx', 'p1', 'Alice');
assert.strictEqual(E.startRoom(r2.lobby.code, 'p1').ok, true);
assert.strictEqual(E.applyRoomEvent(r2.lobby.code, 'p1', { kind: 'roll' }).ok, true);
var fl = E.getRoom(r2.lobby.code).state;
var wSum = fl.currentRoll.white1.value + fl.currentRoll.white2.value;
assert.strictEqual(E.applyRoomEvent(r2.lobby.code, 'p1', { kind: 'takeRoll', color: 'red', index: wSum }).ok, true);
assert.strictEqual(E.applyRoomEvent(r2.lobby.code, 'p1', { kind: 'pass' }).ok, true);
assert.strictEqual(E.getRoom(r2.lobby.code).state.rolled, false);

// 3. Fireworks: final countdown fix (draw last card gives other players 1 turn!)
var r3 = E.createRoom('Fireworks', 'p1', 'Alice');
E.joinRoom(r3.lobby.code, 'p2', 'Bob');
E.startRoom(r3.lobby.code, 'p1');
var fwRoom = E.getRoom(r3.lobby.code);
fwRoom.state.drawPile.cards = [{ color: 'red', number: 1, hintedColor: null, hintedNumber: null }];
var discardRes = E.applyRoomEvent(r3.lobby.code, 'p1', { kind: 'fw_discard', cardIndex: 0 });
assert.strictEqual(discardRes.ok, true);
assert.strictEqual(E.isRoundOverFireworks(discardRes.state.state), false, 'Other player must still get final turn');
assert.strictEqual(discardRes.state.state.currentPlayerIndex, 1);
var p2Res = E.applyRoomEvent(r3.lobby.code, 'p2', { kind: 'fw_discard', cardIndex: 0 });
assert.strictEqual(p2Res.ok, true);
assert.strictEqual(E.isRoundOverFireworks(p2Res.state.state), true, 'Game ends after final turn returns to drawer');

// 4. Glum: play normal + all-joker set + pass
var r4 = E.createRoom('Glum', 'p1', 'Alice');
E.joinRoom(r4.lobby.code, 'p2', 'Bob');
E.joinRoom(r4.lobby.code, 'p3', 'Carol');
E.startRoom(r4.lobby.code, 'p1');
var gState = E.getRoom(r4.lobby.code).state;
gState.glumPlayers[0].deck = [{ kind: 'normal', suit: 'spades', value: 'five' }, { kind: 'joker' }];
gState.glumPlayers[1].deck = [{ kind: 'joker' }, { kind: 'normal', suit: 'hearts', value: 'three' }];
assert.strictEqual(E.applyRoomEvent(r4.lobby.code, 'p1', {
  kind: 'glum_playSet',
  glumSet: { cards: [{ kind: 'normal', suit: 'spades', value: 'five' }], declaredValue: null }
}).ok, true);
assert.strictEqual(E.applyRoomEvent(r4.lobby.code, 'p2', {
  kind: 'glum_playSet',
  glumSet: { cards: [{ kind: 'joker' }], declaredValue: null }
}).ok, true);

console.log('ALL ENGINE TESTS PASSED');
