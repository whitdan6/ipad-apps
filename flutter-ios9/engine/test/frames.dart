import 'dart:ui';

/// Stage 2 check: count frame callbacks and report once a second for 10 s.
void main() {
  final d = PlatformDispatcher.instance;
  print('dart: main() running, locale=${d.locale}, views=${d.views.length}');
  void size(String when) {
    final v = d.views.first;
    print('dart: $when: screen ${v.physicalSize}, ratio ${v.devicePixelRatio}, top inset ${v.padding.top}, lifecycle ${d.initialLifecycleState}');
  }

  size('at start');
  var count = 0, seconds = 0;
  Duration? start;
  d.onMetricsChanged = () => size('metrics changed');
  d.onPointerDataPacket = (p) => print('dart: touch ${p.data.first.change} at ${p.data.first.physicalX.round()},${p.data.first.physicalY.round()}');
  d.onBeginFrame = (now) {
    start ??= now;
    count++;
    final ms = (now - start!).inMilliseconds;
    if (ms >= 1000) {
      print('dart: ${(count * 1000 / ms).toStringAsFixed(1)} frame callbacks per second');
      count = 0;
      start = now;
      if (++seconds == 10) size('DONE');
    }
  };
  d.onDrawFrame = () {
    if (seconds < 10) d.scheduleFrame();
  };
  d.scheduleFrame();
}
