import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Markdown parts the card does not style itself (headings, list markers, the
/// blockquote box) fall back to the host theme. The markdown package has to
/// read that theme from `package:material_ui`; reading the SDK's Material
/// `Theme` instead yields light-theme colors in a dark app.
void main() {
  const markdown = '# heading\n\n- bullet\n\n1. number\n\n> quote';

  Future<ColorScheme> pumpMarkdown(WidgetTester tester, ThemeData theme) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: AdaptiveCardsCanvas.map(
            content: const {
              'type': 'AdaptiveCard',
              'version': '1.5',
              'body': [
                {'type': 'TextBlock', 'text': markdown, 'wrap': true},
              ],
            },
            hostConfigs: HostConfigs(),
            showDebugJson: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return theme.colorScheme;
  }

  /// The effective color of the rendered span whose text is [text].
  Color? colorOf(WidgetTester tester, String text) {
    final richText = tester.widget<RichText>(
      find.byWidgetPredicate(
        (widget) => widget is RichText && widget.text.toPlainText() == text,
      ),
    );
    Color? color;
    void visit(InlineSpan span, Color? inherited) {
      final effective = span.style?.color ?? inherited;
      if (span is! TextSpan) return;
      if (span.text == text) color = effective;
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, effective);
      }
    }

    visit(richText.text, null);
    return color;
  }

  for (final (name, theme) in [
    ('light', ThemeData.light()),
    ('dark', ThemeData.dark()),
  ]) {
    testWidgets('markdown fallback styles follow a $name host theme', (
      tester,
    ) async {
      final scheme = await pumpMarkdown(tester, theme);

      expect(colorOf(tester, 'heading'), scheme.onSurface);
      expect(colorOf(tester, '•'), scheme.onSurface);
      expect(colorOf(tester, '1.'), scheme.onSurface);

      final boxColors = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((decoration) => decoration.color);
      expect(boxColors, contains(scheme.surfaceContainerHighest));
    });
  }
}
