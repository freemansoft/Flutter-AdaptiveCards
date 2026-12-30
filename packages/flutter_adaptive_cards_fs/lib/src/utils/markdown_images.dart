import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_validation.dart';
import 'package:flutter_adaptive_cards_fs/src/security/inherited_security_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/adaptive_image_utils.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the images in [markdown] under the card's URI policy.
///
/// Pass this as the `imageBuilder` of every `MarkdownBody` that shows card
/// text. The default builder of `flutter_markdown_plus` requests any URL and
/// reads local files. A `resource:` image, which names a bundled asset, loads
/// only when the host adds `resource` to the policy's `allowedSchemes`.
MarkdownImageBuilder markdownImageBuilder(String markdown) =>
    // The policy is read in a Builder because MarkdownBody caches its children
    // and would otherwise keep the images of an earlier policy.
    (uri, title, alt) => Builder(
      builder: (context) {
        final policy = InheritedAdaptiveCardSecurityPolicy.uriPolicyOf(context);
        final url = uri.toString();
        final size = _authoredSize(markdown, url);
        final label = alt == null ? null : _unescape(alt);
        if (uri.scheme == 'resource' &&
            policy.validate(url) is AdaptiveUriAllowed) {
          return Image.asset(
            uri.path,
            width: size?.width,
            height: size?.height,
            semanticLabel: label,
            excludeFromSemantics: label == null || label.isEmpty,
          );
        }
        return AdaptiveImageUtils.getImage(
          url,
          width: size?.width,
          height: size?.height,
          fit: BoxFit.scaleDown,
          semanticsLabel: label,
          uriPolicy: policy,
        );
      },
    );

/// Undoes the HTML attribute escaping that the markdown parser applies to alt
/// text, which a screen reader would otherwise read out.
String _unescape(String alt) => alt
    .replaceAll('&quot;', '"')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

/// Size from the `![alt](url#WxH)` form that `flutter_markdown_plus` supports.
///
/// The package removes the fragment before it calls an image builder, so the
/// size has to come from the source text.
Size? _authoredSize(String markdown, String url) {
  final match = RegExp(
    '${RegExp.escape(url)}#([0-9.]+)x([0-9.]+)',
  ).firstMatch(markdown);
  final width = double.tryParse(match?.group(1) ?? '');
  final height = double.tryParse(match?.group(2) ?? '');
  return width == null || height == null ? null : Size(width, height);
}
