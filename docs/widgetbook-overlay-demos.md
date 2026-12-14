---
doc_type: how-to
---

# Widgetbook host-overlay demo pages (sample program)

> **Example (widgetbook sample):** [`widgetbook/`](../widgetbook/) is a demonstration app, not a published package. This doc covers demo plumbing only. Library overlay APIs are in [`reactive-riverpod.md`](reactive-riverpod.md) and package tests. See [`documentation-scope.md`](documentation-scope.md).

Interactive Widgetbook stories that call **`RawAdaptiveCardState`** document overlay APIs (`setText`, `setFacts`, `clearFacts`, …) from arg-driven demo pages. Static JSON-only stories do not need this pattern.

**Related skill:** [`.claude/skills/adaptive-cards-widgetbook-overlay-demos/SKILL.md`](../.claude/skills/adaptive-cards-widgetbook-overlay-demos/SKILL.md)

## Why overlay stories keep their `State`

Widgetbook 4's default story `setup` wraps the story in `KeyedSubtree(key: ValueKey('$path:$argValues'))`. Every arg (knob) edit changes that key and **remounts** the page: the card reloads, a spinner shows, and document overlays are lost. Widgetbook 3 had the same effect through `ValueKey(state.uri)`, which the pages worked around with module-level `GlobalKey`s.

**Fix:** each overlay story declares a `_Defaults` whose `setup` returns the story widget unchanged, from [`stories/story_setup.dart`](../widgetbook/lib/stories/story_setup.dart):

```dart
const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);
```

The page keeps its `State`, receives each new arg value as a constructor parameter, and reads it as `widget.<arg>` in `build()`.

## Shared widgetbook modules

| Module                                                                             | Purpose                                                                                                  |
| ---------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| [`widgetbook_card_registry.dart`](../widgetbook/lib/widgetbook_card_registry.dart) | `widgetbookCardTypeRegistry` (default) and `widgetbookChartOverlayCardTypeRegistry` (chart overlay demo) |
| [`overlay_demo_scaffold.dart`](../widgetbook/lib/overlay_demo_scaffold.dart)       | `OverlayDemoPageState` mixin — asset load, post-frame apply queue, retry, card shell                     |

Non-overlay widgetbook pages that need chart elements should also use `widgetbookCardTypeRegistry` from the registry module.

## Shared implementation checklist

Every `widgetbook/lib/*_overlay_page.dart` and its story should satisfy:

| Check          | Requirement                                                                                                                                                      |
| -------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Story setup    | `const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);` in the stories file                                                                   |
| Scaffold mixin | `with OverlayDemoPageState<…>` — see [`overlay_demo_scaffold.dart`](../widgetbook/lib/overlay_demo_scaffold.dart)                                                |
| Registry       | `widgetbookCardTypeRegistry` or `widgetbookChartOverlayCardTypeRegistry` from [`widgetbook_card_registry.dart`](../widgetbook/lib/widgetbook_card_registry.dart) |
| Args           | One constructor parameter per arg, defaulting to the card JSON baseline; `build()` reads `widget.<arg>`                                                          |
| Asset load     | `loadOverlayCardAsset(path, {injectIds})` in `initState` (text_block sets `injectIds: true`)                                                                     |
| Apply queue    | Page `_queue…` → `scheduleOverlayApply(_flushPendingOverlay)` → `runWhenCardReady`                                                                               |
| Dedup          | `_lastApplied…` — skip notifier call when value unchanged                                                                                                        |
| Debug          | `showDebugJson: true` via `buildOverlayCard` (chart overlay: `wrapScrollView: false` only)                                                                       |
| Story          | `lib/stories/components/<element>/<demo>.stories.dart` with `Meta(<Page>.new)` and a `ComponentMeta`; regenerate `components.g.dart`                             |
| Imports        | Prefer public `package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart`; `injectIds` lives in the scaffold                                              |

### Apply lifecycle strategies

Choose based on overlay cost and Widgetbook rebuild frequency:

