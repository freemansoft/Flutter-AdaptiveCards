import 'package:flutter_adaptive_cards_fs/src/additional.dart';
import 'package:flutter_adaptive_cards_fs/src/riverpod/providers.dart';
import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/security/inherited_security_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/adaptive_image_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Reserves the area a `Media` element occupies, for its poster or its player.
///
/// Every `Media` renderer uses this, so a card keeps its layout whether or not
/// the host registers an inline player.
class const MediaFrame({
  super.key,

  /// `Media` JSON supplying `spacing` and `separator`.
  required final Map<String, dynamic> adaptiveMap,

  /// Poster or player shown in the frame.
  required final Widget child,
}) extends StatelessWidget {
  /// Creates the frame around [child].
  this;

  @override
  Widget build(BuildContext context) {
    return SeparatorElement(
      adaptiveMap: adaptiveMap,
      child: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: AspectRatio(aspectRatio: 3 / 2, child: child),
      ),
    );
  }
}

/// The `Media` poster, which is the surface a user taps to play.
///
/// Custom `Media` elements show this before playback to match the built-in
/// element. The image is the card's `poster`, or the HostConfig
/// `media.defaultPoster` when the card has none. The active `AdaptiveUriPolicy`
/// applies to the card's `poster`, but not to `defaultPoster`, which the host
/// app supplies.
class const MediaPoster({
  super.key,

  /// `Media` JSON supplying `poster` and `altText`.
  required final Map<String, dynamic> adaptiveMap,

  /// Called when the user asks to play. Pass null when there is nothing to
  /// play; the poster then has no play button and is not a button to
  /// assistive technology.
  required final VoidCallback? onPlay,
}) extends StatelessWidget {
  /// Creates the poster for a `Media` element.
  this;

  @override
  Widget build(BuildContext context) {
    // The author's altText is the accessible name; the library owns no
    // strings, so an unlabeled poster stays unlabeled rather than announcing an
    // untranslated 'Play'.
    final altText = adaptiveMap['altText']?.toString() ?? '';
    final label = altText.isEmpty ? null : altText;
    final (posterUrl, uriPolicy) = _poster(context);

    if (onPlay == null) {
      if (posterUrl == null) return const SizedBox.shrink();
      return AdaptiveImageUtils.getImage(
        posterUrl,
        semanticsLabel: label,
        uriPolicy: uriPolicy,
      );
    }

    // Already named by the Semantics button below; labeling the image too would
    // announce the name twice.
    final image = posterUrl == null
        ? null
        : AdaptiveImageUtils.getDecorativeImage(
            posterUrl,
            uriPolicy: uriPolicy,
          );

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onPlay,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ?image,
            const Center(child: Icon(Icons.play_arrow, size: 100)),
          ],
        ),
      ),
    );
  }

  /// The poster url and the policy it must pass, which is null for the host's
  /// own default poster.
  (String?, AdaptiveUriPolicy?) _poster(BuildContext context) {
    final cardPoster = adaptiveMap['poster']?.toString();
    if (cardPoster != null) {
      return (
        cardPoster.isEmpty ? null : cardPoster,
        InheritedAdaptiveCardSecurityPolicy.uriPolicyOf(context),
      );
    }
    final defaultPoster = ProviderScope.containerOf(
      context,
    ).read(styleReferenceResolverProvider).getMediaConfig()?.defaultPoster;
    return (
      defaultPoster == null || defaultPoster.isEmpty ? null : defaultPoster,
      null,
    );
  }
}
