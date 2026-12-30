---
name: adaptive-cards-monorepo-workspace
description: >
  Workspace layout, fvm usage, correct working directories for commands,
  and inter-package dependency relationships for the Flutter-AdaptiveCards
  monorepo. Use this whenever running flutter/dart commands or navigating
  the project structure.
---

# Dart Monorepo Workspace Skill

## Repository Layout

```text
Flutter-AdaptiveCards/           ← workspace root (pubspec.yaml declares workspace)
├── pubspec.yaml                 ← workspace manifest ONLY — no real package here
├── .fvmrc                       ← pins Flutter SDK version (fvm)
├── packages/
│   ├── flutter_adaptive_cards_fs/    ← MAIN LIBRARY (published to pub.dev)
│   ├── flutter_adaptive_charts_fs/        ← charting extension package
│   ├── flutter_adaptive_media_fs/         ← inline video playback extension package
│   ├── flutter_adaptive_template_fs/      ← AdaptiveCard template merging package
│   └── flutter_adaptive_cards_host_fs/    ← backend invoke bridge (published to pub.dev)
├── adaptive_explorer/           ← desktop editor/preview app (not published)
└── widgetbook/                  ← widgetbook demo app (not published)
```

### `pubspec.yaml` Workspace Declaration

```yaml
name: _
publish_to: none
environment:
  sdk: ^3.10.4
workspace:
  - packages/flutter_adaptive_cards_fs
  - packages/flutter_adaptive_charts_fs
  - packages/flutter_adaptive_media_fs
  - packages/flutter_adaptive_template_fs
  - packages/flutter_adaptive_cards_host_fs
  - widgetbook
  - adaptive_explorer
```

The root `pubspec.yaml` is **not a real package**. It exists solely to declare
the workspace and lock shared transitive dependencies in `pubspec.lock`.

---

## Flutter Version Management (fvm)

