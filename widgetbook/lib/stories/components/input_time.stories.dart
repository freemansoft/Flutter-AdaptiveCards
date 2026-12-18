import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'input_time.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'InputTime',
  path: '[Components]',
);

final $inputTimeExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/inputs/input_time/example1.json'),
);

final $inputTimeExample2 = _Story(
  name: 'Example 2',
  args: _Args.fixed(url: 'lib/samples/inputs/input_time/example2.json'),
);
