import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

void main() {
  const element = {
    'type': 'Input.Time',
    'id': 'time',
    'value': '10:00',
    'min': '09:30',
    'max': '11:30',
  };

  final changes = <Object?>[];
  setUp(changes.clear);

  /// Picks [hour]:[minute] (AM) in the picker's keyboard-entry mode.
  Future<void> pickMorningTime(
    WidgetTester tester,
    String hour,
    String minute,
  ) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [element],
        },
        title: 'time range',
        onChange: (invoke) => changes.add(invoke.value),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(generateWidgetKey(element)));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, hour);
    await tester.enterText(fields.last, minute);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  for (final (hour, minute, reason) in [
    ('8', '45', 'an hour before min'),
    ('9', '29', 'in the min hour but before min'),
    ('11', '31', 'in the max hour but after max'),
  ]) {
    testWidgets('rejects a time $reason and keeps the current one', (
      tester,
    ) async {
      await pickMorningTime(tester, hour, minute);

      expect(find.text('10:00 AM'), findsOneWidget);
      expect(changes, isEmpty);
      expect(
        find.text(
          'Time $hour:$minute AM must be between 9:30 AM and 11:30 AM',
        ),
        findsOneWidget,
      );
    });
  }

  for (final (hour, minute) in [('9', '30'), ('10', '15'), ('11', '30')]) {
    testWidgets('accepts $hour:$minute, limits included', (tester) async {
      await pickMorningTime(tester, hour, minute);

      expect(find.text('$hour:$minute AM'), findsOneWidget);
      expect(changes, ['${hour.padLeft(2, '0')}:$minute']);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('ignores the result when the card was removed meanwhile', (
    tester,
  ) async {
    final showCard = ValueNotifier(true);
    addTearDown(showCard.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: showCard,
            builder: (_, show, _) => show
                ? AdaptiveCardsCanvas.map(
                    content: const {
                      'type': 'AdaptiveCard',
                      'version': '1.5',
                      'body': [element],
                    },
                    hostConfigs: HostConfigs(),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(generateWidgetKey(element)));
    await tester.pumpAndSettle();

    showCard.value = false;
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
