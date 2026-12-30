/// Flutter Adaptive Cards
///
/// Used when creating new widgets that add to the AdaptiveCard widget set
///
library;

/// functionality on the widgets like getters
export 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';

/// so new widgets can have the same wrapper classesSeparator class, etc
export 'package:flutter_adaptive_cards_fs/src/additional.dart';

/// HostConfig chart layout types for chart element packages
export 'package:flutter_adaptive_cards_fs/src/hostconfig/charts_layout_config.dart';

/// Optional-package overlay merge hooks for extension packages.
export 'package:flutter_adaptive_cards_fs/src/riverpod/element_overlay_extension.dart';
export 'package:flutter_adaptive_cards_fs/src/riverpod/providers.dart';

/// key generation and other utils used when creating components with our key
/// generation
export 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';

/// Poster and layout frame for packages that replace the `Media` element.
export 'package:flutter_adaptive_cards_fs/src/widgets/media_poster.dart';
