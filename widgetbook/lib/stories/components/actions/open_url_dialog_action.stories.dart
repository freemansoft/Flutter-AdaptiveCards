import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'open_url_dialog_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.OpenUrlDialog',
  path: '[Components]/Actions',
);

final $v16ActionsOpenUrlDialog = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/v1.6/action_open_url_dialog.json'),
);
