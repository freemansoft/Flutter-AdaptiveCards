---
name: adaptive-cards-accessibility
description: >
  Semantics contract for Adaptive Card elements — how labels, headings, live
  regions, and decorative-vs-meaningful images are exposed to screen readers,
  and how to test them with `tester.ensureSemantics()`. Use when adding or
  changing any element, input, or action widget, and at code review.
---

# Adaptive Cards Accessibility Skill

## Overview

A rendered card is mostly **author-supplied content**, so accessibility here is
not "add a label" — it is deciding **whose text becomes the accessible name**,
and making sure the widget tree does not announce that text twice or not at all.

The library already has helpers for this. Use them rather than hand-rolling
`Semantics` widgets; a bespoke `Semantics` wrapper next to a visible label is the
most common way to introduce a **double announcement**.

---

## The four rules

### 1. Author text is the accessible name — never substitute a placeholder

`altText` from card JSON is the accessible name for images, icons, and media.
When the author omits it, the element is **decorative** and must be *excluded*
from the semantics tree.

**Pass `null` to `getImage`. Do not invent a fallback string.**

```dart
// packages/flutter_adaptive_cards_fs/lib/src/utils/adaptive_image_utils.dart
AdaptiveImageUtils.getImage(
  url,
  semanticsLabel: adaptiveMap['altText']?.toString(),
  uriPolicy: InheritedAdaptiveCardSecurityPolicy.uriPolicyOf(context),
);
```

