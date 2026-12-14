import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'examples.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Examples',
  path: '[Other]',
);

final $samplesExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(
    url: 'lib/samples/examples/example1.json',
    supportMarkdown: false,
  ),
);

final $samplesExample2 = _Story(
  name: 'Example 2',
  args: _Args.fixed(url: 'lib/samples/examples/example2.json'),
);

final $samplesExample3 = _Story(
  name: 'Example 3',
  args: _Args.fixed(url: 'lib/samples/examples/example3.json'),
);

final $samplesExample4 = _Story(
  name: 'Example 4',
  args: _Args.fixed(url: 'lib/samples/examples/example4.json'),
);

final $samplesExample5 = _Story(
  name: 'Example 5',
  args: _Args.fixed(url: 'lib/samples/examples/example5.json'),
);

final $samplesExample6 = _Story(
  name: 'Example 6',
  args: _Args.fixed(url: 'lib/samples/examples/example6.json'),
);

final $samplesExample7 = _Story(
  name: 'Example 7',
  args: _Args.fixed(url: 'lib/samples/examples/example7.json'),
);

final $samplesExample8 = _Story(
  name: 'Example 8',
  args: _Args.fixed(url: 'lib/samples/examples/example8.json'),
);

final $samplesExample9 = _Story(
  name: 'Example 9',
  args: _Args.fixed(url: 'lib/samples/examples/example9.json'),
);

final $samplesExample10 = _Story(
  name: 'Example 10',
  args: _Args.fixed(url: 'lib/samples/examples/example10.json'),
);

final $samplesExample11 = _Story(
  name: 'Example 11',
  args: _Args.fixed(url: 'lib/samples/examples/example11.json'),
);

final $samplesExample12 = _Story(
  name: 'Example 12',
  args: _Args.fixed(url: 'lib/samples/examples/example12.json'),
);

final $samplesExample13 = _Story(
  name: 'Example 13',
  args: _Args.fixed(url: 'lib/samples/examples/example13.json'),
);

// Won't run on windows
final $samplesExample15 = _Story(
  name: 'Example 15 (Video)',
  args: _Args.fixed(url: 'lib/samples/examples/example15.json'),
);
