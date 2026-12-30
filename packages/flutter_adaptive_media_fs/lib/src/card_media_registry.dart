import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_media_fs/src/adaptive_media_player.dart';

/// Registers inline `Media` playback with the card renderer.
///
/// Hosts pass [additionalMediaElements] to `CardTypeRegistry.addedElements`.
/// Without it the core package renders `Media` as a poster that opens the
/// source url, so apps that never play video avoid the player plugins.
class CardMediaRegistry {
  /// The `Media` builder, which replaces the core element of the same type.
  ///
  /// Spread it together with other extension maps in
  /// `CardTypeRegistry(addedElements: {...})`. No overlay extension is needed:
  /// the core already applies `url` overlays to `Media`.
  static final Map<String, ElementCreator> additionalMediaElements = {
    'Media': (map) => AdaptiveMediaPlayer(adaptiveMap: map),
  };
}
