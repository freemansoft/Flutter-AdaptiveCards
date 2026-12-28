import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

Map<String, dynamic> _carousel(int pageCount) => {
  'type': 'AdaptiveCard',
  'version': '1.5',
  'body': [
    {
      'type': 'Carousel',
      'id': 'carousel',
      'pages': [
        for (var i = 1; i <= pageCount; i++)
          {
            'type': 'CarouselPage',
            'items': [
              {'type': 'TextBlock', 'text': 'page $i'},
            ],
          },
      ],
    },
  ],
};

void main() {
  Finder dot(int number) => find.bySemanticsLabel('Go to slide $number');

  Finder drawnDot(int number) =>
      find.descendant(of: dot(number), matching: find.byType(DecoratedBox));

  Future<void> pumpCarousel(WidgetTester tester, int pageCount) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(map: _carousel(pageCount), title: 'dots'),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'dots meet the platform minimum tap area without being drawn larger',
    (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCarousel(tester, 3);

      final minimum = debugDefaultTargetPlatformOverride == TargetPlatform.macOS
          ? 28.0
          : 48.0;
      for (final number in [1, 2, 3]) {
        final rect = tester.getSemantics(dot(number)).rect;
        expect(rect.width, greaterThanOrEqualTo(minimum));
        expect(rect.height, greaterThanOrEqualTo(minimum));
      }
      expect(tester.getSize(drawnDot(1)), const Size(24, 8));
      expect(tester.getSize(drawnDot(2)), const Size(8, 8));
      handle.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('tapping beside a drawn dot goes to its page', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCarousel(tester, 2);
    expect(find.text('page 2').hitTestable(), findsNothing);

    await tester.tapAt(tester.getCenter(drawnDot(2)) + const Offset(0, 16));
    await tester.pumpAndSettle();

    expect(find.text('page 2').hitTestable(), findsOneWidget);
    handle.dispose();
  });

  testWidgets('many dots share a narrow width without overflowing', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpCarousel(tester, 15);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(drawnDot(1)), const Size(24, 8));
    expect(tester.getSize(drawnDot(15)), const Size(8, 8));
    handle.dispose();
  });
}
