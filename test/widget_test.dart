import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simple_calculator/main.dart';

void main() {
  testWidgets('Basic mode performs calculation and clear', (tester) async {
    await tester.pumpWidget(const SimpleCalculatorApp());

    final displayFinder = find.byKey(const Key('calculator_display'));
    expect(tester.widget<Text>(displayFinder).data, '0');
    expect(find.text('sin'), findsNothing);

    await tester.tap(find.text('7'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('='));
    await tester.pump();

    expect(tester.widget<Text>(displayFinder).data, '12');

    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(tester.widget<Text>(displayFinder).data, '12');

    await tester.tap(find.text('C'));
    await tester.pump();
    expect(tester.widget<Text>(displayFinder).data, '0');
  });

  testWidgets('Switches between Basic and Scientific modes', (tester) async {
    await tester.pumpWidget(const SimpleCalculatorApp());

    final displayFinder = find.byKey(const Key('calculator_display'));

    await tester.tap(find.byKey(const Key('mode_scientific')));
    await tester.pumpAndSettle();

    expect(find.text('sin'), findsOneWidget);
    expect(find.text('DEG'), findsOneWidget);

    await tester.tap(find.byKey(const Key('calc_btn_3')));
    await tester.tap(find.byKey(const Key('calc_btn_0')));
    await tester.tap(find.byKey(const Key('calc_btn_sin')));
    await tester.pump();
    expect(tester.widget<Text>(displayFinder).data, '0.5');

    await tester.tap(find.byKey(const Key('angle_unit_toggle')));
    await tester.pump();
    expect(find.text('RAD'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mode_basic')));
    await tester.pumpAndSettle();
    expect(find.text('sin'), findsNothing);
    expect(tester.widget<Text>(displayFinder).data, '0.5');
  });
}
