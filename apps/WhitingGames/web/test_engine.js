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

// 5. Azul: setup, factory leftover, first-player marker, pattern/wall rules, scoring
assert.strictEqual(E.azulWallColor(0, 0), 'blue');
assert.strictEqual(E.azulWallColor(1, 0), 'teal');
assert.strictEqual(E.azulFloorLoss(0), 0);
assert.strictEqual(E.azulFloorLoss(4), 6);
assert.strictEqual(E.azulFloorLoss(7), 14);

var r5 = E.createRoom('Azul', 'p1', 'Alice');
E.joinRoom(r5.lobby.code, 'p2', 'Bob');
assert.strictEqual(E.startRoom(r5.lobby.code, 'p1').ok, true);
var aRoom = E.getRoom(r5.lobby.code);
assert.strictEqual(aRoom.state.factories.length, 5);
assert.strictEqual(aRoom.state.factories[0].length, 4);
assert.strictEqual(aRoom.state.bag.length, 80);
assert.strictEqual(aRoom.state.center.firstPlayer, true);

aRoom.state.factories[0] = ['blue', 'blue', 'red', 'yellow'];
aRoom.state.currentPlayerIndex = 0;
assert.strictEqual(E.applyRoomEvent(r5.lobby.code, 'p1', {
  kind: 'azul_take', from: 'factory', factoryIndex: 0, color: 'blue', line: 1
}).ok, true);
aRoom = E.getRoom(r5.lobby.code);
assert.strictEqual(aRoom.state.azulPlayers[0].patternLines[1].length, 2);
assert.strictEqual(aRoom.state.factories[0].length, 0);
assert.ok(aRoom.state.center.tiles.indexOf('red') !== -1);
assert.ok(aRoom.state.center.tiles.indexOf('yellow') !== -1);

aRoom.state.center.tiles = ['red', 'red', 'black'];
aRoom.state.center.firstPlayer = true;
aRoom.state.currentPlayerIndex = 1;
assert.strictEqual(E.applyRoomEvent(r5.lobby.code, 'p2', {
  kind: 'azul_take', from: 'center', color: 'red', line: 0
}).ok, true);
aRoom = E.getRoom(r5.lobby.code);
assert.strictEqual(aRoom.state.azulPlayers[1].patternLines[0][0], 'red');
assert.strictEqual(aRoom.state.azulPlayers[1].floor.indexOf('first') !== -1, true);
assert.strictEqual(aRoom.state.azulPlayers[1].floor.indexOf('red') !== -1, true);

aRoom.state.azulPlayers[0].wall[1][2] = 'yellow';
aRoom.state.azulPlayers[0].patternLines[1] = [];
aRoom.state.currentPlayerIndex = 0;
aRoom.state.factories[1] = ['yellow', 'yellow', 'blue', 'black'];
assert.strictEqual(E.applyRoomEvent(r5.lobby.code, 'p1', {
  kind: 'azul_take', from: 'factory', factoryIndex: 1, color: 'yellow', line: 1
}).ok, false, 'Cannot place a color already on that wall row');

var wall = [
  [null, null, null, null, null],
  [null, null, null, null, null],
  [null, null, null, null, null],
  [null, null, null, null, null],
  [null, null, null, null, null]
];
assert.strictEqual(E.azulScorePlacement(wall, 2, 2), 1);
wall[2][1] = 'teal';
wall[2][2] = 'blue';
assert.strictEqual(E.azulScorePlacement(wall, 2, 2), 2);
wall[1][2] = 'black';
assert.strictEqual(E.azulScorePlacement(wall, 2, 2), 4);

aRoom.state.factories = [[], [], [], [], []];
aRoom.state.center = { tiles: [], firstPlayer: false };
aRoom.state.azulPlayers[0].patternLines = [['blue'], [], [], [], []];
aRoom.state.azulPlayers[0].floor = [];
aRoom.state.azulPlayers[0].score = 4;
aRoom.state.azulPlayers[1].patternLines = [[], [], [], [], []];
aRoom.state.azulPlayers[1].floor = ['first'];
aRoom.state.azulPlayers[1].score = 3;
aRoom.state.phase = 'offer';
aRoom.state.currentPlayerIndex = 0;
aRoom.state.factories[0] = ['red'];
assert.strictEqual(E.applyRoomEvent(r5.lobby.code, 'p1', {
  kind: 'azul_take', from: 'factory', factoryIndex: 0, color: 'red', line: -1
}).ok, true);
aRoom = E.getRoom(r5.lobby.code);
assert.strictEqual(aRoom.state.round, 2);
assert.strictEqual(aRoom.state.azulPlayers[0].wall[0][0], 'blue');
assert.strictEqual(aRoom.state.azulPlayers[0].score, 4);
assert.strictEqual(aRoom.state.azulPlayers[1].score, 2);
assert.strictEqual(aRoom.state.currentPlayerIndex, 1);

var r6 = E.createRoom('Azul', 'p1', 'Alice');
E.joinRoom(r6.lobby.code, 'p2', 'Bob');
E.joinRoom(r6.lobby.code, 'p3', 'Carol');
E.joinRoom(r6.lobby.code, 'p4', 'Dan');
assert.strictEqual(E.joinRoom(r6.lobby.code, 'p5', 'Eve').ok, false);

console.log('ALL ENGINE TESTS PASSED');
