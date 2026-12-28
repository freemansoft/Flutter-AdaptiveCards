import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

void main() {
  const submitAction = {
    'type': 'Action.Submit',
    'id': 'submit',
    'title': 'Submit',
  };
  const time = {'type': 'Input.Time', 'id': 'field', 'value': '10:00'};
  const date = {'type': 'Input.Date', 'id': 'field', 'value': '2025-02-15'};

  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  final changes = <Object?>[];
  final submissions = <Map<String, dynamic>>[];
  setUp(() {
    changes.clear();
    submissions.clear();
  });

  Future<void> openPicker(
    WidgetTester tester,
    Map<String, dynamic> element,
  ) async {
    await tester.tap(find.byKey(generateWidgetKey(element)));
    await tester.pumpAndSettle();
    expect(find.text('OK'), findsOneWidget);
  }

  Future<void> pumpCardAndOpenPicker(
    WidgetTester tester,
    Map<String, dynamic> element,
  ) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [element],
          'actions': [submitAction],
        },
        title: 'cupertino picker',
        onChange: (invoke) => changes.add(invoke.value),
        onSubmit: (invoke) => submissions.add(invoke.data),
      ),
    );
    await tester.pumpAndSettle();
    await openPicker(tester, element);
  }

  /// Scrolls the wheel showing [from] forward by one item.
  Future<void> scrollWheel(WidgetTester tester, String from) async {
    await tester.drag(
      find.text(from),
      const Offset(0, -32),
      touchSlopY: 0,
      warnIfMissed: false, // The wheel's children do not hit test themselves.
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapOk(WidgetTester tester) async {
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('OK'), findsNothing);
  }

  Future<void> tapBarrier(WidgetTester tester) async {
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('OK'), findsNothing);
  }

  Future<Object?> submittedValue(WidgetTester tester) async {
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    return submissions.single['field'];
  }

  for (final (element, wheel, shown, scrolledShown, scrolledValue) in [
    (time, '10', '10:00 AM', '11:00 AM', '11:00'),
    (date, '15', '2025-02-15', '2025-02-16', '2025-02-16'),
  ]) {
    final type = element['type'];

    testWidgets('$type keeps its value when the barrier is tapped', (
      tester,
    ) async {
      await pumpCardAndOpenPicker(tester, element);
      await scrollWheel(tester, wheel);
      await tapBarrier(tester);

      expect(find.text(shown), findsOneWidget);
      expect(changes, isEmpty);
      expect(await submittedValue(tester), element['value']);
    }, variant: ios);

    testWidgets('$type commits the scrolled value on OK', (tester) async {
      await pumpCardAndOpenPicker(tester, element);
      await scrollWheel(tester, wheel);
      await tapOk(tester);

      expect(find.text(scrolledShown), findsOneWidget);
      expect(changes, [scrolledValue]);
      expect(await submittedValue(tester), scrolledValue);
    }, variant: ios);

    testWidgets('$type commits the initially shown value on OK', (
      tester,
    ) async {
      await pumpCardAndOpenPicker(tester, element);
      await tapOk(tester);

      expect(find.text(shown), findsOneWidget);
      expect(changes, [element['value']]);
    }, variant: ios);

    for (final (how, close) in [('OK', tapOk), ('the barrier', tapBarrier)]) {
      testWidgets('$type ignores $how when the card was removed meanwhile', (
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
                        content: {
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
        await openPicker(tester, element);

        showCard.value = false;
        await tester.pumpAndSettle();
        await close(tester);

        expect(tester.takeException(), isNull);
      }, variant: ios);
    }
  }

  testWidgets('Input.Date without a value stays empty when the barrier is '
      'tapped', (tester) async {
    const emptyDate = {'type': 'Input.Date', 'id': 'field'};
    await pumpCardAndOpenPicker(tester, emptyDate);
    await tapBarrier(tester);

    expect(changes, isEmpty);
    expect(await submittedValue(tester), isNull);
  }, variant: ios);
}
