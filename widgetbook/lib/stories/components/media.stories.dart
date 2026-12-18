import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'media.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Media',
  path: '[Components]',
);

final $mediaExample1 = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/media/example1.json'),
);
