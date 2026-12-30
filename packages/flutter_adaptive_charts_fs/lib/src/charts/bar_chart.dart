import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_extend_fs.dart';
import 'package:flutter_adaptive_charts_fs/src/charts/chart_chrome.dart';
import 'package:flutter_adaptive_charts_fs/src/charts/chart_label.dart';
import 'package:flutter_adaptive_charts_fs/src/charts/chart_overlay_mixin.dart';
import 'package:flutter_adaptive_charts_fs/src/charts/chart_semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Layout variants supported by [AdaptiveBarChart] for Adaptive Card bar chart
/// types.
///
/// See also:
/// * https://adaptivecards.microsoft.com/?topic=Chart.HorizontalBar
/// * https://adaptivecards.microsoft.com/?topic=Chart.VerticalBar
/// * https://adaptivecards.microsoft.com/?topic=Chart.HorizontalBar.Stacked
/// * https://adaptivecards.microsoft.com/?topic=Chart.VerticalBar.Grouped
enum BarChartType {
  /// Vertical bar chart (`Chart.VerticalBar`).
  vertical,

  /// Grouped vertical bar chart (`Chart.VerticalBar.Grouped`).
  verticalGrouped,

  /// Horizontal bar chart (`Chart.HorizontalBar`).
  horizontal,

  /// Stacked horizontal bar chart (`Chart.HorizontalBar.Stacked`).
  horizontalStacked,
}

/// Space `SideTitleWidget` leaves between a label and the axis, plus rounding.
const _barNameSpace = 9.0;

BarChartAlignment _toFlChartAlignment(BarChartAlignmentToken token) {
  switch (token) {
    case BarChartAlignmentToken.spaceBetween:
      return BarChartAlignment.spaceBetween;
    case BarChartAlignmentToken.spaceEvenly:
      return BarChartAlignment.spaceEvenly;
    case BarChartAlignmentToken.start:
      return BarChartAlignment.start;
    case BarChartAlignmentToken.end:
      return BarChartAlignment.end;
    case BarChartAlignmentToken.spaceAround:
      return BarChartAlignment.spaceAround;
  }
}

/// Renders Adaptive Card bar chart elements using fl_chart.
///
/// Registered in the chart element dispatch table for types such as
/// `Chart.VerticalBar`, `Chart.HorizontalBar`, and grouped or stacked variants.
/// Uses [AdaptiveElementWidgetMixin] for element identity and is wrapped in
/// [SeparatorElement] for card layout and spacing.
class AdaptiveBarChart({
  @override required final Map<String, dynamic> adaptiveMap,

  /// The bar chart layout variant derived from the card element's `type`.
  required final BarChartType type,
}) extends ConsumerStatefulWidget with AdaptiveElementWidgetMixin {
  /// Creates a bar chart element from [adaptiveMap] with the given [type].
  this : super(key: generateAdaptiveWidgetKey(adaptiveMap)) {
    id = loadId(adaptiveMap);
  }

  @override
  late final String id;

  @override
  AdaptiveBarChartState createState() => AdaptiveBarChartState();
}

