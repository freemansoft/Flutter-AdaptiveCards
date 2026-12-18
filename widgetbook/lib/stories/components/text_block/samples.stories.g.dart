// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'samples.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<GenericPage, StoryArgs<GenericPage>>;
typedef _Scenario = GenericPageScenario;
typedef _Defaults = GenericPageDefaults;
typedef _Story = GenericPageStory;
typedef _Args = GenericPageArgs;
final GenericPageComponent = Component<GenericPage, StoryArgs<GenericPage>>(
  name: componentMeta.name ?? 'GenericPage',
  path: componentMeta.path ?? 'stories/components/text_block',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''A simplified page widget for Widgetbook that displays a single AdaptiveCard
from a local asset URL.

Based on example/lib/generic_page.dart but adapted for Widgetbook:
- Displays a single card (not a list)
- No Scaffold/AppBar (Widgetbook provides its own chrome)''',
  stories: [
    $textBlockExample1..$generatedName = 'textBlockExample1',
    $textBlockExample2..$generatedName = 'textBlockExample2',
    $textBlockExample3..$generatedName = 'textBlockExample3',
    $textBlockExample4..$generatedName = 'textBlockExample4',
    $textBlockExample5..$generatedName = 'textBlockExample5',
    $textBlockExample6..$generatedName = 'textBlockExample6',
    $textBlockExample7..$generatedName = 'textBlockExample7',
    $textBlockExample8..$generatedName = 'textBlockExample8',
    $textBlockExample9..$generatedName = 'textBlockExample9',
    $textBlockExample10..$generatedName = 'textBlockExample10',
    $textBlockExample11..$generatedName = 'textBlockExample11',
    $richTextBlockDemo..$generatedName = 'richTextBlockDemo',
  ],
);
typedef GenericPageScenario = Scenario<GenericPage, GenericPageArgs>;
typedef GenericPageDefaults = Defaults<GenericPage, GenericPageArgs>;

class GenericPageStory extends Story<GenericPage, GenericPageArgs> {
  GenericPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    GenericPageArgs? args,
    StoryWidgetBuilder<GenericPage, GenericPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? GenericPageArgs(),
         builder:
             builder ??
             (context, args) => GenericPage(
               key: args.key,
               url: args.url,
               supportMarkdown: args.supportMarkdown,
               initData: args.initData,
             ),
       );
}

class GenericPageArgs extends StoryArgs<GenericPage> {
  GenericPageArgs({
    Arg<Key?>? key,
    Arg<String>? url,
    Arg<bool>? supportMarkdown,
    Arg<Map<String, String>>? initData,
  }) : this.keyArg = $initArg('key', key, null),
       this.urlArg = $initArg('url', url, StringArg(''))!,
       this.supportMarkdownArg = $initArg(
         'supportMarkdown',
         supportMarkdown,
         BoolArg(true),
       )!,
       this.initDataArg = $initArg('initData', initData, ConstArg(const {}))!;

  GenericPageArgs.fixed({
    Key? key,
    String url = '',
    bool supportMarkdown = true,
    Map<String, String> initData = const {},
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.urlArg = $initArg('url', Arg.fixed(url), null)!,
       this.supportMarkdownArg = $initArg(
         'supportMarkdown',
         Arg.fixed(supportMarkdown),
         null,
       )!,
       this.initDataArg = $initArg('initData', Arg.fixed(initData), null)!;

  final Arg<Key?>? keyArg;

  final Arg<String> urlArg;

  final Arg<bool> supportMarkdownArg;

  final Arg<Map<String, String>> initDataArg;

  Key? get key => keyArg?.value;

  String get url => urlArg.value;

  bool get supportMarkdown => supportMarkdownArg.value;

  Map<String, String> get initData => initDataArg.value;

  @override
  List<Arg?> get list => [keyArg, urlArg, supportMarkdownArg, initDataArg];
}
