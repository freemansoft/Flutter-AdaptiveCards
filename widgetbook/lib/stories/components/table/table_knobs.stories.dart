import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/stories/story_setup.dart';
import 'package:widgetbook_workspace/table_knobs_page.dart';

part 'table_knobs.stories.g.dart';

const meta = Meta(TableKnobsPage.new);

const componentMeta = ComponentMeta(
  name: 'Table knobs',
  path: '[Components]/Table',
);

const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);

SingleArg<String> _widthArg(String value) =>
    SingleArg(value, values: tableWidthOptions);

final $tableWidthsKnobs = _Story(
  name: 'Column widths + minHeight (knobs)',
  args: _Args(
    assetPath: Arg.fixed('lib/samples/table/table_widths_demo.json'),
    gridStyle: SingleArg('accent', values: tableStyleOptions),
    column1Width: _widthArg('auto'),
    column2Width: _widthArg('stretch'),
    column3Width: _widthArg('60px'),
    column4Width: _widthArg('2'),
    cellMinHeight: DoubleArg(
      0,
      style: const SliderDoubleArgStyle(min: 0, max: 200, divisions: 20),
    ),
    cellStyle: SingleArg('good', values: ['none', ...tableStyleOptions]),
  ),
);
