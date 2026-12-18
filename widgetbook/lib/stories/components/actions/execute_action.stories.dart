import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'execute_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.Execute',
  path: '[Components]/Actions',
);

final $actionExecuteExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/action_execute/example1.json'),
);