/// State for [AdaptiveBarChart]; parses JSON data and builds the fl_chart
/// widget.
class AdaptiveBarChartState extends ConsumerState<AdaptiveBarChart>
    with
        AdaptiveElementMixin,
        AdaptiveVisibilityMixin,
        ProviderScopeMixin,
        ChartOverlayMixin {
  /// Parsed bar groups passed to the underlying [BarChart].
  late List<BarChartGroupData> barGroups;

  /// Category labels displayed on the chart axis.
  late List<String> xLabels;

  /// Upper bound of the value axis after padding.
  late double maxY;

  /// Per-group display values for `showBarValues`.
  late List<String> barValueLabels;

  String? _chartTitle;
  String? _xAxisTitle;
  String? _yAxisTitle;
  bool _showBarValues = false;
  bool _showLegend = false;
  List<ChartLegendEntry> _legendEntries = [];

  /// Parsed data for the text alternative.
  List<ChartSeries> _series = [];

  @override
  void onResolvedChartChanged() {
    _parseData();
  }

  void _parseData() {
    final map = resolvedChartMap;
    final layout = styleResolver.resolveBarChartLayout();
    final colorSet = map['colorSet']?.toString();
    final palette = styleResolver.resolveChartPalette(colorSet: colorSet);

    _chartTitle = map['title']?.toString();
    _xAxisTitle = map['xAxisTitle']?.toString();
    _yAxisTitle = map['yAxisTitle']?.toString();
    _showBarValues = map['showBarValues'] as bool? ?? false;
    _showLegend = map['showLegend'] as bool? ?? false;
    _legendEntries = [];
    _series = [];

    final data = map['data'];
    barGroups = [];
    xLabels = [];
    barValueLabels = [];
    maxY = layout.emptyMaxY;
    if (data is! List) return;
    maxY = 0;

    final bool isStacked =
        widget.type == BarChartType.verticalGrouped && map['stacked'] == true;
    final bool isGrouped =
        widget.type == BarChartType.verticalGrouped &&
        (!map.containsKey('stacked') ||
            map['stacked'] == null ||
            map['stacked'] == false);

    if (widget.type == BarChartType.horizontalStacked) {
      _parseStackedBars(data, layout, palette);
    } else if (isStacked || isGrouped) {
      final Map<String, List<Map<String, dynamic>>> pivotData = {};

      int seriesIndex = 0;
      for (final series in data) {
        final List<dynamic>? points =
            series['data'] as List<dynamic>? ??
            series['values'] as List<dynamic>?;
        if (points == null) continue;

        final String seriesLegend =
            series['legend']?.toString() ?? 'Series ${seriesIndex + 1}';
        final Color defaultSeriesColor = palette[seriesIndex % palette.length];
        final Color seriesColor = styleResolver.resolveChartColor(
          series['color']?.toString(),
          fallback: defaultSeriesColor,
        );
        if (_showLegend) {
          _legendEntries.add(
            ChartLegendEntry(label: seriesLegend, color: seriesColor),
          );
        }

        final spokenSeries = _parseSeries(series, points);
        _series.add(spokenSeries);

        for (final (i, point) in points.indexed) {
          final spokenPoint = spokenSeries.points[i];
          final String x = spokenPoint.x?.toString() ?? 'Unknown';
          if (!pivotData.containsKey(x)) {
            pivotData[x] = [];
          }
          pivotData[x]!.add({
            'y': spokenPoint.value,
            'color': point['color'] ?? series['color'],
            'fallbackColor': seriesColor,
          });
        }
        seriesIndex++;
      }

      int xIndex = 0;
      pivotData.forEach((key, items) {
        xLabels.add(key);
        final List<BarChartRodData> rods = [];
        double groupDisplayValue = 0;

        if (isStacked) {
          final rod = _stackedRod([
            for (final item in items)
              (
                item['y'] as double,
                styleResolver.resolveChartColor(
                  item['color'] as String?,
                  fallback: item['fallbackColor'] as Color,
                ),
              ),
          ], layout);
          groupDisplayValue = rod.toY;
          if (rod.toY > maxY) maxY = rod.toY;
          rods.add(rod);
        } else {
          for (final item in items) {
            final double val = (item['y'] as num).toDouble();
            if (val > maxY) maxY = val;
            groupDisplayValue = val;
            final String? colorStr = item['color'] as String?;
            final Color fallback = item['fallbackColor'] as Color;
            final Color color = styleResolver.resolveChartColor(
              colorStr,
              fallback: fallback,
            );

            rods.add(
              BarChartRodData(
                toY: val,
                color: color,
                width: layout.barWidth,
                borderRadius: BorderRadius.circular(layout.barBorderRadius),
              ),
            );
          }
        }

        barValueLabels.add(groupDisplayValue.toStringAsFixed(0));
        barGroups.add(
          BarChartGroupData(
            x: xIndex,
            barRods: rods,
            barsSpace: layout.barsSpace,
          ),
        );
        xIndex++;
      });
    } else {
      final spokenPoints = <ChartPoint>[];
      _series.add(ChartSeries(points: spokenPoints));

      final Map<String, List<Map<String, dynamic>>> groupedData = {};
      for (final item in data) {
        final String x = item['x']?.toString() ?? 'Unknown';
        groupedData.putIfAbsent(x, () => []).add(item);
      }

      int xIndex = 0;
      groupedData.forEach((key, items) {
        xLabels.add(key);
        final List<BarChartRodData> rods = [];
        double groupMax = 0;

        for (final item in items) {
          final double val = (item['y'] as num? ?? 0).toDouble();
          spokenPoints.add(ChartPoint(x: item['x']?.toString(), value: val));
          if (val > maxY) maxY = val;
          if (val > groupMax) groupMax = val;
          final String? colorStr = item['color']?.toString();
          final Color fallback = palette[rods.length % palette.length];
          final Color color = styleResolver.resolveChartColor(
            colorStr,
            fallback: fallback,
          );

          rods.add(
            BarChartRodData(
              toY: val,
              color: color,
              width: layout.barWidth,
              borderRadius: BorderRadius.circular(layout.barBorderRadius),
            ),
          );
        }

        barValueLabels.add(groupMax.toStringAsFixed(0));
        barGroups.add(
          BarChartGroupData(
            x: xIndex,
            barRods: rods,
            barsSpace: layout.barsSpace,
          ),
        );
        xIndex++;
      });
    }

    if (maxY == 0) maxY = layout.emptyMaxY;
    maxY *= layout.maxYPaddingFactor;
  }

  bool get _isHorizontal =>
      widget.type == BarChartType.horizontal ||
      widget.type == BarChartType.horizontalStacked;

  /// Reads one series of a grouped or stacked chart, in the author's order.
  ChartSeries _parseSeries(dynamic series, List<dynamic> points) => ChartSeries(
    name: firstAuthoredText([
      series['legend']?.toString(),
      series['title']?.toString(),
    ]),
    points: [
      for (final point in points)
        ChartPoint(
          x: (point['legend'] ?? point['x'])?.toString(),
          value: ((point['value'] ?? point['y'] ?? 0) as num).toDouble(),
        ),
    ],
  );

  /// Parses `Chart.HorizontalBar.Stacked`, where each series is one bar and the
  /// `legend` of its points names the colored segments.
  ///
  /// `Chart.VerticalBar.Grouped` is the other way round: there a series is a
  /// color, and the `x` of its points names the bars.
  void _parseStackedBars(
    List<dynamic> data,
    BarChartLayout layout,
    List<Color> palette,
  ) {
    // Keyed by legend so that a segment has the same color in every bar. A
    // segment without a legend is identified by its position in the bar.
    final segmentColors = <Object, Color>{};

    for (final series in data) {
      final points = (series['data'] ?? series['values']) as List<dynamic>?;
      if (points == null) continue;
      final parsed = _parseSeries(series, points);
      _series.add(parsed);

      final segments = <(double, Color)>[];
      for (final (i, point) in parsed.points.indexed) {
        final legendColor = segmentColors.putIfAbsent(
          point.x ?? i,
          () => styleResolver.resolveChartColor(
            points[i]['color']?.toString(),
            fallback: palette[segmentColors.length % palette.length],
          ),
        );
        final color = styleResolver.resolveChartColor(
          points[i]['color']?.toString(),
          fallback: legendColor,
        );
        segments.add((point.value, color));
      }

      final rod = _stackedRod(segments, layout);
      if (rod.toY > maxY) maxY = rod.toY;
      xLabels.add(parsed.name ?? '');
      barValueLabels.add(rod.toY.toStringAsFixed(0));
      barGroups.add(
        BarChartGroupData(
          x: barGroups.length,
          barRods: [rod],
          barsSpace: layout.barsSpace,
        ),
      );
    }

    if (_showLegend) {
      _legendEntries = [
        for (final MapEntry(key: legend, value: color) in segmentColors.entries)
          if (legend is String) ChartLegendEntry(label: legend, color: color),
      ];
    }
  }

  /// One bar made of [segments] placed end to end.
  BarChartRodData _stackedRod(
    List<(double, Color)> segments,
    BarChartLayout layout,
  ) {
    final stackItems = <BarChartRodStackItem>[];
    double runningSum = 0;
    for (final (value, color) in segments) {
      stackItems.add(
        BarChartRodStackItem(runningSum, runningSum + value, color),
      );
      runningSum += value;
    }
    return BarChartRodData(
      toY: runningSum,
      rodStackItems: stackItems,
      width: layout.barWidth,
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(layout.stackedBarBorderRadius),
    );
  }

  /// Space for the bar names of a horizontal chart, which sit beside the bars.
  ///
  /// Capped at a third of [chartWidth] so that long names wrap instead of
  /// squeezing the bars out.
  double _barNameWidth(
    BuildContext context,
    BarChartLayout layout,
    double chartWidth,
  ) {
    final widest = measureWidestLabel(
      context,
      xLabels,
      TextStyle(fontSize: layout.categoryLabelFontSize),
    );
    return (widest.ceilToDouble() + _barNameSpace).clamp(
      math.min(layout.categoryAxisReservedSize, chartWidth / 3),
      chartWidth / 3,
    );
  }

  SideTitles _categorySideTitles(BarChartLayout layout, double reservedSize) {
    return SideTitles(
      showTitles: layout.showCategoryTitles,
      reservedSize: reservedSize,
      getTitlesWidget: (val, meta) {
        final int index = val.toInt();
        final String text = (index >= 0 && index < xLabels.length)
            ? xLabels[index]
            : '';
        return SideTitleWidget(
          meta: meta,
          child: Text(
            text,
            maxLines: _isHorizontal ? 2 : null,
            overflow: _isHorizontal ? TextOverflow.ellipsis : null,
            textAlign: _isHorizontal ? TextAlign.end : null,
            style: TextStyle(fontSize: layout.categoryLabelFontSize),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    listenForChartOverlayChanges();
    final layout = styleResolver.resolveBarChartLayout();
    return Visibility(
      visible: isVisible,
      child: SeparatorElement(
        adaptiveMap: adaptiveMap,
        child: ChartChrome(
          title: _chartTitle,
          semanticsLabel: describeChart(
            format: ChartValueFormatter.of(context),
            title: _chartTitle,
            xAxisTitle: _xAxisTitle,
            yAxisTitle: _yAxisTitle,
            series: _series,
          ),
          legendEntries: _showLegend ? _legendEntries : const [],
          chart: SizedBox(
            height: layout.height,
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  _buildChart(context, layout, constraints.maxWidth),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChart(
    BuildContext context,
    BarChartLayout layout,
    double chartWidth,
  ) {
    const valueAxis = SideTitles(
      showTitles: true,
      reservedSize: 28,
    );

    final topValueAxis = SideTitles(
      showTitles: _showBarValues,
      reservedSize: _showBarValues ? 20 : 0,
      getTitlesWidget: (val, meta) {
        final index = val.toInt();
        if (index < 0 || index >= barValueLabels.length) {
          return const SizedBox.shrink();
        }
        return SideTitleWidget(
          meta: meta,
          child: Text(
            barValueLabels[index],
            style: TextStyle(fontSize: layout.categoryLabelFontSize),
          ),
        );
      },
    );

    Widget axisName(String? name) {
      if (name == null || name.isEmpty) return const SizedBox.shrink();
      return Text(name, style: Theme.of(context).textTheme.labelSmall);
    }

    final categoryTitles = AxisTitles(
      sideTitles: _categorySideTitles(
        layout,
        _isHorizontal
            ? _barNameWidth(context, layout, chartWidth)
            : layout.categoryAxisReservedSize,
      ),
      axisNameWidget: axisName(_xAxisTitle),
      axisNameSize: 24,
    );
    final valueTitles = AxisTitles(
      sideTitles: valueAxis,
      axisNameWidget: axisName(_yAxisTitle),
      axisNameSize: 24,
    );

    final barValueTitles = AxisTitles(sideTitles: topValueAxis);

    // A horizontal chart is a vertical one turned clockwise, axes included: its
    // bottom ends up on the left and its right at the bottom.
    return BarChart(
      BarChartData(
        barGroups: barGroups,
        maxY: maxY,
        alignment: _toFlChartAlignment(layout.alignment),
        titlesData: _isHorizontal
            ? FlTitlesData(
                topTitles: barValueTitles,
                bottomTitles: categoryTitles,
                leftTitles: const AxisTitles(),
                rightTitles: valueTitles,
              )
            : FlTitlesData(
                topTitles: barValueTitles,
                bottomTitles: categoryTitles,
                leftTitles: valueTitles,
              ),
        rotationQuarterTurns: _isHorizontal ? 1 : 0,
      ),
    );
  }
}
