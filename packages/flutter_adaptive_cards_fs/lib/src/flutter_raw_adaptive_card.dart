import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_adaptive_cards_fs/src/action/action_type_registry.dart';
import 'package:flutter_adaptive_cards_fs/src/adaptive_cards_canvas.dart';
import 'package:flutter_adaptive_cards_fs/src/cards/inputs/choice_filter.dart';
import 'package:flutter_adaptive_cards_fs/src/hostconfig/host_config.dart';
import 'package:flutter_adaptive_cards_fs/src/hostconfig/theme_color_fallbacks.dart';
import 'package:flutter_adaptive_cards_fs/src/models/action_invoke.dart';
import 'package:flutter_adaptive_cards_fs/src/models/adaptive_card_update.dart';
import 'package:flutter_adaptive_cards_fs/src/models/choice.dart';
import 'package:flutter_adaptive_cards_fs/src/models/data_query.dart';
import 'package:flutter_adaptive_cards_fs/src/models/fact.dart';
import 'package:flutter_adaptive_cards_fs/src/reference_resolver.dart';
import 'package:flutter_adaptive_cards_fs/src/registry.dart';
import 'package:flutter_adaptive_cards_fs/src/riverpod/providers.dart';
import 'package:flutter_adaptive_cards_fs/src/security/adaptive_fetch_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/security/inherited_security_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Low-level card renderer when you already have parsed JSON.
///
/// Prefer [AdaptiveCardsCanvas] for loading and host wiring.
class const RawAdaptiveCard.fromMap({
  super.key,

  /// Root Adaptive Card JSON for this subtree (ids injected at runtime).
  required final Map<String, dynamic> map,

  /// Registry that maps element `type` strings to widgets.
  final CardTypeRegistry cardTypeRegistry = const CardTypeRegistry(),

  /// Registry that maps action `type` strings to tap handlers.
  final ActionTypeRegistry actionTypeRegistry =
      const DefaultActionTypeRegistry(),

  /// Optional seed values or patch maps applied to input overlays on load.
  final Map? initData,

  /// Host callback invoked when an input value changes.
  final void Function(InputChangeInvoke invoke)? onChange,

  /// When true, the root card body scrolls as a list.
  final bool listView = false,

  /// When true (debug only), shows a button that displays [map] as JSON.
  final bool showDebugJson = true,

  /// Selects light vs dark [HostConfigs] when not
  /// [AdaptiveCardBrightnessMode.auto].
  final AdaptiveCardBrightnessMode brightnessMode =
      AdaptiveCardBrightnessMode.auto,

  /// Current user id for root `refresh.userIds` auto-refresh gating.
  final String? currentUserId,

  /// Optional policy for validating card-controlled URLs (`Action.OpenUrl`,
  /// markdown links, media/image sources). When null, an ancestor
  /// [InheritedAdaptiveCardSecurityPolicy] is used, falling back to
  /// [AdaptiveUriPolicy.standard].
  final AdaptiveUriPolicy? uriPolicy,

  /// Optional policy bounding card-initiated fetches. When null, an ancestor
  /// policy is used, falling back to [AdaptiveFetchPolicy.standard].
  final AdaptiveFetchPolicy? fetchPolicy,

  /// Light/dark HostConfig palette used for styling resolution.
  required final HostConfigs hostConfigs,
}) extends StatefulWidget {
  /// Renders [map] with [hostConfigs] and optional registries; ids are injected
  /// at runtime.
  this;

  @override
  RawAdaptiveCardState createState() => RawAdaptiveCardState();
}

/// Host-facing card state: runtime overlays, validation, and imperative updates
/// without mutating baseline JSON.
class RawAdaptiveCardState() extends State<RawAdaptiveCard> {
  /// Creates raw-card state; obtain via [GlobalKey] when calling host APIs.
  this;

  ///.  Wrapper around the host config
  late ReferenceResolver _resolver;

  // The root element that is loaded from the map
  late Widget _adaptiveElement;

