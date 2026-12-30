import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_validation.dart';
import 'package:flutter_adaptive_cards_fs/src/widgets/adaptive_error_placeholder.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// 1×1 transparent PNG used as the fallback provider for a denied image URL.
final Uint8List _transparentPixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

/// Helpers for loading Adaptive Cards image URLs (network, SVG, data URI).
///
/// Every image a card can name must load through this class, so that an
/// untrusted card cannot make the host app request a private address. The
/// `uriPolicy` parameters are required for that reason: pass
/// `InheritedAdaptiveCardSecurityPolicy.uriPolicyOf(context)` for a URL from
/// card JSON. Pass null only for a URL the host app itself supplied, such as
/// one from HostConfig. `data:image/` URLs make no request and are always
/// allowed.
class AdaptiveImageUtils {
  /// Returns a widget that loads [url] as raster, SVG, or `data:` image.
  ///
  /// A URL that [uriPolicy] denies renders a broken-image icon, so the reader
  /// can tell that content is missing. For icons and backgrounds use
  /// [getDecorativeImage], which leaves them out instead.
  ///
  /// Pass the author's `altText` as [semanticsLabel]. Without one the image is
  /// decorative and is left out of the semantics tree.
  static Widget getImage(
    String url, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Color? color,
    String? semanticsLabel,
    required AdaptiveUriPolicy? uriPolicy,
  }) {
    return _load(
          url,
          width: width,
          height: height,
          fit: fit,
          color: color,
          semanticsLabel: semanticsLabel,
          uriPolicy: uriPolicy,
        ) ??
        Icon(
          Icons.broken_image,
          size: width ?? height,
          color: color,
          semanticLabel: semanticsLabel,
        );
  }

  /// Returns an image that is decoration, such as an icon or a background, or
  /// null when [uriPolicy] denies [url].
  ///
  /// The image is left out of the semantics tree. Lay out as if the card had
  /// no image when this returns null: a broken-image icon would draw attention
  /// to something that carries no content.
  static Widget? getDecorativeImage(
    String url, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    required AdaptiveUriPolicy? uriPolicy,
  }) {
    return _load(
      url,
      width: width,
      height: height,
      fit: fit,
      uriPolicy: uriPolicy,
    );
  }

  /// Returns an [ImageProvider] for [url] (memory or network).
  ///
  /// A URL that [uriPolicy] denies yields a transparent 1×1 image.
  static ImageProvider getImageProvider(
    String url, {
    required AdaptiveUriPolicy? uriPolicy,
  }) {
    final dataBytes = _dataImageBytes(url);
    if (dataBytes != null) return MemoryImage(dataBytes);
    if (_isDenied(url, uriPolicy)) return MemoryImage(_transparentPixelPng);
    return NetworkImage(url);
  }

  /// The widget that loads [url], or null when [uriPolicy] denies it.
  static Widget? _load(
    String url, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Color? color,
    String? semanticsLabel,
    required AdaptiveUriPolicy? uriPolicy,
  }) {
    // Never substitute a placeholder string for a missing label. An image
    // without one is decorative and must be excluded explicitly: a null label
    // alone still leaves an unnamed image node in the semantics tree.
    final isDecorative = semanticsLabel == null || semanticsLabel.isEmpty;
    final dataBytes = _dataImageBytes(url);
    if (dataBytes != null) {
      return Image.memory(
        dataBytes,
        width: width,
        height: height,
        fit: fit,
        color: color,
        semanticLabel: semanticsLabel,
        excludeFromSemantics: isDecorative,
      );
    }

    if (_isDenied(url, uriPolicy)) return null;

    if (url.toLowerCase().contains('.svg')) {
      return SvgPicture.network(
        url,
        width: width,
        height: height,
        fit: fit,
        colorFilter: color != null
            ? ColorFilter.mode(color, BlendMode.srcIn)
            : null,
        semanticsLabel: semanticsLabel,
        excludeFromSemantics: isDecorative,
        errorBuilder: (context, error, stackTrace) => AdaptiveErrorPlaceholder(
          message: 'Failed to load image: $url',
          width: width,
          height: height,
          semanticsLabel: semanticsLabel,
        ),
      );
    } else {
      return Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        color: color,
        semanticLabel: semanticsLabel,
        excludeFromSemantics: isDecorative,
        errorBuilder: (context, error, stackTrace) => AdaptiveErrorPlaceholder(
          message: 'Failed to load image: $url',
          width: width,
          height: height,
          semanticsLabel: semanticsLabel,
        ),
      );
    }
  }

  static bool _isDenied(String url, AdaptiveUriPolicy? uriPolicy) =>
      uriPolicy != null && uriPolicy.validate(url) is AdaptiveUriDenied;

  /// The bytes of a `data:image/` [url], or null for any other URL and for
  /// malformed data.
  static Uint8List? _dataImageBytes(String url) {
    if (!url.startsWith('data:image/')) return null;
    if (!url.contains('base64,')) {
      return Uri.tryParse(url)?.data?.contentAsBytes();
    }
    try {
      // Browsers accept base64 without padding, which normalize restores.
      return base64Decode(base64.normalize(url.split('base64,')[1]));
    } on FormatException {
      return null;
    }
  }
}
