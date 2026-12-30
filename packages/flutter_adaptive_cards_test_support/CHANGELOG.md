# Changelog

All notable changes to this **unpublished** workspace test package are documented here.

## [0.19.0]

- no changes yet

## [0.18.0]

- Require Dart SDK 3.14 and Flutter 3.50.3.
- Test harness `MaterialApp` comes from `package:material_ui`.
- Upgrade `package_config` to 3.0.0.

## [0.17.0]

- chore: require Dart SDK ^3.13.0 and Flutter 3.47.4 (FVM pin, CI pins, `very_good_analysis` ^11.0.0). Constructors use the Dart 3.13 abbreviated in-body syntax (`new(...)`, `factory(...)`) and the new formatter output, as required by the lints `very_good_analysis` 11 enables.
- refactor: classes use Dart 3.13 primary constructors with declaring parameters; field docs sit on the parameters in the class header and constructor docs on the in-body `this` declaration. `use_declaring_parameters` is enforced by `analysis_options.yaml`. No behavior change; public constructor signatures are unchanged.

## [0.13.0]

### Added 0.13.0

- **`loadBundledTestFonts()`** loads every font declared in the test bundle's `FontManifest.json` — most importantly **MaterialIcons** (present because consuming packages set `uses-material-design: true`). It runs in `adaptiveCardsTestExecutable`'s `setUpAll` alongside the Roboto loader, so golden tests now render Adaptive Cards `Icon`/`Badge`/rating glyphs instead of empty tofu boxes. Package-declared fonts in the manifest are de-prefixed and loaded too.

### Changed 0.13.0

- **`getTestWidgetFromMap` / `getTestWidgetFromPath`** accept an optional `onHttp` callback so tests can wire the deprecated/legacy `Action.Http` (`HttpActionInvoke`) handler on `InheritedAdaptiveCardHandlers`.
- **`MyTestHttpOverrides`** accepts an optional `urlResponder` parameter — a `({List<int> bytes, String contentType}) Function(Uri url)?` factory. When provided, it is called for every request and can return a custom response; returning `null` falls back to the default PNG/SVG image stub. Allows tests to simulate JSON card payloads (e.g., for `Action.OpenUrlDialog`) without declaring a bespoke `HttpOverrides` subclass.
- Restored Roboto and RobotoMono italic faces (10 `.ttf` files) to `assets/fonts/Roboto/` for golden tests that use italic styles.
- Roboto golden-test fonts moved to `assets/fonts/Roboto/` and loaded from the test_support package directory (removed cwd-relative `File` loading and `fontsRoot` parameter).

## [0.10.0]

### Added 0.10.0

- Initial **`flutter_adaptive_cards_test_support`** package for shared monorepo widget/golden test infrastructure:
  - **`http_overrides.dart`** — Fake HTTP client and transparent PNG fixture bytes (replaces mockito-based mocks in charts tests when consumers migrate).
  - **`test_widget_helpers.dart`** — `getTestWidgetFromMap`, `getTestWidgetFromPath`, `getTestWidgetFromString` with optional `CardTypeRegistry`, `listView`, and `scrollable` scaffold options.
  - **`golden_helpers.dart`** — `configureTestView`, `getGoldenPath`, `getV16SampleForGoldenTest`, `getSampleForGoldenTest`.
  - **`flutter_test_config.dart`** — `adaptiveCardsTestExecutable` and `loadAdaptiveCardsTestFonts`.
- **README** documenting usage from `flutter_adaptive_cards_fs` and extension packages (e.g. charts via registry wrapper).
- **`getTestWidgetFromMap`** / **`getTestWidgetFromPath`:** optional **`onRefresh`** handler, **`currentUserId`**, and **`supportMarkdown`** for root-card refresh and plain TextBlock tests.
