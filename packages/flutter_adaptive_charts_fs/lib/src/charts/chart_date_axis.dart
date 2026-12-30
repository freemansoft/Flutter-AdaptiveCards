import 'dart:math' as math;

/// Clear space kept between two date labels.
const _labelGap = 12.0;

/// Tick spacings within a day, in minutes.
const _minuteSteps = [1, 2, 5, 10, 15, 30, 60, 120, 180, 240, 360, 720];

/// Tick spacing in milliseconds for a date axis that starts at its first tick.
///
/// Ticks are whole days apart, or a round number of minutes when [hasTimes], so
/// that no two of them format to the same label. Labels are [labelWidth] wide,
/// and the outermost two are moved inside the [axisWidth], which is why they
/// need more room than their own width.
///
/// The result exceeds [range] when only the first label fits.
double dateAxisInterval({
  required double range,
  required double axisWidth,
  required double labelWidth,
  required bool hasTimes,
}) {
  final unit = hasTimes ? Duration.millisecondsPerMinute : _day;
  final gapCount = axisWidth ~/ (labelWidth * 1.5 + _labelGap);
  if (gapCount < 2) {
    final fitsBothEnds = axisWidth >= labelWidth * 2 + _labelGap;
    return fitsBothEnds ? math.max(range, unit.toDouble()) : range * 2 + unit;
  }

  final smallest = range / gapCount;
  if (hasTimes) {
    for (final minutes in _minuteSteps) {
      final step = minutes * Duration.millisecondsPerMinute;
      if (step >= smallest) return step.toDouble();
    }
  }
  return math.max(1, (smallest / _day).ceil()) * _day.toDouble();
}

const int _day = Duration.millisecondsPerDay;
