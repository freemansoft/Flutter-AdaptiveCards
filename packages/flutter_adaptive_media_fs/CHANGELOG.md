# Changelog

## [0.19.0]

- no changes yet

## [0.18.0]

- Initial release. The inline video player for the `Media` element moved here from `flutter_adaptive_cards_fs`, so that the core package does not depend on `chewie` and `video_player`. Playback behavior is unchanged, except that it now works on web. In earlier releases a card with a `Media` element failed to render there with `Unsupported operation: Platform._operatingSystem`.
- `CardMediaRegistry.additionalMediaElements` registers the player. Pass it in `CardTypeRegistry(addedElements: {...})`.
