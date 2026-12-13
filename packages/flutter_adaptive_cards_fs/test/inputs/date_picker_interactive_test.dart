import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

void main() {
  testWidgets('Date picker allows interactive date change', (
    WidgetTester tester,
  ) async {
    final Map<String, dynamic> map = {
      'type': 'AdaptiveCard',
      'body': [
        {
          'type': 'Input.Date',
          'id': 'pickDateInteractive',
          'label': 'Pick Date',
        },
      ],
    };

    final Widget widget = getTestWidgetFromMap(
      map: map,
      title: 'Date Picker Interactive Test',
      initData: const {'pickDateInteractive': '2025-02-02'},
    );

    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    final dateMap = map['body'][0] as Map<String, dynamic>;
    // Open the date picker
    await tester.tap(find.byKey(generateWidgetKey(dateMap)));
    await tester.pumpAndSettle();

    // Try tapping a different day in the calendar, e.g., '10'
    final dayFinder = find.text('10');
    expect(dayFinder, findsWidgets);
    await tester.tap(dayFinder.first);
    await tester.pumpAndSettle();

    // Confirm selection
    final okFinder = find.text('OK');
    expect(okFinder, findsWidgets);
    await tester.tap(okFinder.first);
    await tester.pumpAndSettle();

    // After confirming, the field should contain the new formatted date (same month/year)
    final TextFormField field = tester.widget(
      find.byKey(generateWidgetKey(dateMap)),
    );

    expect(field.controller!.text, equals('2025-02-10'));
  });
}
