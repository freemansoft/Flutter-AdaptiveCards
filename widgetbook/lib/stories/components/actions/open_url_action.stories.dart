import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'open_url_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.OpenUrl',
  path: '[Components]/Actions',
);

final $actionOpenUrlExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/action_open_url/example1.json'),
);

final $actionOpenUrlExample2 = _Story(
  name: 'Example 2',
  args: _Args.fixed(url: 'lib/samples/action_open_url/example2.json'),
);
