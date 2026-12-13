import 'package:flutter_adaptive_cards_fs/src/cards/inputs/time.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

void main() {
  testWidgets(
    'Tapping TimeInput opens picker and confirming OK preserves time',
    (
      WidgetTester tester,
    ) async {
      final Map<String, dynamic> map = {
        'type': 'AdaptiveCard',
        'body': [
          {
            'type': 'Input.Time',
            'id': 'pickTime',
          },
        ],
      };

      final Widget widget = getTestWidgetFromMap(
        map: map,
        title: 'Time Picker Integration Test',
        initData: const {'pickTime': '12:30'},
      );

      await tester.pumpWidget(widget);
      await tester.pumpAndSettle();

      final timeMap = map['body'][0] as Map<String, dynamic>;
      // Tap the time button to open the picker
      await tester.tap(find.byKey(generateWidgetKey(timeMap)));
      await tester.pumpAndSettle();

      // Confirm by tapping OK in the dialog
      final okFinder = find.text('OK');
      expect(okFinder, findsWidgets);
      await tester.tap(okFinder.first);
      await tester.pumpAndSettle();

      // Append input to verify the value returned contains the expected time
      final dynamic state = tester.state(find.byType(AdaptiveTimeInput));
      final Map<String, dynamic> out = {};
      state.appendInput(out);
      expect(out['pickTime'].toString().contains('12:30'), isTrue);
    },
  );
}
