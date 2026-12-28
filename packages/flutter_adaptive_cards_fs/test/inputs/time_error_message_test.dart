import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';

import '../utils/test_utils.dart';

/// When Submit rejects an `Input.Time`, the card says why.
void main() {
  const errorMessage = 'Choose a start time';
  const submitAction = {
    'type': 'Action.Submit',
    'id': 'submit',
    'title': 'Submit',
  };
  const resetAction = {
    'type': 'Action.ResetInputs',
    'id': 'reset',
    'title': 'Reset',
  };
  const requiredTime = {
    'type': 'Input.Time',
    'id': 'time',
    'label': 'Start',
    'isRequired': true,
    'errorMessage': errorMessage,
  };

  final submissions = <Map<String, dynamic>>[];
  setUp(submissions.clear);

  Future<void> tapAction(
    WidgetTester tester,
    Map<String, dynamic> action,
  ) async {
    await tester.tap(find.byKey(generateAdaptiveWidgetKey(action)).first);
    await tester.pumpAndSettle();
  }

  /// Pumps [element] and taps Submit, which its value must not pass.
  Future<void> pumpAndSubmitInvalid(
    WidgetTester tester,
    Map<String, dynamic> element,
  ) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [element],
          'actions': [submitAction, resetAction],
        },
        title: 'time error message',
        onSubmit: (invoke) => submissions.add(invoke.data),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(errorMessage), findsNothing);

    await tapAction(tester, submitAction);
    expect(submissions, isEmpty);
  }

  testWidgets('a required time without a value shows its error on Submit', (
    tester,
  ) async {
    await pumpAndSubmitInvalid(tester, requiredTime);

    expect(find.text(errorMessage), findsOneWidget);
  });

  for (final (value, reason) in [
    ('08:00', 'before min'),
    ('12:00', 'after max'),
  ]) {
    testWidgets('a time $reason shows its error on Submit', (tester) async {
      await pumpAndSubmitInvalid(tester, {
        'type': 'Input.Time',
        'id': 'time',
        'value': value,
        'min': '09:30',
        'max': '11:30',
        'errorMessage': errorMessage,
      });

      expect(find.text(errorMessage), findsOneWidget);
    });
  }

  testWidgets('the error is announced as a live region', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpAndSubmitInvalid(tester, requiredTime);

    expect(
      tester.getSemantics(find.text(errorMessage)),
      isSemantics(isLiveRegion: true, label: errorMessage),
    );
    handle.dispose();
  });

  testWidgets('picking a valid time clears the error', (tester) async {
    await pumpAndSubmitInvalid(tester, requiredTime);
    expect(find.text(errorMessage), findsOneWidget);

    // The picker opens at the current time, which has no limits to break here.
    await tester.tap(find.byKey(generateWidgetKey(requiredTime)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(errorMessage), findsNothing);

    await tapAction(tester, submitAction);
    expect(submissions.single['time'], isNotNull);
  });

  testWidgets('resetting the inputs clears the error', (tester) async {
    await pumpAndSubmitInvalid(tester, requiredTime);
    expect(find.text(errorMessage), findsOneWidget);

    await tapAction(tester, resetAction);
    expect(find.text(errorMessage), findsNothing);
  });
}
