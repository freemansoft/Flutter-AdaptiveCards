import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

void main() {
  const bothPickers = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  final changes = <Object?>[];
  setUp(changes.clear);

  /// Opens the picker and presses OK, which returns the time it opened on.
  Future<void> openPickerAndTapOk(
    WidgetTester tester,
    Map<String, dynamic> attributes,
  ) async {
    final element = {'type': 'Input.Time', 'id': 'field', ...attributes};
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [element],
        },
        title: 'time picker opening',
        onChange: (invoke) => changes.add(invoke.value),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(generateWidgetKey(element)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final (description, attributes, expected) in [
    (
      // One allowed minute keeps this independent of when the test runs.
      'without a value opens on the allowed time',
      {'min': '03:07', 'max': '03:07'},
      '03:07',
    ),
    (
      'opens on min when the value is earlier',
      {'value': '08:59', 'min': '09:30', 'max': '17:15'},
      '09:30',
    ),
    (
      'opens on max when the value is later',
      {'value': '17:16', 'min': '09:30', 'max': '17:15'},
      '17:15',
    ),
    (
      'opens on a value in range',
      {'value': '10:45', 'min': '09:30', 'max': '17:15'},
      '10:45',
    ),
    (
      'opens on min with no max',
      {'value': '08:00', 'min': '09:30'},
      '09:30',
    ),
  ]) {
    testWidgets('Input.Time $description', (tester) async {
      await openPickerAndTapOk(tester, attributes);

      expect(changes, [expected]);
      expect(find.byType(SnackBar), findsNothing);
    }, variant: bothPickers);
  }

  testWidgets('Input.Time with min after max opens and rejects the time', (
    tester,
  ) async {
    await openPickerAndTapOk(tester, {
      'value': '12:00',
      'min': '17:00',
      'max': '09:00',
    });

    expect(changes, isEmpty);
    expect(find.byType(SnackBar), findsOneWidget);
  }, variant: bothPickers);
}
