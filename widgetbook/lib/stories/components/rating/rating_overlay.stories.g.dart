// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'rating_overlay.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<RatingOverlayPage, StoryArgs<RatingOverlayPage>>;
typedef _Scenario = RatingOverlayPageScenario;
typedef _Defaults = RatingOverlayPageDefaults;
typedef _Story = RatingOverlayPageStory;
typedef _Args = RatingOverlayPageArgs;
final RatingOverlayPageComponent =
    Component<RatingOverlayPage, StoryArgs<RatingOverlayPage>>(
      name: componentMeta.name ?? 'RatingOverlayPage',
      path: componentMeta.path ?? 'stories/components/rating',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page that applies the [value] arg to the display Rating via
[RawAdaptiveCardState.applyUpdates].''',
      stories: [$ratingDisplayOverlay..$generatedName = 'ratingDisplayOverlay'],
    );
typedef RatingOverlayPageScenario =
    Scenario<RatingOverlayPage, RatingOverlayPageArgs>;
typedef RatingOverlayPageDefaults =
    Defaults<RatingOverlayPage, RatingOverlayPageArgs>;

class RatingOverlayPageStory
    extends Story<RatingOverlayPage, RatingOverlayPageArgs> {
  RatingOverlayPageStory({
    super.name,
    super.designLink,
    SetupBuilder<RatingOverlayPage, RatingOverlayPageArgs>? setup,
    super.modes,
    RatingOverlayPageArgs? args,
    StoryWidgetBuilder<RatingOverlayPage, RatingOverlayPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? RatingOverlayPageArgs(),
         builder:
             builder ??
             (context, args) =>
                 RatingOverlayPage(key: args.key, value: args.value),
         setup: setup ?? _defaults.setup!,
       );
}

class RatingOverlayPageArgs extends StoryArgs<RatingOverlayPage> {
  RatingOverlayPageArgs({Arg<Key?>? key, Arg<double>? value})
    : this.keyArg = $initArg('key', key, null),
      this.valueArg = $initArg('value', value, DoubleArg(2))!;

  RatingOverlayPageArgs.fixed({Key? key, double value = 2})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.valueArg = $initArg('value', Arg.fixed(value), null)!;

  final Arg<Key?>? keyArg;

  final Arg<double> valueArg;

  Key? get key => keyArg?.value;

  double get value => valueArg.value;

  @override
  List<Arg?> get list => [keyArg, valueArg];
}
