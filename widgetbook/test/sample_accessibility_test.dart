import 'dart:convert';
import 'dart:io';

// The checkers are not exported; AccessibilityTools itself does not run them
// in tests unless its internal debug flag is set.
import 'package:accessibility_tools/src/checkers/checker_base.dart';
import 'package:accessibility_tools/src/checkers/image_label_checker.dart';
import 'package:accessibility_tools/src/checkers/input_label_checker.dart';
import 'package:accessibility_tools/src/checkers/minimum_tap_area_checker.dart';
import 'package:accessibility_tools/src/checkers/semantic_label_checker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_cards_test_support/flutter_adaptive_cards_test_support.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_workspace/widgetbook_card_registry.dart';

typedef _Gaps = ({int unnamed, int smallOnMobile, int smallOnDesktop});

const _Gaps _noGaps = (unnamed: 0, smallOnMobile: 0, smallOnDesktop: 0);

/// Issues that come from what a sample's author wrote, not from the library:
/// controls with no `label`, `placeholder`, `altText` or action `title` to
/// announce, and a `selectAction` on an image or line of text the author made
/// smaller than a tap target. The counts are exact, so remove an entry when its
/// sample is fixed.
const _knownGaps = <String, _Gaps>{
  'lib/samples/container/select_action.json': (
    unnamed: 0,
    smallOnMobile: 3,
    smallOnDesktop: 0,
  ),
  'lib/samples/examples/example15.json': (
    unnamed: 1,
    smallOnMobile: 0,
    smallOnDesktop: 0,
  ),
  'lib/samples/examples/example2.json': (
    unnamed: 1,
    smallOnMobile: 0,
    smallOnDesktop: 0,
  ),
  'lib/samples/examples/example8.json': (
    unnamed: 1,
    smallOnMobile: 0,
    smallOnDesktop: 0,
  ),
  'lib/samples/image/height_set_in_pixels.json': (
    unnamed: 1,
    smallOnMobile: 1,
    smallOnDesktop: 0,
  ),
  'lib/samples/image/select_action.json': (
    unnamed: 1,
    smallOnMobile: 1,
    smallOnDesktop: 1,
  ),
  'lib/samples/image/width_and_heigh_set_in_pixels.json': (
    unnamed: 1,
    smallOnMobile: 0,
    smallOnDesktop: 0,
  ),
  'lib/samples/image/width_set_in_pixels.json': (
    unnamed: 1,
    smallOnMobile: 1,
    smallOnDesktop: 1,
  ),
  'lib/samples/inputs/input_choice_set/example1.json': (
    unnamed: 2,
    smallOnMobile: 0,
    smallOnDesktop: 0,
  ),
  'lib/samples/pnp_templates/ac-qv-cafe.json': (
    unnamed: 0,
    smallOnMobile: 1,
    smallOnDesktop: 0,
  ),
  'lib/samples/pnp_templates/ac-qv-event.json': (
    unnamed: 0,
    smallOnMobile: 1,
    smallOnDesktop: 1,
  ),
  'lib/samples/pnp_templates/ac-qv-faqs.json': (
    unnamed: 0,
    smallOnMobile: 4,
    smallOnDesktop: 0,
  ),
  'lib/samples/pnp_templates/ac-qv-holidays.json': (
    unnamed: 0,
    smallOnMobile: 1,
    smallOnDesktop: 0,
  ),
  'lib/samples/pnp_templates/ac-qv-timeoff.json': (
    unnamed: 0,
    smallOnMobile: 1,
    smallOnDesktop: 0,
  ),
  'lib/samples/v1.6/action_reset_inputs.json': (
    unnamed: 1,
    smallOnMobile: 0,
    smallOnDesktop: 0,
  ),
};

/// Runs the checkers behind the catalog's `AccessibilityTools` addon over the
/// first render of every sample card, so a new gap fails here instead of
/// scrolling past in the console.
void main() {
  setUp(() => HttpOverrides.global = MyTestHttpOverrides());

  final samples =
      Directory('lib/samples')
          .listSync(recursive: true)
          .whereType<File>()
          .map((file) => file.path)
          .where((path) => path.endsWith('.json'))
          .toList()
        ..sort();

  test('sample cards are found', () => expect(samples, isNotEmpty));

  for (final path in samples) {
    testWidgets(
      path,
      (tester) async {
        final handle = tester.ensureSemantics();
        // Tall enough to lay out every sample; the tap area checker skips
        // nodes that are partly off screen.
        tester.view
          ..physicalSize = const Size(800, 6000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: AdaptiveCardsCanvas.map(
                  content: json.decode(
                    File(path).readAsStringSync(),
                  ) as Map<String, dynamic>,
                  cardTypeRegistry: widgetbookCardTypeRegistry,
                  hostConfigs: HostConfigs(),
                ),
              ),
            ),
          ),
        );
        // Progress indicators never settle, so pump a fixed time instead.
        await tester.pump();
        // Decode images up front: their size decides their tap area.
        for (final element in find.byType(Image).evaluate().toList()) {
          final image = (element.widget as Image).image;
          await tester.runAsync(() => precacheImage(image, element));
        }
        await tester.pump(const Duration(seconds: 1));

        final minimum = MinimumTapAreas.material.forPlatform(
          defaultTargetPlatform,
        );
        final issues = _issues(tester, minimum);
        final isMobile = defaultTargetPlatform == TargetPlatform.android;
        final gaps = _knownGaps[path] ?? _noGaps;
        expect(
          (
            unnamed: issues.where((issue) => issue.contains('missing')).length,
            small: issues.where((issue) => issue.contains('too small')).length,
          ),
          (
            unnamed: gaps.unnamed,
            small: isMobile ? gaps.smallOnMobile : gaps.smallOnDesktop,
          ),
          reason: issues.join('\n'),
        );
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );
  }
}

List<String> _issues(WidgetTester tester, double minimumTapArea) {
  final checkers = <SemanticsNodeChecker>[
    SemanticLabelChecker(),
    InputLabelChecker(),
    ImageLabelChecker(),
    MinimumTapAreaChecker(minTapArea: minimumTapArea),
  ];
  final issues = <String>[];

  void visit(RenderObject renderObject) {
    final node = renderObject.debugSemantics;
    if (node != null) {
      for (final checker in checkers) {
        final issue = checker.checkNode(node, renderObject);
        if (issue != null) {
          issues.add('${issue.message}\n  at ${issue.getDebugCreator()}');
        }
      }
    }
    renderObject.visitChildrenForSemantics(visit);
  }

  tester.binding.rootElement!.renderObject!.visitChildrenForSemantics(visit);
  return issues;
}
