import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_cards_test_support/flutter_adaptive_cards_test_support.dart';
import 'package:flutter_adaptive_media_fs/flutter_adaptive_media_fs.dart';
import 'package:material_ui/material_ui.dart';

export 'package:flutter_adaptive_cards_test_support/flutter_adaptive_cards_test_support.dart';

/// 1x1 transparent PNG, so the poster renders from memory with no network I/O.
const String posterDataUri =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
    'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

/// [CardTypeRegistry] with the inline `Media` player registered.
final CardTypeRegistry mediaCardTypeRegistry = CardTypeRegistry(
  addedElements: CardMediaRegistry.additionalMediaElements,
);

/// Builds a `Media` element that plays [url].
Map<String, dynamic> mediaElement({
  String url = 'https://example.com/clip.mp4',
  String? altText = 'Overview video',
}) => {
  'type': 'Media',
  'id': 'clip',
  'poster': posterDataUri,
  'altText': ?altText,
  'sources': [
    {'url': url},
  ],
};

/// Renders [media] in a card with the inline player registered.
Widget getMediaTestWidget(Map<String, dynamic> media) => getTestWidgetFromMap(
  map: {
    'type': 'AdaptiveCard',
    'body': [media],
  },
  title: 'media',
  cardTypeRegistry: mediaCardTypeRegistry,
  scrollable: true,
);
