/// Converts a chart data point's `x` field to a plottable double.
///
/// Numbers pass through. ISO-8601 date/datetime strings are converted to
/// epoch milliseconds so time-series points plot in correct order and spacing.
/// Anything unparseable yields `0.0`.
double parseChartXValue(dynamic raw) {
  if (raw is num) return raw.toDouble();
  if (raw is String) {
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed.millisecondsSinceEpoch.toDouble();
  }
  return 0;
}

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
