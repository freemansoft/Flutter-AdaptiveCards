---
name: adaptive-cards-release-flutter-upgrade-sdk
description: >
  Use when upgrading the pinned Flutter/Dart SDK version across the monorepo —
  updating FVM config, GitHub Actions, pubspec.yaml SDK constraints, and
  changelogs so every package and CI pipeline stays in sync.
---

# Flutter SDK Upgrade Protocol

Follow this procedure when upgrading the Flutter and Dart SDK versions used in this monorepo. Ensuring all configurations, packages, and CI pipelines stay in sync is critical for monorepo health.

## 1. Upgrade FVM (Flutter Version Management)

FVM is the source of truth for the local development environment. `fvm flutter --version` will automatically update the fvm managed local flutter to the correct version if it is not already installed.

You can manually update flutter versions by running:

- Run `fvm install <new-flutter-version>` (e.g., `fvm install 3.50.3`) in the root of the repository if the new target version of flutter is not already installed.
- Run `fvm use <new-flutter-version>` (e.g., `fvm use 3.50.3`) in the root of the repository.
- Verify that `.fvmrc` has been updated with the new version. That is the tracked pin and the only one a reviewer sees. Everything under `.fvm/` — the `flutter_sdk` and `versions/<version>` symlinks, and the legacy `fvm_config.json` FVM 4.x still writes for backward compatibility — is generated and gitignored, so it is local state rather than something to verify into a commit. Resolution comes from `.fvmrc`: a stale `.fvm/fvm_config.json` will sit at an old version while `fvm flutter --version` correctly reports the new one, which is why drift there goes unnoticed. `fvm use` regenerates all of it.
- `fvm use` (FVM 4.x) rewrites `.vscode/settings.json` (`dart.flutterSdkPath`); keep that. Separately, Flutter's own project migration (`flutter_tools/lib/src/migrations/analysis_options_migration.dart`, run by `flutter pub get` and other commands from 3.47 on) adds `analyzer: exclude:` entries for `build/**` and each platform directory that exists to every `analysis_options.yaml` it finds. Those are part of the upgrade: run `fvm flutter pub get` once, keep what it writes, and commit it with the SDK bump so later commands stop dirtying the tree.
- If the new `very_good_analysis` release enables lints that ship with quick-fixes, run `fvm dart fix --apply` at the workspace root and again in `adaptive_chat_server_dart/`, then re-run `fvm flutter analyze`. The `unnecessary_unawaited` fix has mangled multi-line `unawaited(...)` calls (it drops the wrapper but leaves the trailing `),`), so expect to repair those by hand.
- Goldens are engine-sensitive. Run `fvm flutter test --tags=golden` in `packages/flutter_adaptive_cards_fs` and `packages/flutter_adaptive_charts_fs`; confirm a failure reproduces on the unmodified sources (stash everything except `.fvmrc`; `.fvm/` is gitignored, so a stash leaves it alone anyway) before regenerating with `--update-goldens --name "<test names>"`. Only the current platform's `gold_files/<os>/` set can be regenerated locally; the other platform's set is checked in CI.

## 2. Update CI/CD Workflows

The GitHub Actions workflows must use the exact same Flutter version as FVM to prevent CI drifts.

There is more than one pin, in more than one workflow file. Find them all rather than working from a remembered list:

```bash
grep -rn "flutter-version:\|sdk:" .github/workflows/
```

- For each `subosito/flutter-action` step, set `flutter-version:` to the new FVM version exactly.
- For each `dart-lang/setup-dart` step, set `sdk:` to the Dart version that Flutter ships (`fvm dart --version` after step 1).
- Re-run the grep and confirm nothing was left behind.

Missing one leaves a job building against a different SDK than every other job. For the jobs that run `dart format`, that surfaces as CI failing on code that is clean locally, with no local command reproducing it.

## 3. Update Package `pubspec.yaml` Files

All packages in the monorepo should share the same minimum Dart/Flutter SDK requirements.

Find them the same way — a hand-maintained list here goes stale every time a package is added:

```bash
git grep -n "^  sdk:" -- '*/pubspec.yaml' 'pubspec.yaml'
```

That currently spans the five published packages, `flutter_adaptive_cards_test_support`, `adaptive_explorer`, `widgetbook`, both Adaptive Chat apps, and the root workspace `pubspec.yaml`.

- Update each `environment:` constraint to match the new minimum Dart SDK (and optionally Flutter SDK) corresponding to the new Flutter version.

  ```yaml
  environment:
    sdk: ^<new-dart-version>
  ```

## 4. Update Changelogs

Document the SDK bump so consumers of the packages are aware of the new minimum requirements.

- Add a bullet point to the `CHANGELOG.md` file for every updated package under the `Unreleased` or upcoming version heading.
- Example: `- Require Dart SDK <new-dart-version> and Flutter <new-flutter-version>`

## 5. Verify the Upgrade

Ensure that the new SDK version does not break existing code or cause new linting errors.

- Ensure dependencies are resolved (using `fvm flutter pub get` or `upgrade` at the workspace root).
- Run `fvm flutter analyze` to catch any new static analysis errors or deprecations introduced by the newer SDK.
- Run `fvm flutter test` to ensure all tests continue to pass.
- Run `fvm flutter build apk --debug` in `widgetbook/` and `adaptive_chat_client/`. CI builds only `widgetbook`, and `flutter test` does not exercise `android/`.
- Fix any deprecations or breaking changes introduced by the new Flutter/Dart version before committing.
