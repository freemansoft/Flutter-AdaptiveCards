import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'image_set.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'ImageSet',
  path: '[Components]',
);

final $imageSetExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/image_set/example1.json'),
);

final $imageSetExample2 = _Story(
  name: 'Example 2',
  args: _Args.fixed(url: 'lib/samples/image_set/example2.json'),
);
