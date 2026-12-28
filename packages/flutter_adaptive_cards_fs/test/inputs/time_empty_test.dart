import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

/// `Input.Time` without a `value` holds no time until the user picks one.
void main() {
  SubmitActionInvoke? submitted;
  setUp(() => submitted = null);

  Future<Finder> pumpTime(
    WidgetTester tester, [
    Map<String, dynamic> extra = const {},
  ]) async {
    final element = {'type': 'Input.Time', 'id': 'time', ...extra};
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [element],
          'actions': [
            {'type': 'Action.Submit', 'title': 'Submit'},
          ],
        },
        title: 'empty time',
        onSubmit: (invoke) => submitted = invoke,
      ),
    );
    await tester.pumpAndSettle();
    return find.byKey(generateWidgetKey(element));
  }

  String shownText(WidgetTester tester, Finder button) => tester
      .widget<Text>(find.descendant(of: button, matching: find.byType(Text)))
      .data!;

  String spokenName(WidgetTester tester, Finder button) =>
      tester.getSemantics(button).getSemanticsData().label;

  testWidgets('shows the placeholder and submits no time', (tester) async {
    final button = await pumpTime(tester, {'placeholder': 'Start'});

    expect(shownText(tester, button), 'Start');

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(submitted, isNotNull);
    expect(submitted!.data['time'], isNull);
  });

  testWidgets('opens the picker at the current time and submits the pick', (
    tester,
  ) async {
    final button = await pumpTime(tester, {'placeholder': 'Start'});
    expect(shownText(tester, button), 'Start');

    final before = TimeOfDay.now();
    await tester.tap(button);
    await tester.pumpAndSettle();
    final after = TimeOfDay.now();
    final opened = tester
        .widget<TimePickerDialog>(find.byType(TimePickerDialog))
        .initialTime;
    expect([before, after], contains(opened));

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
      shownText(tester, button),
      opened.format(tester.element(button)),
    );

    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    final hh = opened.hour.toString().padLeft(2, '0');
    final mm = opened.minute.toString().padLeft(2, '0');
    expect(submitted!.data['time'], '$hh:$mm');
  });

  // The button's text and its accessible name must not repeat each other.
  for (final (description, extra, shown, name) in [
    ('a placeholder', {'placeholder': 'Start'}, 'Start', 'Start'),
    ('a label', {'label': 'Start'}, 'Start', 'Start'),
    (
      'a label and an empty placeholder',
      {'label': 'Start', 'placeholder': ''},
      'Start',
      'Start',
    ),
    (
      'a label and a placeholder',
      {'label': 'Start', 'placeholder': 'Pick one'},
      'Pick one',
      'Start\nPick one',
    ),
    // The author named nothing, so the picker's own localized title is shown.
    ('neither', <String, String>{}, 'Select time', 'Select time'),
    (
      'empty strings',
      {'label': '', 'placeholder': ''},
      'Select time',
      'Select time',
    ),
  ]) {
    testWidgets('with $description, shows and announces "$shown"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final button = await pumpTime(tester, extra);

      expect(shownText(tester, button), shown);
      expect(spokenName(tester, button), name);
      handle.dispose();
    });
  }
}
