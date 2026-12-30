import 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';
import 'package:flutter_adaptive_cards_fs/src/models/media_source.dart';
import 'package:flutter_adaptive_cards_fs/src/riverpod/providers.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_adaptive_cards_fs/src/widgets/media_poster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Implements
/// * https://adaptivecards.io/explorer/Media.html
/// * https://learn.microsoft.com/en-us/adaptive-cards/schema-explorer/media
/// * https://adaptivecards.io/explorer/MediaSource.html
/// * https://learn.microsoft.com/en-us/adaptive-cards/schema-explorer/media-source
///
/// Shows the poster and opens the source url when tapped, so the core package
/// needs no video player. Hosts that want inline playback register
/// `flutter_adaptive_media_fs`, which replaces this element.
class AdaptiveMedia({
  @override required final Map<String, dynamic> adaptiveMap,
}) extends ConsumerStatefulWidget with AdaptiveElementWidgetMixin {
  /// Creates a `Media` poster from [adaptiveMap] JSON.
  this : super(key: generateAdaptiveWidgetKey(adaptiveMap)) {
    id = loadId(adaptiveMap);
  }

  @override
  late final String id;

  @override
  AdaptiveMediaState createState() => AdaptiveMediaState();
}

/// State for [AdaptiveMedia]; follows url overlays and opens the source.
class AdaptiveMediaState extends ConsumerState<AdaptiveMedia>
    with AdaptiveElementMixin, AdaptiveVisibilityMixin, ProviderScopeMixin {
  /// Opens [url] as an `Action.OpenUrl` would, so the host's action registry,
  /// URI policy, and `onOpenUrl` handler all apply.
  void openSource(String url) {
    final action = {'type': 'Action.OpenUrl', 'url': url};
    actionTypeRegistry
        .getActionForType(map: action)
        ?.tap(
          context: context,
          rawAdaptiveCardState: rawRootCardWidgetState,
          adaptiveMap: action,
        );
  }

  @override
  Widget build(BuildContext context) {
    final resolved = ref.watch(resolvedElementProvider(id)) ?? adaptiveMap;
    final sources = mediaSourcesFromJsonList(resolved['sources']);
    final url = sources.isEmpty ? '' : sources.first.url.trim();

    return Visibility(
      visible: isVisible,
      child: MediaFrame(
        adaptiveMap: adaptiveMap,
        child: MediaPoster(
          adaptiveMap: adaptiveMap,
          onPlay: url.isEmpty ? null : () => openSource(url),
        ),
      ),
    );
  }
}
