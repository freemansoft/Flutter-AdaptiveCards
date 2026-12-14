// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'authentication.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<AuthenticationDemoPage, StoryArgs<AuthenticationDemoPage>>;
typedef _Scenario = AuthenticationDemoPageScenario;
typedef _Defaults = AuthenticationDemoPageDefaults;
typedef _Story = AuthenticationDemoPageStory;
typedef _Args = AuthenticationDemoPageArgs;
final AuthenticationDemoPageComponent =
    Component<AuthenticationDemoPage, StoryArgs<AuthenticationDemoPage>>(
      name: componentMeta.name ?? 'AuthenticationDemoPage',
      path: componentMeta.path ?? 'stories/components/adaptive_card_element',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook page for root-card `authentication` with SnackBar feedback on the
sign-in handoff.

Demonstrates the sign-in button path: tapping a button fires `onSignin` with
the button `value` (sign-in URL) and the `connectionName`. A real host opens
the URL, captures the OAuth redirect, and swaps in the returned card.''',
      stories: [
        $adaptiveCardAuthenticationDemo
          ..$generatedName = 'adaptiveCardAuthenticationDemo',
      ],
    );
typedef AuthenticationDemoPageScenario =
    Scenario<AuthenticationDemoPage, AuthenticationDemoPageArgs>;
typedef AuthenticationDemoPageDefaults =
    Defaults<AuthenticationDemoPage, AuthenticationDemoPageArgs>;

class AuthenticationDemoPageStory
    extends Story<AuthenticationDemoPage, AuthenticationDemoPageArgs> {
  AuthenticationDemoPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    AuthenticationDemoPageArgs? args,
    StoryWidgetBuilder<AuthenticationDemoPage, AuthenticationDemoPageArgs>?
    builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? AuthenticationDemoPageArgs(),
         builder:
             builder ??
             (context, args) => AuthenticationDemoPage(key: args.key),
       );
}

class AuthenticationDemoPageArgs extends StoryArgs<AuthenticationDemoPage> {
  AuthenticationDemoPageArgs({Arg<Key?>? key})
    : this.keyArg = $initArg('key', key, null);

  AuthenticationDemoPageArgs.fixed({Key? key})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null);

  final Arg<Key?>? keyArg;

  Key? get key => keyArg?.value;

  @override
  List<Arg?> get list => [keyArg];
}
