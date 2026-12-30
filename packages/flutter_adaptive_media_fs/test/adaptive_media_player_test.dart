import 'package:chewie/chewie.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_extend_fs.dart';
import 'package:flutter_adaptive_media_fs/src/adaptive_media_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'utils/fake_video_player_platform.dart';
import 'utils/test_utils.dart';

const _signedUrl = 'https://signed.example/v.mp4';

void main() {
  late FakeVideoPlayerPlatform fake;

  setUp(() {
    fake = FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = fake;
  });

  AdaptiveMediaPlayerState playerState(WidgetTester tester) =>
      tester.state(find.byType(AdaptiveMediaPlayer));

  void setSourceUrl(WidgetTester tester, String url) {
    ProviderScope.containerOf(
      tester.element(find.byType(AdaptiveMediaPlayer)),
    ).read(adaptiveCardDocumentProvider.notifier).setUrl('clip', url);
  }

  testWidgets('shows the poster and creates no player until asked to play', (
    tester,
  ) async {
    await tester.pumpWidget(getMediaTestWidget(mediaElement()));
    await tester.pumpAndSettle();

    // The poster is what the user sees before playback, not the video.
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.byType(Chewie), findsNothing);

    // Nothing is fetched until the user opts in.
    expect(fake.createdUrls, isEmpty);
  });

  testWidgets('tapping the poster starts playback and shows the player', (
    tester,
  ) async {
    await tester.pumpWidget(getMediaTestWidget(mediaElement()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    expect(fake.createdUrls, ['https://example.com/clip.mp4']);
    expect(find.byType(Chewie), findsOneWidget);
    expect(fake.playCount, greaterThan(0));
  });

  testWidgets('a source on a private host never creates a player', (
    tester,
  ) async {
    await tester.pumpWidget(
      getMediaTestWidget(
        mediaElement(url: 'http://192.168.1.10/internal.mp4'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    expect(fake.createdUrls, isEmpty);
    expect(playerState(tester).videoPlayerController, isNull);
    // The poster stays in place of the player.
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a poster on a private host is not loaded', (tester) async {
    await tester.pumpWidget(
      getMediaTestWidget({
        ...mediaElement(),
        'poster': 'http://192.168.1.10/poster.png',
      }),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });

  testWidgets('the poster stays when the video cannot be initialized', (
    tester,
  ) async {
    fake.failToInitialize = true;
    await tester.pumpWidget(getMediaTestWidget(mediaElement()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    expect(fake.createdUrls, hasLength(1));
    expect(fake.disposeCount, 1);
    expect(playerState(tester).videoPlayerController, isNull);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a url overlay before playback is used once the user plays', (
    tester,
  ) async {
    await tester.pumpWidget(getMediaTestWidget(mediaElement()));
    await tester.pumpAndSettle();

    setSourceUrl(tester, _signedUrl);
    await tester.pumpAndSettle();
    expect(playerState(tester).sourceUrl, _signedUrl);
    expect(fake.createdUrls, isEmpty);

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();
    expect(fake.createdUrls, [_signedUrl]);
  });

  testWidgets('a url overlay during playback replaces the player', (
    tester,
  ) async {
    await tester.pumpWidget(getMediaTestWidget(mediaElement()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    setSourceUrl(tester, _signedUrl);
    await tester.pumpAndSettle();

    expect(fake.createdUrls, ['https://example.com/clip.mp4', _signedUrl]);
    expect(fake.disposeCount, 1);
    expect(find.byType(Chewie), findsOneWidget);
  });

  testWidgets('removing the card disposes the player', (tester) async {
    await tester.pumpWidget(getMediaTestWidget(mediaElement()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    expect(fake.disposeCount, 1);
  });

  testWidgets('altText names the play button, once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(getMediaTestWidget(mediaElement()));
    await tester.pumpAndSettle();

    final label = find.bySemanticsLabel('Overview video');
    expect(label, findsOneWidget);
    final data = tester.getSemantics(label).getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);

    handle.dispose();
  });

  testWidgets('captionSources are parsed', (tester) async {
    await tester.pumpWidget(
      getMediaTestWidget({
        ...mediaElement(),
        'captionSources': [
          {'mimeType': 'vtt', 'url': 'https://example.com/en.vtt'},
        ],
      }),
    );
    await tester.pumpAndSettle();

    expect(
      playerState(tester).captionSources.single.url,
      'https://example.com/en.vtt',
    );
  });
}
