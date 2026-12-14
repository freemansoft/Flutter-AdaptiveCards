import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'insert_image_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.InsertImage',
  path: '[Components]/Actions',
);

final $v16ActionsInsertImage = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/v1.6/action_insert_image.json'),
);
