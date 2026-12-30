import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/adaptive_image_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('getImage returns a broken-image placeholder for a denied URL', () {
    final widget = AdaptiveImageUtils.getImage(
      'http://192.168.1.1/secret.png',
      uriPolicy: AdaptiveUriPolicy.standard,
    );
    expect(widget, isA<Icon>());
    expect((widget as Icon).icon, Icons.broken_image);
  });

  test('getImage allows an in-policy network URL', () {
    final widget = AdaptiveImageUtils.getImage(
      'https://example.com/ok.png',
      uriPolicy: AdaptiveUriPolicy.standard,
    );
    expect(widget, isA<Image>());
  });

  test('getDecorativeImage returns null for a denied URL', () {
    expect(
      AdaptiveImageUtils.getDecorativeImage(
        'http://192.168.1.1/secret.png',
        uriPolicy: AdaptiveUriPolicy.standard,
      ),
      isNull,
    );
  });

  test('allows a data: image that is not base64', () {
    final widget = AdaptiveImageUtils.getImage(
      'data:image/png,%89PNG',
      uriPolicy: AdaptiveUriPolicy.standard,
    );
    expect((widget as Image).image, isA<MemoryImage>());
  });

  test('a malformed data: image is denied instead of throwing', () {
    const url = 'data:image/png;base64,!!!';
    const uriPolicy = AdaptiveUriPolicy.standard;
    expect(
      AdaptiveImageUtils.getImage(url, uriPolicy: uriPolicy),
      isA<Icon>(),
    );
    expect(
      AdaptiveImageUtils.getDecorativeImage(url, uriPolicy: uriPolicy),
      isNull,
    );
    expect(
      AdaptiveImageUtils.getImageProvider(url, uriPolicy: uriPolicy),
      isA<MemoryImage>(),
    );
  });

  test('a base64 data: image without padding loads', () {
    final widget = AdaptiveImageUtils.getImage(
      'data:image/png;base64,iVBORw0KGgo',
      uriPolicy: AdaptiveUriPolicy.standard,
    );
    expect((widget as Image).image, isA<MemoryImage>());
  });

  test('getImageProvider returns a memory fallback for a denied URL', () {
    final provider = AdaptiveImageUtils.getImageProvider(
      'http://127.0.0.1/secret.png',
      uriPolicy: AdaptiveUriPolicy.standard,
    );
    expect(provider, isA<MemoryImage>());
  });

  test('getImage with a null policy loads a URL the host supplied', () {
    final widget = AdaptiveImageUtils.getImage(
      'http://192.168.1.1/x.png',
      uriPolicy: null,
    );
    expect(widget, isA<Image>());
  });
}
