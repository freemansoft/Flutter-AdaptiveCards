import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'progress_bar.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'ProgressBar',
  path: '[Components]',
);

final $v16ProgressBar = _Story(
  name: 'Example 1',
  args: _Args.fixed(url: 'lib/samples/v1.6/progress_bar.json'),
);
