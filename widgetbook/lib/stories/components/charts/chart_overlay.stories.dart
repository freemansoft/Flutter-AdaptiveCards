import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/chart_overlay_page.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'chart_overlay.stories.g.dart';

const meta = Meta(ChartOverlayPage.new);

const componentMeta = ComponentMeta(
  name: 'Chart overlay',
  path: '[Components]/Charts',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

final $chartOverlayDemo = _Story(
  name: 'Chart overlay (knob)',
  args: _Args(
    firstBarValue: DoubleArg(
      10,
      style: const SliderDoubleArgStyle(min: 0, max: 50, divisions: 50),
    ),
  ),
);
