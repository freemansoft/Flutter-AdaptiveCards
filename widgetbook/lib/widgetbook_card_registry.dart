import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_charts_fs/flutter_adaptive_charts_fs.dart';
import 'package:flutter_adaptive_media_fs/flutter_adaptive_media_fs.dart';

/// Default [CardTypeRegistry] for widgetbook sample app: chart elements and
/// inline `Media` playback.
///
/// Use for generic, network, knob, and non-chart-overlay demo pages.
final CardTypeRegistry widgetbookCardTypeRegistry = CardTypeRegistry(
  addedElements: {
    ...CardChartsRegistry.additionalChartElements,
    ...CardMediaRegistry.additionalMediaElements,
  },
);

/// [CardTypeRegistry] for the widgetbook chart overlay demo page.
///
/// Includes chart [ElementOverlayExtension]s
/// in addition to the element builders above.
final CardTypeRegistry widgetbookChartOverlayCardTypeRegistry =
    CardTypeRegistry(
      addedElements: {
        ...CardChartsRegistry.additionalChartElements,
        ...CardMediaRegistry.additionalMediaElements,
      },
      overlayExtensions: CardChartsRegistry.overlayExtensions,
    );
