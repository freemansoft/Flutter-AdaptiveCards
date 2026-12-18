import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'reset_inputs_action.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Action.ResetInputs',
  path: '[Components]/Actions',
);

final $v16ActionsReset = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/v1.6/action_reset_inputs.json'),
);

final $v16ActionsResetTargeted = _Story(
  name: 'Targeted',
  args: _Args.fixed(url: 'lib/samples/v1.6/action_reset_inputs_targeted.json'),
);