  /// Deep-copied baseline for [baselineMapProvider]; stable across [build]
  /// so runtime overlays are not cleared when the host rebuilds this card.
  late Map<String, dynamic> _baselineMap;

  /// Riverpod container for this card scope; available after first frame for
  /// advanced host integrations outside widget [build].
  ProviderContainer? documentContainer;

  /// creates a deep copy with ids injected
  static Map<String, dynamic> _deepCopyBaseline(Map<String, dynamic> map) {
    final copy = json.decode(json.encode(map)) as Map<String, dynamic>;
    injectIds(copy);
    return copy;
  }

  @override
  void initState() {
    super.initState();
    // Resolver initialization moved to didChangeDependencies to access context
    // Theme

    _baselineMap = _deepCopyBaseline(widget.map);
    _adaptiveElement = widget.cardTypeRegistry.getElement(
      map: _baselineMap,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateResolver();
  }

  @override
  void didUpdateWidget(RawAdaptiveCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.map != widget.map) {
      _baselineMap = _deepCopyBaseline(widget.map);
      _adaptiveElement = widget.cardTypeRegistry.getElement(
        map: _baselineMap,
      );
    } else if (oldWidget.cardTypeRegistry != widget.cardTypeRegistry) {
      _adaptiveElement = widget.cardTypeRegistry.getElement(
        map: _baselineMap,
      );
    }
    _updateResolver();
  }

  Brightness _themeBrightness() {
    switch (widget.brightnessMode) {
      case AdaptiveCardBrightnessMode.light:
        return Brightness.light;
      case AdaptiveCardBrightnessMode.dark:
        return Brightness.dark;
      case AdaptiveCardBrightnessMode.auto:
        return Theme.of(context).brightness;
    }
  }

  void _updateResolver() {
    final brightness = _themeBrightness();
    widget.hostConfigs.current = brightness == Brightness.dark
        ? widget.hostConfigs.dark
        : widget.hostConfigs.light;

    _resolver = ReferenceResolver(
      hostConfigs: widget.hostConfigs,
      colorFallbacks: ThemeColorFallbacks(Theme.of(context)),
    );
  }

  /// Forces a card subtree rebuild when host logic changes state outside
  /// overlay notifiers.
  void rebuild() {
    setState(() {});
  }

  /// Seeds input overlays from [map] (e.g. `RawAdaptiveCard.initData`).
  ///
  /// Flat maps `{id: value}` seed input values only. Maps whose values are
  /// patch objects `{id: {choices: …, value: …}}` delegate to
  /// [applyUpdatesFromMap].
  void initInput(Map map) {
    final container = documentContainer;
    if (container == null) return;
    final normalized = Map<String, Object?>.from(map);
    if (normalized.values.any((value) => value is Map)) {
      applyUpdatesFromMap(normalized);
      return;
    }
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .seedInputValues(normalized);
  }

  /// Applies sparse overlay patches without mutating baseline JSON.
  void applyUpdates({
    Iterable<AdaptiveElementUpdate> elements = const [],
    Iterable<AdaptiveActionUpdate> actions = const [],
  }) {
    final container = documentContainer;
    if (container == null) return;
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .applyUpdates(
          elements: elements,
          actions: actions,
        );
  }

  /// Parses [byId] patch maps (Adaptive Card property names) into overlay
  /// updates.
  void applyUpdatesFromMap(Map<String, Object?> byId) {
    final container = documentContainer;
    if (container == null) return;
    final parsed = container
        .read(adaptiveCardDocumentProvider.notifier)
        .updatesFromPatchMap(byId);
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .applyUpdates(
          elements: parsed.elements,
          actions: parsed.actions,
        );
  }

  /// Sets host-driven validation overlays for input [id].
  void setInputError(
    String id, {
    String? message,
    bool isInvalid = true,
  }) {
    final container = documentContainer;
    if (container == null) return;
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .setInputError(
          id,
          errorMessage: message,
          isInvalid: isInvalid,
        );
  }

