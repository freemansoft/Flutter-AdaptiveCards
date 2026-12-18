import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'samples.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Samples',
  path: '[Components]/TextBlock',
);

final $textBlockExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/text_block/example1.json'),
);

final $textBlockExample2 = _Story(
  name: 'Example 2',
  args: _Args.fixed(url: 'lib/samples/text_block/example2.json'),
);

final $textBlockExample3 = _Story(
  name: 'Example 3',
  args: _Args.fixed(url: 'lib/samples/text_block/example3.json'),
);

final $textBlockExample4 = _Story(
  name: 'Example 4',
  args: _Args.fixed(url: 'lib/samples/text_block/example4.json'),
);

final $textBlockExample5 = _Story(
  name: 'Example 5',
  args: _Args.fixed(url: 'lib/samples/text_block/example5.json'),
);

final $textBlockExample6 = _Story(
  name: 'Example 6',
  args: _Args.fixed(url: 'lib/samples/text_block/example6.json'),
);

final $textBlockExample7 = _Story(
  name: 'Example 7',
  args: _Args.fixed(url: 'lib/samples/text_block/example7.json'),
);

final $textBlockExample8 = _Story(
  name: 'Example 8',
  args: _Args.fixed(url: 'lib/samples/text_block/example8.json'),
);

final $textBlockExample9 = _Story(
  name: 'Example 9',
  args: _Args.fixed(url: 'lib/samples/text_block/example9.json'),
);

final $textBlockExample10 = _Story(
  name: 'Example 10',
  args: _Args.fixed(url: 'lib/samples/text_block/example10.json'),
);

final $textBlockExample11 = _Story(
  name: 'Example 11 (no markdown)',
  args: _Args.fixed(
    url: 'lib/samples/text_block/example11.json',
    supportMarkdown: false,
  ),
);

final $richTextBlockDemo = _Story(
  name: 'RichTextBlock demo',
  args: _Args.fixed(url: 'lib/samples/v1.2/rich_text_block_demo.json'),
);
