import 'package:flutter/semantics.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_cards_fs/src/action/action_type_registry.dart';
import 'package:flutter_adaptive_cards_fs/src/action/generic_action.dart';
import 'package:flutter_adaptive_cards_fs/src/cards/elements/media.dart';
import 'package:flutter_adaptive_cards_fs/src/hostconfig/media_config.dart';
import 'package:flutter_adaptive_cards_fs/src/riverpod/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

/// 1x1 transparent PNG, so the poster renders from memory with no network I/O.
const String _posterDataUri =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
    'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

const _clipUrl = 'https://example.com/clip.mp4';

Map<String, dynamic> _media({
  String? url = _clipUrl,
  String? poster = _posterDataUri,
  String? altText = 'Overview video',
}) => {
  'type': 'Media',
  'id': 'clip',
  'poster': ?poster,
  'altText': ?altText,
  if (url != null)
    'sources': [
      {'url': url},
      {'url': 'https://example.com/second.webm'},
    ],
};

void main() {
  late List<String> opened;

  setUp(() => opened = []);

  Future<void> pumpMedia(
    WidgetTester tester,
    Map<String, dynamic> media, {
    HostConfigs? hostConfigs,
  }) async {
    await tester.pumpWidget(
      getTestWidgetFromMap(
        map: {
          'type': 'AdaptiveCard',
          'body': [media],
        },
        title: 'media',
        scrollable: true,
        hostConfigs: hostConfigs,
        onOpenUrl: (invoke) => opened.add(invoke.url),
      ),
    );
    await tester.pumpAndSettle();
  }

  void setSourceUrl(WidgetTester tester, String url) {
    ProviderScope.containerOf(
      tester.element(find.byType(AdaptiveMedia)),
    ).read(adaptiveCardDocumentProvider.notifier).setUrl('clip', url);
  }

  testWidgets('shows the poster with a play button', (tester) async {
    await pumpMedia(tester, _media());

    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets('uses the HostConfig default poster when the card has none', (
    tester,
  ) async {
    await pumpMedia(
      tester,
      _media(poster: null),
      hostConfigs: HostConfigs(
        light: HostConfig(
          media: MediaConfig(
            defaultPoster: _posterDataUri,
            playButton: '',
            allowInlinePlayback: true,
          ),
        ),
      ),
    );

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('keeps the play button when there is no poster', (tester) async {
    await pumpMedia(tester, _media(poster: null));

    expect(find.byType(Image), findsNothing);
    await tester.tap(find.byIcon(Icons.play_arrow));
    expect(opened, [_clipUrl]);
  });

  testWidgets('tapping sends the first source url to onOpenUrl', (
    tester,
  ) async {
    await pumpMedia(tester, _media());

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    expect(opened, [_clipUrl]);
  });

  testWidgets('tapping uses the host action registry', (tester) async {
    final registry = _RecordingActionRegistry();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdaptiveCardsCanvas.map(
              content: {
                'type': 'AdaptiveCard',
                'body': [_media()],
              },
              hostConfigs: HostConfigs(),
              actionTypeRegistry: registry,
              showDebugJson: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.play_arrow));

    expect(registry.openUrl.urls, [_clipUrl]);
  });

  testWidgets('a url the policy denies is not opened', (tester) async {
    await pumpMedia(tester, _media(url: 'http://192.168.1.10/internal.mp4'));

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
    expect(find.textContaining('URL blocked'), findsOneWidget);
  });

  testWidgets('a url overlay replaces the source that is opened', (
    tester,
  ) async {
    await pumpMedia(tester, _media());
    setSourceUrl(tester, 'https://signed.example/v.mp4');
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pumpAndSettle();

    expect(opened, ['https://signed.example/v.mp4']);
  });

  testWidgets('a url overlay adds the play button when it arrives late', (
    tester,
  ) async {
    await pumpMedia(tester, _media(url: null));
    expect(find.byIcon(Icons.play_arrow), findsNothing);

    setSourceUrl(tester, 'https://signed.example/v.mp4');
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });

  for (final (name, url) in [('no source', null), ('a blank url', ' ')]) {
    testWidgets('with $name the poster has no play button', (tester) async {
      await pumpMedia(tester, _media(url: url));

      expect(find.byType(Image), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsNothing);
      await tester.tap(find.byType(Image));
      expect(opened, isEmpty);
    });
  }

  testWidgets('the poster fills the same area with and without a source', (
    tester,
  ) async {
    await pumpMedia(tester, _media());
    final withSource = tester.getSize(find.byType(Image));
    await pumpMedia(tester, _media(url: null));

    expect(tester.getSize(find.byType(Image)), withSource);
    expect(withSource.width / withSource.height, closeTo(3 / 2, 0.01));
  });

  group('semantics', () {
    testWidgets('altText names the play button, once', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpMedia(tester, _media());

      final label = find.bySemanticsLabel('Overview video');
      expect(label, findsOneWidget);
      final data = tester.getSemantics(label).getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);

      handle.dispose();
    });

    testWidgets('without altText the play button stays unnamed', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpMedia(tester, _media(altText: null));

      final data = tester
          .getSemantics(find.byIcon(Icons.play_arrow))
          .getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.label, isEmpty);

      handle.dispose();
    });

    testWidgets('without a source altText names an image, not a button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpMedia(tester, _media(url: null));

      final data = tester
          .getSemantics(find.bySemanticsLabel('Overview video'))
          .getSemanticsData();
      expect(data.flagsCollection.isImage, isTrue);
      expect(data.flagsCollection.isButton, isFalse);

      handle.dispose();
    });
  });
}

class _RecordingActionRegistry extends DefaultActionTypeRegistry {
  final openUrl = _RecordingOpenUrl();

  @override
  GenericAction? getActionForType({required Map<String, dynamic> map}) =>
      map['type'] == 'Action.OpenUrl'
      ? openUrl
      : super.getActionForType(map: map);
}

class _RecordingOpenUrl extends GenericActionOpenUrl {
  final List<Object?> urls = [];

  @override
  void tap({
    required BuildContext context,
    required RawAdaptiveCardState rawAdaptiveCardState,
    required Map<String, dynamic> adaptiveMap,
    String? altUrl,
  }) => urls.add(adaptiveMap['url']);
}
