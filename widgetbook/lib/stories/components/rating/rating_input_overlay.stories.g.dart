// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'rating_input_overlay.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<RatingInputOverlayPage, StoryArgs<RatingInputOverlayPage>>;
typedef _Scenario = RatingInputOverlayPageScenario;
typedef _Defaults = RatingInputOverlayPageDefaults;
typedef _Story = RatingInputOverlayPageStory;
typedef _Args = RatingInputOverlayPageArgs;
final RatingInputOverlayPageComponent =
    Component<RatingInputOverlayPage, StoryArgs<RatingInputOverlayPage>>(
      name: componentMeta.name ?? 'RatingInputOverlayPage',
      path: componentMeta.path ?? 'stories/components/rating',
      docsBuilder: componentMeta.docsBuilder,
      docComment:
          r'''Widgetbook page that applies its args to `Input.Rating` through
[RawAdaptiveCardState] overlays (value, label, isRequired, error message).''',
      stories: [$ratingInputOverlay..$generatedName = 'ratingInputOverlay'],
    );
typedef RatingInputOverlayPageScenario =
    Scenario<RatingInputOverlayPage, RatingInputOverlayPageArgs>;
typedef RatingInputOverlayPageDefaults =
    Defaults<RatingInputOverlayPage, RatingInputOverlayPageArgs>;

class RatingInputOverlayPageStory
    extends Story<RatingInputOverlayPage, RatingInputOverlayPageArgs> {
  RatingInputOverlayPageStory({
    super.name,
    super.designLink,
    SetupBuilder<RatingInputOverlayPage, RatingInputOverlayPageArgs>? setup,
    super.modes,
    RatingInputOverlayPageArgs? args,
    StoryWidgetBuilder<RatingInputOverlayPage, RatingInputOverlayPageArgs>?
    builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? RatingInputOverlayPageArgs(),
         builder:
             builder ??
             (context, args) => RatingInputOverlayPage(
               key: args.key,
               value: args.value,
               label: args.label,
               isRequired: args.isRequired,
               showError: args.showError,
             ),
         setup: setup ?? _defaults.setup!,
       );
}

class RatingInputOverlayPageArgs extends StoryArgs<RatingInputOverlayPage> {
  RatingInputOverlayPageArgs({
    Arg<Key?>? key,
    Arg<double>? value,
    Arg<String>? label,
    Arg<bool>? isRequired,
    Arg<bool>? showError,
  }) : this.keyArg = $initArg('key', key, null),
       this.valueArg = $initArg('value', value, DoubleArg(0))!,
       this.labelArg = $initArg(
         'label',
         label,
         StringArg('How was your experience?'),
       )!,
       this.isRequiredArg = $initArg('isRequired', isRequired, BoolArg(false))!,
       this.showErrorArg = $initArg('showError', showError, BoolArg(false))!;

  RatingInputOverlayPageArgs.fixed({
    Key? key,
    double value = 0,
    String label = 'How was your experience?',
    bool isRequired = false,
    bool showError = false,
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.isRequiredArg = $initArg(
         'isRequired',
         Arg.fixed(isRequired),
         null,
       )!,
       this.showErrorArg = $initArg('showError', Arg.fixed(showError), null)!;

  final Arg<Key?>? keyArg;

  final Arg<double> valueArg;

  final Arg<String> labelArg;

  final Arg<bool> isRequiredArg;

  final Arg<bool> showErrorArg;

  Key? get key => keyArg?.value;

  double get value => valueArg.value;

  String get label => labelArg.value;

  bool get isRequired => isRequiredArg.value;

  bool get showError => showErrorArg.value;

  @override
  List<Arg?> get list => [
    keyArg,
    valueArg,
    labelArg,
    isRequiredArg,
    showErrorArg,
  ];
}
