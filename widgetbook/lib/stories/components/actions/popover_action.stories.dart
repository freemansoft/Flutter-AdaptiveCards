import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'popover_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.Popover',
  path: '[Components]/Actions',
);

final $v16Actions = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/v1.6/action_popover.json'),
);
