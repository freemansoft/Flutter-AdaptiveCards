// Self-capturing launch target for the widgetbook sample app.
//
// WHY THIS EXISTS
// ---------------
// `flutter run` opens a window and waits forever — an agent cannot see it, and
// macOS `screencapture` needs Screen Recording permission a headless/sandboxed
// shell does not have. So this target launches the REAL widgetbook (the same
// `widgetbookConfig` lib/main.dart runs) and, a couple of seconds after first
// paint, rasterises the root render view's layer to a PNG via dart:ui +
// dart:io — no OS permission, works headless. widgetbook 4 keeps its app
// widget internal (`runWidgetbook` is the public entry point), so there is no
// widget to wrap in a RepaintBoundary; the root layer covers the whole window.
//
// Run from the widgetbook/ directory (after build_runner has generated
// lib/components.g.dart):
//   SCREENSHOT_OUT=/tmp/wb.png fvm flutter run -d macos \
//     -t .claude/skills/run-widgetbook/driver_main.dart
//
// When SCREENSHOT_OUT is set, the app prints `SCREENSHOT_WRITTEN: <path>` once
// the PNG is on disk; drive.sh waits for that line, then quits the app. Set
// WIDGETBOOK_ROUTE (e.g. `/?path=[Components]/Image/Example 1`) to open a
// story instead of the home page.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/main.dart';

void main() {
  runWidgetbook(_configFor(Platform.environment['WIDGETBOOK_ROUTE']));

  final wantCapture = Platform.environment['SCREENSHOT_OUT'];
  if (wantCapture != null && wantCapture.isNotEmpty) {
    // Widgetbook's shell (navigation + addons) needs a moment to settle.
    Timer(const Duration(seconds: 2), () => unawaited(_capture()));
  }
}

/// Returns [widgetbookConfig], opening on [route] when one is given, e.g.
/// `/?path=[Components]/TextBlock/Samples/Example 1`.
Config _configFor(String? route) {
  if (route == null || route.isEmpty) return widgetbookConfig;
  final c = widgetbookConfig;
  return Config(
    initialRoute: route,
    components: c.components,
    addons: c.addons,
    appBuilder: c.appBuilder,
    home: c.home,
  );
}

Future<void> _capture() async {
  try {
    // The macOS debug build is sandboxed (DebugProfile.entitlements), so it
    // can only write inside its own container. systemTemp resolves there and
    // is still readable by the unsandboxed drive.sh, which copies it out.
    final outPath = '${Directory.systemTemp.path}/widgetbook_capture.png';
    // The root layer already scales by the device pixel ratio, so capturing
    // the physical-size rect at pixelRatio 1 yields a full-resolution PNG.
    // debugLayer is available because `flutter run` builds in debug mode.
    final view = RendererBinding.instance.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    final physicalSize = view.size * view.flutterView.devicePixelRatio;
    final image = await layer.toImage(Offset.zero & physicalSize);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(outPath).writeAsBytesSync(bytes!.buffer.asUint8List());
    // print() reaches flutter run's stdout (as "flutter: …"), which drive.sh
    // greps for the marker; this throwaway driver has no logger.
    // ignore: avoid_print
    print('SCREENSHOT_WRITTEN: $outPath');
  } on Object catch (e) {
    // Surface failures on stdout too so the harness can report them.
    // ignore: avoid_print
    print('SCREENSHOT_FAILED: $e');
  }
}
