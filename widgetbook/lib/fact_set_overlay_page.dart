// Host-only demo: calls [RawAdaptiveCardState.setFacts] on the rendered card.

import 'dart:async';

import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_workspace/overlay_demo_scaffold.dart';
import 'package:widgetbook_workspace/widgetbook_card_registry.dart';

enum FactSetOverlayPreset {
  baseline,
  colors,
  cities,
  foods,
}

const _factSetId = 'demoFactSet';

const _colorsFacts = [
  Fact(title: 'Red', value: '#FF0000'),
  Fact(title: 'Blue', value: '#0000FF'),
  Fact(title: 'Green', value: '#00FF00'),
  Fact(title: 'Yellow', value: '#FFFF00'),
];

const _citiesFacts = [
  Fact(title: 'New York', value: 'USA'),
  Fact(title: 'Paris', value: 'France'),
  Fact(title: 'Tokyo', value: 'Japan'),
  Fact(title: 'Sydney', value: 'Australia'),
];

const _foodsFacts = [
  Fact(title: 'Pizza', value: 'Italy'),
  Fact(title: 'Sushi', value: 'Japan'),
  Fact(title: 'Tacos', value: 'Mexico'),
  Fact(title: 'Pasta', value: 'Italy'),
];

List<Fact>? factsForPreset(FactSetOverlayPreset preset) {
  return switch (preset) {
    FactSetOverlayPreset.baseline => null,
    FactSetOverlayPreset.colors => _colorsFacts,
    FactSetOverlayPreset.cities => _citiesFacts,
    FactSetOverlayPreset.foods => _foodsFacts,
  };
}

/// Widgetbook page that replaces the FactSet's facts with the [preset] arg via
/// [RawAdaptiveCardState.setFacts]; `baseline` restores the card JSON facts.
class const FactSetOverlayPage({
  super.key,

  /// Fact preset applied to the `demoFactSet` element (a story arg).
  final FactSetOverlayPreset preset = FactSetOverlayPreset.baseline,
}) extends StatefulWidget {
  @override
  State<FactSetOverlayPage> createState() => _FactSetOverlayPageState();
}

class _FactSetOverlayPageState extends State<FactSetOverlayPage>
    with OverlayDemoPageState<FactSetOverlayPage> {
  static const _assetPath = 'lib/samples/fact_set/facts_overlay_demo.json';

  FactSetOverlayPreset? _lastAppliedPreset;
  FactSetOverlayPreset? _pendingPreset;
  FactSetOverlayPreset? _lastSeenPresetKnob;
  bool _knobsInitialized = false;

  @override
  void initState() {
    super.initState();
    unawaited(loadOverlayCardAsset(_assetPath));
  }

  void _queueFactsOverlay(FactSetOverlayPreset preset) {
    _pendingPreset = preset;
    if (_lastAppliedPreset == preset) return;
    scheduleOverlayApply(_flushPendingOverlay);
  }

  void _flushPendingOverlay() {
    final preset = _pendingPreset;
    if (preset == null) return;

    runWhenCardReady(
      (cardState) {
        if (_lastAppliedPreset == preset) return;

        if (preset == FactSetOverlayPreset.baseline) {
          cardState.clearFacts(_factSetId);
        } else {
          cardState.setFacts(_factSetId, factsForPreset(preset)!);
        }
        _lastAppliedPreset = preset;
      },
      reschedule: () => scheduleOverlayApply(_flushPendingOverlay),
    );
  }

  void _syncPresetKnob(FactSetOverlayPreset preset) {
    if (!_knobsInitialized) {
      _knobsInitialized = true;
      _lastSeenPresetKnob = preset;
      return;
    }

    if (preset == _lastSeenPresetKnob) return;
    _lastSeenPresetKnob = preset;
    _queueFactsOverlay(preset);
  }

  @override
  Widget build(BuildContext context) {
    _syncPresetKnob(widget.preset);

    return buildOverlayCard(registry: widgetbookCardTypeRegistry);
  }
}
