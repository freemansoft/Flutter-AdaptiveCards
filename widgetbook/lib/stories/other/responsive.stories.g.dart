// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'responsive.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<ResponsiveFlowPage, StoryArgs<ResponsiveFlowPage>>;
typedef _Scenario = ResponsiveFlowPageScenario;
typedef _Defaults = ResponsiveFlowPageDefaults;
typedef _Story = ResponsiveFlowPageStory;
typedef _Args = ResponsiveFlowPageArgs;
final ResponsiveFlowPageComponent =
    Component<ResponsiveFlowPage, StoryArgs<ResponsiveFlowPage>>(
      name: componentMeta.name ?? 'ResponsiveFlowPage',
      path: componentMeta.path ?? 'stories/other',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Widgetbook demo for responsive layout (`targetWidth` / `Layout.Flow`).

Renders the same responsive sample cards the golden and widget tests use,
inside a width-constrained box whose width is driven by the [width] arg.
Dragging the width across the breakpoints flips the card's width bucket, so
containers reflow between vertical stack (narrow) and a wrapping flow
(wide). The [sample] arg picks which responsive sample to render.''',
      stories: [$responsiveFlow..$generatedName = 'responsiveFlow'],
    );
typedef ResponsiveFlowPageScenario =
    Scenario<ResponsiveFlowPage, ResponsiveFlowPageArgs>;
typedef ResponsiveFlowPageDefaults =
    Defaults<ResponsiveFlowPage, ResponsiveFlowPageArgs>;

class ResponsiveFlowPageStory
    extends Story<ResponsiveFlowPage, ResponsiveFlowPageArgs> {
  ResponsiveFlowPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    ResponsiveFlowPageArgs? args,
    StoryWidgetBuilder<ResponsiveFlowPage, ResponsiveFlowPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? ResponsiveFlowPageArgs(),
         builder:
             builder ??
             (context, args) => ResponsiveFlowPage(
               key: args.key,
               width: args.width,
               sample: args.sample,
             ),
       );
}

class ResponsiveFlowPageArgs extends StoryArgs<ResponsiveFlowPage> {
  ResponsiveFlowPageArgs({
    Arg<Key?>? key,
    Arg<double>? width,
    Arg<String>? sample,
  }) : this.keyArg = $initArg('key', key, null),
       this.widthArg = $initArg('width', width, DoubleArg(900))!,
       this.sampleArg = $initArg(
         'sample',
         sample,
         StringArg('Container flow'),
       )!;

  ResponsiveFlowPageArgs.fixed({
    Key? key,
    double width = 900,
    String sample = 'Container flow',
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.widthArg = $initArg('width', Arg.fixed(width), null)!,
       this.sampleArg = $initArg('sample', Arg.fixed(sample), null)!;

  final Arg<Key?>? keyArg;

  final Arg<double> widthArg;

  final Arg<String> sampleArg;

  Key? get key => keyArg?.value;

  double get width => widthArg.value;

  String get sample => sampleArg.value;

  @override
  List<Arg?> get list => [keyArg, widthArg, sampleArg];
}
