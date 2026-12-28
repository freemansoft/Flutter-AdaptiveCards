import 'package:flutter/foundation.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';

import '../utils/test_utils.dart';

void main() {
  const inputs = <String, Map<String, dynamic>>{
    'Input.Text': {'type': 'Input.Text', 'id': 'field'},
    'Input.Number': {'type': 'Input.Number', 'id': 'field'},
    'Input.Date': {'type': 'Input.Date', 'id': 'field'},
    'filtered Input.ChoiceSet': {
      'type': 'Input.ChoiceSet',
      'id': 'field',
      'style': 'filtered',
      'choices': [
        {'title': 'Canada', 'value': 'ca'},
      ],
    },
  };

  for (final MapEntry(key: name, value: element) in inputs.entries) {
    testWidgets(
      '$name is a full tap target on mobile and compact on desktop',
      (tester) async {
        await tester.pumpWidget(
          getTestWidgetFromMap(
            map: {
              'type': 'AdaptiveCard',
              'version': '1.5',
              'body': [element],
            },
            title: 'input height',
          ),
        );
        await tester.pumpAndSettle();

        final isMobile = switch (defaultTargetPlatform) {
          TargetPlatform.android ||
          TargetPlatform.iOS ||
          TargetPlatform.fuchsia => true,
          _ => false,
        };
        expect(
          tester.getSize(find.byKey(generateWidgetKey(element))).height,
          isMobile ? 48 : 40,
        );
      },
      variant: TargetPlatformVariant.all(),
    );
  }
}
