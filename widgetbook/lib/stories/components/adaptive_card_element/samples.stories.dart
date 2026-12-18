import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/generic_page.dart';

part 'samples.stories.g.dart';

const meta = Meta(GenericPage.new);

const componentMeta = ComponentMeta(
  name: 'Samples',
  path: '[Components]/AdaptiveCardElement',
);

final $adaptiveCardSelectAction = _Story(
  name: 'Select Action',
  args: _Args.fixed(
    url: 'lib/samples/adaptive_card_element/select_action.json',
  ),
);
