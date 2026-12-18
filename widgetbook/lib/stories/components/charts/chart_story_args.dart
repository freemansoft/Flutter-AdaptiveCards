import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_workspace/chart_knobs_page.dart';

// Shared arg builders for the per-chart-type stories files. Each stories file
// generates its own `_Args` class, so the builders return single args.

/// `colorSet` override; `null` keeps the sample's value.
NullableSingleArg<String> chartColorSetArg() =>
    NullableSingleArg(null, values: chartColorSetOptions);

/// `valueFormat` override for `Chart.Gauge`; `null` keeps the sample's value.
NullableSingleArg<String> chartValueFormatArg() =>
    NullableSingleArg(null, values: chartValueFormatOptions);

/// Numeric slider override; `null` keeps the sample's value.
NullableDoubleArg chartSliderArg(double min, double max, int divisions) =>
    NullableDoubleArg(
      null,
      style: SliderDoubleArgStyle(min: min, max: max, divisions: divisions),
    );
