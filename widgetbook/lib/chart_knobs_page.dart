// Host-only demo: rebuilds card JSON from story args to patch chart properties.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_workspace/widgetbook_card_registry.dart';

/// `colorSet` values offered by the chart knobs stories; `default` removes the
/// property.
const chartColorSetOptions = <String>[
  'default',
  'categorical',
  'sequential',
  'diverging',
];

/// `valueFormat` values offered for `Chart.Gauge`.
const chartValueFormatOptions = <String>['Percentage', 'Fraction'];

/// Widgetbook page that deep-clones base card JSON and patches every chart
/// element from story args.
///
/// Each override is nullable: `null` keeps the sample's own value, so the
/// first render matches the JSON. Which overrides apply depends on the chart
/// type (axis titles on bar/line, gauge fields on `Chart.Gauge`).
class const ChartKnobsPage({
  /// Asset path to the Adaptive Card JSON (Widgetbook bundle path).
  required final String assetPath,
  super.key,

  /// Chart `title`; an empty string removes it.
  final String? title,

  /// `xAxisTitle` (bar and line charts).
  final String? xAxisTitle,

  /// `yAxisTitle` (bar and line charts).
  final String? yAxisTitle,

  /// Gauge `subLabel`.
  final String? subLabel,

  /// `showBarValues` (bar charts).
  final bool? showBarValues,

  /// `showLegend`.
  final bool? showLegend,

  /// Gauge `showMinMax`.
  final bool? showMinMax,

  /// `colorSet`, one of [chartColorSetOptions].
  final String? colorSet,

  /// Value of the first data point (bar, line, pie, donut).
  final double? sampleValue,

  /// Gauge `min`.
  final double? gaugeMin,

  /// Gauge `max`.
  final double? gaugeMax,

  /// Gauge `value`.
  final double? gaugeValue,

  /// Gauge `valueFormat`, one of [chartValueFormatOptions].
  final String? valueFormat,
}) extends StatefulWidget {
  /// Creates a chart knobs page for the sample at [assetPath].
  this;

  @override
  State<ChartKnobsPage> createState() => _ChartKnobsPageState();
}

class _ChartKnobsPageState extends State<ChartKnobsPage> {
  final GlobalKey<RawAdaptiveCardState> _cardKey = GlobalKey();

  Map<String, dynamic>? _baseCardMap;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCard());
  }

  Future<void> _loadCard() async {
    final json = await rootBundle.loadString(widget.assetPath);
    final map = jsonDecode(json) as Map<String, dynamic>;
    if (!mounted) {
      return;
    }
    setState(() => _baseCardMap = map);
  }

  List<Map<String, dynamic>> _findCharts(Map<String, dynamic> root) {
    final charts = <Map<String, dynamic>>[];
    _collectCharts(root, charts);
    return charts;
  }

  void _collectCharts(Object? node, List<Map<String, dynamic>> charts) {
    if (node is Map<String, dynamic>) {
      final type = node['type']?.toString();
      if (type != null && type.startsWith('Chart.')) {
        charts.add(node);
      }
      for (final value in node.values) {
        _collectCharts(value, charts);
      }
    } else if (node is List) {
      for (final item in node) {
        _collectCharts(item, charts);
      }
    }
  }

  bool _isBarChartType(String type) => type.contains('Bar');

  bool _hasSampleValue(String type) =>
      _isBarChartType(type) ||
      const {'Chart.Line', 'Chart.Pie', 'Chart.Donut'}.contains(type);

  Map<String, dynamic> _cloneAndPatchCharts() {
    final patched =
        jsonDecode(jsonEncode(_baseCardMap)) as Map<String, dynamic>;
    for (final chart in _findCharts(patched)) {
      _patchCommon(chart);
      final type = chart['type']?.toString() ?? '';
      if (_isBarChartType(type) || type == 'Chart.Line') {
        _patchAxes(chart, isBar: _isBarChartType(type));
      } else if (type == 'Chart.Gauge') {
        _patchGauge(chart);
      }
      final sampleValue = widget.sampleValue;
      if (sampleValue != null && _hasSampleValue(type)) {
        _patchSampleValue(chart, sampleValue);
      }
    }
    return patched;
  }

  void _patchCommon(Map<String, dynamic> chart) {
    final title = widget.title;
    if (title != null) {
      title.isEmpty ? chart.remove('title') : chart['title'] = title;
    }
    final colorSet = widget.colorSet;
    if (colorSet != null) {
      colorSet == 'default'
          ? chart.remove('colorSet')
          : chart['colorSet'] = colorSet;
    }
    _putIfSet(chart, 'showLegend', widget.showLegend);
  }

  void _patchAxes(Map<String, dynamic> chart, {required bool isBar}) {
    _putIfSet(chart, 'xAxisTitle', widget.xAxisTitle);
    _putIfSet(chart, 'yAxisTitle', widget.yAxisTitle);
    if (isBar) _putIfSet(chart, 'showBarValues', widget.showBarValues);
  }

  void _patchGauge(Map<String, dynamic> chart) {
    _putIfSet(chart, 'subLabel', widget.subLabel);
    _putIfSet(chart, 'min', widget.gaugeMin);
    _putIfSet(chart, 'max', widget.gaugeMax);
    _putIfSet(chart, 'value', widget.gaugeValue);
    _putIfSet(chart, 'valueFormat', widget.valueFormat);
    _putIfSet(chart, 'showMinMax', widget.showMinMax);
  }

  void _putIfSet(Map<String, dynamic> chart, String key, Object? value) {
    if (value != null) chart[key] = value;
  }

  void _patchSampleValue(Map<String, dynamic> chart, double sampleValue) {
    final data = chart['data'];
    if (data is! List || data.isEmpty) {
      return;
    }

    final first = data.first;
    if (first is! Map) {
      return;
    }

    if (first.containsKey('y')) {
      first['y'] = sampleValue;
      return;
    }
    if (first.containsKey('value')) {
      first['value'] = sampleValue;
      return;
    }

    final values = first['values'];
    if (values is List && values.isNotEmpty) {
      final v0 = values.first;
      if (v0 is Map && v0.containsKey('y')) {
        v0['y'] = sampleValue;
      }
      return;
    }

    final nested = first['data'];
    if (nested is List && nested.isNotEmpty) {
      final d0 = nested.first;
      if (d0 is Map && d0.containsKey('value')) {
        d0['value'] = sampleValue;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_baseCardMap == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SelectionArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: RawAdaptiveCard.fromMap(
          key: _cardKey,
          map: _cloneAndPatchCharts(),
          cardTypeRegistry: widgetbookCardTypeRegistry,
          hostConfigs: HostConfigs(),
          showDebugJson: true,
        ),
      ),
    );
  }
}
