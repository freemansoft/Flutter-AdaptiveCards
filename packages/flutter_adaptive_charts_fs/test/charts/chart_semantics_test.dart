import 'package:flutter/semantics.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:flutter_adaptive_charts_fs/flutter_adaptive_charts_fs.dart';
import 'package:flutter_adaptive_charts_fs/src/charts/chart_semantics.dart';
import 'package:flutter_adaptive_charts_fs/src/charts/chart_x_value.dart';
import 'package:flutter_adaptive_charts_fs/src/charts/gauge_painter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/test_utils.dart';

const _harnessTitle = 'harness';

Widget _card(Map<String, dynamic> chart) => getChartTestWidgetFromMap(
  map: {
    'type': 'AdaptiveCard',
    'version': '1.6',
    'body': [
      {'id': 'demoChart', ...chart},
    ],
  },
  title: _harnessTitle,
);

/// Every node the chart contributes, in traversal order, so an extra or
/// duplicated announcement fails the test as well as a missing one.
List<SemanticsData> _announced(WidgetTester tester) {
  final nodes = <SemanticsData>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    final isNamed = data.label.isNotEmpty && data.label != _harnessTitle;
    if (isNamed || data.flagsCollection.isImage) nodes.add(data);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(Scaffold).first));
  return nodes;
}

List<String> _labels(WidgetTester tester) =>
    _announced(tester).map((node) => node.label).toList();

Future<void> _pump(WidgetTester tester, Widget widget) async {
  // A card keeps its state across a re-pump, so drop the previous one.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
}

