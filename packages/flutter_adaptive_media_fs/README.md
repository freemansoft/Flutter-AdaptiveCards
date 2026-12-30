# Flutter Adaptive Media

Plays the Adaptive Cards `Media` element inside the card. It is a separate library so that the core Adaptive Cards library does not depend on a video player and its native plugins. This library is available on GitHub [flutter_adaptive_media_fs](https://github.com/freemansoft/Flutter-AdaptiveCards/tree/main/packages/flutter_adaptive_media_fs) and on [pub.dev](https://pub.dev/packages/flutter_adaptive_media_fs). It is not a standalone library. It requires [flutter_adaptive_cards_fs](https://pub.dev/packages/flutter_adaptive_cards_fs).

You need this package only to play video inside a card. Without it, `Media` shows the same poster and play button, and tapping it opens the first source url through the host's `onOpenUrl` handler.

## Microsoft Adaptive Cards

This project is in no way associated with Microsoft. It is an open source project to create an adaptive card implementation for Flutter.

### Flutter-AdaptiveCards mono repo

Libraries available on pub.dev from this repository include:

| Package / Library                                         | pub.dev                                                                                   |
| --------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| The core of Adaptive Cards is supported via               | [flutter_adaptive_cards_fs](https://pub.dev/packages/flutter_adaptive_cards_fs)           |
| Supplemental Adaptive Card based charts are supported via | [flutter_adaptive_charts_fs](https://pub.dev/packages/flutter_adaptive_charts_fs)         |
| Inline video playback for `Media` is supported via        | [flutter_adaptive_media_fs](https://pub.dev/packages/flutter_adaptive_media_fs)           |
| Templating is supported via the                           | [flutter_adaptive_template_fs](https://pub.dev/packages/flutter_adaptive_template_fs)     |
| Backend invoke bridge is supported via                    | [flutter_adaptive_cards_host_fs](https://pub.dev/packages/flutter_adaptive_cards_host_fs) |

## Getting started

Add both packages:

```yaml
dependencies:
  flutter_adaptive_cards_fs: ^0.18.0
  flutter_adaptive_media_fs: ^0.18.0
```

Merge the player into `CardTypeRegistry.addedElements` when building the card. It replaces the core `Media` element:

```dart
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_media_fs/flutter_adaptive_media_fs.dart';

AdaptiveCardsCanvas.map(
  content: cardJson,
  hostConfigs: HostConfigs(),
  cardTypeRegistry: CardTypeRegistry(
    addedElements: CardMediaRegistry.additionalMediaElements,
  ),
);
```

With other extension packages, spread the maps together:

```dart
CardTypeRegistry(
  addedElements: {
    ...CardChartsRegistry.additionalChartElements,
    ...CardMediaRegistry.additionalMediaElements,
  },
  overlayExtensions: CardChartsRegistry.overlayExtensions,
);
```

There is no overlay extension to register. The core package applies `url` overlays to `Media`.

The app needs the platform setup that [video_player](https://pub.dev/packages/video_player#installation) describes, such as network permission.

## Behavior

- The `poster` is the surface the user taps to play. No player is created, and nothing is downloaded, before the tap.
- A card without a `poster` uses the HostConfig `media.defaultPoster`.
- The source url is checked against the active `AdaptiveUriPolicy` before the player is created. If the policy denies it, the poster stays.
- The card's `poster` url is checked against the same policy. If the policy denies it, the play button shows without a poster. `media.defaultPoster` comes from the host app and is not checked.
- A `url` overlay set by the host replaces the source. A running player restarts on the new url.
- `altText` is the accessible name of the play button. A `Media` without `altText` has an unnamed button.

## Supported platforms

`video_player` supports Android, iOS, macOS, and web, and this package runs on all four.

On Windows and Linux there is no player, so the poster stays after a tap. On those platforms, leave the package unregistered and the core `Media` element opens the source url instead.

## Implementation status

Status of inline playback against the Adaptive Cards v1.6 specification. This is the package-specific slice of the project-wide [Implementation Status Matrix](https://github.com/freemansoft/Flutter-AdaptiveCards/blob/main/docs/Implementation-Status.md).

Legend: ✅ complete · ⚠️ partial · ❌ missing

| Element       | Microsoft Spec                                               | Schema Explorer                                                                          | Implementation | Tests  | Notes                                                                                                   |
| ------------- | ------------------------------------------------------------ | ---------------------------------------------------------------------------------------- | -------------- | ------ | ------------------------------------------------------------------------------------------------------- |
| Media         | [spec](https://adaptivecards.io/explorer/Media.html)         | [learn](https://learn.microsoft.com/en-us/adaptive-cards/schema-explorer/media)          | ⚠️ Partial     | ✅ Yes | Plays the first `sources` entry with `chewie` and `video_player`; `poster` is the click-to-play surface |
| CaptionSource | [spec](https://adaptivecards.io/explorer/CaptionSource.html) | [learn](https://learn.microsoft.com/en-us/adaptive-cards/schema-explorer/caption-source) | ⚠️ Partial     | ✅ Yes | Parsed into a typed `CaptionSource` model; tracks are not rendered on the video                         |

### Known gaps

| Area                                       | Gap                                                                            | Impact                                    |
| ------------------------------------------ | ------------------------------------------------------------------------------ | ----------------------------------------- |
| **CaptionSource**                          | Parsed to a typed model; VTT track rendering on the video surface is not wired | Low: media captions                       |
| **Windows and Linux**                      | `video_player` has no implementation, so tapping the poster does nothing       | Medium: do not register the package there |
| **HostConfig `media.allowInlinePlayback`** | Parsed but not read; a registered player always plays inline                   | Low                                       |

## Package structure

```mermaid
flowchart TB
  subgraph media_pkg["flutter_adaptive_media_fs"]
    CMR["CardMediaRegistry.additionalMediaElements\n'Media' → ElementCreator"]
    Player["AdaptiveMediaPlayer\nchewie + video_player"]
    CMR --> Player
  end

  subgraph core["flutter_adaptive_cards_fs"]
    CTR["CardTypeRegistry\naddedElements merge"]
    Poster["MediaPoster · MediaFrame\nshared with the core Media element"]
    Policy["AdaptiveUriPolicy"]
    Resolved["resolvedElementProvider\nurl overlay"]
  end

  CMR -->|"host passes at construction"| CTR
  Player --> Poster
  Player --> Policy
  Resolved --> Player
```

See [optional-packages-and-extensions.md](https://github.com/freemansoft/Flutter-AdaptiveCards/blob/main/docs/optional-packages-and-extensions.md) for why this package is separate and for the consumer checklist.

## Additional information

This package is part of the [Flutter-AdaptiveCards](https://github.com/freemansoft/Flutter-AdaptiveCards) ecosystem. The repository has details about how the packages fit together, how to contribute, and how to file issues.
