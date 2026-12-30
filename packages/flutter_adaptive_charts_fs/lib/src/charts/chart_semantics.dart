import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_extend_fs.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Most points a chart reads out in full.
///
/// 24 covers two series of monthly values. Past that a listener cannot hold
/// the values, so each series is cut to its ends and extremes.
const maxSpokenChartPoints = 24;

/// One data point of a chart's text alternative.
///
/// Use one for every value a chart draws, recorded while parsing the resolved
/// element so that overlay changes are described too. Pass [x] unformatted:
/// its type decides how [ChartValueFormatter.position] announces it.
class const ChartPoint({
  /// Position or category: an author's string, or a number or [DateTime] that
  /// the chart plots on a scale. Null when the author gave none.
  required final Object? x,

  /// Plotted value.
  required final double value,
}) {
  /// Creates a point at [x] with [value].
  this;
}

/// A run of points announced together under the author's series name.
///
/// Use one per line, bar series or stack when passing data to [describeChart].
/// A chart without series, such as a pie or a simple bar chart, uses a single
/// unnamed one. A gauge has one reading rather than points, so it builds its
/// description with [joinChartLines] instead.
class const ChartSeries({
  /// Points in the order the chart draws them.
  required final List<ChartPoint> points,

  /// Author's series name. Leave null when there is none; a name the library
  /// made up must not be spoken.
  final String? name,
}) {
  /// Creates a series of [points] with an optional [name].
  this;
}

/// Formats chart values for the locale the card is shown in.
///
/// Use this for every number, percentage or date in a chart's text
/// alternative, rather than `toString` or a bare `NumberFormat` or
/// `DateFormat`. Create it in `build` with [ChartValueFormatter.of] and do not
/// store it, so that a locale change reaches the description.
class ChartValueFormatter._({
  required final String? _locale,
  required final MaterialLocalizations? _localizations,
}) {
  /// Reads the locale from [context], so call it from `build`.
  factory of(BuildContext context) => ChartValueFormatter._(
    locale: Localizations.maybeLocaleOf(context)?.toString(),
    localizations: Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    ),
  );

  /// A data value, such as `1,292.5`.
  String number(double value) {
    final format = _numberFormat();
    // The default of three decimals would announce 0.0004 as 0.
    if (value.abs() < 1) format.maximumSignificantDigits = 3;
    return format.format(value);
  }

  /// A fraction of one as a percentage, such as `75%`.
  String percent(double fraction) =>
      NumberFormat.percentPattern(_verifiedLocale).format(fraction);

  /// A [ChartPoint.x]: strings are the author's and stay verbatim.
  String? position(Object? x) => switch (x) {
    // Axis numbers are often years, so they take no grouping separator.
    final num number => (_numberFormat()..turnOffGrouping()).format(number),
    final DateTime date => _date(date),
    _ => firstAuthoredText([x?.toString()]),
  };

  NumberFormat _numberFormat() => NumberFormat.decimalPattern(_verifiedLocale);

  /// `NumberFormat` throws for a locale it has no data for.
  String? get _verifiedLocale => Intl.verifiedLocale(
    _locale,
    NumberFormat.localeExists,
    onFailure: (_) => 'en_US',
  );

  /// Goes through [MaterialLocalizations] because `DateFormat` throws until the
  /// host has loaded date data for the locale.
  String _date(DateTime date) {
    final localizations = _localizations;
    if (localizations == null) return date.toIso8601String();
    final day = localizations.formatShortDate(date);
    if (date.hour == 0 && date.minute == 0) return day;
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date));
    return '$day $time';
  }
}

/// Text alternative for a chart of [series], or null when there is nothing to
/// describe.
///
/// Holds only the author's text and formatted values, as lists rather than
/// sentences, so it needs no translation.
String? describeChart({
  required ChartValueFormatter format,
  required List<ChartSeries> series,
  String? title,
  String? xAxisTitle,
  String? yAxisTitle,
}) {
  final pointCount = series.fold(0, (sum, s) => sum + s.points.length);
  final isLong = pointCount > maxSpokenChartPoints;
  return joinChartLines([
    title,
    _joinAuthored([xAxisTitle, yAxisTitle], ': '),
    for (final s in series) ...[
      s.name,
      (isLong ? _notablePoints(s.points) : s.points)
          .map((point) => _describePoint(point, format))
          .join(', '),
    ],
  ]);
}

/// Joins the non-empty [lines], or returns null when there are none.
String? joinChartLines(Iterable<String?> lines) => _joinAuthored(lines, '\n');

String? _joinAuthored(Iterable<String?> texts, String separator) =>
    firstAuthoredText([
      texts.nonNulls.where((text) => text.isNotEmpty).join(separator),
    ]);

/// A null [point] stands for points left out.
String _describePoint(ChartPoint? point, ChartValueFormatter format) {
  if (point == null) return '…';
  final value = format.number(point.value);
  final position = format.position(point.x);
  return position == null ? value : '$position: $value';
}

/// First, lowest, highest and last of [points] in chart order, with a null
/// wherever points were left out between them.
List<ChartPoint?> _notablePoints(List<ChartPoint> points) {
  if (points.isEmpty) return const [];
  var lowest = 0;
  var highest = 0;
  for (var i = 1; i < points.length; i++) {
    if (points[i].value < points[lowest].value) lowest = i;
    if (points[i].value > points[highest].value) highest = i;
  }
  final kept = {0, lowest, highest, points.length - 1}.toList()..sort();
  return [
    for (final (i, index) in kept.indexed) ...[
      if (i > 0 && index > kept[i - 1] + 1) null,
      points[index],
    ],
  ];
}

/// Announces a whole chart as one image named [label].
///
/// Use this once around each chart, outside its title and legend. Charts laid
/// out with `ChartChrome` already have it; wrap a chart directly only when it
/// brings its own layout, as the gauge does. Do not put interactive widgets in
/// [child], because assistive technology could not reach them.
///
/// Everything inside [child] is hidden from assistive technology: axis ticks
/// would be read as unrelated numbers, and the visible title and legend are
/// already part of [label]. Without a [label] the chart adds no node.
class const ChartSemantics({
  /// Text alternative, usually from [describeChart].
  required final String? label,

  /// The chart with its title and legend.
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  /// Wraps [child] in a single image node named [label].
  this;

  @override
  Widget build(BuildContext context) {
    if (label == null) return ExcludeSemantics(child: child);
    return Semantics(
      container: true,
      image: true,
      label: label,
      excludeSemantics: true,
      child: child,
    );
  }
}
