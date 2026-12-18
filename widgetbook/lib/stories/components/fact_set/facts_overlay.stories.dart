import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/fact_set_overlay_page.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'facts_overlay.stories.g.dart';

const meta = Meta(FactSetOverlayPage.new);

const componentMeta = ComponentMeta(
  name: 'Facts overlay',
  path: '[Components]/FactSet',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

final $factSetFactsOverlay = _Story(name: 'Facts overlay (knob)');
