import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_media_fs/flutter_adaptive_media_fs.dart';

/// [CardTypeRegistry] used for the preview pane.
///
/// Adds the inline `Media` player to the core element set, so a video plays in
/// the preview instead of opening its url. `Chart.*` is not registered.
final CardTypeRegistry explorerCardTypeRegistry = CardTypeRegistry(
  addedElements: CardMediaRegistry.additionalMediaElements,
);
