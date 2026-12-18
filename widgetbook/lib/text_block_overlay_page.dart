// Host-only demo: calls package-internal [RawAdaptiveCardState.setText].

import 'dart:async';

import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_workspace/overlay_demo_scaffold.dart';
import 'package:widgetbook_workspace/widgetbook_card_registry.dart';

/// Widgetbook page that applies the [bodyText] arg to the `bodyText` element
/// via [RawAdaptiveCardState.setText].
class const TextBlockOverlayPage({
  super.key,

  /// Text written into the `bodyText` TextBlock (a story arg).
  final String bodyText = 'Initial body from card JSON.',
}) extends StatefulWidget {
  @override
  State<TextBlockOverlayPage> createState() => _TextBlockOverlayPageState();
}

class _TextBlockOverlayPageState extends State<TextBlockOverlayPage>
    with OverlayDemoPageState<TextBlockOverlayPage> {
  static const _assetPath = 'lib/samples/text_block/text_overlay_demo.json';
  static const _bodyTextId = 'bodyText';

  String? _lastAppliedBodyText;
  String? _pendingBodyText;

  @override
  void initState() {
    super.initState();
    unawaited(loadOverlayCardAsset(_assetPath, injectIds: true));
  }

  void _queueBodyOverlay(String bodyText) {
    _pendingBodyText = bodyText;
    if (_lastAppliedBodyText == bodyText) {
      return;
    }
    scheduleOverlayApply(_flushPendingOverlay);
  }

  void _flushPendingOverlay() {
    final bodyText = _pendingBodyText;
    if (bodyText == null) {
      return;
    }

    runWhenCardReady(
      (cardState) {
        if (_lastAppliedBodyText != bodyText) {
          cardState.setText(_bodyTextId, bodyText);
          _lastAppliedBodyText = bodyText;
        }
      },
      reschedule: () => scheduleOverlayApply(_flushPendingOverlay),
    );
  }

  @override
  Widget build(BuildContext context) {
    _queueBodyOverlay(widget.bodyText);

    return buildOverlayCard(registry: widgetbookCardTypeRegistry);
  }
}
