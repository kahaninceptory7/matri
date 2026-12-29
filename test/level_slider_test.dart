import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matri/core/theme/app_colors.dart';
import 'package:matri/core/widgets/level_slider.dart';

void main() {
  testWidgets('snaps tap and drag to tick indices and ignores no-op moves',
      (WidgetTester tester) async {
    final List<double> flow = <double>[];
    await tester.pumpWidget(_host(
      max: 4,
      tickCount: 5,
      initial: 2,
      width: 304,
      onEmit: (double v) => flow.add(v),
    ));

    final Rect r = tester.getRect(find.byType(LevelSlider));
    expect(r.width, 304);
    expect(r.height, 32);

    // Tap near tick 1 (center at local x = 8 + 72 = 80, we tap 10px left of it).
    await tester.tapAt(Offset(r.left + 70, r.center.dy));
    await tester.pump();
    expect(flow, isNotEmpty);
    expect(flow.last, 1);
    expect(tester.widget<LevelSlider>(find.byType(LevelSlider)).value, 1);

    // Small drag around current thumb at tick 1 stays within its snap band.
    final int countAfterTap = flow.length;
    final TestGesture gesture =
        await tester.startGesture(Offset(r.left + 80, r.center.dy));
    await gesture.moveBy(const Offset(4, 0));
    await gesture.up();
    await tester.pump();
    expect(flow.length, countAfterTap);

    // Long drags clamp to ends and emit only integer indices.
    await tester.drag(find.byType(LevelSlider), const Offset(-400, 0));
    await tester.pump();
    expect(flow.last, 0);
    await tester.drag(find.byType(LevelSlider), const Offset(600, 0));
    await tester.pump();
    expect(flow.last, 4);
    for (final double v in flow) {
      expect(v % 1, 0);
      expect(v, inInclusiveRange(0, 4));
    }

    // 10-tick pain scale: tick centers at local 8 + 32*i.
    final List<double> pain = <double>[];
    await tester.pumpWidget(_host(
      max: 9,
      tickCount: 10,
      initial: 6,
      width: 304,
      onEmit: (double v) => pain.add(v),
    ));
    final Rect pr = tester.getRect(find.byType(LevelSlider));
    await tester
        .tapAt(Offset(pr.left + 8 + 32 * 5 + 3, pr.center.dy)); // near tick 5
    await tester.pump();
    expect(pain.last, 5);
    await tester.tapAt(Offset(pr.right - 1, pr.center.dy)); // near right end
    await tester.pump();
    expect(pain.last, 9);
    await tester.drag(find.byType(LevelSlider), const Offset(-600, 0));
    await tester.pump();
    expect(pain.last, 0);
  });

  testWidgets('clamps to ends and steps one tick in semantics',
      (WidgetTester tester) async {
    final List<double> out = <double>[];
    await tester.pumpWidget(_host(
      max: 4,
      tickCount: 5,
      initial: 4,
      width: 304,
      onEmit: (double v) => out.add(v),
    ));

    Semantics semanticsWidget() =>
        tester.widget<Semantics>(find.byWidgetPredicate(
            (Widget w) => w is Semantics && w.properties.slider == true));

    semanticsWidget().properties.onIncrease!();
    await tester.pump();
    expect(out, isEmpty); // already at max 4

    semanticsWidget().properties.onDecrease!();
    await tester.pump();
    expect(out, <double>[3]);

    out.clear();
    await tester.pumpWidget(_host(
      max: 9,
      tickCount: 10,
      initial: 6,
      width: 304,
      onEmit: (double v) => out.add(v),
    ));
    semanticsWidget().properties.onIncrease!();
    await tester.pump();
    expect(out, <double>[7]);
  });

  testWidgets('paints white track, brand active fill, contrast ticks and thumb',
      (WidgetTester tester) async {
    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: SizedBox(
                width: 304,
                height: 32,
                child: LevelSlider(
                  value: 1,
                  max: 4,
                  tickCount: 5,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.runAsync(() async {
      final RenderRepaintBoundary boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 1);
      final ByteData bytes =
          (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      int argb(int x, int y) {
        final int o = (y * image.width + x) * 4;
        return (bytes.getUint8(o + 3) << 24) |
            (bytes.getUint8(o) << 16) |
            (bytes.getUint8(o + 1) << 8) |
            bytes.getUint8(o + 2);
      }

      // Tick centers at 8, 80, 152, 224, 296; thumb at tick 1 -> x=80.
      expect(argb(260, 16), AppColors.white.value); // inactive track
      expect(
          argb(296, 16), AppColors.brand.value); // dot after thumb: dark purple
      expect(argb(40, 16), AppColors.brand.value); // active track fill
      expect(argb(8, 16),
          AppColors.lavender100.value); // dot on active track: light
      expect(argb(80, 16), AppColors.brand.value); // thumb on top
      image.dispose();
    });
  });
}

Widget _host({
  required double initial,
  required double max,
  required int tickCount,
  required double width,
  required ValueChanged<double> onEmit,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: _SliderHost(
          key: ValueKey<double>(initial),
          initial: initial,
          max: max,
          tickCount: tickCount,
          width: width,
          onEmit: onEmit,
        ),
      ),
    ),
  );
}

class _SliderHost extends StatefulWidget {
  const _SliderHost({
    super.key,
    required this.initial,
    required this.max,
    required this.tickCount,
    required this.width,
    required this.onEmit,
  });

  final double initial;
  final double max;
  final int tickCount;
  final double width;
  final ValueChanged<double> onEmit;

  @override
  State<_SliderHost> createState() => _SliderHostState();
}

class _SliderHostState extends State<_SliderHost> {
  late double value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: LevelSlider(
        value: value,
        max: widget.max,
        tickCount: widget.tickCount,
        onChanged: (double v) {
          widget.onEmit(v);
          setState(() => value = v);
        },
      ),
    );
  }
}
