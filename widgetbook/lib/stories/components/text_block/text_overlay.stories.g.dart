// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'text_overlay.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<TextBlockOverlayPage, StoryArgs<TextBlockOverlayPage>>;
typedef _Scenario = TextBlockOverlayPageScenario;
typedef _Defaults = TextBlockOverlayPageDefaults;
typedef _Story = TextBlockOverlayPageStory;
typedef _Args = TextBlockOverlayPageArgs;
final TextBlockOverlayPageComponent =
    Component<TextBlockOverlayPage, StoryArgs<TextBlockOverlayPage>>(
      name: componentMeta.name ?? 'TextBlockOverlayPage',
      path: componentMeta.path ?? 'stories/components/text_block',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page that applies the [bodyText] arg to the `bodyText` element
via [RawAdaptiveCardState.setText].''',
      stories: [$textBlockTextOverlay..$generatedName = 'textBlockTextOverlay'],
    );
typedef TextBlockOverlayPageScenario =
    Scenario<TextBlockOverlayPage, TextBlockOverlayPageArgs>;
typedef TextBlockOverlayPageDefaults =
    Defaults<TextBlockOverlayPage, TextBlockOverlayPageArgs>;

class TextBlockOverlayPageStory
    extends Story<TextBlockOverlayPage, TextBlockOverlayPageArgs> {
  TextBlockOverlayPageStory({
    super.name,
    super.designLink,
    SetupBuilder<TextBlockOverlayPage, TextBlockOverlayPageArgs>? setup,
    super.modes,
    TextBlockOverlayPageArgs? args,
    StoryWidgetBuilder<TextBlockOverlayPage, TextBlockOverlayPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? TextBlockOverlayPageArgs(),
         builder:
             builder ??
             (context, args) =>
                 TextBlockOverlayPage(key: args.key, bodyText: args.bodyText),
         setup: setup ?? _defaults.setup!,
       );
}

class TextBlockOverlayPageArgs extends StoryArgs<TextBlockOverlayPage> {
  TextBlockOverlayPageArgs({Arg<Key?>? key, Arg<String>? bodyText})
    : this.keyArg = $initArg('key', key, null),
      this.bodyTextArg = $initArg(
        'bodyText',
        bodyText,
        StringArg('Initial body from card JSON.'),
      )!;

  TextBlockOverlayPageArgs.fixed({
    Key? key,
    String bodyText = 'Initial body from card JSON.',
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.bodyTextArg = $initArg('bodyText', Arg.fixed(bodyText), null)!;

  final Arg<Key?>? keyArg;

  final Arg<String> bodyTextArg;

  Key? get key => keyArg?.value;

  String get bodyText => bodyTextArg.value;

  @override
  List<Arg?> get list => [keyArg, bodyTextArg];
}
