// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'table_knobs.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<TableKnobsPage, StoryArgs<TableKnobsPage>>;
typedef _Scenario = TableKnobsPageScenario;
typedef _Defaults = TableKnobsPageDefaults;
typedef _Story = TableKnobsPageStory;
typedef _Args = TableKnobsPageArgs;
final TableKnobsPageComponent =
    Component<TableKnobsPage, StoryArgs<TableKnobsPage>>(
      name: componentMeta.name ?? 'TableKnobsPage',
      path: componentMeta.path ?? 'stories/components/table',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page that deep-clones a base card and patches its first Table
from story args, demonstrating `auto`/`stretch`/numeric/`px` column widths
plus cell `minHeight` and `style`.

The defaults mirror `lib/samples/table/table_widths_demo.json`, so the
first render matches the sample.''',
      stories: [$tableWidthsKnobs..$generatedName = 'tableWidthsKnobs'],
    );
typedef TableKnobsPageScenario = Scenario<TableKnobsPage, TableKnobsPageArgs>;
typedef TableKnobsPageDefaults = Defaults<TableKnobsPage, TableKnobsPageArgs>;

class TableKnobsPageStory extends Story<TableKnobsPage, TableKnobsPageArgs> {
  TableKnobsPageStory({
    super.name,
    super.designLink,
    SetupBuilder<TableKnobsPage, TableKnobsPageArgs>? setup,
    super.modes,
    TableKnobsPageArgs? args,
    StoryWidgetBuilder<TableKnobsPage, TableKnobsPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? TableKnobsPageArgs(),
         builder:
             builder ??
             (context, args) => TableKnobsPage(
               assetPath: args.assetPath,
               key: args.key,
               showGridLines: args.showGridLines,
               firstRowAsHeader: args.firstRowAsHeader,
               gridStyle: args.gridStyle,
               column1Width: args.column1Width,
               column2Width: args.column2Width,
               column3Width: args.column3Width,
               column4Width: args.column4Width,
               cellMinHeight: args.cellMinHeight,
               cellStyle: args.cellStyle,
             ),
         setup: setup ?? _defaults.setup!,
       );
}

class TableKnobsPageArgs extends StoryArgs<TableKnobsPage> {
  TableKnobsPageArgs({
    Arg<String>? assetPath,
    Arg<Key?>? key,
    Arg<bool>? showGridLines,
    Arg<bool>? firstRowAsHeader,
    Arg<String>? gridStyle,
    Arg<String>? column1Width,
    Arg<String>? column2Width,
    Arg<String>? column3Width,
    Arg<String>? column4Width,
    Arg<double>? cellMinHeight,
    Arg<String>? cellStyle,
  }) : this.assetPathArg = $initArg('assetPath', assetPath, StringArg(''))!,
       this.keyArg = $initArg('key', key, null),
       this.showGridLinesArg = $initArg(
         'showGridLines',
         showGridLines,
         BoolArg(true),
       )!,
       this.firstRowAsHeaderArg = $initArg(
         'firstRowAsHeader',
         firstRowAsHeader,
         BoolArg(true),
       )!,
       this.gridStyleArg = $initArg(
         'gridStyle',
         gridStyle,
         StringArg('accent'),
       )!,
       this.column1WidthArg = $initArg(
         'column1Width',
         column1Width,
         StringArg('auto'),
       )!,
       this.column2WidthArg = $initArg(
         'column2Width',
         column2Width,
         StringArg('stretch'),
       )!,
       this.column3WidthArg = $initArg(
         'column3Width',
         column3Width,
         StringArg('60px'),
       )!,
       this.column4WidthArg = $initArg(
         'column4Width',
         column4Width,
         StringArg('2'),
       )!,
       this.cellMinHeightArg = $initArg(
         'cellMinHeight',
         cellMinHeight,
         DoubleArg(0),
       )!,
       this.cellStyleArg = $initArg('cellStyle', cellStyle, StringArg('good'))!;

  TableKnobsPageArgs.fixed({
    String assetPath = '',
    Key? key,
    bool showGridLines = true,
    bool firstRowAsHeader = true,
    String gridStyle = 'accent',
    String column1Width = 'auto',
    String column2Width = 'stretch',
    String column3Width = '60px',
    String column4Width = '2',
    double cellMinHeight = 0,
    String cellStyle = 'good',
  }) : this.assetPathArg = $initArg('assetPath', Arg.fixed(assetPath), null)!,
       this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.showGridLinesArg = $initArg(
         'showGridLines',
         Arg.fixed(showGridLines),
         null,
       )!,
       this.firstRowAsHeaderArg = $initArg(
         'firstRowAsHeader',
         Arg.fixed(firstRowAsHeader),
         null,
       )!,
       this.gridStyleArg = $initArg('gridStyle', Arg.fixed(gridStyle), null)!,
       this.column1WidthArg = $initArg(
         'column1Width',
         Arg.fixed(column1Width),
         null,
       )!,
       this.column2WidthArg = $initArg(
         'column2Width',
         Arg.fixed(column2Width),
         null,
       )!,
       this.column3WidthArg = $initArg(
         'column3Width',
         Arg.fixed(column3Width),
         null,
       )!,
       this.column4WidthArg = $initArg(
         'column4Width',
         Arg.fixed(column4Width),
         null,
       )!,
       this.cellMinHeightArg = $initArg(
         'cellMinHeight',
         Arg.fixed(cellMinHeight),
         null,
       )!,
       this.cellStyleArg = $initArg('cellStyle', Arg.fixed(cellStyle), null)!;

  final Arg<String> assetPathArg;

  final Arg<Key?>? keyArg;

  final Arg<bool> showGridLinesArg;

  final Arg<bool> firstRowAsHeaderArg;

  final Arg<String> gridStyleArg;

  final Arg<String> column1WidthArg;

  final Arg<String> column2WidthArg;

  final Arg<String> column3WidthArg;

  final Arg<String> column4WidthArg;

  final Arg<double> cellMinHeightArg;

  final Arg<String> cellStyleArg;

  String get assetPath => assetPathArg.value;

  Key? get key => keyArg?.value;

  bool get showGridLines => showGridLinesArg.value;

  bool get firstRowAsHeader => firstRowAsHeaderArg.value;

  String get gridStyle => gridStyleArg.value;

  String get column1Width => column1WidthArg.value;

  String get column2Width => column2WidthArg.value;

  String get column3Width => column3WidthArg.value;

  String get column4Width => column4WidthArg.value;

  double get cellMinHeight => cellMinHeightArg.value;

  String get cellStyle => cellStyleArg.value;

  @override
  List<Arg?> get list => [
    assetPathArg,
    keyArg,
    showGridLinesArg,
    firstRowAsHeaderArg,
    gridStyleArg,
    column1WidthArg,
    column2WidthArg,
    column3WidthArg,
    column4WidthArg,
    cellMinHeightArg,
    cellStyleArg,
  ];
}