  /// Clears validation overlays for input [id].
  void clearInputError(String id) {
    final container = documentContainer;
    if (container == null) return;
    container.read(adaptiveCardDocumentProvider.notifier).clearInputError(id);
  }

  /// Factory-resets one input id (same rules as Action.ResetInputs per field).
  ///
  /// Clears overlay value, choices, validation, `isRequired`, `label`, and
  /// `placeholder` for [id]. See `docs/reactive-riverpod.md#reset-semantics`.
  void resetInput(String id) {
    final container = documentContainer;
    if (container == null) return;
    container.read(adaptiveCardDocumentProvider.notifier).resetInput(id);
  }

  /// Replaces effective `"text"` for element [id] (e.g. `TextBlock`).
  void setText(String id, String text) {
    final container = documentContainer;
    if (container == null) return;
    container.read(adaptiveCardDocumentProvider.notifier).setText(id, text);
  }

  /// Clears text overlay for element [id].
  void clearText(String id) {
    final container = documentContainer;
    if (container == null) return;
    container.read(adaptiveCardDocumentProvider.notifier).clearText(id);
  }

  /// Overrides the host `inputs.text.revealPasswordEnabled` default for input
  /// [id].
  void setRevealPasswordEnabled(String id, {required bool enabled}) {
    final container = documentContainer;
    if (container == null) return;
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .setRevealPasswordEnabled(id, enabled: enabled);
  }

  /// Clears the password reveal toggle override for [id].
  void clearRevealPasswordEnabled(String id) {
    final container = documentContainer;
    if (container == null) return;
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .clearRevealPasswordEnabled(id);
  }

  /// Replaces effective `"facts"` for `FactSet` [id].
  void setFacts(String id, List<Fact> facts) {
    final container = documentContainer;
    if (container == null) return;
    container.read(adaptiveCardDocumentProvider.notifier).setFacts(id, facts);
  }

  /// Clears facts overlay for [id].
  void clearFacts(String id) {
    final container = documentContainer;
    if (container == null) return;
    container.read(adaptiveCardDocumentProvider.notifier).clearFacts(id);
  }

  /// Replaces effective `"inlines"` for `RichTextBlock` [id].
  void setInlines(String id, List<Map<String, dynamic>> inlines) {
    final container = documentContainer;
    if (container == null) return;
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .setInlines(id, inlines);
  }

  /// Clears inlines overlay for [id].
  void clearInlines(String id) {
    final container = documentContainer;
    if (container == null) return;
    container.read(adaptiveCardDocumentProvider.notifier).clearInlines(id);
  }

  /// Patches optional-package overlay payload for [id] and [extensionId].
  void patchExtensionOverlay(
    String id,
    String extensionId,
    Map<String, dynamic> patch, {
    bool clearPayload = false,
  }) {
    final container = documentContainer;
    if (container == null) return;
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .patchExtensionOverlay(
          id,
          extensionId,
          patch,
          clearPayload: clearPayload,
        );
  }

  /// Sets whether action [id] is enabled (AC 1.5).
  void setActionEnabled(String id, {required bool enabled}) {
    final container = documentContainer;
    if (container == null) return;
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .setActionEnabled(id, enabled: enabled);
  }

  /// Replaces `Input.ChoiceSet` choices for [id] via the document overlay.
  void loadInput(String id, Map map) {
    final container = documentContainer;
    if (container == null) return;
    final choices = map.entries
        .map(
          (entry) => Choice(
            title: entry.key.toString(),
            value: entry.value.toString(),
          ),
        )
        .toList();
    container
        .read(adaptiveCardDocumentProvider.notifier)
        .setChoices(
          id,
          choices,
        );
  }

  /// Notifies the host that input [id] changed, optionally with a [dataQuery].
  void changeValue(String id, dynamic value, {DataQuery? dataQuery}) {
    widget.onChange?.call(
      InputChangeInvoke(
        inputId: id,
        value: value,
        dataQuery: dataQuery,
        cardState: this,
      ),
    );
  }

