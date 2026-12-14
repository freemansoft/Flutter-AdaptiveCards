// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'microsoft15.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<NetworkPage, StoryArgs<NetworkPage>>;
typedef _Scenario = NetworkPageScenario;
typedef _Defaults = NetworkPageDefaults;
typedef _Story = NetworkPageStory;
typedef _Args = NetworkPageArgs;
final NetworkPageComponent = Component<NetworkPage, StoryArgs<NetworkPage>>(
  name: componentMeta.name ?? 'NetworkPage',
  path: componentMeta.path ?? 'stories/other',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''A simplified page widget for Widgetbook that displays a single AdaptiveCard
from a network URL.

Based on example/lib/network_page.dart but adapted for Widgetbook:
- No Scaffold/AppBar (Widgetbook provides its own chrome)''',
  stories: [
    $networkExpenseReport..$generatedName = 'networkExpenseReport',
    $networkShowCardWizard..$generatedName = 'networkShowCardWizard',
    $networkAgenda..$generatedName = 'networkAgenda',
    $networkFlightUpdateTable..$generatedName = 'networkFlightUpdateTable',
  ],
);
typedef NetworkPageScenario = Scenario<NetworkPage, NetworkPageArgs>;
typedef NetworkPageDefaults = Defaults<NetworkPage, NetworkPageArgs>;

class NetworkPageStory extends Story<NetworkPage, NetworkPageArgs> {
  NetworkPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    NetworkPageArgs? args,
    StoryWidgetBuilder<NetworkPage, NetworkPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? NetworkPageArgs(),
         builder:
             builder ??
             (context, args) => NetworkPage(key: args.key, url: args.url),
       );
}

class NetworkPageArgs extends StoryArgs<NetworkPage> {
  NetworkPageArgs({Arg<Key?>? key, Arg<String>? url})
    : this.keyArg = $initArg('key', key, null),
      this.urlArg = $initArg('url', url, StringArg(''))!;

  NetworkPageArgs.fixed({Key? key, String url = ''})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.urlArg = $initArg('url', Arg.fixed(url), null)!;

  final Arg<Key?>? keyArg;

  final Arg<String> urlArg;

  Key? get key => keyArg?.value;

  String get url => urlArg.value;

  @override
  List<Arg?> get list => [keyArg, urlArg];
}
