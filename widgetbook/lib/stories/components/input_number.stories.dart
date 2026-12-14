import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'input_number.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'InputNumber',
  path: '[Components]',
);

final $inputNumberExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(
    url: 'lib/samples/inputs/input_number/example1.json',
  ),
);
