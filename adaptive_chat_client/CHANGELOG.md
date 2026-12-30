# Changelog

## [0.19.0]

- no changes yet

## [0.18.0]

- Require Dart SDK 3.14 and Flutter 3.50.3.
- Raise the Android build tooling to the Flutter 3.50.3 template versions: Android Gradle Plugin 9.3.1 (from 9.1.0), Gradle 9.5.0 (from 9.3.1), Kotlin 2.4.20 (from 2.4.0). Flutter 3.50.3 requires Android Gradle Plugin 9.1.1 or later, so `flutter build apk` failed with the previous versions.
- Migrate to `package:material_ui`; regenerated `AppLocalizations` uses `GlobalMaterialLocalizations.delegates` from `material_ui`. Drop the direct `flutter_localizations` dependency.
- Register `flutter_adaptive_media_fs` for chat bubbles, so `Media` elements still play inline.

## [0.17.0]

- chore: require Dart SDK ^3.13.0 and Flutter 3.47.4 (FVM pin, CI pins, `very_good_analysis` ^11.0.0). Constructors use the Dart 3.13 abbreviated in-body syntax (`new(...)`, `factory(...)`) and the new formatter output, as required by the lints `very_good_analysis` 11 enables.
- refactor: classes use Dart 3.13 primary constructors with declaring parameters; field docs sit on the parameters in the class header and constructor docs on the in-body `this` declaration. `use_declaring_parameters` is enforced by `analysis_options.yaml`. No behavior change; public constructor signatures are unchanged.
- chore: platform folders regenerated in place from the Flutter 3.47.4 `flutter create` template: iOS 15.0 / macOS 12.0 deployment targets, UIScene lifecycle (`SceneDelegate.swift`), Android Gradle Plugin 9.1.0 with built-in Kotlin, Gradle 9.3.1, Swift Package Manager workspace references, the Windows `utils.cpp` bounds fix (CWE-126), and the macOS sandbox capability keys. Re-applied the macOS `network.client` entitlement and the iOS display name "Adaptive Chat"; the previously committed Xcode signing team is removed.
