import 'package:flutter_adaptive_cards_fs/src/cards/adaptive_card_element.dart';
import 'package:flutter_adaptive_cards_fs/src/cards/inputs/text.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

void main() {
  testWidgets('TextInput renders with label and correct key', (
    WidgetTester tester,
  ) async {
    final Map<String, dynamic> map = {
      'type': 'AdaptiveCard',
      'body': [
        {
          'type': 'Input.Text',
          'id': 'myText',
          'label': 'Full name',
          'placeholder': 'Enter your name',
        },
      ],
    };

    final Widget widget = getTestWidgetFromMap(
      map: map,
      title: 'Text Input Test',
    );

    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    final textMap = map['body'][0] as Map<String, dynamic>;
    expect(find.text('Full name'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byKey(generateWidgetKey(textMap)), findsOneWidget);
  });

  testWidgets('TextInput required validation shows error message', (
    WidgetTester tester,
  ) async {
    final Map<String, dynamic> map = {
      'type': 'AdaptiveCard',
      'body': [
        {
          'type': 'Input.Text',
          'id': 'requiredText',
          'label': 'Required',
          'isRequired': true,
          'errorMessage': 'This field is required',
        },
      ],
    };

    final Widget widget = getTestWidgetFromMap(
      map: map,
      title: 'Text Input Validation Test',
    );

    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    final AdaptiveCardElementState cardState = tester.state(
      find.byType(AdaptiveCardElement),
    );

    final bool valid = cardState.formKey.currentState!.validate();

    expect(valid, isFalse);

    // Error message should be visible
    await tester.pump();
    expect(find.text('This field is required'), findsOneWidget);
  });

  testWidgets('TextInput loads initial value from initData and appendInput', (
    WidgetTester tester,
  ) async {
    final Map<String, dynamic> map = {
      'type': 'AdaptiveCard',
      'body': [
        {
          'type': 'Input.Text',
          'id': 'initText',
          'label': 'Init',
        },
      ],
    };

    final Widget widget = getTestWidgetFromMap(
      map: map,
      title: 'Text Input initData Test',
      initData: const {'initText': 'initial value'},
    );

    await tester.pumpWidget(widget);
    await tester.pumpAndSettle();

    final textMap = map['body'][0] as Map<String, dynamic>;
    final TextFormField field = tester.widget(
      find.byKey(generateWidgetKey(textMap)),
    );

    expect(field.controller!.text, equals('initial value'));

    // Change text via UI and assert appendInput returns the value
    await tester.enterText(find.byKey(generateWidgetKey(textMap)), 'hello');
    await tester.pump();

    final dynamic state = tester.state(find.byType(AdaptiveTextInput));
    final Map<String, dynamic> out = {};
    state.appendInput(out);
    expect(out['initText'], 'hello');
  });
}
