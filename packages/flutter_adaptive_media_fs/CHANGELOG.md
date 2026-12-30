# Changelog

## [0.19.0]

- The card's `poster` image follows the active `AdaptiveUriPolicy`, as the video source already did. By default a poster on a loopback or private-network host is no longer requested, and the play button shows without it. To allow such hosts, pass a `uriPolicy` with `allowLoopback` or `allowPrivateHosts` to `RawAdaptiveCard`, or wrap the card in `InheritedAdaptiveCardSecurityPolicy`. The HostConfig `media.defaultPoster` is not checked.

## [0.18.0]

- Initial release. The inline video player for the `Media` element moved here from `flutter_adaptive_cards_fs`, so that the core package does not depend on `chewie` and `video_player`. Playback behavior is unchanged, except that it now works on web. In earlier releases a card with a `Media` element failed to render there with `Unsupported operation: Platform._operatingSystem`.
- `CardMediaRegistry.additionalMediaElements` registers the player. Pass it in `CardTypeRegistry(addedElements: {...})`.
