import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  testWidgets('AnimatedContainer animates width from 100 to 220', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    final boxFinder = find.byType(AnimatedContainer);
    expect(tester.getSize(boxFinder).width, 100);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midWidth = tester.getSize(boxFinder).width;
    expect(midWidth, greaterThan(100));
    expect(midWidth, lessThan(220));

    await tester.pumpAndSettle();
    expect(tester.getSize(boxFinder).width, 220);
  });

  testWidgets('FadeTransition inside AnimatedOpacity reaches 1.0', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fadeFinder = find.descendant(
      of: find.byType(AnimatedOpacity),
      matching: find.byType(FadeTransition),
    );
    final fade = tester.widget<FadeTransition>(fadeFinder);
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('ExplicitDemo shows 50 % halfway through Forward', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('StaggeredDemo animates Container width to 200', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final boxFinder = find.descendant(
      of: find.byType(Opacity),
      matching: find.byType(Container),
    );
    expect(tester.getSize(boxFinder).width, 200);
  });

  testWidgets('AnimatedListDemo adds Item 4 and removes it on delete tap',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('Item 4'), findsOneWidget);

    final item4Tile = find.ancestor(
      of: find.text('Item 4'),
      matching: find.byType(ListTile),
    );
    await tester.tap(
      find.descendant(
        of: item4Tile,
        matching: find.byIcon(Icons.delete),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('HeroDemo opens HeroDetail with box-0 app bar', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
  });

  test('RingPainter shouldRepaint compares progress', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo pumps for 1 second with WavePainter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
    await tester.pump(const Duration(seconds: 1));

    final wavePaint = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.painter is WavePainter,
    );
    expect(wavePaint, findsOneWidget);
  });
}