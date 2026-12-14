// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'chart_overlay.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<ChartOverlayPage, StoryArgs<ChartOverlayPage>>;
typedef _Scenario = ChartOverlayPageScenario;
typedef _Defaults = ChartOverlayPageDefaults;
typedef _Story = ChartOverlayPageStory;
typedef _Args = ChartOverlayPageArgs;
final ChartOverlayPageComponent =
    Component<ChartOverlayPage, StoryArgs<ChartOverlayPage>>(
      name: componentMeta.name ?? 'ChartOverlayPage',
      path: componentMeta.path ?? 'stories/components/charts',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Widgetbook page that drives `demoChart` through the chart overlay
extensions `patchChartProperties` and `setChartData`, using the
[titlePreset] and [firstBarValue] args.''',
      stories: [$chartOverlayDemo..$generatedName = 'chartOverlayDemo'],
    );
typedef ChartOverlayPageScenario =
    Scenario<ChartOverlayPage, ChartOverlayPageArgs>;
typedef ChartOverlayPageDefaults =
    Defaults<ChartOverlayPage, ChartOverlayPageArgs>;

class ChartOverlayPageStory
    extends Story<ChartOverlayPage, ChartOverlayPageArgs> {
  ChartOverlayPageStory({
    super.name,
    super.designLink,
    SetupBuilder<ChartOverlayPage, ChartOverlayPageArgs>? setup,
    super.modes,
    ChartOverlayPageArgs? args,
    StoryWidgetBuilder<ChartOverlayPage, ChartOverlayPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? ChartOverlayPageArgs(),
         builder:
             builder ??
             (context, args) => ChartOverlayPage(
               key: args.key,
               titlePreset: args.titlePreset,
               firstBarValue: args.firstBarValue,
             ),
         setup: setup ?? _defaults.setup!,
       );
}

class ChartOverlayPageArgs extends StoryArgs<ChartOverlayPage> {
  ChartOverlayPageArgs({
    Arg<Key?>? key,
    Arg<ChartOverlayTitlePreset>? titlePreset,
    Arg<double>? firstBarValue,
  }) : this.keyArg = $initArg('key', key, null),
       this.titlePresetArg = $initArg(
         'titlePreset',
         titlePreset,
         EnumArg<ChartOverlayTitlePreset>(
           ChartOverlayTitlePreset.baseline,
           values: ChartOverlayTitlePreset.values,
         ),
       )!,
       this.firstBarValueArg = $initArg(
         'firstBarValue',
         firstBarValue,
         DoubleArg(10),
       )!;

  ChartOverlayPageArgs.fixed({
    Key? key,
    ChartOverlayTitlePreset titlePreset = ChartOverlayTitlePreset.baseline,
    double firstBarValue = 10,
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.titlePresetArg = $initArg(
         'titlePreset',
         Arg.fixed(titlePreset),
         null,
       )!,
       this.firstBarValueArg = $initArg(
         'firstBarValue',
         Arg.fixed(firstBarValue),
         null,
       )!;

  final Arg<Key?>? keyArg;

  final Arg<ChartOverlayTitlePreset> titlePresetArg;

  final Arg<double> firstBarValueArg;

  Key? get key => keyArg?.value;

  ChartOverlayTitlePreset get titlePreset => titlePresetArg.value;

  double get firstBarValue => firstBarValueArg.value;

  @override
  List<Arg?> get list => [keyArg, titlePresetArg, firstBarValueArg];
}
