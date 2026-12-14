import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/chart_knobs_page.dart';
import 'package:widgetbook_workspace/stories/components/charts/chart_story_args.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'bar_vertical.stories.g.dart';

const meta = Meta(ChartKnobsPage.new);

const componentMeta = ComponentMeta(
  name: 'Bar Vertical',
  path: '[Components]/Charts',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

/// Every live override starts `null`, which keeps the sample's value. Bar
/// charts use the axis titles, `showBarValues`, and the first data point.
/// The other page parameters are pinned to `null` so the Args panel hides
/// them.
_Args _chartArgs(String assetPath) => _Args(
  assetPath: Arg.fixed(assetPath),
  subLabel: Arg.fixed(null),
  showMinMax: Arg.fixed(null),
  colorSet: chartColorSetArg(),
  sampleValue: chartSliderArg(0, 400, 80),
  gaugeMin: Arg.fixed(null),
  gaugeMax: Arg.fixed(null),
  gaugeValue: Arg.fixed(null),
  valueFormat: Arg.fixed(null),
);

final $v16ChartBarVertical = _Story(
  name: 'Example 1',
  args: _chartArgs('lib/samples/v1.6/chart_bar_vertical.json'),
);

final $chartsInteractiveKnobs = _Story(
  name: 'Knobs demo',
  args: _chartArgs('lib/samples/charts/chart_knobs_demo.json'),
);
