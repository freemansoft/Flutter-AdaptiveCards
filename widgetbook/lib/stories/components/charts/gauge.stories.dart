import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/chart_knobs_page.dart';
import 'package:widgetbook_workspace/stories/components/charts/chart_story_args.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'gauge.stories.g.dart';

const meta = Meta(ChartKnobsPage.new);

const componentMeta = ComponentMeta(
  name: 'Gauge',
  path: '[Components]/Charts',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

/// Every live override starts `null`, which keeps the sample's value.
/// Gauges use the gauge fields. The other page parameters are pinned to
/// `null` so the Args panel hides them.
_Args _chartArgs(String assetPath) => _Args(
  assetPath: Arg.fixed(assetPath),
  xAxisTitle: Arg.fixed(null),
  yAxisTitle: Arg.fixed(null),
  showBarValues: Arg.fixed(null),
  colorSet: chartColorSetArg(),
  sampleValue: Arg.fixed(null),
  gaugeMin: chartSliderArg(0, 200, 40),
  gaugeMax: chartSliderArg(1, 400, 80),
  gaugeValue: chartSliderArg(0, 400, 80),
  valueFormat: chartValueFormatArg(),
);

final $v16ChartGauge = _Story(
  name: 'Example 1',
  args: _chartArgs('lib/samples/v1.6/chart_gauge.json'),
);
