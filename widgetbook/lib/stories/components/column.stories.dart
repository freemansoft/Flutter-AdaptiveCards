import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'column.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Column',
  path: '[Components]',
);

// this sample should probably be moved to Column use cases and directory
final $samplesExample14 = _Story(
  name: 'Column SelectAction',
  args: _Args.fixed(url: 'lib/samples/examples/example14.json'),
);

final $columnExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/column/example1.json'),
);

final $columnExample2 = _Story(
  name: 'Select Action',
  args: _Args.fixed(url: 'lib/samples/column/select_action.json'),
);

final $columnExample3 = _Story(
  name: 'Example 3',
  args: _Args.fixed(url: 'lib/samples/column/example3.json'),
);

final $columnExample4 = _Story(
  name: 'Example 4',
  args: _Args.fixed(url: 'lib/samples/column/example4.json'),
);

final $columnExample5 = _Story(
  name: 'Example 5',
  args: _Args.fixed(url: 'lib/samples/column/example5.json'),
);
