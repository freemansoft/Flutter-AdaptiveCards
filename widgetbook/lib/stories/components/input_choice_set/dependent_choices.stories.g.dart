// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'dependent_choices.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<
      DependentChoiceSetDemoPage,
      StoryArgs<DependentChoiceSetDemoPage>
    >;
typedef _Scenario = DependentChoiceSetDemoPageScenario;
typedef _Defaults = DependentChoiceSetDemoPageDefaults;
typedef _Story = DependentChoiceSetDemoPageStory;
typedef _Args = DependentChoiceSetDemoPageArgs;
final DependentChoiceSetDemoPageComponent =
    Component<
      DependentChoiceSetDemoPage,
      StoryArgs<DependentChoiceSetDemoPage>
    >(
      name: componentMeta.name ?? 'DependentChoiceSetDemoPage',
      path: componentMeta.path ?? 'stories/components/input_choice_set',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook demonstrating country → city dependent Input.ChoiceSet fields.

Both use cases ("host cascade" and "Teams Data.Query") use this widget with
different [assetPath] values but the same [handleDependentChoiceSetChange]
handler.

Card JSON defines valueChangedAction reset on the country field. This page
supplies country-specific choices via RawAdaptiveCardState.applyUpdates.

Phase 1: associatedInputs merges sibling input values into Data.Query
parameters on city onChange. Country change preloads city choices; the city
branch can also resolve choices from dataQuery.parameters['country'].''',
      stories: [
        $inputChoiceSetValueChangedActionHostCascade
          ..$generatedName = 'inputChoiceSetValueChangedActionHostCascade',
        $inputChoiceSetValueChangedActionTeamsDataQuery
          ..$generatedName = 'inputChoiceSetValueChangedActionTeamsDataQuery',
      ],
    );
typedef DependentChoiceSetDemoPageScenario =
    Scenario<DependentChoiceSetDemoPage, DependentChoiceSetDemoPageArgs>;
typedef DependentChoiceSetDemoPageDefaults =
    Defaults<DependentChoiceSetDemoPage, DependentChoiceSetDemoPageArgs>;

class DependentChoiceSetDemoPageStory
    extends Story<DependentChoiceSetDemoPage, DependentChoiceSetDemoPageArgs> {
  DependentChoiceSetDemoPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    DependentChoiceSetDemoPageArgs? args,
    StoryWidgetBuilder<
      DependentChoiceSetDemoPage,
      DependentChoiceSetDemoPageArgs
    >?
    builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? DependentChoiceSetDemoPageArgs(),
         builder:
             builder ??
             (context, args) => DependentChoiceSetDemoPage(
               key: args.key,
               assetPath: args.assetPath,
             ),
       );
}

class DependentChoiceSetDemoPageArgs
    extends StoryArgs<DependentChoiceSetDemoPage> {
  DependentChoiceSetDemoPageArgs({Arg<Key?>? key, Arg<String>? assetPath})
    : this.keyArg = $initArg('key', key, null),
      this.assetPathArg = $initArg('assetPath', assetPath, StringArg(''))!;

  DependentChoiceSetDemoPageArgs.fixed({Key? key, String assetPath = ''})
    : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
      this.assetPathArg = $initArg('assetPath', Arg.fixed(assetPath), null)!;

  final Arg<Key?>? keyArg;

  final Arg<String> assetPathArg;

  Key? get key => keyArg?.value;

  String get assetPath => assetPathArg.value;

  @override
  List<Arg?> get list => [keyArg, assetPathArg];
}
