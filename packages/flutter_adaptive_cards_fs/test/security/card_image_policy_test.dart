import 'dart:convert';
import 'dart:io';

import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_cards_fs/src/hostconfig/media_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

/// Every place in card JSON that can load an image, as a card built around a
/// given image URL. Add an entry here when an element gains an image property.
final Map<String, Map<String, dynamic> Function(String url)> _places = {
  'Image': (url) => _body({'type': 'Image', 'url': url}),
  'card backgroundImage': (url) => {
    ..._body({'type': 'TextBlock', 'text': 'Hello'}),
    'backgroundImage': url,
  },
  'Container backgroundImage': (url) => _body({
    'type': 'Container',
    'backgroundImage': {'url': url, 'fillMode': 'repeat'},
    'items': [
      {'type': 'TextBlock', 'text': 'Hello'},
    ],
  }),
  'empty Container backgroundImage': (url) => _body({
    'type': 'Container',
    'minHeight': '40px',
    'backgroundImage': url,
  }),
  'Column backgroundImage': (url) => _columnSet({
    'type': 'Column',
    'backgroundImage': url,
    'items': [
      {'type': 'TextBlock', 'text': 'Hello'},
    ],
  }),
  'empty Column backgroundImage': (url) => _columnSet({
    'type': 'Column',
    'minHeight': '40px',
    'backgroundImage': url,
  }),
  'ColumnSet backgroundImage': (url) => _body({
    'type': 'ColumnSet',
    'backgroundImage': url,
    'columns': [
      {
        'type': 'Column',
        'items': [
          {'type': 'TextBlock', 'text': 'Hello'},
        ],
      },
    ],
  }),
  'TableCell backgroundImage': (url) => _body({
    'type': 'Table',
    'columns': [
      {'width': 1},
    ],
    'rows': [
      {
        'type': 'TableRow',
        'cells': [
          {
            'type': 'TableCell',
            'backgroundImage': url,
            'items': [
              {'type': 'TextBlock', 'text': 'Hello'},
            ],
          },
        ],
      },
    ],
  }),
  'Badge iconUrl': (url) => _body({
    'type': 'Badge',
    'text': 'Hello',
    'iconUrl': url,
  }),
  'CompoundButton iconUrl': (url) => _body({
    'type': 'CompoundButton',
    'title': 'Hello',
    'iconUrl': url,
  }),
  'action iconUrl': (url) => {
    ..._body({'type': 'TextBlock', 'text': 'Body'}),
    'actions': [
      {'type': 'Action.Submit', 'title': 'Hello', 'iconUrl': url},
    ],
  },
  'sign-in button image': (url) => {
    ..._body({'type': 'TextBlock', 'text': 'Body'}),
    'authentication': {
      'buttons': [
        {'type': 'signin', 'title': 'Hello', 'image': url, 'value': 'x'},
      ],
    },
  },
  'Media poster': (url) => _body({
    'type': 'Media',
    'poster': url,
    'sources': [
      {'mimeType': 'video/mp4', 'url': 'https://example.com/clip.mp4'},
    ],
  }),
  'Media poster without a source': (url) => _body({
    'type': 'Media',
    'poster': url,
  }),
  'TextBlock markdown image': (url) => _body({
    'type': 'TextBlock',
    'text': 'Hello ![pic]($url)',
  }),
  'FactSet markdown image': (url) => _body({
    'type': 'FactSet',
    'facts': [
      {'title': 'Hello', 'value': '![pic]($url)'},
    ],
  }),
};

/// Places whose image is decoration, so a blocked one leaves no trace.
final List<String> _decorativePlaces = _places.keys
    .where(
      (place) => !const {
        'Image',
        'Media poster without a source',
        'TextBlock markdown image',
        'FactSet markdown image',
      }.contains(place),
    )
    .toList();

Map<String, dynamic> _body(Map<String, dynamic> element) => {
  'type': 'AdaptiveCard',
  'version': '1.5',
  'body': [element],
};

Map<String, dynamic> _columnSet(Map<String, dynamic> column) => _body({
  'type': 'ColumnSet',
  'columns': [column],
});

const _dataPng =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAFElEQVR4nGNkYPjPgA0wYRUd'
    'tBIAy0MBD1YkjLoAAAAASUVORK5CYII=';

/// Hosts that received a request during the current test. A set, because the
/// stub asks its responder more than once per request.
final Set<String> _requestedHosts = {};

