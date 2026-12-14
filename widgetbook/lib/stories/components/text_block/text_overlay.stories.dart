import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';
import 'package:widgetbook_workspace/text_block_overlay_page.dart';

part 'text_overlay.stories.g.dart';

const meta = Meta(TextBlockOverlayPage.new);

const componentMeta = ComponentMeta(
  name: 'Text overlay',
  path: '[Components]/TextBlock',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

final $textBlockTextOverlay = _Story(name: 'Text overlay (knob)');
