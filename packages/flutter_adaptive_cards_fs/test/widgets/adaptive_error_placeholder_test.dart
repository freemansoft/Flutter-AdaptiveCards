import 'package:flutter_adaptive_cards_fs/src/widgets/adaptive_error_placeholder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const message = 'Failed to load image: https://example.com/a/long/path.png';

  for (final (width, height) in <(double?, double?)>[
    (30, 20),
    (16, 16),
    (100, 100),
    (null, 24),
    (40, null),
  ]) {
    testWidgets('fits a $width x $height box', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AdaptiveErrorPlaceholder(
                message: message,
                width: width,
                height: height,
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(AdaptiveErrorPlaceholder));
      if (width != null) expect(size.width, width);
      if (height != null) expect(size.height, height);
      expect(find.text(message), findsOneWidget);
      expect(find.semantics.byLabel(message), findsOneWidget);
      semantics.dispose();
    });
  }
}
