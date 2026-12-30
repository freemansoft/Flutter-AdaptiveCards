# widgetbook for Flutter Adaptive Cards

**Sample / demonstration app** (not published). Showcases how the library packages render Adaptive Card JSON and optional host callbacks. Package architecture is documented under `docs/` and `packages/*/README.md` — see [`docs/documentation-scope.md`](../docs/documentation-scope.md).

A trashy use of the [Widgetbook](https://widgetbook.io) library from [Widgetbook pub.dev](https://pub.dev/packages/widgetbook) to view various json adaptive card samples in the Flutter Adaptive Cards project. The goal is to use this to explore rendering adaptive cards in Flutter. This is mostly json file driven and there is no way to manipulate any of the properties of the adaptive cards to see how they render.

## Refresh the code generated after every change in the stories. You must refresh and restart to see json file changes

```bash
fvm dart run build_runner build
fvm flutter run
```

## How the catalog is organized (widgetbook 4)

The app runs [widgetbook 4](https://pub.dev/packages/widgetbook) (`runWidgetbook(widgetbookConfig)` in [`lib/main.dart`](lib/main.dart)). widgetbook 4 replaced the `@UseCase` annotation with a Component / Story / Args model:

- Each [`lib/stories/**/*.stories.dart`](lib/stories/) file is one **component**. It declares `const meta = Meta(<PageWidget>.new);`, a `ComponentMeta` with the navigation `name` and `path`, and one top-level `final $<name> = _Story(name: …, args: …);` per story.
- `build_runner` writes a `*.stories.g.dart` part next to each file (the `_Story` / `_Args` classes) and [`lib/components.g.dart`](lib/components.g.dart), the list `main.dart` passes to `Config`. All generated files are committed.
- **Args replace knobs.** The page widget's constructor parameters become args. JSON-only stories pass `_Args.fixed(url: …)`, so they show no controls; knob pages pass styled args (sliders, dropdowns) where the generated default input does not fit.
- A stories file targets one widget class, so element groups that mix `GenericPage` samples with an interactive demo page are folders: `[Components]/TextBlock` holds a **Samples** component and a **Text overlay** component.
- `[Components]/Actions` has one component per action type (**Action.OpenUrl**, **Action.Submit**, **Action.Http**, …), and `[Components]/Charts` has one component per chart type (**Donut**, **Pie**, **Bar Vertical**, …) beside **Chart overlay**.
- Each component's **Docs** page is widgetbook 4's default (`defaultDocsBuilder`): the component name, the widget's doc comment, and every story rendered in turn.
- Two components with the same name and path collide in the navigation tree and the second one's stories disappear. [`test/catalog_test.dart`](test/catalog_test.dart) checks for that, the story count, and that every local sample path exists.
- [`test/sample_accessibility_test.dart`](test/sample_accessibility_test.dart) runs the `accessibility_tools` checkers over every sample card. A new sample needs a `label` or `placeholder` on inputs, `altText` on tappable images and media, and a `title` on a `selectAction` without text.
- Knob and overlay pages keep their `State` across arg edits through `_Defaults(setup: keepStateAcrossArgChanges)` ([`lib/stories/story_setup.dart`](lib/stories/story_setup.dart)); see [`docs/widgetbook-overlay-demos.md`](../docs/widgetbook-overlay-demos.md).
- [`build.yaml`](build.yaml) disables widgetbook's `telemetry` builder, which otherwise posts a usage report (hashed git email, first-commit SHA, remote owner URL) on each non-CI `build_runner` run.

## Adding a new category or directory of json samples

When you add JSON under a **new** folder in `lib/samples/` (for example `lib/samples/v1.4/`):

1. **Register the directory** in [`pubspec.yaml`](pubspec.yaml) under `flutter: assets:` — Flutter only bundles declared asset paths; `AdaptiveCardsCanvas.asset` will fail at runtime if the folder is missing from this list.
2. Add a `_Story` to the matching `lib/stories/**/*.stories.dart` file, or a new stories file for a new element group (or a dedicated overlay page when host callbacks are required).
3. Regenerate the stories (`fvm dart run build_runner build`), run `fvm flutter test`, and restart the app.

Existing sample roots already listed in `pubspec.yaml` include `lib/samples/charts/`, `lib/samples/v1.4/`, `lib/samples/v1.5/`, `lib/samples/v1.6/`, and per-element folders such as `lib/samples/text_block/`.

## Integration tests

[`integration_test/app_test.dart`](integration_test/app_test.dart) runs on a real device, desktop, or simulator, with the platform plugins that widget tests do not have. It covers the app starting on a story, picking and submitting a date and a time, submitting an input inside an `Action.ShowCard`, and playing the sample video.

```zsh
cd widgetbook
fvm flutter test integration_test -d macos
fvm flutter test integration_test -d <simulator id>   # ids: fvm flutter devices
```

- They are not run in CI. Run them before a release, and after a Flutter SDK, picker, or media change.
- The video test downloads its clip, so it needs a network connection.
- `fvm flutter test` without a path runs only `test/`.

## Interactive host demos (not JSON-only)

Some stories wire host callbacks so behavior is visible beyond static card JSON.

**Host-overlay knob demos** (`setText`, `setFacts`, `clearFacts`, …) follow a shared pattern (keep-state story setup, post-frame apply queue, registry). See [`docs/widgetbook-overlay-demos.md`](../docs/widgetbook-overlay-demos.md).

| Widgetbook path                                                                  | Page                                      | Behavior                                                                                                                                                                                                   |
| -------------------------------------------------------------------------------- | ----------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **TextBlock** → Text overlay → Text overlay (knob)                               | `lib/text_block_overlay_page.dart`        | `bodyText` arg drives `setText` on a `TextBlock`                                                                                                                                                           |
| **FactSet** → Facts overlay → Facts overlay (knob)                               | `lib/fact_set_overlay_page.dart`          | Dropdown presets drive `setFacts` / `clearFacts` on `demoFactSet`                                                                                                                                          |
| **InputChoiceSet** → Dependent choices → Value changed action (host cascade)     | `lib/dependent_choice_set_demo_page.dart` | Country `valueChangedAction` resets city; shared `onChange` repopulates city choices (`value_changed_action_filtered.json`). Filtered country picker searches/displays **titles**; submit uses **values**. |
| **InputChoiceSet** → Dependent choices → Value changed action (Teams Data.Query) | same page, different JSON                 | Same handler; city uses `choices.data` / filtered style (`value_changed_action_dependent_query.json`). Filtered city list/search uses **titles**; values submitted on pick.                                |
| **AdaptiveCardElement** → Refresh → Refresh                                      | `lib/refresh_demo_page.dart`              | Manual refresh affordance; **`onRefresh`** SnackBar (`lib/samples/v1.4/refresh_demo.json`)                                                                                                                 |

Both dependent ChoiceSet stories share **`handleDependentChoiceSetChange`**: the country branch runs for both; the city / `Data.Query` branch runs only when the card defines `choices.data`. See [Dependent ChoiceSet (country → city)](../docs/form-inputs.md#dependent-choiceset-country--city).

## mac OS changes

1. Outgoing connections had to be enabled in the Runner Signing & Capabilities
