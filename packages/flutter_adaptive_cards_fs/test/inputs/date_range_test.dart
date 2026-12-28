import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

void main() {
  const ios = TargetPlatform.iOS;
  const bothPickers = TargetPlatformVariant({TargetPlatform.android, ios});

  final changes = <Object?>[];
  setUp(changes.clear);

  Future<void> pumpCardAndOpenPicker(
    WidgetTester tester,
    Map<String, dynamic> attributes,
  ) async {
    final element = {'type': 'Input.Date', 'id': 'field', ...attributes};
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [element],
        },
        title: 'date range',
        onChange: (invoke) => changes.add(invoke.value),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(generateWidgetKey(element)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> tapOk(WidgetTester tester) async {
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  // Each card opens the picker and presses OK, which commits the date the
  // picker opened on.
  for (final (description, attributes, expected) in [
    (
      'without a value opens on min when today is earlier',
      {'min': '2990-03-10', 'max': '2990-03-20'},
      '2990-03-10',
    ),
    (
      'without a value opens on max when today is later',
      {'min': '1990-03-10', 'max': '1990-03-20'},
      '1990-03-20',
    ),
    (
      'without a value opens on a far future min with no max',
      {'min': '2990-03-10'},
      '2990-03-10',
    ),
    (
      'without a value opens on a distant max with no min',
      {'max': '1950-03-20'},
      '1950-03-20',
    ),
    (
      'opens on min when the value is earlier',
      {'value': '2025-01-01', 'min': '2025-03-10', 'max': '2025-03-20'},
      '2025-03-10',
    ),
    (
      'opens on max when the value is later',
      {'value': '2025-06-01', 'min': '2025-03-10', 'max': '2025-03-20'},
      '2025-03-20',
    ),
    (
      'opens on a value equal to max',
      {'value': '2025-03-20', 'min': '2025-03-10', 'max': '2025-03-20'},
      '2025-03-20',
    ),
    (
      'opens on an old value with no range',
      {'value': '1950-03-15'},
      '1950-03-15',
    ),
  ]) {
    testWidgets('Input.Date $description', (tester) async {
      await pumpCardAndOpenPicker(tester, attributes);
      await tapOk(tester);

      expect(tester.takeException(), isNull);
      expect(changes, [expected]);
      expect(find.text(expected), findsOneWidget);
    }, variant: bothPickers);
  }

  testWidgets('Input.Date opens but rejects every date when min is after max', (
    tester,
  ) async {
    await pumpCardAndOpenPicker(tester, {
      'value': '2025-03-15',
      'min': '2025-03-20',
      'max': '2025-03-10',
    });
    await tapOk(tester);

    expect(tester.takeException(), isNull);
    expect(changes, isEmpty);
    expect(find.text('Out of range.'), findsOneWidget);
  }, variant: bothPickers);

  for (final (limit, start, drag) in [
    ('max', '2025-03-20', -32.0),
    ('min', '2025-03-10', 32.0),
  ]) {
    testWidgets('Input.Date cannot be scrolled past $limit', (tester) async {
      await pumpCardAndOpenPicker(tester, {
        'value': start,
        'min': '2025-03-10',
        'max': '2025-03-20',
      });
      await tester.drag(
        find.text(start.substring(8)),
        Offset(0, drag),
        touchSlopY: 0,
        warnIfMissed: false, // The wheel's children do not hit test themselves.
      );
      await tester.pumpAndSettle();
      await tapOk(tester);

      expect(changes, [start]);
    }, variant: TargetPlatformVariant.only(ios));
  }
}
