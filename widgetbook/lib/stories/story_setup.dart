import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';

/// Story `setup` that returns the story widget unchanged, so an arg (knob)
/// edit rebuilds the page in place instead of remounting it.
///
/// Widgetbook 4's default setup keys the story subtree by its arg values,
/// which recreates the page's `State` on every edit. The overlay and knob
/// demo pages hold a loaded card and its document overlays in that `State`,
/// so their stories declare `const _Defaults _defaults = _Defaults(setup:
/// keepStateAcrossArgChanges);` and react to new constructor values instead.
Widget keepStateAcrossArgChanges(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) => child;
