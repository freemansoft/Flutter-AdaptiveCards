import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'submit_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.Submit',
  path: '[Components]/Actions',
);

final $actionSubmitExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/action_submit/example1.json'),
);

final $actionIsEnabledExample1 = _Story(
  name: 'isEnabled',
  args: _Args.fixed(url: 'lib/samples/action_enable/action_is_enabled.json'),
);
