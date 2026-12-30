# Changelog

## [0.19.0]

- Add a debug Android build (`flutter build apk --debug`) to the CI workflow, so a Flutter upgrade that needs newer Android build tooling fails CI.

## [0.18.0]

- Require Dart SDK 3.14 and Flutter 3.50.3.
- Raise the Android build tooling to the Flutter 3.50.3 template versions: Android Gradle Plugin 9.3.1 (from 9.1.0), Gradle 9.5.0 (from 9.3.1), Kotlin 2.4.20 (from 2.4.0). Flutter 3.50.3 requires Android Gradle Plugin 9.1.1 or later, so `flutter build apk` failed with the previous versions.
- Migrate to `package:material_ui`; localization delegates come from `GlobalMaterialLocalizations.delegates`. Drop the direct `flutter_localizations` dependency.
- Drop the `format` dependency; log messages use string interpolation.
- Point sample card images at `raw.githubusercontent.com/microsoft/AdaptiveCards/main/source/nodejs/adaptivecards-site/themes/adaptivecards/source/content/`. The previous `adaptivecards.io/content/*` and `cdn.adaptivecards.io/assets/*` URLs return 404.
- Migrate to widgetbook 4.0.0-beta.16 and accessibility_tools 3.0.0. Both import `material_ui`, so `MaterialThemeAddon` takes `material_ui` `ThemeData` and `AccessibilityTools` no longer needs `MaterialUiCompatibilityBridge`. `widgetbook_annotation` and `widgetbook_generator` are dropped; the generator ships inside `widgetbook` 4.
- Replace the 138 `@UseCase` functions in `adaptive_cards_use_cases.dart` and the `widget_types.dart` stubs with 60 components in `lib/stories/**/*.stories.dart` (`Meta` / `ComponentMeta` / `_Story`). Generated output moves from `main.directories.g.dart` to a `*.stories.g.dart` part per file plus `components.g.dart`. Element groups that mix `GenericPage` samples with a demo page become folders (for example `[Components]/TextBlock` holds **Samples** and **Text overlay**). `[Components]/Actions` and `[Components]/Charts` instead have one component per action or chart type (`Action.OpenUrl` → `Example 1`, `Charts` → `Donut`); the **Chart knobs** grouping is gone, and the chart stories share arg builders from `chart_story_args.dart`. Each chart type shows only the args it reads (axis titles and `showBarValues` on bars, gauge fields on `Chart.Gauge`); the rest are pinned with `Arg.fixed(null)`, which hides them.
- Convert the `context.knobs` calls on the knob and overlay pages to constructor parameters that widgetbook 4 exposes as args, and drop the page `GlobalKey`s; their stories keep page `State` across arg edits with `_Defaults(setup: keepStateAcrossArgChanges)`. Chart knob args are nullable overrides (`null` keeps the sample's value) because widgetbook 4 args cannot take initial values from JSON loaded at runtime. Arg labels are now the parameter names.
- Add `build.yaml`, which disables widgetbook's telemetry builder (it posts hashed git email, first-commit SHA, and remote owner URL on each non-CI `build_runner` run).
- Replace the placeholder widget test with `test/catalog_test.dart` (story count, unique component paths, every local sample path exists). The run-widgetbook driver captures the root render-view layer, since widgetbook 4 keeps its app widget internal, and accepts a `WIDGETBOOK_ROUTE` to open a story.
- Add the `com.apple.security.network.client` entitlement to the macOS `DebugProfile` and `Release` entitlements. Without it the sandbox refused outbound connections (`SocketException: Operation not permitted`), so every network-loaded story failed on macOS. The entitlement was absent since the sample moved out of the example app in January 2026.
- Set `AccessibilityTools` to `LogLevel.warning`. The default level reprinted a how-to guide for every issue each time the issue list changed.
- Add `test/sample_accessibility_test.dart`, which runs the `accessibility_tools` checkers over the first render of every sample card at the mobile and desktop tap-target sizes. Samples whose author data is incomplete are listed with exact counts.
- Add `altText` to the Media elements in `media/example1.json` and a `title` to the card-level `selectAction` in `adaptive_card_element/select_action.json`.
- Add a CI workflow (`.github/workflows/widgetbook.yml`) that runs `flutter analyze`, the catalog test, a check that the committed generated code matches `build_runner` output, and `dart format`.
- Add `integration_test/app_test.dart`, which runs the app and sample cards on a real device, desktop, or simulator: startup, date and time picking, a ShowCard input, and video playback. It is run manually, not in CI.
- Register `flutter_adaptive_media_fs` in both card registries, so `Media` samples still play inline.

## [0.17.0]

- chore: require Dart SDK ^3.13.0 and Flutter 3.47.4 (FVM pin, CI pins, `very_good_analysis` ^11.0.0). Constructors use the Dart 3.13 abbreviated in-body syntax (`new(...)`, `factory(...)`) and the new formatter output, as required by the lints `very_good_analysis` 11 enables.
- refactor: classes use Dart 3.13 primary constructors with declaring parameters; field docs sit on the parameters in the class header and constructor docs on the in-body `this` declaration. `use_declaring_parameters` is enforced by `analysis_options.yaml`. No behavior change; public constructor signatures are unchanged.
- chore: platform folders regenerated in place from the Flutter 3.47.4 `flutter create` template: iOS 15.0 / macOS 12.0 deployment targets, UIScene lifecycle (`SceneDelegate.swift`), Android Gradle Plugin 9.1.0 with built-in Kotlin, Gradle 9.3.1, Swift Package Manager workspace references, the Windows `utils.cpp` bounds fix (CWE-126), and the macOS sandbox capability keys. No customizations existed; the Xcode signing team is not committed.

## [0.16.0]

- no changes yet

## [0.15.0]

- Added a **Rounded corners (knobs)** demo use case (Components → Rounded corners): [`RoundedCornersKnobsPage`](lib/rounded_corners_knobs_page.dart) exercises the Teams `roundedCorners` property with a `cornerRadius` knob across `Container`, `ColumnSet`, `Column`, `Table`, and `Image`. New `RoundedCorners` stub in `widget_types.dart` and use-case wiring in `adaptive_cards_use_cases.dart`.
- Fixed the `Media` sample video sources in `lib/samples/media/example1.json` and `lib/samples/examples/example15.json` — the dead `cdn.adaptivecards.io` MP4 URL is replaced with a working GitHub-hosted sample video so the poster / click-to-play demo actually plays.

## [0.14.0]

- no changes yet

## [0.13.0]

- Added an **Action.Http** demo use case (Components → Actions): `HttpActionDemoPage` wires `onHttp` to a SnackBar showing the resolved method/url/body/headers after `{{nameInput.value}}` substitution. New sample `lib/samples/action_http/example1.json`. `Action.Http` is the deprecated/legacy original Adaptive Cards HTTP action model (superseded by `Action.Execute`), still used by Outlook Actionable Messages.

## [0.12.0]

- no changes yet

## [0.11.0]

### Sample app plumbing 0.11.0

- **Shared card registry:** [`widgetbook_card_registry.dart`](lib/widgetbook_card_registry.dart) — `widgetbookCardTypeRegistry` (chart elements) and `widgetbookChartOverlayCardTypeRegistry` (+ overlay extensions for the chart overlay demo). Replaces repeated inline `CardTypeRegistry(addedElements: CardChartsRegistry…)` in generic, network, chart knobs, dependent choice set, and overlay pages.
- **Overlay demo scaffold:** [`overlay_demo_scaffold.dart`](lib/overlay_demo_scaffold.dart) — `OverlayDemoPageState` mixin for asset load, post-frame apply scheduling, document-ready retry (30 attempts), and the common `RawAdaptiveCard` shell. All five `*_overlay_page.dart` demos now use it; per-page knob sync and overlay apply logic stay in each page.

### Overlay demo use cases 0.11.0 (Waves 1–3)

- **Charts → Chart overlay (knob):** **[`ChartOverlayPage`](lib/chart_overlay_page.dart)** with **`lib/samples/charts/chart_overlay_demo.json`** — `setChartData` / `patchChartProperties` via **`RawAdaptiveCardState`** (requires **`CardChartsRegistry.overlayExtensions`**).
- **Rating → Rating input overlay (knob):** **[`RatingInputOverlayPage`](lib/rating_input_overlay_page.dart)** with **`lib/samples/inputs/rating_input_overlay_demo.json`** — `applyUpdates` / `setInputError` on **`Input.Rating`** id `demoRating`.
- **Rating → Rating display overlay (knob):** **[`RatingOverlayPage`](lib/rating_overlay_page.dart)** with **`lib/samples/elements/rating_overlay_demo.json`** — slider drives `applyUpdates` on display **`Rating`** id `stars`.

### Other use cases 0.11.0

- **TextBlock → RichTextBlock demo** with sample **`lib/samples/v1.2/rich_text_block_demo.json`**.
- **AdaptiveCard → Refresh** use case: **[`RefreshDemoPage`](lib/refresh_demo_page.dart)** with sample **`lib/samples/v1.4/refresh_demo.json`** — manual refresh affordance logs **`onRefresh`** to a SnackBar.
- **`pubspec.yaml` assets:** registered **`lib/samples/v1.2/`**, **`lib/samples/v1.4/`**, **`lib/samples/elements/`**, and **`lib/samples/charts/`** (as needed per demo JSON).

## [0.10.0]

- Removed unused **`cupertino_icons`** and **`path`** dependencies from `pubspec.yaml`.
- **Icon (v1.5 hub)** use case with sample **`lib/samples/v1.5/icon_demo.json`**.
- **`Chart.Gauge`** sample: **`lib/samples/v1.6/chart_gauge.json`**.
- **Charts** use cases (Donut, Pie, Bar, Line, Gauge, Knobs demo): **[`ChartKnobsPage`](lib/chart_knobs_page.dart)** — live knobs for `title`, axis titles, `showBarValues`, `showLegend`, `colorSet`, gauge fields, and sample data values; uses per-sample **`chartKnobsPageKeyFor`** GlobalKeys so knob edits do not remount the card host.
- Asset bundle: **`lib/samples/charts/`** for chart knob demo JSON.
- **`appBuilder`:** forwards Widgetbook **Material Theme** addon selection to **`MaterialApp`** `theme` / `darkTheme` / `themeMode` so card use cases respect light/dark mode (pairs with **`ThemeColorFallbacks`** in `flutter_adaptive_cards_fs`).

## [0.9.0]

- Added **Input.ChoiceSet → Value changed action (host cascade)** and **Value changed action (Teams Data.Query)** use cases with shared [`lib/dependent_choice_set_demo_page.dart`](lib/dependent_choice_set_demo_page.dart) — demonstrates Teams dependent-input pattern (`valueChangedAction` reset + host `applyUpdates` for country → city)
- Sample JSON: `lib/samples/inputs/input_choice_set/value_changed_action_dependent_query.json` (Teams-shaped `choices.data` on city field)

## [0.8.0]

- Updated to Dart SDK 3.12 and Flutter 3.44
- Migrated to Swift Package Manager from CocoaPods
- Fixed home pane bottom overflow on short windows: `AdaptiveCardsWidgetbookHome` now uses a `SingleChildScrollView` while keeping content vertically centered when it fits
- Added **TextBlock → Text overlay (knob)** use case (`text_overlay_demo.json`, `TextBlockOverlayPage`) demonstrating host `setText` on a `TextBlock`
- **Knob-driven use cases that must keep state:** Widgetbook 3 keys `UseCaseBuilder` with `ValueKey(state.uri)`, so each knob edit changes the URI and remounts the use-case subtree (full card flicker, spinner, debug chrome). Use a module-level `GlobalKey` on the stable host widget—see `textBlockOverlayPageKey` in `lib/text_block_overlay_page.dart`—and read knobs inside that widget’s `build` so only overlay APIs (e.g. `setText`) run on change. Reuse this pattern for other interactive knobs over `RawAdaptiveCard`

## [0.7.0]

- Version alignment and dependency updates for 0.7.0 release.

## [0.6.0]

- Bumped versions to 0.6.0 for next development cycle
- Updated to Dart SDK 3.11 and Flutter 3.41

## [0.5.0] - 2026-04-19

- Added Widgetbook examples for new chart types
- version numbers were sync'd to 0.5.0

## [0.4.0] - 2026-04-14

- version numbers were sync'd to the flutter_adaptive_charts_fs 0.4.0 version
