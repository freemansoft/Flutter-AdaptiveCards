/// Converts a chart data point's `x` field to a plottable double.
///
/// Numbers pass through. ISO-8601 date/datetime strings become milliseconds so
/// time-series points plot in correct order and spacing. The milliseconds count
/// from the epoch as if the author's clock time were UTC, which keeps every day
/// the same length and lets [chartXValueToDate] return the date as written.
/// Anything unparseable yields `0.0`.
double parseChartXValue(dynamic raw) {
  if (raw is num) return raw.toDouble();
  final date = parseSpokenXValue(raw);
  if (date is! DateTime) return 0;
  return DateTime.utc(
    date.year,
    date.month,
    date.day,
    date.hour,
    date.minute,
    date.second,
    date.millisecond,
  ).millisecondsSinceEpoch.toDouble();
}

/// The date at a [plotted] position from [parseChartXValue].
DateTime chartXValueToDate(double plotted) =>
    DateTime.fromMillisecondsSinceEpoch(plotted.round(), isUtc: true);

/// Offset at the end of an ISO-8601 time, such as `Z` or `+02:00`.
final _utcOffset = RegExp(r'(:\d\d.*?)(?:[zZ]|[+-]\d\d(?::?\d\d)?)$');

/// The same `x` field as a value to announce: the number, the date, or the
/// author's text when it is neither.
///
/// A date keeps the clock time the author wrote. Converting it to another zone
/// could announce the day before.
Object? parseSpokenXValue(dynamic raw) {
  if (raw is! String) return raw;
  final clockTime = raw.replaceFirstMapped(_utcOffset, (match) => match[1]!);
  return DateTime.tryParse(clockTime) ?? raw;
}
