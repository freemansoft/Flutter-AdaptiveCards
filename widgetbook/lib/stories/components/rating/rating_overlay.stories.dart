import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/rating_overlay_page.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'rating_overlay.stories.g.dart';

const meta = Meta(RatingOverlayPage.new);

const componentMeta = ComponentMeta(
  name: 'Rating overlay',
  path: '[Components]/Rating',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

final $ratingDisplayOverlay = _Story(
  name: 'Rating display overlay (knob)',
  args: _Args(
    value: DoubleArg(
      2,
      style: const SliderDoubleArgStyle(min: 0, max: 5, divisions: 10),
    ),
  ),
);
