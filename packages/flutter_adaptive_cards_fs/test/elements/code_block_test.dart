import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../utils/test_utils.dart';

void main() {
  testWidgets('CodeBlock renders text from spec codeSnippet property', (
    WidgetTester tester,
  ) async {
    const card = {
      'type': 'AdaptiveCard',
      'version': '1.5',
      'body': [
        {
          'type': 'CodeBlock',
          'codeSnippet': 'final answer = 42;',
          'language': 'dart',
          'startLineNumber': 1,
        },
      ],
    };

    await tester.pumpWidget(
      getTestWidgetFromMap(map: card, title: 'CodeBlock codeSnippet'),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('final answer = 42;'), findsOneWidget);
  });

  testWidgets('CodeBlock renders text from legacy code property', (
    WidgetTester tester,
  ) async {
    const card = {
      'type': 'AdaptiveCard',
      'version': '1.5',
      'body': [
        {
          'type': 'CodeBlock',
          'code': 'print("hello");',
          'language': 'dart',
          'startLineNumber': 1,
        },
      ],
    };

    await tester.pumpWidget(
      getTestWidgetFromMap(map: card, title: 'CodeBlock code legacy'),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('print("hello");'), findsOneWidget);
  });

  testWidgets('CodeBlock exposes the code as text, not as a text field', (
    WidgetTester tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: const {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': [
            {
              'type': 'CodeBlock',
              'codeSnippet': 'first();\nsecond();',
              'startLineNumber': 41,
            },
          ],
        },
        title: 'CodeBlock semantics',
      ),
    );
    await tester.pumpAndSettle();

    final data = tester
        .getSemantics(find.bySemanticsLabel('first();\nsecond();'))
        .getSemanticsData();
    expect(data.flagsCollection.isTextField, isFalse);
    expect(data.hasAction(SemanticsAction.longPress), isFalse);
    // Line numbers are drawn, not announced.
    expect(find.textContaining('41\n42'), findsOneWidget);
    expect(find.semantics.byValue(RegExp('41')), findsNothing);
    expect(find.semantics.byLabel(RegExp('41')), findsNothing);
    handle.dispose();
  });
}
