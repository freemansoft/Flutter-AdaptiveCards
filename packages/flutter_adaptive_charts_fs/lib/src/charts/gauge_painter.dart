import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A colored segment on the gauge arc.
class const GaugeSegment({
  /// Segment fill color.
  required final Color color,

  /// Relative size used to proportion segment arcs along the gauge.
  required final double size,

  /// Optional legend label for this segment.
  final String? legend,
}) {
  /// Creates a gauge segment with [color], proportional [size], and optional
  /// [legend].
  this;
}

/// How the gauge center value is formatted.
enum GaugeValueFormat {
  /// Display as a percentage of the min–max range (for example `75%`).
  percentage,

  /// Display as value over max (for example `75/100`).
  fraction,
}

/// Maps [value] between [min] and [max] to a fraction in `[0, 1]`.
double normalizeGaugeValue(double value, double min, double max) {
  if (max <= min) {
    return 0;
  }
  return ((value - min) / (max - min)).clamp(0.0, 1.0);
}

/// The segment the needle points into at [fraction] of the arc, or null when
/// none is drawn there.
///
/// A needle on a border belongs to the segment that starts there.
GaugeSegment? gaugeSegmentAt(List<GaugeSegment> segments, double fraction) {
  final drawn = segments.where((segment) => segment.size > 0).toList();
  final totalSize = drawn.fold<double>(0, (sum, s) => sum + s.size);
  var end = 0.0;
  for (final segment in drawn) {
    end += segment.size / totalSize;
    // Tolerates rounding error in the running sum.
    if (fraction < end - 1e-9) return segment;
  }
  return drawn.lastOrNull;
}

/// Converts a normalized fraction to an angle in radians on the semicircular
/// gauge.
///
/// The arc runs from left (π radians) through the top to right (0), clockwise.
double gaugeFractionToAngle(double fraction) => math.pi + fraction * math.pi;

/// Formats the gauge value for display in the chart center.
String formatGaugeValue({
  required double value,
  required double min,
  required double max,
  required GaugeValueFormat format,
}) {
  switch (format) {
    case GaugeValueFormat.percentage:
      final percent = (normalizeGaugeValue(value, min, max) * 100).round();
      return '$percent%';
    case GaugeValueFormat.fraction:
      final displayValue = value.round();
      final displayMax = max.round();
      return '$displayValue/$displayMax';
  }
}

/// Paints a semicircular gauge with colored segments and a value needle.
class GaugePainter({
  /// Current gauge reading.
  required final double value,

  /// Minimum scale value.
  required final double min,

  /// Maximum scale value.
  required final double max,

  /// Colored arc segments; sizes are proportional weights.
  required final List<GaugeSegment> segments,

  /// Whether min and max labels are drawn at the arc ends.
  required final bool showMinMax,

  /// Center value display format.
  required final GaugeValueFormat valueFormat,

  /// Optional text below the formatted value.
  required final String? subLabel,

  /// Background track color behind segments.
  required final Color trackColor,

  /// Needle indicator color.
  required final Color needleColor,

  /// Style for min/max endpoint labels.
  required final TextStyle labelStyle,

  /// Style for the center formatted value.
  required final TextStyle valueStyle,

  /// Style for [subLabel].
  required final TextStyle subLabelStyle,
}) extends CustomPainter {
  /// Creates a gauge painter with the given scale, segments, and display
  /// options.
  this;

  static const double _startAngle = math.pi;
  static const double _sweepAngle = math.pi;
  static const double _strokeWidth = 14;
  static const double _needleLengthFactor = 0.78;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.92);
    final radius = math.min(size.width / 2 - 16, size.height * 0.75);

    final trackRect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(trackRect, _startAngle, _sweepAngle, false, trackPaint);

    _paintSegments(canvas, trackRect);

    final fraction = normalizeGaugeValue(value, min, max);
    final needleAngle = gaugeFractionToAngle(fraction);
    _paintNeedle(canvas, center, radius, needleAngle);

    _paintCenterText(canvas, center, radius);
    if (showMinMax) {
      _paintMinMaxLabels(canvas, center, radius);
    }
  }

  void _paintSegments(Canvas canvas, Rect rect) {
    final totalSize = segments.fold<double>(
      0,
      (sum, segment) => sum + segment.size,
    );
    if (totalSize <= 0) {
      return;
    }

    var currentAngle = _startAngle;
    for (final segment in segments) {
      if (segment.size <= 0) {
        continue;
      }
      final segmentSweep = _sweepAngle * (segment.size / totalSize);
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, currentAngle, segmentSweep, false, paint);
      currentAngle += segmentSweep;
    }
  }

  void _paintNeedle(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
  ) {
    final needleLength = radius * _needleLengthFactor;
    final tip = Offset(
      center.dx + needleLength * math.cos(angle),
      center.dy + needleLength * math.sin(angle),
    );

    final needlePaint = Paint()
      ..color = needleColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, tip, needlePaint);

    final hubPaint = Paint()
      ..color = needleColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 5, hubPaint);
  }

  void _paintCenterText(Canvas canvas, Offset center, double radius) {
    final formatted = formatGaugeValue(
      value: value,
      min: min,
      max: max,
      format: valueFormat,
    );

    final valuePainter = TextPainter(
      text: TextSpan(text: formatted, style: valueStyle),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: radius * 1.6);

    final valueOffset = Offset(
      center.dx - valuePainter.width / 2,
      center.dy - radius * 0.45 - valuePainter.height,
    );
    valuePainter.paint(canvas, valueOffset);

    final subLabelText = subLabel;
    if (subLabelText != null && subLabelText.isNotEmpty) {
      final subPainter = TextPainter(
        text: TextSpan(text: subLabelText, style: subLabelStyle),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: radius * 1.6);

      subPainter.paint(
        canvas,
        Offset(
          center.dx - subPainter.width / 2,
          valueOffset.dy + valuePainter.height + 4,
        ),
      );
    }
  }

  void _paintMinMaxLabels(Canvas canvas, Offset center, double radius) {
    final minText = _formatEndpoint(min);
    final maxText = _formatEndpoint(max);

    _paintEndpointLabel(
      canvas,
      center,
      radius,
      gaugeFractionToAngle(0),
      minText,
      alignLeft: true,
    );
    _paintEndpointLabel(
      canvas,
      center,
      radius,
      gaugeFractionToAngle(1),
      maxText,
      alignLeft: false,
    );
  }

  String _formatEndpoint(double endpoint) {
    if (valueFormat == GaugeValueFormat.percentage) {
      final percent = (normalizeGaugeValue(endpoint, min, max) * 100).round();
      return '$percent%';
    }
    return endpoint.round().toString();
  }

  void _paintEndpointLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    String text, {
    required bool alignLeft,
  }) {
    final labelRadius = radius + _strokeWidth + 8;
    final anchor = Offset(
      center.dx + labelRadius * math.cos(angle),
      center.dy + labelRadius * math.sin(angle),
    );

    final painter = TextPainter(
      text: TextSpan(text: text, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final offset = Offset(
      anchor.dx - (alignLeft ? painter.width : 0),
      anchor.dy - painter.height / 2,
    );
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant GaugePainter oldDelegate) {
    return value != oldDelegate.value ||
        min != oldDelegate.min ||
        max != oldDelegate.max ||
        showMinMax != oldDelegate.showMinMax ||
        valueFormat != oldDelegate.valueFormat ||
        subLabel != oldDelegate.subLabel ||
        trackColor != oldDelegate.trackColor ||
        needleColor != oldDelegate.needleColor ||
        segments.length != oldDelegate.segments.length;
  }
}