`getImage` sets `excludeFromSemantics` when the label is absent, which is the
correct behavior for decoration. A `null` label alone is not enough: Flutter's
`Image` still emits an unnamed `image` node. For icons and backgrounds use
`AdaptiveImageUtils.getDecorativeImage`, which is always excluded and returns
null when the URI policy blocks the URL. Do not call `Image.network` directly:
it skips the policy, and `card_image_policy_test.dart` rejects it. A fallback like
`'alt text not set'` or `'image'` is worse than nothing: it forces a screen
reader to read noise on every decorative image. There is a regression test
pinning this (`accessibility_semantics_test.dart` — *"Image without altText is
not labeled 'alt text not set'"*), so this is not a preference.

### 2. Inputs: link the visible label to the control, and exclude the duplicate

The visible label built by `loadLabel()` is a **sibling** widget. Assistive
technology reads it as an unrelated node, so focusing the field announces the
value with no idea what it is for. Two helpers in
`packages/flutter_adaptive_cards_fs/lib/src/utils/utils.dart` fix this:

- **`inputSemanticsLabel({label, hintText, isRequired})`** — builds the spoken
  name from the label, or from the author's `placeholder` (`hintText`) when there
  is no label, and appends `", required"`. Returns `null` when both are absent. The visible label marks required fields with a `*`
  glyph, which screen readers do not reliably convey.
- **`labelInputSemantics({field, label, hintText, isRequired, controller})`** —
  wraps the control in `MergeSemantics(Semantics(label: ...))` so the name and the
  field's own value are announced as one node. Returns `field` unchanged when there
  is no author text. Pass the hint the field displays as `hintText`, and the text
  field's `controller`, so the hint is not announced twice while it is showing.

The **visible** label must then be wrapped in `ExcludeSemantics`, or the name is
announced twice. The pair is load-bearing — always apply both:

```dart
// see text.dart, number.dart, date.dart, time.dart for the canonical shape
ExcludeSemantics(child: loadLabel(context: context, label: label, isRequired: isRequired)),
labelInputSemantics(
  field: myTextField,
  label: label,
  hintText: input.placeholder,
  isRequired: isRequired,
  controller: controller,
),
```

**Fallback chains use `firstAuthoredText([...])`, not `??`.** Card JSON can carry
an attribute as `""`, which `??` accepts and then announces nothing.

**An icon beside its own text stays unnamed.** Naming the icon with the button's
`title` or the badge's `text` announces that text twice.

### 3. Validation errors are live regions

A validation message that appears after a failed submit is invisible to a screen
reader user who has already moved focus past the field. The error builder in
`utils.dart` wraps the message in `Semantics(liveRegion: true)` so assistive
technology announces it on appearance without re-focusing the control. Any new
transient, user-visible status message should do the same.

### 4. Headings are structural, not stylistic

A TextBlock with `"style": "heading"` sets `header: true` **and** a
`headingLevel` from HostConfig (defaulting to 2). Screen reader users navigate by
heading, so a heading that only *looks* big is not a heading. Never fake one with
font size alone.

---

## Reference: what is already wired

Read these before adding semantics to a new element — the pattern you need almost
certainly exists.

| Concern | Where |
| --- | --- |
| Input label + required, exclude duplicate | `utils.dart` → `inputSemanticsLabel`, `labelInputSemantics` |
| Error message live region | `utils.dart` (error builder) |
| Decorative vs meaningful image (null label) | `utils/adaptive_image_utils.dart` |
| Heading role + level | `cards/elements/text_block.dart`, `rich_text_block.dart` |
| Value semantics + `ExcludeSemantics` on the visual | `widgets/rating_stars.dart` |
| Merged control semantics | `cards/inputs/toggle.dart`, `rating.dart`, `choice_set.dart` |
| Progress announcement | `cards/elements/progress_bar.dart`, `progress_ring.dart` |
| Table header role + header-to-cell association | `cards/containers/table.dart` |
| Chart as one image with a data description | `flutter_adaptive_charts_fs` → `charts/chart_semantics.dart` |

### Why `Table` annotates instead of merging

Flutter validates table roles strictly — a `SemanticsRole.table` node's children
must all be `row`s, and a `row`'s children must be `cell`/`columnHeader`. But
`TableRow` is a **data holder with no render object**, so there is no node to hang
a row role on; using the table roles would trip Flutter's own assertion, and
faking one row-node-per-cell would misreport the table's geometry to assistive
technology.

So `table.dart` does the thing that works on every platform today: header cells
get `Semantics(header: true)`, and each body cell is **annotated** with its column
header (`Semantics(label: 'Status')`), which Flutter absorbs into the same node as
the cell's text — announcing "Status Delayed" instead of a context-free "Delayed".

**Annotate, do not `MergeSemantics`.** Merging would flatten a cell's
`selectAction` or nested `Input.*` into the cell node and destroy its independent
focusability. Annotation leaves interactive descendants as their own nodes; there
is a regression test pinning exactly this (`table_semantics_test.dart` — *"a
selectAction cell stays an independently focusable button"*).

**Residual limitation:** a column whose header cell has no text (image-only) is
left unlabeled — correctly, since there is nothing to speak. And because Flutter
exposes no true table geometry, screen readers still cannot report "row 3 of 12"
or navigate cell-by-cell as a grid.

---

## Testing

Semantics are **not** built unless a test asks for them. Every accessibility test
must open a handle and dispose it:

```dart
testWidgets('heading-styled TextBlock exposes header + level', (tester) async {
  final handle = tester.ensureSemantics();          // REQUIRED
  await tester.pumpWidget(buildCard({'type': 'TextBlock', 'text': 'H', 'style': 'heading'}));
  await tester.pumpAndSettle();

  final data = tester.getSemantics(find.text('H')).getSemanticsData();
  expect(data.flagsCollection.isHeader, isTrue);
  expect(data.headingLevel, 2);

  handle.dispose();                                  // REQUIRED
});
```

Assertion styles, by what you are proving:

- **A name is announced** → `find.bySemanticsLabel('...')`.
- **A name is *not* announced** (decorative, or no double-read) →
  `expect(find.bySemanticsLabel('...'), findsNothing)`.
- **A role or flag** (`isHeader`, `isButton`, `isTextField`, `headingLevel`,
  `isLiveRegion`) → `tester.getSemantics(finder).getSemanticsData()`.

Existing suites to extend rather than duplicate:

- `test/accessibility_semantics_test.dart` — decorative images, `selectAction`
  button naming, rating values, carousel dots.
- `test/input_label_semantics_test.dart` — label + required, no double-read.
- `test/input_placeholder_semantics_test.dart` — `placeholder` as the fallback
  name, empty and filled.
- `test/label_fallback_semantics_test.dart` — absent or empty attributes, and text
  shown in two places being announced once.
- `test/elements/carousel_dots_tap_area_test.dart`,
  `test/inputs/input_height_test.dart` — tap-target sizes per platform.
- `widgetbook/test/sample_accessibility_test.dart` — runs the `accessibility_tools`
  checkers over the first render of every widgetbook sample card. Its `_knownGaps`
  table lists samples whose author data is missing; do not add a library gap to it.
- `test/input_error_and_progress_a11y_test.dart` — live regions, progress.
- `test/textblock_heading_and_factset_semantics_test.dart` — heading roles.
- `test/inputs/choice_set_filtered_semantics_test.dart` — filtered choice sets.
- `test/containers/table_semantics_test.dart` — header cells, header-to-cell
  association, interactive cells staying focusable.
- `packages/flutter_adaptive_charts_fs/test/charts/chart_semantics_test.dart` — the
  description of every registered chart type, overlays, locale, long series.

**A new element with a user-visible name, role, or value needs a semantics test.**
It is the only way these regressions get caught — they are invisible in goldens.

---

## Known gaps

These are the known holes at the time of writing — confirm each against the
current widget before acting, since one may already be fixed. Do not treat the
list as a backlog you must clear in passing, but **do not add to it**, and prefer
fixing the one you are already touching.

- **Long or segmented charts in `flutter_adaptive_charts_fs`** — a chart's
  description has no library-owned words, so it cannot say that a series over the
  point limit was shortened (it has an `…`), and a gauge names only the segment
  its value is in. These wait for `AdaptiveStrings`.
- **`CompoundButton`** — correctly an `ElevatedButton` (button role) with a
  correctly-unlabeled decorative icon, but `title` and `description` are separate
  `Text` nodes inside it. Verify they merge into one announcement; if they read as
  two nodes, wrap in `MergeSemantics`.
- **`CodeBlock`** — the code is exposed as plain text and the line numbers are
  excluded; `language` is parsed but never announced.

- **Hardcoded English names** — `Input.Rating` announces "Rating", and
  `Accordion` / `TabSet` show "Untitled" / "Tab" for a missing `title`. These wait
  for `AdaptiveStrings`; see **`adaptive-cards-localization`**.
- **Failed decorative images** — the error placeholder announces its message,
  including the URL, even when the image has no `altText`.
- **Choice picker search field** — fixed 40 high, below the 48 mobile tap target.

`Accordion` (`ExpansionTile`) and `TabSet` (`TabBar`/`Tab`) inherit Material's
built-in expand/collapse and tab semantics, so they are **not** gaps — do not
"fix" them by wrapping in redundant `Semantics`.

---

## Review checklist

- [ ] Author `altText` used as the accessible name; **absent `altText` → `null`**,
      never a placeholder string.
- [ ] Input control wrapped with `labelInputSemantics`, **and** the visible label
      wrapped in `ExcludeSemantics`.
- [ ] Required state reaches the accessible name (not conveyed by the `*` glyph alone).
- [ ] Transient status/validation text is a `liveRegion`.
- [ ] Headings use `header: true` + `headingLevel`, not just a large font.
- [ ] Interactive targets expose a **name** and a **role** (button/tab/checkbox).
- [ ] No double announcement — a bespoke `Semantics` next to a visible label is the
      usual cause.
- [ ] A semantics test exists, and it calls `tester.ensureSemantics()`.
