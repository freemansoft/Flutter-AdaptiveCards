import 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';
import 'package:flutter_adaptive_cards_fs/src/additional.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

///
/// https://adaptivecards.io/explorer/Input.Time.html
/// https://learn.microsoft.com/en-us/adaptive-cards/schema-explorer/input-time
///
class AdaptiveTimeInput({
  @override required final Map<String, dynamic> adaptiveMap,
}) extends ConsumerStatefulWidget with AdaptiveElementWidgetMixin {
  /// Creates a time input from [adaptiveMap] JSON.
  this : super(key: generateAdaptiveWidgetKey(adaptiveMap)) {
    id = loadId(adaptiveMap);
  }

  @override
  late final String id;

  @override
  AdaptiveTimeInputState createState() => AdaptiveTimeInputState();
}

/// State for [AdaptiveTimeInput]; opens a platform time picker on tap.
class AdaptiveTimeInputState extends ConsumerState<AdaptiveTimeInput>
    with
        AdaptiveTextualInputMixin,
        AdaptiveElementMixin,
        AdaptiveInputMixin,
        AdaptiveVisibilityMixin,
        ProviderScopeMixin {
  /// Currently selected time, or null when the input has no value.
  TimeOfDay? selectedTime;

  /// Minimum allowed time from `min` (`HH:mm`).
  late TimeOfDay min;

  /// Maximum allowed time from `max` (`HH:mm`).
  late TimeOfDay max;
  bool _initialValueSynced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    min = parseTime(adaptiveMap['min']) ?? const TimeOfDay(minute: 0, hour: 0);
    max =
        parseTime(adaptiveMap['max']) ?? const TimeOfDay(minute: 59, hour: 23);

    if (!_initialValueSynced) {
      _initialValueSynced = true;
      selectedTime = parseTime(readResolvedInput().valueAsString);
    }
  }

  @override
  void resetInput() {
    super.resetInput();
    setState(() {});
  }

  /// Parses an Adaptive Cards time string (`HH:mm`) into [TimeOfDay].
  TimeOfDay? parseTime(String? time) {
    if (time == null || time.isEmpty) return null;
    final List<String> times = time.split(':');
    assert(times.length == 2, 'Invalid TimeOfDay format');
    return TimeOfDay(hour: int.parse(times[0]), minute: int.parse(times[1]));
  }

  @override
  Widget build(BuildContext context) {
    listenForResolvedValueChanges();
    final input = watchResolvedInput();
    final emptyText = firstAuthoredText([input.placeholder, input.label]);

    return Visibility(
      visible: isVisible,
      child: SeparatorElement(
        adaptiveMap: adaptiveMap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: loadLabel(
                context: context,
                label: input.label,
                isRequired: input.isRequired,
              ),
            ),
            labelInputSemantics(
              label: input.label,
              hintText: input.placeholder,
              isRequired: input.isRequired,
              field: ElevatedButton(
                key: generateWidgetKey(adaptiveMap),
                onPressed: () async {
                  final TimeOfDay? result = await rawRootCardWidgetState
                      .timePickerForPlatform(
                        context,
                        selectedTime,
                        min,
                        max,
                      );
                  // The card may be gone by the time the picker closes.
                  if (!context.mounted) return;
                  // Null means the picker was cancelled, which changes nothing.
                  if (result != null) {
                    // The Material picker cannot limit its choices, so check
                    // the result here. Both limits are allowed values.
                    if (result.isBefore(min) || result.isAfter(max)) {
                      rawRootCardWidgetState.showError(
                        'Time ${result.format(context)} must be between '
                        '${min.format(context)} and '
                        '${max.format(context)}',
                      );
                    } else {
                      setState(() {
                        selectedTime = result;
                      });
                      final hh = result.hour.toString().padLeft(2, '0');
                      final mm = result.minute.toString().padLeft(2, '0');
                      final value = '$hh:$mm';
                      setDocumentInputValue(value);
                      rawRootCardWidgetState.changeValue(id, value);
                      notifyUserInputValueChanged(value, committed: true);
                    }
                  }
                },
                child: ExcludeSemantics(
                  // Without a distinct label the author's text is already the
                  // button's name; reading it here would announce it twice.
                  excluding:
                      selectedTime == null &&
                      emptyText != null &&
                      emptyText ==
                          firstAuthoredText([input.label, input.placeholder]),
                  child: Text(
                    selectedTime?.format(rawRootCardWidgetState.context) ??
                        emptyText ??
                        // Without author text the button would be blank and
                        // unnamed, so it borrows the time picker's title.
                        MaterialLocalizations.of(
                          context,
                        ).timePickerDialHelpText,
                  ),
                ),
              ),
            ),
            loadErrorMessage(
              context: context,
              errorMessage: input.errorMessage,
              showError: input.isInvalid,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void appendInput(Map map) {
    final time = selectedTime;
    if (time == null) {
      map[id] = null;
    } else {
      final hh = time.hour.toString().padLeft(2, '0');
      final mm = time.minute.toString().padLeft(2, '0');
      map[id] = '$hh:$mm';
    }
  }

  @override
  void initInput(Map map) {
    if (map[id] != null) {
      setDocumentInputValue(map[id]);
    }
  }

  @override
  bool checkRequired() {
    return true;
  }

  @override
  void onDocumentValueChanged(Object? valueFromDocument) {
    final next = valueFromDocument?.toString();
    final parsed = parseTime(next);
    if (parsed?.hour == selectedTime?.hour &&
        parsed?.minute == selectedTime?.minute) {
      return;
    }
    setState(() {
      selectedTime = parsed;
    });
  }
}
