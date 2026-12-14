import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/rounded_corners_knobs_page.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'rounded_corners.stories.g.dart';

const meta = Meta(RoundedCornersKnobsPage.new);

const componentMeta = ComponentMeta(
  name: 'RoundedCorners',
  path: '[Components]',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

final $roundedCornersKnobs = _Story(
  name: 'Rounded corners (knobs)',
  args: _Args(
    cornerRadius: DoubleArg(
      8,
      style: const SliderDoubleArgStyle(min: 0, max: 32, divisions: 32),
    ),
  ),
);
