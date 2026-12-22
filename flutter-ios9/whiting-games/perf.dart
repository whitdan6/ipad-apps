import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_games/main.dart' as app;

/// Runs the app and logs how long frames take, in groups of animation.
/// Build with PERF=1.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final run = <FrameTiming>[];
  void flush() {
    if (run.length > 3) {
      String stats(Duration Function(FrameTiming) f) {
        final ms = [for (final t in run) f(t).inMicroseconds / 1000]..sort();
        return 'mid ${ms[ms.length ~/ 2].toStringAsFixed(0)} p90 ${ms[ms.length * 9 ~/ 10].toStringAsFixed(0)} max ${ms.last.toStringAsFixed(0)}';
      }

      final time = run.last.timestampInMicroseconds(FramePhase.rasterFinish) - run.first.timestampInMicroseconds(FramePhase.vsyncStart);
      final slow = run.where((t) => t.buildDuration.inMilliseconds > 16 || t.rasterDuration.inMilliseconds > 16).length;
      debugPrint('perf: ${run.length} frames in ${time ~/ 1000} ms, $slow slow | build ${stats((t) => t.buildDuration)} | '
          'raster ${stats((t) => t.rasterDuration)} | pictures ${run.last.pictureCacheCount}');
    }
    run.clear();
  }

  SchedulerBinding.instance.addTimingsCallback((timings) {
    for (final t in timings) {
      if (run.isNotEmpty &&
          t.timestampInMicroseconds(FramePhase.vsyncStart) - run.last.timestampInMicroseconds(FramePhase.rasterFinish) > 250000) {
        flush();
      }
      run.add(t);
      if (run.length >= 120) flush();
    }
  });
  app.main();
}
