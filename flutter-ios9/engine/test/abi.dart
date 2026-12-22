import 'dart:ffi';

double _cb(int a, double b, double c, int d, double e, double f) => a + b * 10 + c * 100 + d * 1000 + e * 10000 + f * 100000;

void checkAbi() {
  final lib = DynamicLibrary.process();
  var bad = 0;
  void check(String name, num got, num want) {
    if (got != want) bad++;
    if (got != want) print('dart: ABI $name WRONG: got $got, want $want');
  }

  final split = lib.lookupFunction<Double Function(Pointer<Void>, Double, Double, Double),
      double Function(Pointer<Void>, double, double, double)>('abi_split');
  var one = 1.5 + DateTime.now().year - DateTime.now().year; // not a constant
  check('split', split(nullptr, one, 2.5, 3.5), 178.5);
  check('split const', split(nullptr, 1.5, 2.5, 3.5), 178.5);
  final five = lib.lookupFunction<Double Function(Int, Int, Int, Int, Int, Double, Double, Int),
      double Function(int, int, int, int, int, double, double, int)>('abi_five');
  check('five', five(1, 2, 3, 4, 5, one, 2.5, 6), 62665);
  final long = lib.lookupFunction<Int64 Function(Int, Int64, Int, Int64), int Function(int, int, int, int)>('abi_long');
  check('long', long(1, 0x100000002, 3, 0x200000004), 1 + 0x100000002 * 10 + 300 + 0x200000004 * 1000);
  final mixed = lib.lookupFunction<Double Function(Float, Double, Float, Int64, Double, Float),
      double Function(double, double, double, int, double, double)>('abi_mixed');
  check('mixed', mixed(one, 2.5, 3.5, 4, 5.5, 6.5), 709376.5);
  final rect = lib.lookupFunction<Double Function(Pointer<Void>, Double, Double, Double, Double, Pointer<Void>, Pointer<Void>, Int),
      double Function(Pointer<Void>, double, double, double, double, Pointer<Void>, Pointer<Void>, int)>('abi_rect');
  check('rect', rect(nullptr, one, 2.5, 3.5, 4.5, nullptr, nullptr, 5), 54876.5);
  final callback = lib.lookupFunction<Double Function(Pointer<NativeFunction<Double Function(Int, Double, Double, Int64, Float, Double)>>),
      double Function(Pointer<NativeFunction<Double Function(Int, Double, Double, Int64, Float, Double)>>)>('abi_callback');
  check('callback', callback(Pointer.fromFunction(_cb, -1.0)), 1 + 25 + 350 + 4000 + 55000 + 650000);
  print(bad == 0 ? 'dart: ABI checks passed' : 'dart: ABI checks FAILED: $bad');
}
