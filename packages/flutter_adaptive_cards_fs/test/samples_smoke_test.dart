import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'utils/test_utils.dart';

/// These test just validate the samples render without errors
void main() {
  setUp(() {
    // Stub image requests so samples render real images instead of the
    // error placeholder, whose text includes the full URL.
    HttpOverrides.global = MyTestHttpOverrides();
  });

  // The Video player doesn't work on windows or linux
  // https://pub.dev/packages/video_player
  // PLatform doesn't have Platform.isWeb
  if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS || kIsWeb) {}

  // 15 has a video player in it
  // 16 should be testable
  for (int i = 1; i <= 14; i++) {
    testWidgets('example$i smoke test', (tester) async {
      Widget widget = getTestWidgetFromPath(path: 'example$i.json');

      // These are taller than the 800x600 test surface once their images
      // render, so wrap them in a scrollable. example14 shares its image URL
      // with example13, so it renders from the image cache when run in order.
      if (i == 8 || i == 14) {
        widget = SingleChildScrollView(child: IntrinsicHeight(child: widget));
      }
      await tester.pumpWidget(widget);
      await tester.pump(
        const Duration(seconds: 1),
      ); // skip past any activity or animation
    });
  }
}
