import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Fake platform so `VideoPlayerController.initialize()` actually succeeds in a
/// widget test, letting us observe *when* the player is created.
class FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  /// Source url of every player created, oldest first.
  final List<String?> createdUrls = [];

  /// When true, players report an error instead of initializing.
  bool failToInitialize = false;

  /// Number of players disposed.
  int disposeCount = 0;

  /// Number of play requests.
  int playCount = 0;

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    createdUrls.add(options.dataSource.uri);
    return createdUrls.length;
  }

  /// Reports the video as initialized as soon as the controller subscribes.
  /// Emitting any earlier would race the subscription and be dropped.
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) {
    late final StreamController<VideoEvent> events;
    events = StreamController<VideoEvent>(
      // Without this, cancelling returns a root-zone future that the fake test
      // clock never completes, and the controller's dispose() stalls on it.
      onCancel: () async {},
      onListen: () {
        if (failToInitialize) {
          events.addError(
            PlatformException(code: 'VideoError', message: 'unsupported'),
          );
          return;
        }
        events.add(
          VideoEvent(
            eventType: VideoEventType.initialized,
            duration: const Duration(seconds: 10),
            size: const Size(640, 480),
          ),
        );
      },
    );
    return events.stream;
  }

  @override
  Future<void> play(int playerId) async => playCount++;

  @override
  Future<void> dispose(int playerId) async => disposeCount++;

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Widget buildView(int playerId) => const SizedBox.expand();
}
