import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'container.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Container',
  path: '[Components]',
);

final $containerExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/container/example1.json'),
);

final $containerExample2 = _Story(
  name: 'Select Action',
  args: _Args.fixed(url: 'lib/samples/container/select_action.json'),
);

final $containerExample3 = _Story(
  name: 'Example 3',
  args: _Args.fixed(url: 'lib/samples/container/example3.json'),
);

final $containerExample4 = _Story(
  name: 'Example 4',
  args: _Args.fixed(url: 'lib/samples/container/example4.json'),
);

final $containerExample5 = _Story(
  name: 'Example 5',
  args: _Args.fixed(url: 'lib/samples/container/example5.json'),
);
