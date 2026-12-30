# Changelog

## [0.19.0]

- Screen readers announce each `Chart.*` element as one image described by its title, axis titles, series names, and values; a gauge gives its value, the segment it falls in, and its `subLabel`. The description follows chart overlays and uses the app locale for numbers and line chart dates. A chart with more than 24 points gives only the first, lowest, highest, and last point of each series. The title, legend, and axis labels are no longer separate semantics nodes, so tests that find them with `find.bySemanticsLabel` need to match the chart's description instead.
- Add `intl` ^0.20.2 as a dependency, for locale-correct numbers.
- `Chart.HorizontalBar.Stacked` draws one bar per series `title`, with a colored segment for each point `legend`, as Teams does. It previously drew one bar per point `legend`. With `showLegend`, the legend lists the point legends instead of `Series 1`, `Series 2`. A `color` on a series no longer applies to this chart type; set it on the points.
- `Chart.HorizontalBar` and `Chart.HorizontalBar.Stacked` show each bar's name beside it. The bars were numbered from 0, and most names were missing. Names take up to a third of the chart width and two lines.
- `Chart.Line` shows dates in the app locale on the horizontal axis when every `x` is an ISO 8601 date, instead of epoch milliseconds. Dates and times are plotted as written, without converting between time zones, so points that mix UTC offsets are placed by their clock time.

## [0.18.0]

