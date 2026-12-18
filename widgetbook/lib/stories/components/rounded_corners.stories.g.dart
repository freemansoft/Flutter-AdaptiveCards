// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'rounded_corners.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<RoundedCornersKnobsPage, StoryArgs<RoundedCornersKnobsPage>>;
typedef _Scenario = RoundedCornersKnobsPageScenario;
typedef _Defaults = RoundedCornersKnobsPageDefaults;
typedef _Story = RoundedCornersKnobsPageStory;
typedef _Args = RoundedCornersKnobsPageArgs;
final RoundedCornersKnobsPageComponent =
    Component<RoundedCornersKnobsPage, StoryArgs<RoundedCornersKnobsPage>>(
      name: componentMeta.name ?? 'RoundedCornersKnobsPage',
      path: componentMeta.path ?? 'stories/components',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page demonstrating the Teams `roundedCorners` property on
Container, ColumnSet, Column, Table, and Image, with the radius driven by
`HostConfig.cornerRadius`.

Two story args drive the demo:
- [roundedCorners] is patched into every element's JSON.
- [cornerRadius] is used to *construct* the [HostConfig] passed to
  [RawAdaptiveCard.fromMap], proving the radius comes from HostConfig
  rather than being hardcoded per element.''',
      stories: [$roundedCornersKnobs..$generatedName = 'roundedCornersKnobs'],
    );
typedef RoundedCornersKnobsPageScenario =
    Scenario<RoundedCornersKnobsPage, RoundedCornersKnobsPageArgs>;
typedef RoundedCornersKnobsPageDefaults =
    Defaults<RoundedCornersKnobsPage, RoundedCornersKnobsPageArgs>;

class RoundedCornersKnobsPageStory
    extends Story<RoundedCornersKnobsPage, RoundedCornersKnobsPageArgs> {
  RoundedCornersKnobsPageStory({
    super.name,
    super.designLink,
    SetupBuilder<RoundedCornersKnobsPage, RoundedCornersKnobsPageArgs>? setup,
    super.modes,
    RoundedCornersKnobsPageArgs? args,
    StoryWidgetBuilder<RoundedCornersKnobsPage, RoundedCornersKnobsPageArgs>?
    builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? RoundedCornersKnobsPageArgs(),
         builder:
             builder ??
             (context, args) => RoundedCornersKnobsPage(
               key: args.key,
               roundedCorners: args.roundedCorners,
               cornerRadius: args.cornerRadius,
             ),
         setup: setup ?? _defaults.setup!,
       );
}

class RoundedCornersKnobsPageArgs extends StoryArgs<RoundedCornersKnobsPage> {
  RoundedCornersKnobsPageArgs({
    Arg<Key?>? key,
    Arg<bool>? roundedCorners,
    Arg<double>? cornerRadius,
  }) : this.keyArg = $initArg('key', key, null),
       this.roundedCornersArg = $initArg(
         'roundedCorners',
         roundedCorners,
         BoolArg(true),
       )!,
       this.cornerRadiusArg = $initArg(
         'cornerRadius',
         cornerRadius,
         DoubleArg(8),
       )!;

  RoundedCornersKnobsPageArgs.fixed({
    Key? key,
    bool roundedCorners = true,
    double cornerRadius = 8,
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.roundedCornersArg = $initArg(
         'roundedCorners',
         Arg.fixed(roundedCorners),
         null,
       )!,
       this.cornerRadiusArg = $initArg(
         'cornerRadius',
         Arg.fixed(cornerRadius),
         null,
       )!;

  final Arg<Key?>? keyArg;

  final Arg<bool> roundedCornersArg;

  final Arg<double> cornerRadiusArg;

  Key? get key => keyArg?.value;

  bool get roundedCorners => roundedCornersArg.value;

  double get cornerRadius => cornerRadiusArg.value;

  @override
  List<Arg?> get list => [keyArg, roundedCornersArg, cornerRadiusArg];
}
