import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metrivo/app.dart';

/// Reads the text currently shown in the "To" result.
String resultText(WidgetTester tester) {
  final finder = find.descendant(
    of: find.byKey(const Key('result-display')),
    matching: find.byType(EditableText),
  );
  return tester.widget<EditableText>(finder.last).controller.text;
}

void main() {
  testWidgets('select category, type a value, swap, check result', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MetrivoApp());
    await tester.pumpAndSettle();

    expect(find.text('Metrivo'), findsOneWidget);

    // Pick the Weight category: defaults become kg → lb.
    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();
    expect(find.text('Kilogram'), findsWidgets);
    expect(find.text('Pound'), findsWidgets);

    // Enter 10 kg.
    await tester.enterText(find.byKey(const Key('input-field')), '10');
    await tester.pumpAndSettle();
    expect(resultText(tester), '22.046226');

    // Swap: now 22.046226 lb → kg.
    await tester.tap(find.byKey(const Key('swap-button')));
    await tester.pumpAndSettle();

    final input = tester.widget<TextField>(
      find.byKey(const Key('input-field')),
    );
    expect(input.controller!.text, '22.046226');
    expect(resultText(tester), '10');
    expect(find.text('1 lb = 0.453592 kg'), findsOneWidget);

    // Negative values are rejected outside temperature.
    await tester.enterText(find.byKey(const Key('input-field')), '-5');
    await tester.pumpAndSettle();
    expect(input.controller!.text, '22.046226');
  });
}