- **Breaking:** cards must be rendered under `MaterialApp` from `package:material_ui`. In the host app, replace `package:flutter/material.dart` imports with `package:material_ui/material_ui.dart`; `MaterialApp` keeps its name. Under the SDK `MaterialApp`, cards ignore the host theme, and several inputs, including `Input.Text`, `Input.Number`, and `Input.Date`, throw "No MaterialLocalizations found". See the [`package:material_ui` section](https://github.com/freemansoft/Flutter-AdaptiveCards/blob/main/packages/flutter_adaptive_cards_fs/README.md#material-comes-from-packagematerial_ui) of the `flutter_adaptive_cards_fs` README.
- Require Dart SDK 3.14 and Flutter 3.50.3.
- Add `material_ui` ^1.13.0 as a dependency.
- Remove the `http`, `intl`, and `uuid` dependencies, which the package did not use.

## [0.17.0]

- chore: add consumer-minimal `.pubignore` so pub.dev archives exclude `test/`, `coverage/`, and other non-consumer files.
- chore: require Dart SDK ^3.13.0 and Flutter 3.47.4 (FVM pin, CI pins, `very_good_analysis` ^11.0.0). Constructors use the Dart 3.13 abbreviated in-body syntax (`new(...)`, `factory(...)`) and the new formatter output, as required by the lints `very_good_analysis` 11 enables.
- Added: `flutter_adaptive_charts_widgets_fs.dart`, a second entrypoint
  exposing the chart widget classes (`AdaptivePieChart`, `AdaptiveBarChart` +
  `BarChartType`, `AdaptiveLineChart`, `AdaptiveGaugeChart`, and their `State`
  classes) so hosts can assert `find.byType(...)` in widget tests or embed a
  chart outside a card. The existing `flutter_adaptive_charts_fs.dart`
  entrypoint is unchanged.
- refactor: classes use Dart 3.13 primary constructors with declaring parameters; field docs sit on the parameters in the class header and constructor docs on the in-body `this` declaration. `use_declaring_parameters` is enforced by `analysis_options.yaml`. No behavior change; public constructor signatures are unchanged.

## [0.16.0]

- no changes yet

## [0.15.0]

### Changed 0.15.0

- Make `ChartElementOverlayExtension` / `CardChartsRegistry.overlayExtensions` `const` now that `ElementOverlayExtension` has a documented `const` constructor.

## [0.14.0]

### Changed 0.14.0

- **Internal cleanup (no behavior change)** — applied `dart format` across the package (`lib/` + `test/`), fixing formatting drift, and re-wrapped 14 over-long `///` doc comments to satisfy the now-enabled `lines_longer_than_80_chars` lint. No API or runtime changes.

## [0.13.0]

### Changed 0.13.0

- **Docs:** README now carries the package's **Implementation status** (per-chart status + property-gap tables, legend, and a chart **Known gaps** note), moved here from the central `docs/Implementation-Status.md` so it is visible on pub.dev.

### Tests 0.13.0

- Added `Chart.Pie` / `Chart.Donut` widget tests (data parsing, `value`/`y` and `legend`/`title`/`x` fallbacks, legend rendering, empty-data, and donut center space) covering the previously-untested `pie_donut_chart.dart`.

## [0.12.0]

### Fixed 0.12.0

- **`Chart.Line` datetime X axis:** ISO date/datetime `x` values now convert to epoch milliseconds instead of collapsing to 0, so time-series points plot in correct order and spacing.

## [0.11.0]

- **`ChartOverlayMixin` / chart widgets:** `ChartOverlayMixin` converted from `on State<T>` to `on ConsumerState<T>`; `AdaptiveBarChart`, `AdaptiveLineChart`, `AdaptivePieChart`, `AdaptiveGaugeChart` converted from `StatefulWidget`/`State` to `ConsumerStatefulWidget`/`ConsumerState`. Internal refactor; no public API changes.
- Removed duplicate `assets/fonts/` tree; golden tests load Roboto from `flutter_adaptive_cards_test_support`.

- **Chart runtime overlays:** **`ChartElementOverlayExtension`** registered via **`CardChartsRegistry.overlayExtensions`**; extension methods on **`RawAdaptiveCardState`** (`setChartData`, `patchChartProperties`, `clearChartData`, …).
- **`ChartOverlayMixin`** + **`AdaptiveVisibilityMixin`** on bar, line, pie/donut, and gauge chart widgets — reactive `data` and chrome patches via `resolvedElementProvider`.
- **`ElementOverlayExtension.overlayPatchKeys`** whitelists chart host patch keys (`data`, `chartProperties`, …).
- Tests: **`test/charts/chart_overlay_test.dart`**, **`test/charts/chart_overlay_notifier_test.dart`**.

## [0.10.0]

- **`Chart.Gauge`:** **`AdaptiveGaugeChart`** and **`GaugePainter`** (`CustomPainter` semicircular gauge) — `value`, `min` / `max`, `segments`, `valueFormat` (`percentage` / `fraction`), `title`, `subLabel`, `showLegend`, `showMinMax`, and `colorSet`.
- **`ChartChrome`:** shared title and legend wrapper used by bar, line, pie, donut, and gauge chart elements.
- **Chart chrome on existing types:** bar, line, pie, and donut charts now render `title`, `xAxisTitle`, `yAxisTitle`, `showBarValues`, `showLegend`, and `colorSet` from element JSON.
- **`CardChartsRegistry`:** registers **`Chart.Gauge`** (replaces prior donut-only placeholder).
- Tests: gauge widget and painter tests; sample JSON **`test/samples/v1.6/chart_gauge.json`**; golden **`test/golden_v1_6_test.dart`** (`v1_6_gauge.png`).
- README: documents **`colorSet`**, Teams semantic color tokens, and chart chrome properties.
- Test harness re-exports **`flutter_adaptive_cards_test_support`** from **`test/utils/test_utils.dart`** with chart-specific **`getChartTestWidget*`** / **`getChartSampleForGoldenTest`** wrappers and **`chartCardTypeRegistry`**.
- **`flutter_test_config.dart`** delegates to shared **`adaptiveCardsTestExecutable`**.
- Removed unused **`mockito`** dev dependency.
- Regenerated linux and macos golden baselines for theme-derived HostConfig color fallbacks.

## [0.9.0]

- Version alignment with `flutter_adaptive_cards_fs` 0.9.0 (`^0.9.0` dependency).

## [0.8.0]

- Updated to Dart SDK 3.12 and Flutter 3.44

## [0.7.0]

- Version alignment and dependency updates for 0.7.0 release.

## [0.6.0]

- Bumped versions to 0.6.0 for next development cycle
- Updated to Dart SDK 3.11 and Flutter 3.41

## [0.5.0] - 2026-04-19

- Added `Chart.HorizontalBar.Stacked` support
- Added `Chart.VerticalBar.Grouped` support
- Fixed bar chart x-axis rendering to show labels instead of indices
- version numbers were sync'd to 0.5.0
- Standardized color resolution using `ReferenceResolver` and `HostConfig`.
- Added support for custom color palettes and default colors via `HostConfig`.
- All chart types now respect semantic color names ('good', 'warning', 'attention', 'accent').

## [0.4.0] - 2026-04-14

- Added horizontal bar chart sample
- Horizontal bar charts now render correctly

## [0.3.0] - 2026-04-12

- Initial release of the split `flutter_adaptive_charts_fs` package for Flutter Adaptive Cards ecosystem.
- **Golden Image Reorganization:** Restructured golden images into platform-specific subdirectories (`test/gold_files/linux/`, `test/gold_files/macos/`, etc.).
- **Dynamic Golden Resolution:** Added `getGoldenPath` helper in `test_utils.dart` to automatically select the appropriate golden directory based on the host platform.
