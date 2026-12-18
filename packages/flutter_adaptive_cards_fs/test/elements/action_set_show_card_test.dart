import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

Map<String, dynamic> _showCard(String id, String text) => {
  'type': 'Action.ShowCard',
  'id': id,
  'title': 'Show $id',
  'card': {
    'type': 'AdaptiveCard',
    'id': '${id}Card',
    'body': [
      {'type': 'TextBlock', 'id': '${id}Text', 'text': text},
    ],
  },
};

Finder _button(String actionId) => find.descendant(
  of: find.byKey(generateAdaptiveWidgetKey({'id': actionId})),
  matching: find.byType(ElevatedButton),
);

Future<void> _pumpCard(WidgetTester tester, Map<String, dynamic> map) async {
  await tester.pumpWidget(getTestWidgetFromMap(map: map, title: 'ShowCard'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ShowCard in an ActionSet element expands and collapses', (
    WidgetTester tester,
  ) async {
    await _pumpCard(tester, {
      'type': 'AdaptiveCard',
      'version': '1.5',
      'body': [
        {
          'type': 'ActionSet',
          'id': 'set',
          'actions': [_showCard('inSet', 'Set content')],
        },
      ],
    });

    expect(find.text('Set content'), findsNothing);

    await tester.tap(_button('inSet'));
    await tester.pumpAndSettle();
    expect(find.text('Set content'), findsOneWidget);

    await tester.tap(_button('inSet'));
    await tester.pumpAndSettle();
    expect(find.text('Set content'), findsNothing);
  });

  testWidgets('ActionSet and root ShowCards expand independently', (
    WidgetTester tester,
  ) async {
    await _pumpCard(tester, {
      'type': 'AdaptiveCard',
      'version': '1.5',
      'body': [
        {
          'type': 'ActionSet',
          'id': 'set',
          'actions': [_showCard('inSet', 'Set content')],
        },
      ],
      'actions': [_showCard('atRoot', 'Root content')],
    });

    await tester.tap(_button('atRoot'));
    await tester.pumpAndSettle();
    await tester.tap(_button('inSet'));
    await tester.pumpAndSettle();

    expect(find.text('Root content'), findsOneWidget);
    expect(find.text('Set content'), findsOneWidget);
  });

  testWidgets('ShowCard inside an expanded ShowCard keeps its parent open', (
    WidgetTester tester,
  ) async {
    final outer = _showCard('outer', 'Outer content');
    (outer['card'] as Map<String, dynamic>)['actions'] = [
      _showCard('inner', 'Inner content'),
    ];
    await _pumpCard(tester, {
      'type': 'AdaptiveCard',
      'version': '1.5',
      'body': <Map<String, dynamic>>[],
      'actions': [outer],
    });

    await tester.tap(_button('outer'));
    await tester.pumpAndSettle();
    await tester.tap(_button('inner'));
    await tester.pumpAndSettle();

    expect(find.text('Outer content'), findsOneWidget);
    expect(find.text('Inner content'), findsOneWidget);
  });
}
