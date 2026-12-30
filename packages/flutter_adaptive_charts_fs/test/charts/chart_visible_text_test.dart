import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

Map<String, dynamic> _cardMap(Map<String, dynamic> chart) => {
  'type': 'AdaptiveCard',
  'version': '1.6',
  'body': [
    {'id': 'demoChart', ...chart},
  ],
};

Future<void> _pump(WidgetTester tester, Map<String, dynamic> chart) async {
  configureTestView(size: const Size(500, 800));
  await tester.pumpWidget(
    getChartTestWidgetFromMap(map: _cardMap(chart), title: 'harness'),
  );
  await tester.pumpAndSettle();
}

Map<String, dynamic> _stacked({bool withColors = true}) => {
  'type': 'Chart.HorizontalBar.Stacked',
  'showLegend': true,
  'data': [
    for (final (title, values) in [
      ('Outlook', [24, 27, 18]),
      ('Teams', [9, 100, 22]),
    ])
      {
        'title': title,
        'data': [
          for (final (i, color) in ['#00FF00', '#FFAA00', '#FF0000'].indexed)
            {
              'legend': '2023-05-0${i + 1}',
              'value': values[i],
              if (withColors) 'color': color,
            },
        ],
      },
  ],
};

Map<String, dynamic> _line(List<Object> xValues) => {
  'type': 'Chart.Line',
  'data': [
    for (final (i, x) in xValues.indexed) {'x': x, 'y': 100 + i},
  ],
};

BarChartData _bars(WidgetTester tester) =>
    tester.widget<BarChart>(find.byType(BarChart)).data;

/// Text drawn below the plot of a line chart, from left to right.
List<String> _bottomLabels(WidgetTester tester) => [
  for (final element in _bottomTexts(tester)) (element.widget as Text).data!,
];

List<Element> _bottomTexts(WidgetTester tester) {
  final chart = tester.getRect(find.byType(LineChart));
  final texts = find
      .descendant(of: find.byType(LineChart), matching: find.byType(Text))
      .evaluate()
      .where((element) => _rectOf(element).center.dy > chart.bottom - 32)
      .where((element) => (element.widget as Text).data!.isNotEmpty)
      .toList();
  return texts..sort((a, b) => _rectOf(a).left.compareTo(_rectOf(b).left));
}

