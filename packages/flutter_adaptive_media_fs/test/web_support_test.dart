import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // `dart:io` compiles for web but throws when used, and these tests run on the
  // Dart VM, where it works. Reading `Platform` in the player broke every card
  // with a `Media` element on web without failing a test.
  test('the package does not import dart:io, which throws on web', () {
    final importsDartIo = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => file.readAsStringSync().contains("'dart:io'"))
        .map((file) => file.path);

    expect(importsDartIo, isEmpty);
  });
}
