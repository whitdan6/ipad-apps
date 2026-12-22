import 'dart:ui';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_games/common/state.dart';
import 'package:flutter_games/common/theme.dart';
import 'package:flutter_games/screens/flylo.dart';

/// The Flylo board and carousel, sliding and flipping by themselves.
void main() => runApp(MaterialApp(theme: darkTheme, home: const Bench()));

class Bench extends StatefulWidget {
  const Bench({super.key});
  @override
  State<Bench> createState() => _BenchState();
}

class _BenchState extends State<Bench> {
  final c = CarouselSliderController();
  final t = <FrameTiming>[];
  var flipped = 4;
  var shown = true;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addTimingsCallback(t.addAll);
    run();
  }

  Future<void> measure(String name, Future<void> Function() f) async {
    t.clear();
    await f();
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final x = [...t];
    if (x.isEmpty) return;
    String s(Duration Function(FrameTiming) f) {
      final ms = [for (final q in x) f(q).inMicroseconds / 1000]..sort();
      return '${ms[ms.length ~/ 2].toStringAsFixed(1)}/${ms[ms.length * 9 ~/ 10].toStringAsFixed(1)}/${ms.last.toStringAsFixed(0)}';
    }
    var gap = 0.0, missed = 0;
    for (var i = 1; i < x.length; i++) {
      final g = (x[i].timestampInMicroseconds(FramePhase.rasterFinish) - x[i - 1].timestampInMicroseconds(FramePhase.rasterFinish)) / 1000;
      if (g < 600 && g > gap) gap = g;
      if (g < 600 && g > 25) missed++;
    }
    debugPrint('bench: $name: ${x.length} frames, $missed late, longest gap ${gap.toStringAsFixed(0)} ms | build ${s((q) => q.buildDuration)} | raster ${s((q) => q.rasterDuration)}');
  }

  Future<void> run() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    for (var i = 1; i <= 6; i++) {
      await measure('slide $i', () => c.animateToPage(i % 3));
    }
    for (var i = 0; i < 6; i++) {
      await measure('flip $i', () async => setState(() => flipped++));
      await measure('draw card $i', () async => setState(() => shown = !shown));
    }
    await measure('slide again', () => c.animateToPage(1));
    debugPrint('bench: done');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Flylo')),
    body: Column(children: [
      Expanded(flex: 5, child: LayoutBuilder(builder: (context, constraints) => CarouselSlider.builder(
        carouselController: c,
        options: CarouselOptions(viewportFraction: .8, height: constraints.maxHeight, enlargeCenterPage: true),
        itemCount: 3,
        itemBuilder: (context, index, _) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text("Player $index's turn", style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(['Blue Whale (you)', 'Green Ferret', 'Orange Tiger'][index]),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Current Total: ${index * 7 + 5}'), Text('Overall Score: ${index * 13 + 2}')]),
          const SizedBox(height: 10),
          SizedBox(height: constraints.maxHeight * .7, width: constraints.maxWidth * .9, child: Center(child: GridView.count(
            shrinkWrap: true, scrollDirection: Axis.horizontal, crossAxisCount: 3, childAspectRatio: 2,
            children: [for (var i = 0; i < 12; i++) FlyloCard(GameCard(CardNum.values[(i * 4 + index * 5) % 15], flipped: i < flipped))],
          ))),
        ])),
      ))),
      Expanded(flex: 2, child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [const FlyloCard(GameCard(CardNum.p3)), SizedBox(width: 80, height: 100, child: AnimatedAlign(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic, alignment: shown ? Alignment.center : const Alignment(1.4, 1.4), child: const FlyloCard(GameCard(CardNum.p9, flipped: true))))]))),
    ]),
  );
}