Future<void> _pumpCard(
  WidgetTester tester,
  Map<String, dynamic> card, {
  AdaptiveUriPolicy? policy,
}) async {
  Widget body = AdaptiveCardsCanvas.map(
    content: card,
    hostConfigs: HostConfigs(),
    showDebugJson: false,
  );
  if (policy != null) {
    // Inside MaterialApp, where a host wraps a single card. Routes pushed by
    // the card do not see this ancestor.
    body = InheritedAdaptiveCardSecurityPolicy(
      uriPolicy: policy,
      fetchPolicy: AdaptiveFetchPolicy.standard,
      child: body,
    );
  }
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: body)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // Flutter shares one HTTP client between all network images, so install the
  // recorder once, before the first image loads.
  setUpAll(() {
    HttpOverrides.global = MyTestHttpOverrides(
      urlResponder: (url) {
        if (url.path.endsWith('.json')) {
          final card = _body({
            'type': 'Image',
            'url': 'https://example.com/a.png',
          });
          return (
            bytes: utf8.encode(jsonEncode(card)),
            contentType: 'application/json',
          );
        }
        _requestedHosts.add(url.host);
        return (bytes: TransparentImage.bytes, contentType: 'image/png');
      },
    );
  });

  setUp(() {
    _requestedHosts.clear();
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  for (final MapEntry(key: place, value: cardWith) in _places.entries) {
    group(place, () {
      for (final host in ['192.168.1.1', '127.0.0.1', 'localhost', '0.0.0.0']) {
        testWidgets('does not request $host by default', (tester) async {
          await _pumpCard(tester, cardWith('http://$host/a.png'));

          expect(_requestedHosts, isEmpty);
          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('does not request a private SVG by default', (tester) async {
        await _pumpCard(tester, cardWith('http://10.0.0.1/a.svg'));

        expect(_requestedHosts, isEmpty);
      });

      testWidgets('requests a public host', (tester) async {
        await _pumpCard(tester, cardWith('https://example.com/a.png'));

        expect(_requestedHosts, {'example.com'});
      });

      testWidgets('requests loopback under the development policy', (
        tester,
      ) async {
        await _pumpCard(
          tester,
          cardWith('http://localhost/a.png'),
          policy: AdaptiveUriPolicy.development,
        );

        expect(_requestedHosts, {'localhost'});
      });

      testWidgets('requests only hosts in allowedHosts', (tester) async {
        const policy = AdaptiveUriPolicy(allowedHosts: {'cdn.example.com'});

        await _pumpCard(
          tester,
          cardWith('https://example.com/a.png'),
          policy: policy,
        );
        expect(_requestedHosts, isEmpty);

        await tester.pumpWidget(const SizedBox());
        await _pumpCard(
          tester,
          cardWith('https://cdn.example.com/a.png'),
          policy: policy,
        );
        expect(_requestedHosts, {'cdn.example.com'});
      });

      testWidgets('renders a data: image', (tester) async {
        await _pumpCard(tester, cardWith(_dataPng));

        final images = [
          ...tester.widgetList<Image>(find.byType(Image)).map((i) => i.image),
          ...tester
              .widgetList<Container>(find.byType(Container))
              .map((c) => c.decoration)
              .whereType<BoxDecoration>()
              .map((d) => d.image?.image),
        ].nonNulls;
        expect(images.single, isA<MemoryImage>());
        expect(_requestedHosts, isEmpty);
        expect(tester.takeException(), isNull);
      });
    });
  }

  for (final place in _decorativePlaces) {
    testWidgets('a blocked $place leaves no trace', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpCard(tester, _places[place]!('http://192.168.1.1/a.png'));

      expect(find.byIcon(Icons.broken_image), findsNothing);
      expect(find.textContaining('192.168.1.1'), findsNothing);
      expect(
        find.semantics.byPredicate(
          (node) => node.getSemanticsData().flagsCollection.isImage,
        ),
        findsNothing,
      );
      semantics.dispose();
    });
  }

  testWidgets('a blocked poster keeps the play button and its name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpCard(
      tester,
      _body({
        'type': 'Media',
        'poster': 'http://192.168.1.1/a.png',
        'altText': 'Launch video',
        'sources': [
          {'mimeType': 'video/mp4', 'url': 'https://example.com/clip.mp4'},
        ],
      }),
    );

    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.semantics.byLabel('Launch video'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a HostConfig defaultPoster is not blocked', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AdaptiveCardsCanvas.map(
              content: _body({'type': 'Media'}),
              hostConfigs: HostConfigs(
                light: HostConfig(
                  media: MediaConfig(
                    defaultPoster: 'http://192.168.1.1/poster.png',
                    playButton: '',
                    allowInlinePlayback: true,
                  ),
                ),
              ),
              showDebugJson: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(_requestedHosts, {'192.168.1.1'});
  });

  group('markdown images', () {
    Map<String, dynamic> textBlock(String text) =>
        _body({'type': 'TextBlock', 'text': text});

    testWidgets('announce their alt text', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpCard(
        tester,
        textBlock('![The "Acme" logo](https://example.com/a.png#30x20)'),
      );

      expect(find.semantics.byLabel('The "Acme" logo'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('without alt text stay out of the semantics tree', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _pumpCard(
        tester,
        textBlock('![](https://example.com/a.png#30x20)'),
      );

      expect(
        find.semantics.byPredicate(
          (node) => node.getSemanticsData().flagsCollection.isImage,
        ),
        findsNothing,
      );
      semantics.dispose();
    });

    testWidgets('keep a size given as a URL fragment', (tester) async {
      await _pumpCard(
        tester,
        textBlock('![pic](https://example.com/a.png#30x20)'),
      );

      expect(tester.getSize(find.byType(Image)), const Size(30, 20));
    });

    testWidgets('keep each size when the text could confuse them', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        textBlock(
          '![a](HTTPS://Example.com/a.png#30x20) '
          '![b](https://example.com/b.png#30x20) '
          '![c](https://example.com/b.png#60x40) '
          '![d](<https://example.com/a b.png#50x10>) '
          '![e](https://example.com/e.png) https://example.com/e.png#99x99',
        ),
      );

      expect(
        tester
            .widgetList<Image>(find.byType(Image))
            .map((image) => (image.width, image.height)),
        [(30, 20), (30, 20), (60, 40), (50, 10), (null, null)],
      );
    });

    testWidgets('keep the link around an image', (tester) async {
      final opened = <String>[];
      await tester.pumpWidget(
        getTestWidgetFromMap(
          title: 'linked image',
          map: textBlock(
            '[![logo](https://example.com/a.png#30x20)](https://example.com/x)',
          ),
          onOpenUrl: (invoke) => opened.add(invoke.url),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Image));

      expect(opened, ['https://example.com/x']);
    });

    testWidgets('do not read local files', (tester) async {
      await _pumpCard(tester, textBlock('![pic](file:///etc/a.png)'));

      expect(find.byType(Image), findsNothing);
    });

    testWidgets('load bundled assets only when the host allows resource:', (
      tester,
    ) async {
      final card = textBlock('![pic](resource:assets/a.png)');
      await _pumpCard(tester, card);
      expect(find.byType(Image), findsNothing);

      await _pumpCard(
        tester,
        card,
        policy: const AdaptiveUriPolicy(allowedSchemes: {'https', 'resource'}),
      );
      expect(
        tester.widget<Image>(find.byType(Image)).image,
        isA<AssetImage>(),
      );
      // The asset does not exist in the test bundle.
      tester.takeException();
    });

    testWidgets('apply a policy that changes after the first build', (
      tester,
    ) async {
      final card = textBlock('![pic](http://localhost/a.png)');
      await _pumpCard(tester, card, policy: AdaptiveUriPolicy.standard);
      expect(_requestedHosts, isEmpty);

      await _pumpCard(tester, card, policy: AdaptiveUriPolicy.development);
      expect(_requestedHosts, {'localhost'});
    });
  });

  // A nested card opens on its own route, outside the host's policy widget.
  final nestedCardActions = <String, Map<String, dynamic>>{
    'Action.Popover': {
      'card': _body({'type': 'Image', 'url': 'https://example.com/a.png'}),
    },
    'Action.OpenUrlDialog': {'url': 'https://cdn.example.com/card.json'},
  };
  for (final MapEntry(key: type, value: action) in nestedCardActions.entries) {
    testWidgets('the card opened by $type uses the policy of its parent', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        {
          ..._body({'type': 'TextBlock', 'text': 'Body'}),
          'actions': [
            {'type': type, 'title': 'Open', ...action},
          ],
        },
        policy: const AdaptiveUriPolicy(allowedHosts: {'cdn.example.com'}),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.broken_image), findsOneWidget);
      expect(_requestedHosts, isEmpty);
    });
  }

  testWidgets('a malformed data: background keeps the container content', (
    tester,
  ) async {
    await _pumpCard(
      tester,
      _places['Container backgroundImage']!('data:image/png;base64,!!!'),
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Hello', findRichText: true), findsOneWidget);
  });

  group('AdaptiveCardsCanvas uriPolicy reaches the rendered card', () {
    final card = _places['Badge iconUrl']!('http://localhost/a.png');
    final canvases = <String, AdaptiveCardsCanvas Function()>{
      'default': () => AdaptiveCardsCanvas(
        adaptiveCardContentProvider: MemoryAdaptiveCardContentProvider(
          content: card,
        ),
        hostConfigs: HostConfigs(),
        uriPolicy: AdaptiveUriPolicy.development,
      ),
      'map': () => AdaptiveCardsCanvas.map(
        content: card,
        hostConfigs: HostConfigs(),
        uriPolicy: AdaptiveUriPolicy.development,
      ),
      'json': () => AdaptiveCardsCanvas.json(
        jsonString: jsonEncode(card),
        hostConfigs: HostConfigs(),
        uriPolicy: AdaptiveUriPolicy.development,
      ),
    };
    Future<void> pump(WidgetTester tester, Widget canvas) async {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: canvas)));
      await tester.pumpAndSettle();
    }

    for (final MapEntry(key: name, value: canvas) in canvases.entries) {
      testWidgets('$name constructor', (tester) async {
        await pump(tester, canvas());
        expect(_requestedHosts, {'localhost'});
      });
    }

    testWidgets('network constructor', (tester) async {
      await pump(
        tester,
        AdaptiveCardsCanvas.network(
          url: 'https://cdn.example.com/card.json',
          hostConfigs: HostConfigs(),
          uriPolicy: const AdaptiveUriPolicy(allowedHosts: {'cdn.example.com'}),
        ),
      );
      // The served card shows an image from example.com.
      expect(find.byIcon(Icons.broken_image), findsOneWidget);
      expect(_requestedHosts, isEmpty);
    });

    testWidgets('network without a policy keeps the ancestor policy', (
      tester,
    ) async {
      await pump(
        tester,
        InheritedAdaptiveCardSecurityPolicy(
          uriPolicy: const AdaptiveUriPolicy(allowedHosts: {'cdn.example.com'}),
          fetchPolicy: AdaptiveFetchPolicy.standard,
          child: AdaptiveCardsCanvas.network(
            url: 'https://cdn.example.com/card.json',
            hostConfigs: HostConfigs(),
          ),
        ),
      );
      expect(find.byIcon(Icons.broken_image), findsOneWidget);
      expect(_requestedHosts, isEmpty);
    });
  });

  test('library code loads images only through the checked helpers', () {
    const helpers = {'adaptive_image_utils.dart', 'markdown_images.dart'};
    final comment = RegExp(r'^\s*//.*$', multiLine: true);
    // Constructors that load an image, Markdown widgets without the checked
    // image builder, and a null policy, which means "supplied by the host".
    final direct = RegExp(
      r'\bImage\.(network|file|asset|memory)\(|\bSvgPicture\.\w+\('
      r'|\b(Network|File|Asset|ExactAsset|Memory|Resize)Image\('
      r'|\bFadeInImage\b|\bprecacheImage\(|\bMarkdown\('
      r'|\buriPolicy: null\b',
    );
    final offenders = <String>[];
    for (final package in [
      '.',
      '../flutter_adaptive_charts_fs',
      '../flutter_adaptive_media_fs',
      '../flutter_adaptive_cards_host_fs',
    ]) {
      final files = Directory(
        '$package/lib',
      ).listSync(recursive: true).whereType<File>();
      for (final file in files) {
        final name = file.uri.pathSegments.last;
        if (!name.endsWith('.dart') || helpers.contains(name)) continue;
        final code = file.readAsStringSync().replaceAll(comment, '');
        final markdownBodies = 'MarkdownBody('.allMatches(code).length;
        final checkedBuilders = 'imageBuilder: buildMarkdownImage'
            .allMatches(code)
            .length;
        if (direct.hasMatch(code) || markdownBodies != checkedBuilders) {
          offenders.add(file.path);
        }
      }
    }

    expect(offenders, isEmpty);
  });
}
