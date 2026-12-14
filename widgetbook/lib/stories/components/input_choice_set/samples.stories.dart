import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'samples.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Samples',
  path: '[Components]/InputChoiceSet',
);

final $inputChoiceSetExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(
    url: 'lib/samples/inputs/input_choice_set/example1.json',
  ),
);
