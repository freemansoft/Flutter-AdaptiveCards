import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_validation.dart';
import 'package:flutter_adaptive_cards_fs/src/security/inherited_security_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/adaptive_image_utils.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart';

/// Builds a Markdown image under the card's URI policy.
///
/// Pass this as the `imageBuilder` of every `MarkdownBody` that shows card
/// text, with a [MarkdownImageSyntax] in its `inlineSyntaxes`. The default
/// builder of `flutter_markdown_plus` requests any URL and reads local files. A
/// `resource:` image, which names a bundled asset, loads only when the host
/// adds `resource` to the policy's `allowedSchemes`.
Widget buildMarkdownImage(Uri uri, String? title, String? alt) {
  final (width, height) = _parseSize(title);
  // The policy is read in a Builder because MarkdownBody caches its children
  // and would otherwise keep the images of an earlier policy.
  return Builder(
    builder: (context) {
      final policy = InheritedAdaptiveCardSecurityPolicy.uriPolicyOf(context);
      final url = uri.toString();
      if (uri.scheme == 'resource' &&
          policy.validate(url) is AdaptiveUriAllowed) {
        return Image.asset(
          uri.path,
          width: width,
          height: height,
          semanticLabel: alt,
          excludeFromSemantics: alt == null || alt.isEmpty,
        );
      }
      return AdaptiveImageUtils.getImage(
        url,
        width: width,
        height: height,
        fit: BoxFit.scaleDown,
        semanticsLabel: alt,
        uriPolicy: policy,
      );
    },
  );
}

/// Parses Markdown images for [buildMarkdownImage].
///
/// `flutter_markdown_plus` supports a size in the URL, as in
/// `![alt](url#30x20)`, but does not pass it to an image builder. This syntax
/// carries it in the image title, which cards do not show.
class MarkdownImageSyntax() extends md.ImageSyntax {
  /// Creates the syntax for a `MarkdownBody`'s `inlineSyntaxes`.
  this;

  @override
  md.Element createNode(
    String destination,
    String? title, {
    required List<md.Node> Function() getChildren,
  }) {
    final element = super.createNode(
      destination,
      null,
      getChildren: getChildren,
    );
    final attributes = element.attributes;
    // The parser escapes alt text for HTML, which a screen reader would read.
    attributes['alt'] = _unescape(attributes['alt'] ?? '');
    final parts = attributes['src']!.split('#');
    if (parts.length == 2) attributes['title'] = parts.last;
    return element;
  }
}

String _unescape(String alt) => alt
    .replaceAll('&quot;', '"')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&');

(double?, double?) _parseSize(String? size) {
  final parts = size?.split('x') ?? const [];
  return parts.length == 2
      ? (double.tryParse(parts.first), double.tryParse(parts.last))
      : (null, null);
}
