import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/dependent_choice_set_demo_page.dart';

part 'dependent_choices.stories.g.dart';

const meta = Meta(DependentChoiceSetDemoPage.new);

const componentMeta = ComponentMeta(
  name: 'Dependent choices',
  path: '[Components]/InputChoiceSet',
);

final $inputChoiceSetValueChangedActionHostCascade = _Story(
  name: 'Value changed action (host cascade)',
  args: _Args.fixed(
    assetPath: 'lib/samples/inputs/input_choice_set/value_changed_action_filtered.json',
  ),
);

final $inputChoiceSetValueChangedActionTeamsDataQuery = _Story(
  name: 'Value changed action (Teams Data.Query)',
  args: _Args.fixed(
    assetPath: 'lib/samples/inputs/input_choice_set/value_changed_action_dependent_query.json',
  ),
);
