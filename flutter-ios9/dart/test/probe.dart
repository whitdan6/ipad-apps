import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

int fails = 0;
void check(String name, Object? got, Object? want) {
  final ok = '$got' == '$want';
  if (!ok) fails++;
  print('${ok ? "ok  " : "FAIL"} $name: $got${ok ? "" : "  (want $want)"}');
}

@pragma('vm:never-inline')
int idiv(int a, int b) => a ~/ b;
@pragma('vm:never-inline')
int imod(int a, int b) => a % b;
@pragma('vm:never-inline')
double fdiv(double a, double b) => a / b;

sealed class Shape {}
class Sq extends Shape { Sq(this.s); final double s; }
class Ci extends Shape { Ci(this.r); final double r; }
double area(Shape x) => switch (x) { Sq(:final s) => s * s, Ci(:final r) => math.pi * r * r };

@Native<Int32 Function(Int32)>(symbol: 'abs')
external int cAbs(int x);

typedef Cmp = Int32 Function(Pointer<Int32>, Pointer<Int32>);
int cmp(Pointer<Int32> a, Pointer<Int32> b) => a.value - b.value;

final class Pair extends Struct { @Int64() external int a; @Double() external double b; }

int fib(int n) => n < 2 ? n : fib(n - 1) + fib(n - 2);

Future<void> main(List<String> args) async {
  check('idiv', idiv(1000003, 7), 142857);
  check('idiv neg', idiv(-1000003, 7), -142857);
  check('idiv 64', idiv(9007199254740993, 12345), 729623268913);
  check('mod', imod(-17, 5), 3);
  check('mul 64', idiv(1 << 40, 1) * 12345, 13573471044894720);
  check('shift', (1 << 62) >> 31, 2147483648);
  check('double', fdiv(1, 3), '0.3333333333333333');
  check('sin', math.sin(1).toStringAsFixed(12), '0.841470984808');
  check('to int', (1e15 + 0.5).truncate(), 1000000000000000);
  check('bigint', BigInt.from(2).pow(200), '1606938044258990275541962092341162602522202993782792835301376');
  try { idiv(1, 0); check('div zero', 'no throw', 'throw'); } on UnsupportedError { check('div zero', 'throw', 'throw'); }
  try { [1][5]; } on RangeError catch (e, st) { check('exception', st.toString().isNotEmpty, true); }
  check('sealed', area(Ci(2)).toStringAsFixed(3), '12.566');
  final (a, b: c) = (1, b: 'x'); check('record', '$a$c', '1x');
  check('json', jsonEncode(jsonDecode('{"a":[1,2.5,null,"é"]}')), '{"a":[1,2.5,null,"é"]}');
  check('regexp', RegExp(r'(\d+)-(\w+)').firstMatch('zz 42-abc')!.group(2), 'abc');
  final f = Float32x4(1, 2, 3, 4) * Float32x4(2, 2, 2, 2); check('simd', f.w, 8.0);
  check('float32', (Float32List(1)..[0] = 0.1)[0], '0.10000000149011612');
  // Garbage collection with a surviving graph.
  final keep = <int, List<int>>{};
  for (var i = 0; i < 400000; i++) { final l = List.filled(20, i); if (i % 1000 == 0) keep[i] = l; }
  check('gc', keep.entries.every((e) => e.value.every((v) => v == e.key)), true);
  check('isolate', await Isolate.run(() => fib(24)), 46368);
  check('4 isolates', (await Future.wait([for (var i = 0; i < 4; i++) Isolate.run(() => fib(20 + i))])).join(','), '6765,10946,17711,28657');
  final sw = Stopwatch()..start(); await Future.delayed(const Duration(milliseconds: 200));
  check('timer', sw.elapsedMilliseconds >= 199 && sw.elapsedMilliseconds < 400, true);
  // FFI
  final lib = DynamicLibrary.process();
  check('ffi native', cAbs(-5), 5);
  final malloc = lib.lookupFunction<Pointer<Void> Function(Size), Pointer<Void> Function(int)>('malloc');
  final pow = lib.lookupFunction<Double Function(Double, Double), double Function(double, double)>('pow');
  check('ffi double', pow(2, 0.5).toStringAsFixed(10), '1.4142135624');
  final llabs = lib.lookupFunction<Int64 Function(Int64), int Function(int)>('llabs');
  check('ffi int64', llabs(-(1 << 40)), 1 << 40);
  final p = malloc(40).cast<Int32>();
  for (var i = 0; i < 10; i++) p[i] = (i * 7) % 10;
  final qsort = lib.lookupFunction<Void Function(Pointer<Int32>, Size, Size, Pointer<NativeFunction<Cmp>>), void Function(Pointer<Int32>, int, int, Pointer<NativeFunction<Cmp>>)>('qsort');
  qsort(p, 10, 4, Pointer.fromFunction<Cmp>(cmp, 0));
  check('ffi callback', [for (var i = 0; i < 10; i++) p[i]].join(), '0123456789');
  final nc = NativeCallable<Cmp>.isolateLocal(cmp, exceptionalReturn: 0);
  p[0] = 99; qsort(p, 10, 4, nc.nativeFunction); nc.close();
  check('ffi NativeCallable', p[9], 99);
  final s = malloc(32).cast<Pair>(); s.ref.a = 1 << 50; s.ref.b = 2.5;
  check('ffi struct', '${sizeOf<Pair>()} ${s.ref.a + s.ref.b}', '16 1125899906842626.5');
  final tmp = File('${Directory.systemTemp.path}/dart_probe.txt')..writeAsStringSync('hé');
  check('file', tmp.readAsStringSync(), 'hé'); tmp.deleteSync();
  final srv = await ServerSocket.bind('127.0.0.1', 0); srv.listen((s) { s.write('hi'); s.close(); });
  final sock = await Socket.connect('127.0.0.1', srv.port); check('socket', await utf8.decodeStream(sock), 'hi'); await srv.close();
  print('arch ${Abi.current()}  cpus ${Platform.numberOfProcessors}  rss ${ProcessInfo.currentRss >> 20} MB');
  sw..reset()..start(); final r = fib(32); print('fib(32)=$r in ${sw.elapsedMilliseconds} ms');
  print(fails == 0 ? 'ALL PASSED' : '$fails FAILED');
  exit(fails);
}
