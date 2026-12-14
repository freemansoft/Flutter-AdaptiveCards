// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'facts_overlay.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<FactSetOverlayPage, StoryArgs<FactSetOverlayPage>>;
typedef _Scenario = FactSetOverlayPageScenario;
typedef _Defaults = FactSetOverlayPageDefaults;
typedef _Story = FactSetOverlayPageStory;
typedef _Args = FactSetOverlayPageArgs;
final FactSetOverlayPageComponent =
    Component<FactSetOverlayPage, StoryArgs<FactSetOverlayPage>>(
      name: componentMeta.name ?? 'FactSetOverlayPage',
      path: componentMeta.path ?? 'stories/components/fact_set',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page that replaces the FactSet's facts with the [preset] arg via
[RawAdaptiveCardState.setFacts]; `baseline` restores the card JSON facts.''',
      stories: [$factSetFactsOverlay..$generatedName = 'factSetFactsOverlay'],
    );
typedef FactSetOverlayPageScenario =
    Scenario<FactSetOverlayPage, FactSetOverlayPageArgs>;
typedef FactSetOverlayPageDefaults =
    Defaults<FactSetOverlayPage, FactSetOverlayPageArgs>;

class FactSetOverlayPageStory
    extends Story<FactSetOverlayPage, FactSetOverlayPageArgs> {
  FactSetOverlayPageStory({
    super.name,
    super.designLink,
    SetupBuilder<FactSetOverlayPage, FactSetOverlayPageArgs>? setup,
    super.modes,
    FactSetOverlayPageArgs? args,
    StoryWidgetBuilder<FactSetOverlayPage, FactSetOverlayPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? FactSetOverlayPageArgs(),
         builder:
             builder ??
             (context, args) =>
                 FactSetOverlayPage(key: args.key, preset: args.preset),
         setup: setup ?? _defaults.setup!,
       );
}

class FactSetOverlayPageArgs extends StoryArgs<FactSetOverlayPage> {
  FactSetOverlayPageArgs({Arg<Key?>? key, Arg<FactSetOverlayPreset>? preset})
    : this.keyArg = $initArg('key', key, null),
      this.presetArg = $initArg(
        'preset',
        preset,
        EnumArg<FactSetOverlayPreset>(
          FactSetOverlayPreset.baseline,
          values: FactSetOverlayPreset.values,
        ),
      )!;

  FactSetOverlayPageArgs.fixed({
    Key? key,
    FactSetOverlayPreset preset = FactSetOverlayPreset.baseline,
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.presetArg = $initArg('preset', Arg.fixed(preset), null)!;

  final Arg<Key?>? keyArg;

  final Arg<FactSetOverlayPreset> presetArg;

  Key? get key => keyArg?.value;

  FactSetOverlayPreset get preset => presetArg.value;

  @override
  List<Arg?> get list => [keyArg, presetArg];
}