Rect _rectOf(Element element) {
  final box = element.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Asserts that [labels] sit left of the plot, one per bar from top to bottom.
void _expectBesideBars(WidgetTester tester, List<String> labels) {
  final chart = tester.getRect(find.byType(BarChart));
  final centers = [
    for (final label in labels) tester.getCenter(find.text(label)),
  ];
  for (final center in centers) {
    expect(center.dx, lessThan(chart.left + chart.width / 3));
  }
  final gaps = [
    for (var i = 1; i < centers.length; i++) centers[i].dy - centers[i - 1].dy,
  ];
  expect(gaps, everyElement(greaterThan(20)));
}

void main() {
  group('Chart.HorizontalBar.Stacked', () {
    testWidgets('draws one bar per title with a segment per legend', (
      tester,
    ) async {
      await _pump(tester, _stacked());

      final segments = [
        for (final group in _bars(tester).barGroups)
          [
            for (final item in group.barRods.single.rodStackItems)
              (item.toY - item.fromY, item.color),
          ],
      ];
      const green = Color(0xFF00FF00);
      const amber = Color(0xFFFFAA00);
      const red = Color(0xFFFF0000);
      expect(segments, [
        [(24.0, green), (27.0, amber), (18.0, red)],
        [(9.0, green), (100.0, amber), (22.0, red)],
      ]);
      _expectBesideBars(tester, ['Outlook', 'Teams']);
    });

    testWidgets('legend names the segments, not the series', (tester) async {
      await _pump(tester, _stacked());

      for (final date in ['2023-05-01', '2023-05-02', '2023-05-03']) {
        expect(find.text(date), findsOneWidget);
      }
      expect(find.textContaining('Series'), findsNothing);
    });

    testWidgets('a legend without colors gets one palette color everywhere', (
      tester,
    ) async {
      await _pump(tester, _stacked(withColors: false));

      final colors = [
        for (final group in _bars(tester).barGroups)
          [for (final i in group.barRods.single.rodStackItems) i.color],
      ];
      expect(colors.first.toSet(), hasLength(3));
      expect(colors.last, colors.first);
    });

    testWidgets('unnamed bars and segments get no invented text', (
      tester,
    ) async {
      await _pump(tester, {
        'type': 'Chart.HorizontalBar.Stacked',
        'showLegend': true,
        'data': [
          {
            'data': [
              {'value': 4},
              {'legend': 'Tue', 'value': 5},
            ],
          },
        ],
      });

      expect(find.text('Tue'), findsOneWidget);
      expect(find.text('Unknown'), findsNothing);
      expect(find.textContaining('Series'), findsNothing);
      final rod = _bars(tester).barGroups.single.barRods.single;
      expect(rod.rodStackItems.map((i) => i.toY), [4, 9]);
      expect(
        rod.rodStackItems.first.color,
        isNot(rod.rodStackItems.last.color),
      );
    });
  });

  testWidgets('Chart.HorizontalBar names every bar and both axes', (
    tester,
  ) async {
    await _pump(tester, {
      'type': 'Chart.HorizontalBar',
      'xAxisTitle': 'Fruit',
      'yAxisTitle': 'Sales',
      'data': [
        {'x': 'Category A', 'y': 100},
        {'x': 'Category B', 'y': 250},
        {'x': 'Category C', 'y': 150},
      ],
    });

    _expectBesideBars(tester, ['Category A', 'Category B', 'Category C']);
    // One line each: a name must not be broken to fit a fixed width.
    expect(tester.getSize(find.text('Category A')).height, lessThan(20));

    final chart = tester.getRect(find.byType(BarChart));
    expect(tester.getCenter(find.text('Fruit')).dx, lessThan(chart.left + 40));
    expect(
      tester.getCenter(find.text('Sales')).dy,
      greaterThan(chart.bottom - 40),
    );
    expect(find.text('1'), findsNothing);
  });

  testWidgets('a long bar name leaves most of the width to the bars', (
    tester,
  ) async {
    final name = 'A very long category name ' * 8;
    await _pump(tester, {
      'type': 'Chart.HorizontalBar',
      'data': [
        {'x': name, 'y': 100},
      ],
    });

    final chart = tester.getRect(find.byType(BarChart));
    expect(
      tester.getRect(find.text(name)).right,
      lessThan(chart.left + chart.width / 2),
    );
  });

  group('Chart.Line date ticks', () {
    testWidgets('daily points get one formatted date per day', (tester) async {
      await _pump(
        tester,
        _line(['2023-05-01', '2023-05-02', '2023-05-03', '2023-05-04']),
      );

      expect(_bottomLabels(tester), [
        'May 1, 2023',
        'May 2, 2023',
        'May 3, 2023',
        'May 4, 2023',
      ]);
    });

    testWidgets('labels do not repeat or overlap', (tester) async {
      final spans = <String, List<String>>{
        'two days': ['2023-05-01', '2023-05-02'],
        'a month': [
          for (var day = 10; day < 31; day++) '2023-05-$day',
        ],
        'across a clock change': ['2023-02-20', '2023-04-20', '2023-11-20'],
        'years': ['2001-01-01', '2023-05-04'],
        'hours': ['2023-05-01T09:15:00Z', '2023-05-01T21:45:00Z'],
        'one point': ['2023-05-01'],
      };
      for (final MapEntry(key: name, value: dates) in spans.entries) {
        await tester.pumpWidget(const SizedBox.shrink());
        await _pump(tester, _line(dates));

        final labels = _bottomLabels(tester);
        expect(labels, isNotEmpty, reason: name);
        expect(labels.toSet(), hasLength(labels.length), reason: name);
        expect(labels.join(), isNot(contains('16')), reason: name);

        final chart = tester.getRect(find.byType(LineChart));
        final rects = _bottomTexts(tester).map(_rectOf).toList();
        expect(rects.last.right, lessThanOrEqualTo(chart.right), reason: name);
        for (var i = 1; i < rects.length; i++) {
          expect(rects[i].left, greaterThan(rects[i - 1].right), reason: name);
        }
      }
    });

    testWidgets('a UTC midnight shows the day the author wrote', (
      tester,
    ) async {
      await _pump(
        tester,
        _line(['2023-05-01T00:00:00Z', '2023-05-02T00:00:00Z']),
      );

      expect(_bottomLabels(tester), ['May 1, 2023', 'May 2, 2023']);
    });

    testWidgets('dates follow the app locale', (tester) async {
      configureTestView(size: const Size(500, 800));
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: const [Locale('de')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: AdaptiveCardsCanvas.map(
              content: _cardMap(_line(['2023-05-01', '2023-05-02'])),
              hostConfigs: HostConfigs(),
              showDebugJson: false,
              cardTypeRegistry: chartCardTypeRegistry,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_bottomLabels(tester), ['1. Mai 2023', '2. Mai 2023']);
    });

    testWidgets('numbers keep number labels', (tester) async {
      await _pump(tester, _line([2021, 2022, 2023]));

      expect(_bottomLabels(tester), containsAll(['2021', '2022', '2023']));
    });
  });
}
