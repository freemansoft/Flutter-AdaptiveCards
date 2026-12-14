import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'action_set.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'ActionSet',
  path: '[Components]',
);

final $actionSetSingle = _Story(
  name: 'Single Action Set',
  args: _Args.fixed(
    url: 'lib/samples/action_set/action_set_single.json',
  ),
);

final $actionSetDouble = _Story(
  name: 'Two Action Set',
  args: _Args.fixed(
    url: 'lib/samples/action_set/action_set_double.json',
  ),
);
