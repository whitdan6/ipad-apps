import 'dart:math' as math;
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'abi.dart';

/// Stage 3 check: Flutter's counter app, with an animation and frame timings in the log.
void main() {
  checkAbi();
  FlutterError.onError = (d) => print('dart: ERROR ${d.exceptionAsString()}\n${d.stack}');
  WidgetsFlutterBinding.ensureInitialized();
  final timings = <FrameTiming>[];
  SchedulerBinding.instance.addTimingsCallback((list) {
    if (timings.isEmpty) print('dart: first frame drawn');
    timings.addAll(list);
    if (timings.length < 300) return;
    final us = timings.last.timestampInMicroseconds(FramePhase.rasterFinish) -
        timings.first.timestampInMicroseconds(FramePhase.rasterFinish);
    String ms(Iterable<Duration> d) =>
        (d.fold(0, (a, b) => a + b.inMicroseconds) / d.length / 1000).toStringAsFixed(1);
    print('dart: ${((timings.length - 1) * 1e6 / us).toStringAsFixed(1)} fps, '
        'build ${ms(timings.map((t) => t.buildDuration))} ms, '
        'raster ${ms(timings.map((t) => t.rasterDuration))} ms');
    timings.removeRange(0, timings.length - 1);
  });
  runApp(MaterialApp(
    title: 'Flutter on iOS 9',
    theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
    home: const Counter(),
  ));
}

class Counter extends StatefulWidget {
  const Counter({super.key});
  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> with SingleTickerProviderStateMixin {
  int _count = 0;
  late final _spin = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _add() {
    setState(() => _count++);
    print('dart: button pressed, count $_count');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: const Text('Current Flutter on iOS 9'),
        ),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            AnimatedBuilder(
              animation: _spin,
              builder: (_, child) => Transform.rotate(angle: _spin.value * 2 * math.pi, child: child),
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.orange, Colors.pink, Colors.indigo]),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: const [BoxShadow(blurRadius: 16, color: Colors.black38, offset: Offset(0, 6))],
                ),
              ),
            ),
            const SizedBox(height: 48),
            const Text('You have pushed the button this many times:'),
            Text('$_count', style: Theme.of(context).textTheme.displayLarge),
          ]),
        ),
        floatingActionButton: FloatingActionButton(onPressed: _add, child: const Icon(Icons.add)),
      );
}
