import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/rating_input_overlay_page.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'rating_input_overlay.stories.g.dart';

const meta = Meta(RatingInputOverlayPage.new);

const componentMeta = ComponentMeta(
  name: 'Rating input overlay',
  path: '[Components]/Rating',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

final $ratingInputOverlay = _Story(
  name: 'Rating input overlay (knob)',
  args: _Args(
    value: DoubleArg(
      0,
      style: const SliderDoubleArgStyle(min: 0, max: 5, divisions: 10),
    ),
  ),
);
