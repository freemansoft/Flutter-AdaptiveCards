import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'utils/test_utils.dart';

/// Accessible names when an author leaves an attribute out or empty, and
/// controls that show the same text in two places.
void main() {
  setUp(() {
    HttpOverrides.global = MyTestHttpOverrides();
  });

  Future<void> pumpCard(
    WidgetTester tester, {
    List<Map<String, dynamic>> body = const [],
    Map<String, dynamic> root = const {},
  }) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'version': '1.5',
          'body': body,
          ...root,
        },
        title: 'a test',
      ),
    );
    await tester.pumpAndSettle();
  }

  SemanticsData dataOf(WidgetTester tester, Finder finder) =>
      tester.getSemantics(finder).getSemanticsData();

  group('Input.Toggle', () {
    Future<String> nameOf(
      WidgetTester tester,
      Map<String, dynamic> texts,
    ) async {
      await pumpCard(
        tester,
        body: [
          {'type': 'Input.Toggle', 'id': 't', ...texts},
        ],
      );
      return dataOf(tester, find.byType(Switch)).label;
    }

    testWidgets('shows and announces both label and title', (tester) async {
      final handle = tester.ensureSemantics();
      final name = await nameOf(tester, {
        'label': 'Terms',
        'title': 'I accept',
      });

      expect(name, 'Terms\nI accept');
      expect(find.text('Terms', findRichText: true), findsOneWidget);
      expect(find.text('I accept', findRichText: true), findsOneWidget);
      handle.dispose();
    });

    testWidgets('uses the title when the label is empty', (tester) async {
      final handle = tester.ensureSemantics();
      expect(
        await nameOf(tester, {'label': '', 'title': 'I accept'}),
        'I accept',
      );
      handle.dispose();
    });

    testWidgets('speaks the required state', (tester) async {
      final handle = tester.ensureSemantics();
      expect(
        await nameOf(tester, {'title': 'I accept', 'isRequired': true}),
        'I accept, required',
      );
      handle.dispose();
    });
  });

  testWidgets('selectAction with an empty title uses its tooltip', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpCard(
      tester,
      body: [
        {
          'type': 'Image',
          'url': 'https://example.com/pic.png',
          'selectAction': {
            'type': 'Action.OpenUrl',
            'url': 'https://example.com',
            'title': '',
            'tooltip': 'Open example',
          },
        },
      ],
    );

    expect(find.bySemanticsLabel('Open example'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('expanded ChoiceSet group uses placeholder and required state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpCard(
      tester,
      body: [
        {
          'type': 'Input.ChoiceSet',
          'id': 'c',
          'style': 'expanded',
          'placeholder': 'Pick a country',
          'isRequired': true,
          'choices': [
            {'title': 'Canada', 'value': 'ca'},
          ],
        },
      ],
    );

    expect(find.bySemanticsLabel('Pick a country, required'), findsOneWidget);
    handle.dispose();
  });

  for (final iconUrl in ['icon:Send', 'https://example.com/send.png']) {
    testWidgets('action title is announced once beside $iconUrl', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(
        tester,
        root: {
          'actions': [
            {'type': 'Action.Submit', 'title': 'Send it', 'iconUrl': iconUrl},
          ],
        },
      );

      // An image has no size, and so no semantics, until it is decoded.
      for (final element in find.byType(Image).evaluate().toList()) {
        final image = (element.widget as Image).image;
        await tester.runAsync(() => precacheImage(image, element));
      }
      await tester.pumpAndSettle();

      expect(dataOf(tester, find.bySubtype<ElevatedButton>()).label, 'Send it');
      expect(find.semantics.byLabel(RegExp('Send it')), findsOne);
      handle.dispose();
    });
  }

  testWidgets('badge text is announced once', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(
      tester,
      body: [
        {
          'type': 'Badge',
          'text': 'New',
          'iconUrl': 'https://example.com/star.png',
        },
      ],
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.semantics.byLabel(RegExp('New')), findsOne);
    expect(dataOf(tester, find.text('New')).label, 'New');
    handle.dispose();
  });

  for (final title in [null, '', 'Log in']) {
    testWidgets('sign-in button titled "$title" announces its visible text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCard(
        tester,
        root: {
          'authentication': {
            'text': 'Please continue',
            'buttons': [
              {
                'type': 'signin',
                'title': ?title,
                'value': 'https://example.com/login',
              },
            ],
          },
        },
      );

      final visible = title == null || title.isEmpty ? 'Sign in' : title;
      expect(find.text(visible), findsOneWidget);
      expect(find.semantics.byLabel(RegExp(visible)), findsOne);
      expect(
        dataOf(tester, find.bySubtype<ElevatedButton>()).label,
        visible,
      );
      expect(find.semantics.byLabel(RegExp('signin')), findsNothing);
      handle.dispose();
    });
  }

  testWidgets('choice picker names its search field and clear button', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpCard(
      tester,
      body: [
        {
          'type': 'Input.ChoiceSet',
          'id': 'c',
          'style': 'filtered',
          'label': 'Country',
          'choices': [
            {'title': 'Canada', 'value': 'ca'},
          ],
        },
      ],
    );
    await tester.tap(find.byKey(generateWidgetKeyFromId('c')));
    await tester.pumpAndSettle();

    const strings = DefaultMaterialLocalizations();
    final search = find.ancestor(
      of: find.byIcon(Icons.search),
      matching: find.byType(TextFormField),
    );
    expect(dataOf(tester, search).label, strings.searchFieldLabel);

    await tester.enterText(search, 'can');
    await tester.pumpAndSettle();
    expect(dataOf(tester, search).label, strings.searchFieldLabel);
    expect(find.byTooltip(strings.clearButtonTooltip), findsOneWidget);
    handle.dispose();
  });
}