/// Runs [body] with a formatter for the default (`en`) app locale.
Future<void> _withFormat(
  WidgetTester tester,
  void Function(ChartValueFormatter format) body,
) async {
  late ChartValueFormatter format;
  await _pump(
    tester,
    MaterialApp(
      home: Builder(
        builder: (context) {
          format = ChartValueFormatter.of(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  body(format);
}

const List<Map<String, Object>> _barData = [
  {'x': 'Pear', 'y': 59},
  {'x': 'Banana', 'y': 1292.5},
];

const List<Map<String, Object>> _groupedData = [
  {
    'legend': 'Outlook',
    'values': [
      {'x': 'Mon', 'y': 24},
      {'x': 'Tue', 'y': 27},
    ],
  },
  {
    'legend': 'Teams',
    'values': [
      {'x': 'Mon', 'y': 9},
      {'x': 'Tue', 'y': 100},
    ],
  },
];

const List<Map<String, Object>> _slices = [
  {'title': 'Cat A', 'value': 30},
  {'legend': 'Cat B', 'value': 70},
];

const Map<String, Object> _gauge = {
  'type': 'Chart.Gauge',
  'title': 'Performance',
  'subLabel': 'Q1 target',
  'value': 75,
  'segments': [
    {'value': 50, 'legend': 'Below target'},
    {'value': 50, 'legend': 'On target'},
  ],
};

void main() {
  group('each chart type is announced as one image with its data', () {
    final cases = <String, (Map<String, dynamic>, String)>{
      for (final type in ['Chart.VerticalBar', 'Chart.HorizontalBar'])
        type: (
          {
            'title': 'Fruit',
            'xAxisTitle': 'Kind',
            'yAxisTitle': 'Sales',
            'showBarValues': true,
            'data': _barData,
          },
          'Fruit\nKind: Sales\nPear: 59, Banana: 1,292.5',
        ),
      for (final type in [
        'Chart.VerticalBar.Grouped',
        'Chart.HorizontalBar.Stacked',
      ])
        type: (
          {'title': 'Usage', 'showLegend': true, 'data': _groupedData},
          'Usage\n'
              'Outlook\nMon: 24, Tue: 27\n'
              'Teams\nMon: 9, Tue: 100',
        ),
      for (final type in ['Chart.Pie', 'Chart.Donut'])
        type: (
          {'title': 'Share', 'showLegend': true, 'data': _slices},
          'Share\nCat A: 30, Cat B: 70',
        ),
      'Chart.Line': (
        {
          'title': 'Trend',
          'showLegend': true,
          'data': [
            {'x': '2026-01-06', 'y': 12, 'series': 'Visits'},
            {'x': '2026-01-05', 'y': 10, 'series': 'Visits'},
            {'x': '2026-01-05', 'y': 3, 'series': 'Orders'},
          ],
        },
        'Trend\n'
            'Visits\nJan 5, 2026: 10, Jan 6, 2026: 12\n'
            'Orders\nJan 5, 2026: 3',
      ),
      'Chart.Gauge': (
        {..._gauge, 'showLegend': true},
        'Performance\n75%, On target\nQ1 target',
      ),
    };

    test('covers every registered chart type', () {
      expect(
        cases.keys,
        unorderedEquals(CardChartsRegistry.additionalChartElements.keys),
      );
    });

    cases.forEach((type, data) {
      final (chart, expected) = data;
      testWidgets(type, (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _card({'type': type, ...chart}));

        expect(_labels(tester), [expected]);
        expect(_announced(tester).single.flagsCollection.isImage, isTrue);
        handle.dispose();
      });
    });
  });

  testWidgets('title, legend and axis text stay visible', (tester) async {
    await _pump(
      tester,
      _card({
        'type': 'Chart.VerticalBar.Grouped',
        'title': 'Usage',
        'xAxisTitle': 'Day',
        'showLegend': true,
        'data': _groupedData,
      }),
    );

    for (final text in ['Usage', 'Day', 'Outlook', 'Teams', 'Mon']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('overlay changes update the description', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _card({
        'type': 'Chart.VerticalBar',
        'title': 'Fruit',
        'data': _barData,
      }),
    );

    tester.state<RawAdaptiveCardState>(find.byType(RawAdaptiveCard))
      ..setChartData('demoChart', [
        {'x': 'Kiwi', 'y': 7},
      ])
      ..patchChartProperties('demoChart', {'title': 'Fruit today'});
    await tester.pumpAndSettle();

    expect(_labels(tester), ['Fruit today\nKiwi: 7']);
    handle.dispose();
  });

  testWidgets('a gauge value overlay moves to the matching segment', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, _card(_gauge));

    tester
        .state<RawAdaptiveCardState>(find.byType(RawAdaptiveCard))
        .patchChartProperties('demoChart', {
          'value': 20,
          'valueFormat': 'Fraction',
        });
    await tester.pumpAndSettle();

    expect(_labels(tester), ['Performance\n20/100, Below target\nQ1 target']);
    handle.dispose();
  });

  testWidgets('names the library invents are not spoken', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _card({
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
      }),
    );
    expect(_labels(tester), ['4, Tue: 5']);

    await _pump(
      tester,
      _card({
        'type': 'Chart.Line',
        'showLegend': true,
        'data': [
          {'x': 2025, 'y': 1},
          {'x': 2026, 'y': 2},
        ],
      }),
    );
    expect(_labels(tester), ['2025: 1, 2026: 2']);
    handle.dispose();
  });

  testWidgets('a chart with nothing to describe adds no node', (tester) async {
    final handle = tester.ensureSemantics();
    for (final type in ['Chart.VerticalBar', 'Chart.Line', 'Chart.Pie']) {
      await _pump(tester, _card({'type': type}));
      expect(_announced(tester), isEmpty, reason: type);
    }
    handle.dispose();
  });

  testWidgets('a long series is cut to its ends and extremes', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      _card({
        'type': 'Chart.Line',
        'title': 'Load',
        'data': [
          for (var x = 1; x <= 60; x++)
            {'x': x, 'y': x == 20 ? 2 : (x == 40 ? 99 : 50)},
        ],
      }),
    );

    expect(_labels(tester), ['Load\n1: 50, …, 20: 2, …, 40: 99, …, 60: 50']);
    handle.dispose();
  });

  testWidgets('values and dates follow the app locale', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      MaterialApp(
        locale: const Locale('de'),
        supportedLocales: const [Locale('de')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: AdaptiveCardsCanvas.map(
            content: const {
              'type': 'AdaptiveCard',
              'version': '1.6',
              'body': [
                {
                  'type': 'Chart.Line',
                  'data': [
                    {'x': '2026-05-04', 'y': 1234.5},
                  ],
                },
              ],
            },
            hostConfigs: HostConfigs(),
            showDebugJson: false,
            cardTypeRegistry: chartCardTypeRegistry,
          ),
        ),
      ),
    );

    expect(_labels(tester), ['4. Mai 2026: 1.234,5']);
    handle.dispose();
  });

  testWidgets('small, whole and dated values keep their meaning', (
    tester,
  ) async {
    await _withFormat(tester, (format) {
      expect(format.number(0.0004), '0.0004');
      expect(format.number(0.1 + 0.2), '0.3');
      expect(format.number(0), '0');
      expect(format.number(-1200), '-1,200');
      expect(format.position('2,026 units'), '2,026 units');
      expect(format.position(''), isNull);
      expect(
        format.position(DateTime(2026, 6, 17, 14, 30)),
        'Jun 17, 2026 2:30 PM',
      );
    });
  });

  testWidgets('the point limit counts the whole chart', (tester) async {
    ChartSeries series(String name, int length) => ChartSeries(
      name: name,
      points: [
        for (var i = 1; i <= length; i++)
          ChartPoint(x: '$name$i', value: i.toDouble()),
      ],
    );

    await _withFormat(tester, (format) {
      String? describe(List<ChartSeries> all) =>
          describeChart(format: format, series: all);

      expect(
        describe([series('a', 12), series('b', 12)]),
        isNot(contains('…')),
      );
      expect(
        describe([series('a', 23), series('b', 2)]),
        'a\na1: 1, …, a23: 23\nb\nb1: 1, b2: 2',
      );
    });
  });

  test('a spoken x keeps the date and time the author wrote', () {
    final midnight = DateTime(2026, 6, 17);
    expect(parseSpokenXValue('2026-06-17'), midnight);
    expect(parseSpokenXValue('2026-06-17T00:00:00Z'), midnight);
    expect(parseSpokenXValue('2026-06-17T00:00:00.000+02:00'), midnight);
    expect(parseSpokenXValue('2026-06-17T00:00-0500'), midnight);
    expect(parseSpokenXValue('Week 3'), 'Week 3');
    expect(parseSpokenXValue(3), 3);
    expect(parseSpokenXValue(null), isNull);
  });

  test('gaugeSegmentAt finds the segment under the needle', () {
    GaugeSegment segment(String legend, double size) =>
        GaugeSegment(color: Colors.red, size: size, legend: legend);
    final segments = [
      segment('low', 1),
      segment('empty', 0),
      segment('mid', 2),
      segment('high', 1),
    ];

    expect(gaugeSegmentAt(segments, 0)?.legend, 'low');
    expect(gaugeSegmentAt(segments, 0.25)?.legend, 'mid');
    expect(gaugeSegmentAt(segments, 0.75)?.legend, 'high');
    expect(gaugeSegmentAt(segments, 1)?.legend, 'high');
    expect(gaugeSegmentAt(const [], 0.5), isNull);
  });
}
