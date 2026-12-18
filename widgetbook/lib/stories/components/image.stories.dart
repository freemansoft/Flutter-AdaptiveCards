import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'image.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Image',
  path: '[Components]',
);

final $imageExample1 = _Story(
  name: 'Select Action',
  args: _Args.fixed(url: 'lib/samples/image/select_action.json'),
);

final $imageExample2 = _Story(
  name: 'Example 2',
  args: _Args.fixed(url: 'lib/samples/image/example2.json'),
);

final $imageExample4 = _Story(
  name: 'Example 4',
  args: _Args.fixed(url: 'lib/samples/image/example4.json'),
);

final $imageExample5 = _Story(
  name: 'Example 5',
  args: _Args.fixed(url: 'lib/samples/image/example5.json'),
);

final $imageExample6 = _Story(
  name: 'Example 6',
  args: _Args.fixed(url: 'lib/samples/image/example6.json'),
);

final $imageWidthAndHeightSetInPixels = _Story(
  name: 'Width and Height Set in Pixels',
  args: _Args.fixed(
    url: 'lib/samples/image/width_and_heigh_set_in_pixels.json',
  ),
);

final $imageWidthSetInPixels = _Story(
  name: 'Width Set in Pixels',
  args: _Args.fixed(url: 'lib/samples/image/width_set_in_pixels.json'),
);

final $imageHeightSetInPixels = _Story(
  name: 'Height Set in Pixels',
  args: _Args.fixed(url: 'lib/samples/image/height_set_in_pixels.json'),
);