  /// Displays [message] in a [SnackBar] for quick host feedback.
  void showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Presents a modal [ChoiceFilter] sheet and returns the selection via
  /// [callback].
  Future<void> searchList(
    List<Choice>? data,
    void Function(Choice? value) callback, {
    String? inputId,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
        side: BorderSide(),
      ),
      builder: (BuildContext builder) => SizedBox(
        height: MediaQuery.of(context).copyWith().size.height / 2,
        child: ChoiceFilter(
          key: inputId != null ? generateWidgetKeyFromId(inputId) : null,
          data: data,
          callback: callback,
        ),
      ),
    );
  }

  /// Shows a platform-appropriate date picker constrained by [min] and [max].
  Future<DateTime?> datePickerForPlatform(
    BuildContext context,
    DateTime? value,
    DateTime? min,
    DateTime? max,
  ) {
    if (Theme.of(context).platform == TargetPlatform.macOS ||
        Theme.of(context).platform == TargetPlatform.iOS) {
      return datePickerCupertino(context, value, min, max);
    } else {
      return datePickerMaterial(context, value, min, max);
    }
  }

  /// The dates a picker may offer and the one it opens on.
  ///
  /// The initial date is [value], or today without one, moved to the nearest
  /// limit when it is out of range, because both platform pickers require it to
  /// be in range. Limits are dropped when [min] is after [max], since no date
  /// would satisfy them; the input still rejects the picked date.
  ({DateTime initial, DateTime? min, DateTime? max}) _datePickerRange(
    DateTime? value,
    DateTime? min,
    DateTime? max,
  ) {
    final initial = DateUtils.dateOnly(value ?? DateTime.now());
    if (min != null && max != null && min.isAfter(max)) {
      return (initial: initial, min: null, max: null);
    }
    if (min != null && initial.isBefore(min)) {
      return (initial: min, min: min, max: max);
    }
    if (max != null && initial.isAfter(max)) {
      return (initial: max, min: min, max: max);
    }
    return (initial: initial, min: min, max: max);
  }

  /// Cupertino-style date picker used on iOS and macOS; null [min]/[max] means
  /// no bound in that direction.
  ///
  /// Returns null when the picker is dismissed without pressing OK.
  Future<DateTime?> datePickerCupertino(
    BuildContext context,
    DateTime? value,
    DateTime? min,
    DateTime? max,
  ) {
    final range = _datePickerRange(value, min, max);
    DateTime pickedDate = range.initial;

    // showCupertinoModalPopup is a built-in function of the cupertino library
    return showCupertinoModalPopup<DateTime>(
      context: context,
      useRootNavigator: false, // see if this fixes the pop
      //barrierColor: Theme.of(context).colorScheme.surfaceContainer,
      builder: (popupContext) => SizedBox(
        height: 500,
        child: Column(
          children: [
            SizedBox(
              height: 400,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime: range.initial,
                minimumDate: range.min,
                maximumDate: range.max,
                onDateTimeChanged: (val) {
                  pickedDate = val;
                },
              ),
            ),

            // Pop with the popup's own context: the card may be gone by now.
            CupertinoButton(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(popupContext, pickedDate),
            ),
          ],
        ),
      ),
    );
  }

  /// Material date picker for non-Apple platforms; null [min]/[max] means no bound in that direction.
  Future<DateTime?> datePickerMaterial(
    BuildContext context,
    DateTime? value,
    DateTime? min,
    DateTime? max,
  ) {
    final range = _datePickerRange(value, min, max);
    final now = DateTime.now();
    final initial = range.initial;
    // Material needs both bounds. Measure a missing one from the initial date
    // too, so that a date far from today still falls inside.
    final earliest = initial.isBefore(now) ? initial : now;
    final latest = initial.isAfter(now) ? initial : now;
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: range.min ?? earliest.subtract(const Duration(days: 10000)),
      lastDate: range.max ?? latest.add(const Duration(days: 10000)),
    );
  }

  /// Shows a platform-appropriate time picker within optional bounds.
  Future<TimeOfDay?> timePickerForPlatform(
    BuildContext context,
    TimeOfDay? defaultTime,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
  ) {
    if (Theme.of(context).platform == TargetPlatform.macOS ||
        Theme.of(context).platform == TargetPlatform.iOS) {
      return timePickerCupertino(context, defaultTime, minTime, maxTime);
    } else {
      return timePickerMaterial(context, defaultTime, minTime, maxTime);
    }
  }

  /// The times a picker may offer and the one it opens on.
  ///
  /// The initial time is [value], or the current time without one, moved to the
  /// nearest limit when it is out of range, so that pressing OK at once returns
  /// an allowed time. Limits are dropped when [min] is after [max], since no
  /// time would satisfy them; the input still rejects the picked time.
  ({TimeOfDay initial, TimeOfDay? min, TimeOfDay? max}) _timePickerRange(
    TimeOfDay? value,
    TimeOfDay? min,
    TimeOfDay? max,
  ) {
    final initial = value ?? TimeOfDay.now();
    if (min != null && max != null && min.isAfter(max)) {
      return (initial: initial, min: null, max: null);
    }
    if (min != null && initial.isBefore(min)) {
      return (initial: min, min: min, max: max);
    }
    if (max != null && initial.isAfter(max)) {
      return (initial: max, min: min, max: max);
    }
    return (initial: initial, min: min, max: max);
  }

  /// Cupertino-style time picker used on iOS and macOS.
  ///
  /// Returns null when the picker is dismissed without pressing OK.
  Future<TimeOfDay?> timePickerCupertino(
    BuildContext context,
    TimeOfDay? defaultTime,
    TimeOfDay? minimumTime,
    TimeOfDay? maximumTime,
  ) {
    final range = _timePickerRange(defaultTime, minimumTime, maximumTime);
    final TimeOfDay initialTimeOfDay = range.initial;
    // the picker requires a DateTime but won't be carried forward in the
    // results
    final DateTime initialDateTime = DateTime(
      1,
      1,
      1,
      initialTimeOfDay.hour,
      initialTimeOfDay.minute,
    );
    final DateTime minDateTime = DateTime(
      1,
      1,
      1,
      range.min?.hour ?? 0,
      range.min?.minute ?? 0,
    );
    final DateTime maxDateTime = DateTime(
      1,
      1,
      1,
      range.max?.hour ?? 23,
      range.max?.minute ?? 59,
    );
    assert(() {
      developer.log(
        'CupertinoPicker: initialtimeOfDay:$initialTimeOfDay '
        'initialDateTime:$initialDateTime minDateTime:$minDateTime '
        'maxDateTime:$maxDateTime',
        name: runtimeType.toString(),
      );

      return true;
    }());

    TimeOfDay pickedTimeOfDay = initialTimeOfDay;

    // showCupertinoModalPopup is a built-in function of the cupertino library
    return showCupertinoModalPopup<TimeOfDay>(
      context: context,
      useRootNavigator: false,
      builder: (popupContext) => SizedBox(
        height: 500,
        child: Column(
          children: [
            SizedBox(
              height: 400,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: false,
                initialDateTime: initialDateTime,
                minimumDate: minDateTime,
                maximumDate: maxDateTime,
                onDateTimeChanged: (val) {
                  pickedTimeOfDay = TimeOfDay.fromDateTime(val);
                },
              ),
            ),

            // Pop with the popup's own context: the card may be gone by now.
            CupertinoButton(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(popupContext, pickedTimeOfDay),
            ),
          ],
        ),
      ),
    );
  }

  /// Material time picker, opened on a time within [minTime] and [maxTime].
  ///
  /// It cannot limit its choices, so callers must check the returned time.
  Future<TimeOfDay?> timePickerMaterial(
    BuildContext context,
    TimeOfDay? defaultTime,
    TimeOfDay? minTime,
    TimeOfDay? maxTime,
  ) {
    final range = _timePickerRange(defaultTime, minTime, maxTime);
    return showTimePicker(context: context, initialTime: range.initial);
  }

  @override
  Widget build(BuildContext context) {
    Widget child = _adaptiveElement;

    assert(() {
      if (widget.showDebugJson) {
        child = Column(
          children: <Widget>[
            TextButton(
              onPressed: () {
                const JsonEncoder encoder = JsonEncoder.withIndent('  ');
                final String prettyprint = encoder.convert(widget.map);
                showDialog<void>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text(
                        'JSON (only added in debug mode, you can also turn '
                        'it off manually by passing showDebugJson = false)',
                      ),
                      content: SingleChildScrollView(
                        child: SelectableText(prettyprint),
                      ),
                      contentPadding: const EdgeInsets.all(8),
                    );
                  },
                );
              },
              child: const Text('Debug show the JSON'),
            ),
            const Divider(height: 0),
            child,
          ],
        );
      }
      return true;
    }());
    final backgroundColor = _resolver.resolveContainerBackgroundColor(
      style: widget.map['style']?.toString().toLowerCase(),
    );

    Widget tree = ProviderScope(
      overrides: [
        cardTypeRegistryProvider.overrideWithValue(widget.cardTypeRegistry),
        actionTypeRegistryProvider.overrideWithValue(widget.actionTypeRegistry),
        rawAdaptiveCardStateProvider.overrideWithValue(this),
        styleReferenceResolverProvider.overrideWithValue(_resolver),
        baselineMapProvider.overrideWithValue(_baselineMap),
        currentUserIdProvider.overrideWithValue(widget.currentUserId),
      ],
      child: _AdaptiveCardDocumentLifecycle(
        cardState: this,
        initData: widget.initData,
        child: Card(color: backgroundColor, child: child),
      ),
    );

    // Only install a policy holder when the caller supplied one, resolving any
    // unspecified policy from an ancestor (or the standard default). Wrapping
    // unconditionally would shadow a host-provided ancestor policy.
    if (widget.uriPolicy != null || widget.fetchPolicy != null) {
      tree = InheritedAdaptiveCardSecurityPolicy(
        uriPolicy:
            widget.uriPolicy ??
            InheritedAdaptiveCardSecurityPolicy.uriPolicyOf(context),
        fetchPolicy:
            widget.fetchPolicy ??
            InheritedAdaptiveCardSecurityPolicy.fetchPolicyOf(context),
        child: tree,
      );
    }

    return tree;
  }
}

/// Registers the card-scoped [ProviderContainer] and seeds [initData] overlays.
class const _AdaptiveCardDocumentLifecycle({
  required final RawAdaptiveCardState cardState,
  required final Map? initData,
  required final Widget child,
}) extends StatefulWidget {
  @override
  State<_AdaptiveCardDocumentLifecycle> createState() =>
      _AdaptiveCardDocumentLifecycleState();
}

class _AdaptiveCardDocumentLifecycleState
    extends State<_AdaptiveCardDocumentLifecycle> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void didUpdateWidget(covariant _AdaptiveCardDocumentLifecycle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initData != widget.initData) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _seedInitData());
    }
  }

  void _bootstrap() {
    if (!mounted) return;
    widget.cardState.documentContainer = ProviderScope.containerOf(context);
    _seedInitData();
  }

  void _seedInitData() {
    final initData = widget.initData;
    if (initData == null || initData.isEmpty) return;
    final normalized = <String, Object?>{};
    for (final entry in initData.entries) {
      if (entry.value is Map) {
        normalized[entry.key.toString()] = entry.value;
      } else {
        normalized[entry.key.toString()] = {'value': entry.value};
      }
    }
    widget.cardState.applyUpdatesFromMap(normalized);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
