// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'password_overlay.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      InputTextPasswordOverlayPage,
      StoryArgs<InputTextPasswordOverlayPage>
    >;
typedef _Scenario = InputTextPasswordOverlayPageScenario;
typedef _Defaults = InputTextPasswordOverlayPageDefaults;
typedef _Story = InputTextPasswordOverlayPageStory;
typedef _Args = InputTextPasswordOverlayPageArgs;
final InputTextPasswordOverlayPageComponent =
    Component<
      InputTextPasswordOverlayPage,
      StoryArgs<InputTextPasswordOverlayPage>
    >(
      name: componentMeta.name ?? 'InputTextPasswordOverlayPage',
      path: componentMeta.path ?? 'stories/components/input_text',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page that applies the [revealEnabled] arg via
`RawAdaptiveCardState.setRevealPasswordEnabled`.''',
      stories: [
        $inputTextPasswordOverlay..$generatedName = 'inputTextPasswordOverlay',
      ],
    );
typedef InputTextPasswordOverlayPageScenario =
    Scenario<InputTextPasswordOverlayPage, InputTextPasswordOverlayPageArgs>;
typedef InputTextPasswordOverlayPageDefaults =
    Defaults<InputTextPasswordOverlayPage, InputTextPasswordOverlayPageArgs>;

class InputTextPasswordOverlayPageStory
    extends
        Story<InputTextPasswordOverlayPage, InputTextPasswordOverlayPageArgs> {
  InputTextPasswordOverlayPageStory({
    super.name,
    super.designLink,
    SetupBuilder<
      InputTextPasswordOverlayPage,
      InputTextPasswordOverlayPageArgs
    >?
    setup,
    super.modes,
    InputTextPasswordOverlayPageArgs? args,
    StoryWidgetBuilder<
      InputTextPasswordOverlayPage,
      InputTextPasswordOverlayPageArgs
    >?
    builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? InputTextPasswordOverlayPageArgs(),
         builder:
             builder ??
             (context, args) => InputTextPasswordOverlayPage(
               key: args.key,
               revealEnabled: args.revealEnabled,
             ),
         setup: setup ?? _defaults.setup!,
       );
}

class InputTextPasswordOverlayPageArgs
    extends StoryArgs<InputTextPasswordOverlayPage> {
  InputTextPasswordOverlayPageArgs({Arg<Key?>? key, Arg<bool>? revealEnabled})
    : this.keyArg = $initArg('key', key, null),
      this.revealEnabledArg = $initArg(
        'revealEnabled',
        revealEnabled,
        BoolArg(true),
      )!;

  InputTextPasswordOverlayPageArgs.fixed({Key? key, bool revealEnabled = true})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.revealEnabledArg = $initArg(
        'revealEnabled',
        Arg.fixed(revealEnabled),
        null,
      )!;

  final Arg<Key?>? keyArg;

  final Arg<bool> revealEnabledArg;

  Key? get key => keyArg?.value;

  bool get revealEnabled => revealEnabledArg.value;

  @override
  List<Arg?> get list => [keyArg, revealEnabledArg];
}
