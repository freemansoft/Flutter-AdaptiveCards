import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'show_card_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.ShowCard',
  path: '[Components]/Actions',
);

final $actionShowCardExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/action_show_card/example1.json'),
);
