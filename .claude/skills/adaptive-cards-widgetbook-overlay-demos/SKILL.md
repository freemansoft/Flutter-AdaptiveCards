---
name: adaptive-cards-widgetbook-overlay-demos
description: >
  Example/sample program only: patterns and registry for widgetbook host-overlay demo
  pages (widgetbook/lib/*_overlay_page.dart) and their widgetbook 4 stories. Use when
  adding or reviewing widgetbook knob/arg demos — not for package overlay architecture
  (see reactive-riverpod, form-inputs).
---

# Widgetbook overlay demo pages (sample program)

> **`widgetbook/`** is a demonstration app. Library overlay contracts live in [`docs/reactive-riverpod.md`](../../../docs/reactive-riverpod.md) and package tests. See [`docs/documentation-scope.md`](../../../docs/documentation-scope.md).

Canonical reference: [`docs/widgetbook-overlay-demos.md`](../../../docs/widgetbook-overlay-demos.md)

Use this skill for **Widgetbook demo plumbing** (keep-state story setup, arg lifecycle, story registration). Library overlay APIs are covered by **`adaptive-cards-testing`** and [`docs/reactive-riverpod.md`](../../../docs/reactive-riverpod.md).

## When to use

- Adding or reviewing `widgetbook/lib/*_overlay_page.dart`
- Explaining why overlay stories use `_Defaults(setup: keepStateAcrossArgChanges)`
- Choosing per-build vs change-only apply lifecycle for a new arg demo
- Auditing registry drift between code and docs

## Quick workflow

1. Read [`docs/widgetbook-overlay-demos.md`](../../../docs/widgetbook-overlay-demos.md) — shared checklist + **registry**.
2. If the user names a page, review only that file; otherwise glob `widgetbook/lib/*_overlay_page.dart` and check each registry row.
3. Load page-specific spec/plan from the registry **Spec / plan** column (if any).
4. Compare code vs shared checklist + page-specific docs.
5. If a new page is missing from the registry, recommend adding a row before claiming complete.

## Shared checklist (summary)

- Story in `widgetbook/lib/stories/components/<element>/<demo>.stories.dart` with `Meta(<Page>.new)`, a `ComponentMeta`, and `const _Defaults _defaults = _Defaults(setup: keepStateAcrossArgChanges);`
- `OverlayDemoPageState` mixin from `widgetbook/lib/overlay_demo_scaffold.dart`
- `widgetbookCardTypeRegistry` / `widgetbookChartOverlayCardTypeRegistry` from `widgetbook/lib/widgetbook_card_registry.dart`
- One constructor parameter per arg, defaulting to the JSON baseline; `build()` reads `widget.<arg>`
- Per-page `_queue…` + mixin `scheduleOverlayApply` / `runWhenCardReady` (30-attempt retry)
- `_lastApplied…` dedup
- Prefer public `flutter_adaptive_cards_fs` imports

## Apply lifecycle

| Strategy | Use when | Example |
| -------- | -------- | ------- |
| Per-build queue | Cheap `setText`, string args | `text_block_overlay_page.dart` |
| Change-only sync | Heavy `setFacts`/`clearFacts`, dropdown presets | `fact_set_overlay_page.dart` |

## Registry (keep in sync with code)

| Page | Stories file | Host API | Target id | Lifecycle | Story |
| ---- | ------------ | -------- | --------- | --------- | ----- |
| `text_block_overlay_page.dart` | `text_block/text_overlay.stories.dart` | `setText` | `bodyText` | per-build | Text overlay (knob) |
| `fact_set_overlay_page.dart` | `fact_set/facts_overlay.stories.dart` | `setFacts` / `clearFacts` | `demoFactSet` | change-only | Facts overlay (knob) |

Full columns (assets, args, spec links, the rating and chart pages): see the doc registry table.

## Adding a new overlay page

Follow **Adding a new overlay demo** in [`docs/widgetbook-overlay-demos.md`](../../../docs/widgetbook-overlay-demos.md). Minimum deliverables:

1. `*_overlay_page.dart` + sample JSON with element `id`
2. Stories file with the keep-state `_Defaults`, then `fvm dart run build_runner build` and `fvm flutter test` in `widgetbook/`
3. **Registry row** in the doc
4. Library tests for the host API (not Widgetbook-only)

## Review output template

```markdown
## Summary
One paragraph per reviewed page (or one for a full audit): does `<page>.dart`
match shared patterns and its registry entry?

## Shared pattern compliance

| Page | Keep-state setup | Queue/retry | Args as constructor params | Dedup | Imports | Story registered |
| ---- | ---------------- | ----------- | -------------------------- | ----- | ------- | ---------------- |

## Page-specific behavior
Per page: host API, target id, arg name(s), lifecycle strategy, baseline/clear semantics.

## vs sibling pages
Justify lifecycle differences (per-build queue vs change-only sync).

## Spec / plan alignment
Per page — only when registry lists doc paths; otherwise "checklist only."

## Registry hygiene
Missing rows for existing `*_overlay_page.dart` files, or rows with a wrong
stories file, asset path, or story name.

## Risk assessment

| Item | Risk | Notes |
| ---- | ---- | ----- |

## Verdict
- **Matches** — code aligns with doc + registry (+ spec/plan if applicable), or
- **Regression** — describe drift, or
- **Registry update needed** — new/changed page not reflected in docs.
```

Be precise: quote arg names and API names exactly, reference file paths, and
re-read live files before asserting state. Do not propose refactors unless the
user asks to change implementation.
