import 'package:material_ui/material_ui.dart';

/// Width of the widest of [labels] when drawn on one line in [style].
///
/// fl_chart reserves axis space before it lays out the labels, so a chart whose
/// labels vary in length has to measure them first. Call it from `build`.
double measureWidestLabel(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  final effectiveStyle = DefaultTextStyle.of(context).style.merge(style);
  var widest = 0.0;
  for (final label in labels) {
    painter
      ..text = TextSpan(text: label, style: effectiveStyle)
      ..layout();
    if (painter.width > widest) widest = painter.width;
  }
  painter.dispose();
  return widest;
}
