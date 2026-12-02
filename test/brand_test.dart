import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pomato_flutter/design/design.dart';

void main() {
  testWidgets('wordmarks write on and settle; symbol + lockup render', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildPomatoTheme(Brightness.light),
      home: const Scaffold(
        body: Column(children: [
          PWordmark(script: WordmarkScript.latin, animate: true),
          PWordmark(script: WordmarkScript.hangul, animate: true, colors: BrandColors.reversed),
          PLogoLockup(),
          PBrandSymbol(size: 24, face: false),
        ]),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 700)); // 쓰는 중간
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('pomato'), findsOneWidget);
    expect(find.bySemanticsLabel('포마토'), findsWidgets);
  });

  testWidgets('every pose animates without errors', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildPomatoTheme(Brightness.light),
      home: Scaffold(
        body: Wrap(children: [
          for (final pose in PomatoPose.values) PMascot(size: 60, pose: pose, animate: true),
        ]),
      ),
    ));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('brand paths parse', (tester) async {
    for (final s in [...kSymbol, ...kLatin, ...kHangul]) {
      if (s.isSymbol) continue;
      final length = brandPath(s.d).computeMetrics().fold<double>(0, (a, m) => a + m.length);
      expect(length, greaterThan(0), reason: s.d);
    }
  });
}