This project pins its Flutter SDK version with [fvm](https://fvm.app/).

```bash
# Use the pinned Flutter version for any command:
fvm flutter ...    # instead of plain `flutter`
fvm dart ...       # instead of plain `dart`

# Check which version is pinned:
cat .fvmrc

# Install the pinned version if it's missing:
fvm install
```

> **Important:** Always use `fvm flutter` / `fvm dart` to ensure the correct
> SDK version. The Dart MCP server (`mcp_dart-mcp-server_*`) launches a bare
> `dart`, so it uses the system SDK — prefer shell commands via `fvm` when the
> SDK version matters.

---

## Running Commands in the Correct Directory

Each package is an independent Flutter/Dart project. Run commands **from the
specific package directory**, not the workspace root.

| Task                      | Directory                            | Command                     |
| ------------------------- | ------------------------------------ | --------------------------- |
| Run main library tests    | `packages/flutter_adaptive_cards_fs` | `fvm flutter test`          |
| Run host package tests    | `packages/flutter_adaptive_cards_host_fs` | `fvm flutter test`      |
| Run media package tests   | `packages/flutter_adaptive_media_fs` | `fvm flutter test`          |
| Add a dep to main library | `packages/flutter_adaptive_cards_fs` | `fvm flutter pub add <pkg>` |
| Run the explorer app      | `adaptive_explorer`                  | `fvm flutter run`           |
| Run the widgetbook app    | `widgetbook`                         | `fvm flutter run`           |
| Get all deps (workspace)  | Repo root                            | `fvm flutter pub get`       |
| Analyze all packages      | Repo root                            | `fvm flutter analyze`       |
| Format all code           | Repo root                            | `fvm dart format .`         |

### ✅ Correct — from package directory:

```bash
cd packages/flutter_adaptive_cards_fs
fvm flutter test test/basic_test.dart
```

### ❌ Wrong — from repo root:

```bash
fvm flutter test packages/flutter_adaptive_cards_fs/test/basic_test.dart
# This may fail because asset resolution and test config depend on CWD
```

---

## Inter-Package Dependencies

The sample apps depend on the library packages using **path dependencies**
(resolved automatically by the workspace):

```yaml
# adaptive_explorer/pubspec.yaml excerpt
dependencies:
  flutter_adaptive_cards_fs:
    path: ../packages/flutter_adaptive_cards_fs
  flutter_adaptive_media_fs:
    path: ../packages/flutter_adaptive_media_fs
  flutter_adaptive_template_fs:
    path: ../packages/flutter_adaptive_template_fs
```

```yaml
# widgetbook/pubspec.yaml excerpt
dependencies:
  flutter_adaptive_cards_fs:
    path: ../packages/flutter_adaptive_cards_fs
  flutter_adaptive_charts_fs:
    path: ../packages/flutter_adaptive_charts_fs
  flutter_adaptive_media_fs:
    path: ../packages/flutter_adaptive_media_fs
```

Changes to a library package are **immediately reflected** in the apps without
requiring a publish step — just hot reload or restart.

### Dependency Graph

```
adaptive_explorer  ──► flutter_adaptive_cards_fs
                   ──► flutter_adaptive_media_fs
                   ──► flutter_adaptive_template_fs
widgetbook         ──► flutter_adaptive_cards_fs
                   ──► flutter_adaptive_charts_fs
                   ──► flutter_adaptive_media_fs
flutter_adaptive_charts_fs   ──► flutter_adaptive_cards_fs
flutter_adaptive_media_fs    ──► flutter_adaptive_cards_fs, chewie, video_player
flutter_adaptive_cards_host_fs ──► flutter_adaptive_cards_fs, http
```

---

## Package Purposes

### `packages/flutter_adaptive_cards_fs` — Core Library

- **Published to pub.dev**
- Parses and renders Adaptive Cards JSON as Flutter widgets.
- Entry points:
  - `lib/flutter_adaptive_cards_fs.dart` — public API (import this in consuming apps)
  - `lib/flutter_adaptive_cards_extend_fs.dart` — extension API (import when creating custom elements)
- Contains: element widgets, containers, inputs, actions, HostConfig, registry.

### `packages/flutter_adaptive_charts_fs` — Charts Extension

- **Published to pub.dev**
- **Optional extension** of the core library — not part of `flutter_adaptive_cards_fs`.
- Adds `Chart.*` element widgets and chart overlay behavior; isolates heavy chart dependencies (`fl_chart`, etc.).
- Hosts opt in via `CardTypeRegistry`:
  - `addedElements: CardChartsRegistry.additionalChartElements` — register chart element widgets
  - `overlayExtensions: CardChartsRegistry.overlayExtensions` — register chart overlay merge/patch hooks
- **Do not** add chart classes, chart data structures, or chart-specific overlay fields to the core package. Use `ElementOverlayExtension` + `patchExtensionOverlay` in this package instead.
- Docs: [`docs/optional-packages-and-extensions.md`](../../../docs/optional-packages-and-extensions.md)

### `packages/flutter_adaptive_media_fs` — Media Playback Extension

- **Published to pub.dev**
- **Optional extension** that plays the `Media` element inside the card; isolates `chewie` and `video_player`, which bring native plugins.
- Hosts opt in with `CardTypeRegistry(addedElements: CardMediaRegistry.additionalMediaElements)`. There is no overlay extension.
- Without it, the core `Media` element shows the poster and opens the source url. Keep the core free of video dependencies.

### `packages/flutter_adaptive_template_fs` — Template Package

- **Published to pub.dev**
- Implements [AdaptiveCards template spec](https://learn.microsoft.com/en-us/adaptive-cards/authoring-cards/card-templates).
- Merges JSON data into an Adaptive Card template before rendering.

### `packages/flutter_adaptive_cards_host_fs` — Backend Invoke Bridge

- **Published to pub.dev** (entry: `lib/flutter_adaptive_cards_host_fs.dart`)
- Optional serialize → POST → parse → apply pipeline for Submit/Execute/Refresh/`onChange`.
- Depends on **`flutter_adaptive_cards_fs`** and **`http`**.
- Docs: [backend-host-integration.md](../../../docs/backend-host-integration.md).

### `adaptive_explorer` — Desktop Editor/Preview App

- **Not published**
- macOS/Linux/Windows desktop app for editing and previewing Adaptive Card JSON.
- Uses `file_watcher_service.dart` to watch the JSON file on disk and live-reload
  the preview pane automatically.

### `widgetbook` — Sample demonstration app

- **Not published** — **example / sample program** only; not described as package architecture in `docs/` (see [`documentation-scope.md`](../../../docs/documentation-scope.md)).
- Uses [widgetbook.io](https://widgetbook.io) to catalog card element types and host-callback demos.
- Overlay knob demos: [`docs/widgetbook-overlay-demos.md`](../../../docs/widgetbook-overlay-demos.md).
- widgetbook 4 stories: one component per `lib/stories/**/*.stories.dart` file (`Meta`, `ComponentMeta`, `_Story`/`_Args`); see [`widgetbook/README.md`](../../../widgetbook/README.md#how-the-catalog-is-organized-widgetbook-4).
- Sample JSON lives under `lib/samples/`; **`AdaptiveCardsCanvas.asset`** loads paths from the Flutter asset bundle.
- **New sample directories:** add a line under `flutter: assets:` in `widgetbook/pubspec.yaml` for every **new** folder under `lib/samples/` (for example `lib/samples/v1.4/`). Without this registration, asset loads fail at runtime even when the JSON file exists on disk.
- Generated files: a `*.stories.g.dart` part per stories file plus `lib/components.g.dart` — re-generate with:
  ```bash
  cd widgetbook
  fvm dart run build_runner build
  ```

---

## Analysis and Linting

Each package has its own `analysis_options.yaml`. The project uses
`very_good_analysis` as the base linting ruleset:

```yaml
include: package:very_good_analysis/analysis_options.yaml
```

Run analysis from the root to cover all packages at once:

```bash
fvm flutter analyze
```

---

## Changelog Updates

The changelogs that matter most are those of the published packages, because pub.dev shows them to consumers. When you change a package or app:

1. Document changes that consumers would notice (behavior, public API, dependencies, SDK requirements) under the `## [Unreleased]` section at the top of that package's `CHANGELOG.md` (and in `adaptive_explorer` / `widgetbook` changelogs when those apps change) — per the root `CLAUDE.md` changelog rule. Skip tests, goldens, lint, and README edits. When a later change in the same release backs out or modifies an earlier one, edit the earlier bullet instead of adding another.
2. During a development cycle, keep appending to the single `## [Unreleased]` section; do not add a second heading. At release time it is promoted to `## [<version>]` (see **`adaptive-cards-release-engineer`** §3.1).

After a release is published to pub.dev, follow the **`adaptive-cards-release-engineer`** skill §6: minor version bump across all `pubspec.yaml` files, new `## [<version>]` sections in all **seven** changelogs, and `flutter_adaptive_cards_fs: ^<version>` in `flutter_adaptive_charts_fs`, `flutter_adaptive_media_fs`, and `flutter_adaptive_cards_host_fs`.

---

## Pub Commands Reference

```bash
# Add a runtime dependency to main library
cd packages/flutter_adaptive_cards_fs
fvm flutter pub add some_package

# Add a dev dependency
fvm flutter pub add dev:some_dev_package

# Remove a dependency
fvm dart pub remove some_package

# Check outdated dependencies across all packages
# (run from each package directory)
fvm flutter pub outdated
```
