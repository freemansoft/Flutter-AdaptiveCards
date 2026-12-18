import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/responsive_flow_page.dart';

part 'responsive.stories.g.dart';

const meta = Meta(ResponsiveFlowPage.new);

const componentMeta = ComponentMeta(name: 'Responsive', path: '[Other]');

final $responsiveFlow = _Story(
  name: 'Layout.Flow (width knob)',
  args: _Args(
    width: DoubleArg(
      900,
      style: const SliderDoubleArgStyle(min: 100, max: 1000, divisions: 90),
    ),
    sample: SingleArg(
      'Container flow',
      values: ResponsiveFlowPage.samples.keys.toList(),
    ),
  ),
);
