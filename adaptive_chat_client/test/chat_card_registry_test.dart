import 'package:adaptive_chat_client/src/chat_card_registry.dart';
import 'package:flutter_adaptive_media_fs/flutter_adaptive_media_fs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Media replies play inline', () {
    expect(
      chatCardTypeRegistry.addedElements['Media'],
      same(CardMediaRegistry.additionalMediaElements['Media']),
    );
  });
}
