// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'http_action.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<HttpActionDemoPage, StoryArgs<HttpActionDemoPage>>;
typedef _Scenario = HttpActionDemoPageScenario;
typedef _Defaults = HttpActionDemoPageDefaults;
typedef _Story = HttpActionDemoPageStory;
typedef _Args = HttpActionDemoPageArgs;
final HttpActionDemoPageComponent =
    Component<HttpActionDemoPage, StoryArgs<HttpActionDemoPage>>(
      name: componentMeta.name ?? 'HttpActionDemoPage',
      path: componentMeta.path ?? 'stories/components/actions',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page for the deprecated/legacy `Action.Http` with SnackBar
feedback on invoke.

`Action.Http` was the original Adaptive Cards HTTP action model (schema
v1.0), superseded by `Action.Execute` (Universal Action Model, schema v1.4);
it is still used by Outlook Actionable Messages. This page wires `onHttp` to
show the request the core resolved (method, url, body, headers) after
`{{nameInput.value}}` substitution. The core never performs the request — a
host (for example `flutter_adaptive_cards_host_fs`) supplies the transport.''',
      stories: [$actionHttpExample1..$generatedName = 'actionHttpExample1'],
    );
typedef HttpActionDemoPageScenario =
    Scenario<HttpActionDemoPage, HttpActionDemoPageArgs>;
typedef HttpActionDemoPageDefaults =
    Defaults<HttpActionDemoPage, HttpActionDemoPageArgs>;

class HttpActionDemoPageStory
    extends Story<HttpActionDemoPage, HttpActionDemoPageArgs> {
  HttpActionDemoPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    HttpActionDemoPageArgs? args,
    StoryWidgetBuilder<HttpActionDemoPage, HttpActionDemoPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? HttpActionDemoPageArgs(),
         builder:
             builder ?? (context, args) => HttpActionDemoPage(key: args.key),
       );
}

class HttpActionDemoPageArgs extends StoryArgs<HttpActionDemoPage> {
  HttpActionDemoPageArgs({Arg<Key?>? key})
    : this.keyArg = $initArg('key', key, null);

  HttpActionDemoPageArgs.fixed({Key? key})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null);

  final Arg<Key?>? keyArg;

  Key? get key => keyArg?.value;

  @override
  List<Arg?> get list => [keyArg];
}
