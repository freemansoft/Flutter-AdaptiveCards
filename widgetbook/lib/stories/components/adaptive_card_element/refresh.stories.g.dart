// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'refresh.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<RefreshDemoPage, StoryArgs<RefreshDemoPage>>;
typedef _Scenario = RefreshDemoPageScenario;
typedef _Defaults = RefreshDemoPageDefaults;
typedef _Story = RefreshDemoPageStory;
typedef _Args = RefreshDemoPageArgs;
final RefreshDemoPageComponent =
    Component<RefreshDemoPage, StoryArgs<RefreshDemoPage>>(
      name: componentMeta.name ?? 'RefreshDemoPage',
      path: componentMeta.path ?? 'stories/components/adaptive_card_element',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page for root-card `refresh` with SnackBar feedback on invoke.''',
      stories: [
        $adaptiveCardRefreshDemo..$generatedName = 'adaptiveCardRefreshDemo',
      ],
    );
typedef RefreshDemoPageScenario =
    Scenario<RefreshDemoPage, RefreshDemoPageArgs>;
typedef RefreshDemoPageDefaults =
    Defaults<RefreshDemoPage, RefreshDemoPageArgs>;

class RefreshDemoPageStory extends Story<RefreshDemoPage, RefreshDemoPageArgs> {
  RefreshDemoPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    RefreshDemoPageArgs? args,
    StoryWidgetBuilder<RefreshDemoPage, RefreshDemoPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? RefreshDemoPageArgs(),
         builder: builder ?? (context, args) => RefreshDemoPage(key: args.key),
       );
}

class RefreshDemoPageArgs extends StoryArgs<RefreshDemoPage> {
  RefreshDemoPageArgs({Arg<Key?>? key})
    : this.keyArg = $initArg('key', key, null);

  RefreshDemoPageArgs.fixed({Key? key})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null);

  final Arg<Key?>? keyArg;

  Key? get key => keyArg?.value;

  @override
  List<Arg?> get list => [keyArg];
}
