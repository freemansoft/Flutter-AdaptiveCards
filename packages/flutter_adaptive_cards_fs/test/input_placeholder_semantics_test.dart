import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter_adaptive_cards_fs/src/cards/inputs/time.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'utils/test_utils.dart';

/// Regression tests for inputs named by their `placeholder`.
///
/// Flutter exposes a field's hint only while the field is empty, so an input
/// with no `label` lost its accessible name as soon as it held a value.
void main() {
  setUp(() {
    HttpOverrides.global = MyTestHttpOverrides();
  });

  const choices = [
    {'title': 'United States', 'value': 'us'},
    {'title': 'Canada', 'value': 'ca'},
  ];

  Future<Finder> pumpInput(
    WidgetTester tester,
    Map<String, dynamic> element,
  ) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [element],
        },
        title: 'a test',
      ),
    );
    await tester.pumpAndSettle();
    return find.byKey(generateWidgetKey(element));
  }

  SemanticsData dataOf(WidgetTester tester, Finder field) =>
      tester.getSemantics(field).getSemanticsData();

  // The value must not repeat the placeholder, or a leak of one into the other
  // would go unnoticed.
  final inputs = <String, Map<String, dynamic>>{
    'Input.Text': {'type': 'Input.Text', 'value': 'Ada'},
    'Input.Number': {'type': 'Input.Number', 'value': 7},
    'Input.Date': {'type': 'Input.Date', 'value': '2026-01-02'},
    'compact Input.ChoiceSet': {
      'type': 'Input.ChoiceSet',
      'choices': choices,
      'value': 'us',
    },
    'filtered Input.ChoiceSet': {
      'type': 'Input.ChoiceSet',
      'style': 'filtered',
      'choices': choices,
      'value': 'us',
    },
  };

  for (final MapEntry(key: name, value: json) in inputs.entries) {
    group(name, () {
      Map<String, dynamic> element({
        required bool filled,
        Map<String, dynamic> extra = const {},
      }) => {
        ...json,
        'id': 'field',
        ...extra,
      }..removeWhere((key, _) => key == 'value' && !filled);

      testWidgets('keeps the placeholder as its name once filled', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final field = await pumpInput(
          tester,
          element(filled: true, extra: {'placeholder': 'Pick one'}),
        );

        final data = dataOf(tester, field);
        expect(data.label, 'Pick one');
        expect(data.value, isNotEmpty);
        handle.dispose();
      });

      testWidgets('announces the placeholder once while empty', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final field = await pumpInput(
          tester,
          element(filled: false, extra: {'placeholder': 'Pick one'}),
        );

        expect(dataOf(tester, field).label, 'Pick one');
        handle.dispose();
      });

      testWidgets('announces a label without a placeholder once', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final field = await pumpInput(
          tester,
          element(filled: false, extra: {'label': 'Country'}),
        );

        expect(dataOf(tester, field).label, 'Country');
        handle.dispose();
      });

      testWidgets('speaks required state, empty or filled', (tester) async {
        final handle = tester.ensureSemantics();
        for (final filled in [false, true]) {
          await tester.pumpWidget(const SizedBox());
          final field = await pumpInput(
            tester,
            element(
              filled: filled,
              extra: {'placeholder': 'Pick one', 'isRequired': true},
            ),
          );
          final label = dataOf(tester, field).label;
          expect('Pick one'.allMatches(label), hasLength(1));
          expect('required'.allMatches(label), hasLength(1));
        }
        handle.dispose();
      });

      testWidgets('stays unnamed without a label or placeholder', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final field = await pumpInput(tester, element(filled: true));

        expect(dataOf(tester, field).label, isEmpty);
        handle.dispose();
      });
    });
  }

  testWidgets('a label wins over the placeholder once filled', (tester) async {
    final handle = tester.ensureSemantics();
    final field = await pumpInput(tester, {
      'type': 'Input.Text',
      'id': 'field',
      'label': 'Full name',
      'placeholder': 'As on your passport',
      'value': 'Ada',
    });

    expect(dataOf(tester, field).label, 'Full name');
    handle.dispose();
  });

  testWidgets('the name survives typing into and clearing the field', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final field = await pumpInput(tester, {
      'type': 'Input.Text',
      'id': 'field',
      'placeholder': 'Full name',
    });

    for (final text in ['Ada', '', 'Grace']) {
      await tester.enterText(field, text);
      await tester.pumpAndSettle();
      expect(dataOf(tester, field).label, 'Full name');
      expect(dataOf(tester, field).value, text);
    }
    handle.dispose();
  });

  testWidgets('the name survives choosing from a compact ChoiceSet', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final field = await pumpInput(tester, {
      'type': 'Input.ChoiceSet',
      'id': 'field',
      'placeholder': 'Country',
      'choices': choices,
    });

    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canada').last);
    await tester.pumpAndSettle();

    expect(dataOf(tester, field).label, 'Country');
    expect(dataOf(tester, field).value, 'Canada');
    handle.dispose();
  });

  testWidgets('a compact ChoiceSet shows its placeholder while empty', (
    tester,
  ) async {
    await pumpInput(tester, {
      'type': 'Input.ChoiceSet',
      'id': 'field',
      'placeholder': 'Country',
      'choices': choices,
    });
    expect(find.text('Country'), findsOneWidget);
  });

  testWidgets('a compact ChoiceSet does not show its label as a placeholder', (
    tester,
  ) async {
    final field = await pumpInput(tester, {
      'type': 'Input.ChoiceSet',
      'id': 'field',
      'label': 'Country',
      'choices': choices,
    });
    expect(tester.widget<DropdownMenu<String>>(field).hintText, isNull);
  });

  group('Input.Time', () {
    testWidgets('keeps the placeholder as its name once filled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final field = await pumpInput(tester, {
        'type': 'Input.Time',
        'id': 'field',
        'placeholder': 'Start',
        'value': '10:11',
      });

      final label = dataOf(tester, field).label;
      expect(label, startsWith('Start\n'));
      expect(label, contains('10:11'));
      handle.dispose();
    });

    testWidgets('announces the placeholder once when cleared', (tester) async {
      final handle = tester.ensureSemantics();
      final field = await pumpInput(tester, {
        'type': 'Input.Time',
        'id': 'field',
        'placeholder': 'Start',
      });

      // The card sets no `value`, so a reset clears the selection, which shows
      // the placeholder on the button.
      tester
          .state<AdaptiveTimeInputState>(find.byType(AdaptiveTimeInput))
          .resetInput();
      await tester.pumpAndSettle();

      expect(find.text('Start'), findsOneWidget);
      expect(dataOf(tester, field).label, 'Start');
      handle.dispose();
    });
  });
}
