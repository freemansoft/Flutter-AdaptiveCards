import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_media_fs/src/adaptive_media_player.dart';
import 'package:flutter_test/flutter_test.dart';

import 'utils/test_utils.dart';

void main() {
  test('registering the package replaces the built-in Media element', () {
    final media = mediaElement();

    expect(
      const CardTypeRegistry().getElement(map: media),
      isNot(isA<AdaptiveMediaPlayer>()),
    );
    expect(
      mediaCardTypeRegistry.getElement(map: media),
      isA<AdaptiveMediaPlayer>(),
    );
  });
}
