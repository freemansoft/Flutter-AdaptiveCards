import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'accordion.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Accordion',
  path: '[Components]',
);

final $v16Accordion = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/v1.6/accordion.json'),
);
