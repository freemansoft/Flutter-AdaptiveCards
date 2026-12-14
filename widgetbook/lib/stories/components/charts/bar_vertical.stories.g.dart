// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'bar_vertical.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<ChartKnobsPage, StoryArgs<ChartKnobsPage>>;
typedef _Scenario = ChartKnobsPageScenario;
typedef _Defaults = ChartKnobsPageDefaults;
typedef _Story = ChartKnobsPageStory;
typedef _Args = ChartKnobsPageArgs;
final ChartKnobsPageComponent =
    Component<ChartKnobsPage, StoryArgs<ChartKnobsPage>>(
      name: componentMeta.name ?? 'ChartKnobsPage',
      path: componentMeta.path ?? 'stories/components/charts',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page that deep-clones base card JSON and patches every chart
element from story args.

Each override is nullable: `null` keeps the sample's own value, so the
first render matches the JSON. Which overrides apply depends on the chart
type (axis titles on bar/line, gauge fields on `Chart.Gauge`).''',
      stories: [
        $v16ChartBarVertical..$generatedName = 'v16ChartBarVertical',
        $chartsInteractiveKnobs..$generatedName = 'chartsInteractiveKnobs',
      ],
    );
typedef ChartKnobsPageScenario = Scenario<ChartKnobsPage, ChartKnobsPageArgs>;
typedef ChartKnobsPageDefaults = Defaults<ChartKnobsPage, ChartKnobsPageArgs>;

class ChartKnobsPageStory extends Story<ChartKnobsPage, ChartKnobsPageArgs> {
  ChartKnobsPageStory({
    super.name,
    super.designLink,
    SetupBuilder<ChartKnobsPage, ChartKnobsPageArgs>? setup,
    super.modes,
    ChartKnobsPageArgs? args,
    StoryWidgetBuilder<ChartKnobsPage, ChartKnobsPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? ChartKnobsPageArgs(),
         builder:
             builder ??
             (context, args) => ChartKnobsPage(
               assetPath: args.assetPath,
               key: args.key,
               title: args.title,
               xAxisTitle: args.xAxisTitle,
               yAxisTitle: args.yAxisTitle,
               subLabel: args.subLabel,
               showBarValues: args.showBarValues,
               showLegend: args.showLegend,
               showMinMax: args.showMinMax,
               colorSet: args.colorSet,
               sampleValue: args.sampleValue,
               gaugeMin: args.gaugeMin,
               gaugeMax: args.gaugeMax,
               gaugeValue: args.gaugeValue,
               valueFormat: args.valueFormat,
             ),
         setup: setup ?? _defaults.setup!,
       );
}

class ChartKnobsPageArgs extends StoryArgs<ChartKnobsPage> {
  ChartKnobsPageArgs({
    Arg<String>? assetPath,
    Arg<Key?>? key,
    Arg<String?>? title,
    Arg<String?>? xAxisTitle,
    Arg<String?>? yAxisTitle,
    Arg<String?>? subLabel,
    Arg<bool?>? showBarValues,
    Arg<bool?>? showLegend,
    Arg<bool?>? showMinMax,
    Arg<String?>? colorSet,
    Arg<double?>? sampleValue,
    Arg<double?>? gaugeMin,
    Arg<double?>? gaugeMax,
    Arg<double?>? gaugeValue,
    Arg<String?>? valueFormat,
  }) : this.assetPathArg = $initArg('assetPath', assetPath, StringArg(''))!,
       this.keyArg = $initArg('key', key, null),
       this.titleArg = $initArg('title', title, NullableStringArg(null))!,
       this.xAxisTitleArg = $initArg(
         'xAxisTitle',
         xAxisTitle,
         NullableStringArg(null),
       )!,
       this.yAxisTitleArg = $initArg(
         'yAxisTitle',
         yAxisTitle,
         NullableStringArg(null),
       )!,
       this.subLabelArg = $initArg(
         'subLabel',
         subLabel,
         NullableStringArg(null),
       )!,
       this.showBarValuesArg = $initArg(
         'showBarValues',
         showBarValues,
         NullableBoolArg(null),
       )!,
       this.showLegendArg = $initArg(
         'showLegend',
         showLegend,
         NullableBoolArg(null),
       )!,
       this.showMinMaxArg = $initArg(
         'showMinMax',
         showMinMax,
         NullableBoolArg(null),
       )!,
       this.colorSetArg = $initArg(
         'colorSet',
         colorSet,
         NullableStringArg(null),
       )!,
       this.sampleValueArg = $initArg(
         'sampleValue',
         sampleValue,
         NullableDoubleArg(null),
       )!,
       this.gaugeMinArg = $initArg(
         'gaugeMin',
         gaugeMin,
         NullableDoubleArg(null),
       )!,
       this.gaugeMaxArg = $initArg(
         'gaugeMax',
         gaugeMax,
         NullableDoubleArg(null),
       )!,
       this.gaugeValueArg = $initArg(
         'gaugeValue',
         gaugeValue,
         NullableDoubleArg(null),
       )!,
       this.valueFormatArg = $initArg(
         'valueFormat',
         valueFormat,
         NullableStringArg(null),
       )!;

  ChartKnobsPageArgs.fixed({
    String assetPath = '',
    Key? key,
    String? title = null,
    String? xAxisTitle = null,
    String? yAxisTitle = null,
    String? subLabel = null,
    bool? showBarValues = null,
    bool? showLegend = null,
    bool? showMinMax = null,
    String? colorSet = null,
    double? sampleValue = null,
    double? gaugeMin = null,
    double? gaugeMax = null,
    double? gaugeValue = null,
    String? valueFormat = null,
  }) : this.assetPathArg = $initArg('assetPath', Arg.fixed(assetPath), null)!,
       this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.titleArg = $initArg(
         'title',
         title == null ? null : Arg.fixed(title),
         null,
       ),
       this.xAxisTitleArg = $initArg(
         'xAxisTitle',
         xAxisTitle == null ? null : Arg.fixed(xAxisTitle),
         null,
       ),
       this.yAxisTitleArg = $initArg(
         'yAxisTitle',
         yAxisTitle == null ? null : Arg.fixed(yAxisTitle),
         null,
       ),
       this.subLabelArg = $initArg(
         'subLabel',
         subLabel == null ? null : Arg.fixed(subLabel),
         null,
       ),
       this.showBarValuesArg = $initArg(
         'showBarValues',
         showBarValues == null ? null : Arg.fixed(showBarValues),
         null,
       ),
       this.showLegendArg = $initArg(
         'showLegend',
         showLegend == null ? null : Arg.fixed(showLegend),
         null,
       ),
       this.showMinMaxArg = $initArg(
         'showMinMax',
         showMinMax == null ? null : Arg.fixed(showMinMax),
         null,
       ),
       this.colorSetArg = $initArg(
         'colorSet',
         colorSet == null ? null : Arg.fixed(colorSet),
         null,
       ),
       this.sampleValueArg = $initArg(
         'sampleValue',
         sampleValue == null ? null : Arg.fixed(sampleValue),
         null,
       ),
       this.gaugeMinArg = $initArg(
         'gaugeMin',
         gaugeMin == null ? null : Arg.fixed(gaugeMin),
         null,
       ),
       this.gaugeMaxArg = $initArg(
         'gaugeMax',
         gaugeMax == null ? null : Arg.fixed(gaugeMax),
         null,
       ),
       this.gaugeValueArg = $initArg(
         'gaugeValue',
         gaugeValue == null ? null : Arg.fixed(gaugeValue),
         null,
       ),
       this.valueFormatArg = $initArg(
         'valueFormat',
         valueFormat == null ? null : Arg.fixed(valueFormat),
         null,
       );

  final Arg<String> assetPathArg;

  final Arg<Key?>? keyArg;

  final Arg<String?>? titleArg;

  final Arg<String?>? xAxisTitleArg;

  final Arg<String?>? yAxisTitleArg;

  final Arg<String?>? subLabelArg;

  final Arg<bool?>? showBarValuesArg;

  final Arg<bool?>? showLegendArg;

  final Arg<bool?>? showMinMaxArg;

  final Arg<String?>? colorSetArg;

  final Arg<double?>? sampleValueArg;

  final Arg<double?>? gaugeMinArg;

  final Arg<double?>? gaugeMaxArg;

  final Arg<double?>? gaugeValueArg;

  final Arg<String?>? valueFormatArg;

  String get assetPath => assetPathArg.value;

  Key? get key => keyArg?.value;

  String? get title => titleArg?.value;

  String? get xAxisTitle => xAxisTitleArg?.value;

  String? get yAxisTitle => yAxisTitleArg?.value;

  String? get subLabel => subLabelArg?.value;

  bool? get showBarValues => showBarValuesArg?.value;

  bool? get showLegend => showLegendArg?.value;

  bool? get showMinMax => showMinMaxArg?.value;

  String? get colorSet => colorSetArg?.value;

  double? get sampleValue => sampleValueArg?.value;

  double? get gaugeMin => gaugeMinArg?.value;

  double? get gaugeMax => gaugeMaxArg?.value;

  double? get gaugeValue => gaugeValueArg?.value;

  String? get valueFormat => valueFormatArg?.value;

  @override
  List<Arg?> get list => [
    assetPathArg,
    keyArg,
    titleArg,
    xAxisTitleArg,
    yAxisTitleArg,
    subLabelArg,
    showBarValuesArg,
    showLegendArg,
    showMinMaxArg,
    colorSetArg,
    sampleValueArg,
    gaugeMinArg,
    gaugeMaxArg,
    gaugeValueArg,
    valueFormatArg,
  ];
}
