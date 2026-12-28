import 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';
import 'package:flutter_adaptive_cards_fs/src/additional.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

///
/// https://adaptivecards.io/explorer/Input.Toggle.html
/// https://learn.microsoft.com/en-us/adaptive-cards/schema-explorer/input-toggle
///
class AdaptiveToggle({
  @override required final Map<String, dynamic> adaptiveMap,
}) extends ConsumerStatefulWidget with AdaptiveElementWidgetMixin {
  /// Creates a toggle input from [adaptiveMap] JSON.
  this : super(key: generateAdaptiveWidgetKey(adaptiveMap)) {
    id = loadId(adaptiveMap);
  }

  @override
  late final String id;

  @override
  AdaptiveToggleState createState() => AdaptiveToggleState();
}

/// State for [AdaptiveToggle]; maps a [Switch] to `valueOn` / `valueOff`.
class AdaptiveToggleState extends ConsumerState<AdaptiveToggle>
    with
        AdaptiveInputMixin,
        AdaptiveElementMixin,
        AdaptiveVisibilityMixin,
        ProviderScopeMixin {
  /// Current switch position derived from the document value.
  bool boolValue = false;

  /// Submitted value when the switch is off (`valueOff`).
  late String valueOff;

  /// Submitted value when the switch is on (`valueOn`).
  late String valueOn;

  /// Label shown beside the switch (`title`).
  late String title;

  @override
  void initState() {
    super.initState();

    valueOff = adaptiveMap['valueOff']?.toString().toLowerCase() ?? 'false';
    valueOn = adaptiveMap['valueOn']?.toString().toLowerCase() ?? 'true';
    title = adaptiveMap['title']?.toString() ?? '';
    boolValue = readResolvedInput().valueAsString == valueOn;
  }

  @override
  void resetInput() {
    super.resetInput();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    listenForResolvedValueChanges();
    final input = watchResolvedInput();
    final String? label = firstAuthoredText([input.label]);
    // `title` describes the switch and sits beside it, with `label` above. A
    // toggle that has only one of them shows that one beside the switch.
    final bool showsBoth = label != null && title.isNotEmpty && label != title;

    return Visibility(
      visible: isVisible,
      child: SeparatorElement(
        adaptiveMap: adaptiveMap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Merge the switch and its texts into one semantics node so a
            // screen reader announces them with the toggle state (the switch
            // is the only control here, so merging is safe).
            labelInputSemantics(
              label: label ?? title,
              isRequired: input.isRequired,
              field: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showsBoth)
                    ExcludeSemantics(
                      child: loadLabel(
                        context: context,
                        label: label,
                        isRequired: input.isRequired,
                      ),
                    ),
                  Row(
                    children: <Widget>[
                      Switch(
                        key: generateWidgetKey(adaptiveMap),
                        value: boolValue,
                        onChanged: (newValue) {
                          setState(() {
                            boolValue = newValue;
                          });
                          final docValue = boolValue ? valueOn : valueOff;
                          setDocumentInputValue(docValue);
                          rawRootCardWidgetState.changeValue(id, docValue);
                          notifyUserInputValueChanged(
                            docValue,
                            committed: true,
                          );
                        },
                      ),
                      Expanded(
                        child: ExcludeSemantics(
                          // On its own this text is the switch's name above.
                          excluding: !showsBoth,
                          child: loadLabel(
                            context: context,
                            label: showsBoth ? title : label ?? title,
                            isRequired: input.isRequired && !showsBoth,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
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
    map[id] = boolValue ? valueOn : valueOff;
  }

  @override
  void initInput(Map map) {
    if (map[id] == null) return;
    final raw = map[id];
    if (raw is bool) {
      setDocumentInputValue(raw ? valueOn : valueOff);
    } else {
      setDocumentInputValue(raw);
    }
  }

  @override
  void onDocumentValueChanged(Object? valueFromDocument) {
    final next = valueFromDocument?.toString().toLowerCase();
    final nextBool = next == valueOn;
    if (nextBool == boolValue) return;
    setState(() {
      boolValue = nextBool;
    });
  }

  @override
  bool checkRequired() {
    final input = readResolvedInput();
    if (input.isRequired && !boolValue) {
      setLocalValidationError();
      return false;
    }
    clearLocalValidationError();
    return true;
  }
}
