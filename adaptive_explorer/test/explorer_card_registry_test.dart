import 'package:adaptive_explorer/src/explorer_card_registry.dart';
import 'package:flutter_adaptive_media_fs/flutter_adaptive_media_fs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the preview plays Media inline', () {
    expect(
      explorerCardTypeRegistry.addedElements['Media'],
      same(CardMediaRegistry.additionalMediaElements['Media']),
    );
  });
}
