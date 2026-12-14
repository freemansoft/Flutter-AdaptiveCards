import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'samples.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Samples',
  path: '[Components]/Table',
);

final $tableExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/table/example1.json'),
);

final $tableExample2 = _Story(
  name: 'Example 2',
  args: _Args.fixed(url: 'lib/samples/table/example2.json'),
);
