import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'toggle_visibility_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.ToggleVisibility',
  path: '[Components]/Actions',
);

final $actionToggleVisibilityExample1 = _Story(
  name: 'SelectAction',
  args: _Args.fixed(url: 'lib/samples/action_toggle/example1.json'),
);

final $actionToggleVisibilityExample2 = _Story(
  name: 'Actions',
  args: _Args.fixed(url: 'lib/samples/action_toggle/example2.json'),
);
