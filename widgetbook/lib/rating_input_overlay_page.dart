// Host-only demo: calls [RawAdaptiveCardState.applyUpdates] / [setInputError].

import 'dart:async';

import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_workspace/overlay_demo_scaffold.dart';
import 'package:widgetbook_workspace/widgetbook_card_registry.dart';

const _ratingId = 'demoRating';

/// Widgetbook page that applies its args to `Input.Rating` through
/// [RawAdaptiveCardState] overlays (value, label, isRequired, error message).
class const RatingInputOverlayPage({
  super.key,

  /// Rating value applied to the input (a story arg).
  final double value = 0,

  /// Input label (a story arg).
  final String label = 'How was your experience?',

  /// Whether the input is marked required (a story arg).
  final bool isRequired = false,

  /// Whether the validation error is shown (a story arg).
  final bool showError = false,
}) extends StatefulWidget {
  @override
  State<RatingInputOverlayPage> createState() => _RatingInputOverlayPageState();
}

class _RatingInputOverlayPageState extends State<RatingInputOverlayPage>
    with OverlayDemoPageState<RatingInputOverlayPage> {
  static const _assetPath = 'lib/samples/inputs/rating_input_overlay_demo.json';

  double? _lastAppliedValue;
  String? _lastAppliedLabel;
  bool? _lastAppliedIsRequired;
  bool? _lastAppliedShowError;
  double? _pendingValue;
  String? _pendingLabel;
  bool? _pendingIsRequired;
  bool? _pendingShowError;
  bool _knobsInitialized = false;
  double? _lastSeenValueKnob;
  String? _lastSeenLabelKnob;
  bool? _lastSeenIsRequiredKnob;
  bool? _lastSeenShowErrorKnob;

  @override
  void initState() {
    super.initState();
    unawaited(loadOverlayCardAsset(_assetPath));
  }

  void _queueOverlay({
    required double value,
    required String label,
    required bool isRequired,
    required bool showError,
  }) {
    _pendingValue = value;
    _pendingLabel = label;
    _pendingIsRequired = isRequired;
    _pendingShowError = showError;
    if (_lastAppliedValue == value &&
        _lastAppliedLabel == label &&
        _lastAppliedIsRequired == isRequired &&
        _lastAppliedShowError == showError) {
      return;
    }
    scheduleOverlayApply(_flushPendingOverlay);
  }

  void _flushPendingOverlay() {
    final value = _pendingValue;
    final label = _pendingLabel;
    final isRequired = _pendingIsRequired;
    final showError = _pendingShowError;
    if (value == null ||
        label == null ||
        isRequired == null ||
        showError == null) {
      return;
    }

    runWhenCardReady(
      (cardState) {
        if (_lastAppliedValue == value &&
            _lastAppliedLabel == label &&
            _lastAppliedIsRequired == isRequired &&
            _lastAppliedShowError == showError) {
          return;
        }

        cardState.applyUpdates(
          elements: [
            AdaptiveElementUpdate(
              id: _ratingId,
              value: value,
              label: label,
              isRequired: isRequired,
            ),
          ],
        );

        if (showError) {
          cardState.setInputError(
            _ratingId,
            message: 'Please select a rating',
            isInvalid: true,
          );
        } else {
          cardState.clearInputError(_ratingId);
        }

        _lastAppliedValue = value;
        _lastAppliedLabel = label;
        _lastAppliedIsRequired = isRequired;
        _lastAppliedShowError = showError;
      },
      reschedule: () => scheduleOverlayApply(_flushPendingOverlay),
    );
  }

  void _syncKnobs({
    required double value,
    required String label,
    required bool isRequired,
    required bool showError,
  }) {
    if (!_knobsInitialized) {
      _knobsInitialized = true;
      _lastSeenValueKnob = value;
      _lastSeenLabelKnob = label;
      _lastSeenIsRequiredKnob = isRequired;
      _lastSeenShowErrorKnob = showError;
      return;
    }

    if (value == _lastSeenValueKnob &&
        label == _lastSeenLabelKnob &&
        isRequired == _lastSeenIsRequiredKnob &&
        showError == _lastSeenShowErrorKnob) {
      return;
    }

    _lastSeenValueKnob = value;
    _lastSeenLabelKnob = label;
    _lastSeenIsRequiredKnob = isRequired;
    _lastSeenShowErrorKnob = showError;

    _queueOverlay(
      value: value,
      label: label,
      isRequired: isRequired,
      showError: showError,
    );
  }

  @override
  Widget build(BuildContext context) {
    _syncKnobs(
      value: widget.value,
      label: widget.label,
      isRequired: widget.isRequired,
      showError: widget.showError,
    );

    return buildOverlayCard(registry: widgetbookCardTypeRegistry);
  }
}
