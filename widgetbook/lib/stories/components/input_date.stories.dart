import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'input_date.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'InputDate',
  path: '[Components]',
);

final $inputDateExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/inputs/input_date/example1.json'),
);
