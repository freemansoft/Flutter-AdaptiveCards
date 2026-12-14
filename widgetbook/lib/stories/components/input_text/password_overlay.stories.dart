import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/input_text_password_overlay_page.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';

part 'password_overlay.stories.g.dart';

const meta = Meta(InputTextPasswordOverlayPage.new);

const componentMeta = ComponentMeta(
  name: 'Password overlay',
  path: '[Components]/InputText',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

final $inputTextPasswordOverlay = _Story(
  name: 'Password reveal overlay (knob)',
);