| Strategy             | When to use                                                     | Pattern                                                                  | Current pages                  |
| -------------------- | --------------------------------------------------------------- | ------------------------------------------------------------------------ | ------------------------------ |
| **Per-build queue**  | Cheap overlay writes (string `setText`); dedup handles rebuilds | Call `_queue…(widget.<arg>)` on every `build()`                          | `text_block_overlay_page.dart` |
| **Change-only sync** | Heavier APIs (`setFacts` / `clearFacts`, multi-preset dropdown) | `_sync…Knob(value)` — record first build; queue only on value **change** | `fact_set_overlay_page.dart`   |

Document the chosen strategy in the page file or registry row when adding a new demo.

## Overlay demo registry

Add a row when introducing a new `*_overlay_page.dart`. Page-specific spec/plan links live here—not in generic review agents.

| Page                                                                                 | Stories file                                                                                                         | Host API                                                         | Target id     | Apply lifecycle                 | Args (default)                                                                                                                   | Asset                                               | Widgetbook story                                                | Spec / plan                                                                                                                                                                                    |
| ------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- | ------------- | ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------- | --------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`text_block_overlay_page.dart`](../widgetbook/lib/text_block_overlay_page.dart)     | [`text_overlay.stories.dart`](../widgetbook/lib/stories/components/text_block/text_overlay.stories.dart)             | `setText`                                                        | `bodyText`    | per-build                       | `bodyText` string (`'Initial body from card JSON.'`)                                                                             | `lib/samples/text_block/text_overlay_demo.json`     | **TextBlock** → Text overlay → Text overlay (knob)              | —                                                                                                                                                                                              |
| [`fact_set_overlay_page.dart`](../widgetbook/lib/fact_set_overlay_page.dart)         | [`facts_overlay.stories.dart`](../widgetbook/lib/stories/components/fact_set/facts_overlay.stories.dart)             | `setFacts` / `clearFacts`                                        | `demoFactSet` | change-only (`_syncPresetKnob`) | `preset` `FactSetOverlayPreset` dropdown (`baseline`); `baseline` → `clearFacts`, `colors`/`cities`/`foods` → `setFacts`         | `lib/samples/fact_set/facts_overlay_demo.json`      | **FactSet** → Facts overlay → Facts overlay (knob)              | [spec](superpowers/specs/2026-06-06-factset-facts-overlay-design.md#example-widgetbook-sample-factset-overlay-knob), [plan Task 8](superpowers/plans/2026-06-06-factset-facts-overlay.plan.md) |
| [`rating_input_overlay_page.dart`](../widgetbook/lib/rating_input_overlay_page.dart) | [`rating_input_overlay.stories.dart`](../widgetbook/lib/stories/components/rating/rating_input_overlay.stories.dart) | `applyUpdates` / `setInputError` / `clearInputError`             | `demoRating`  | change-only (`_syncKnobs`)      | `value` slider 0–5 (`0`); `label` string (`'How was your experience?'`); `isRequired` bool (`false`); `showError` bool (`false`) | `lib/samples/inputs/rating_input_overlay_demo.json` | **Rating** → Rating input overlay → Rating input overlay (knob) | [plan Phase 2](superpowers/plans/2026-06-13-overlay-gaps-remediation.plan.md)                                                                                                                  |
| [`rating_overlay_page.dart`](../widgetbook/lib/rating_overlay_page.dart)             | [`rating_overlay.stories.dart`](../widgetbook/lib/stories/components/rating/rating_overlay.stories.dart)             | `applyUpdates`                                                   | `stars`       | change-only (`_syncValueKnob`)  | `value` slider 0–5 (`2`)                                                                                                         | `lib/samples/elements/rating_overlay_demo.json`     | **Rating** → Rating overlay → Rating display overlay (knob)     | [plan Phase 5](superpowers/plans/2026-06-13-overlay-gaps-remediation.plan.md)                                                                                                                  |
| [`chart_overlay_page.dart`](../widgetbook/lib/chart_overlay_page.dart)               | [`chart_overlay.stories.dart`](../widgetbook/lib/stories/components/charts/chart_overlay.stories.dart)               | `setChartData` / `patchChartProperties` / `clearChartProperties` | `demoChart`   | change-only (`_queueOverlay`)   | `titlePreset` `ChartOverlayTitlePreset` dropdown (`baseline`); `firstBarValue` slider 0–50 (`10`)                                | `lib/samples/charts/chart_overlay_demo.json`        | **Charts** → Chart overlay → Chart overlay (knob)               | [plan Phase 8](superpowers/plans/2026-06-13-overlay-gaps-remediation.plan.md)                                                                                                                  |

### FactSet preset reference

| Arg value  | Enum                            | Host action                 | Effective facts           |
| ---------- | ------------------------------- | --------------------------- | ------------------------- |
| `baseline` | `FactSetOverlayPreset.baseline` | `clearFacts('demoFactSet')` | 4 generic facts from JSON |
| `colors`   | `…colors`                       | `setFacts(…, _colorsFacts)` | 4 color facts             |
| `cities`   | `…cities`                       | `setFacts(…, _citiesFacts)` | 4 city facts              |
| `foods`    | `…foods`                        | `setFacts(…, _foodsFacts)`  | 4 food facts              |

## Adding a new overlay demo

1. Create `widgetbook/lib/<element>_overlay_page.dart` following the shared checklist and an existing page as template.
2. Add sample JSON under `widgetbook/lib/samples/` with explicit element **`id`** for overlay targeting.
3. Register asset path in `widgetbook/pubspec.yaml` if under a new folder.
4. Add `widgetbook/lib/stories/components/<element>/<demo>.stories.dart` with `Meta(<Page>.new)`, a `ComponentMeta` naming the component and its `[Components]/<Element>` path, the keep-state `_Defaults`, and one `_Story` per variant. Pass a styled arg (for example `DoubleArg(…, style: SliderDoubleArgStyle(…))`) where the generated default input does not fit.
5. **Add a registry row** to this document.
6. If the feature has a design spec, add an **Example (widgetbook sample)** section there and link from the registry.
7. Run `cd widgetbook && fvm dart run build_runner build`, then `fvm flutter test` (the catalog test counts stories and checks that component paths are unique).
8. Add package/widget tests for the host API in `flutter_adaptive_cards_fs` (see `adaptive-cards-testing` skill)—the Widgetbook page is manual verification only.

## Related demos (not host overlay APIs)

These use the same keep-state story setup but patch cloned JSON instead of document overlays:

| Page                                                                                   | Stories file                                                                                        | Behavior                                           | Notes                                                                                                                                                                                                                                         |
| -------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- | -------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`chart_knobs_page.dart`](../widgetbook/lib/chart_knobs_page.dart)                     | one `*.stories.dart` per chart type in [`charts/`](../widgetbook/lib/stories/components/charts/)    | Mutates chart JSON fields from args                | Every arg is nullable; `null` keeps the sample's value, so the shared builders in `chart_story_args.dart` serve all nine chart samples; each chart type pins the args it ignores with `Arg.fixed(null)`, which hides them from the Args panel |
| [`table_knobs_page.dart`](../widgetbook/lib/table_knobs_page.dart)                     | [`table_knobs.stories.dart`](../widgetbook/lib/stories/components/table/table_knobs.stories.dart)   | Mutates Table widths, grid, and one cell from args | Defaults mirror `table_widths_demo.json`                                                                                                                                                                                                      |
| [`rounded_corners_knobs_page.dart`](../widgetbook/lib/rounded_corners_knobs_page.dart) | [`rounded_corners.stories.dart`](../widgetbook/lib/stories/components/rounded_corners.stories.dart) | Builds card JSON and HostConfig from args          | —                                                                                                                                                                                                                                             |

Other interactive pages (`dependent_choice_set_demo_page.dart`, `refresh_demo_page.dart`) use host **callbacks** (`onChange`, `onRefresh`), not overlay notifier APIs—out of scope for this doc.

## Manual verification

1. `cd widgetbook && fvm flutter run` (or `-d macos`).
2. Open the story from the registry.
3. Confirm baseline renders from JSON without overlay applied (where applicable).
4. Change arg(s)—UI updates without full card remount (no spinner flash on every edit).
5. For clear/baseline presets, confirm effective values revert to JSON baseline.

## Library overlay semantics

Document notifier behavior (`setText`, `setFacts`, `ElementOverlay`, resolved merge) lives in [`docs/reactive-riverpod.md`](reactive-riverpod.md)—not duplicated here. Overlay demo pages only prove host APIs work interactively in Widgetbook.
