import 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';
import 'package:flutter_adaptive_cards_fs/src/additional.dart';
import 'package:flutter_adaptive_cards_fs/src/cards/adaptive_card_element.dart';
import 'package:flutter_adaptive_cards_fs/src/registry.dart';
import 'package:flutter_adaptive_cards_fs/src/riverpod/providers.dart';
import 'package:flutter_adaptive_cards_fs/src/riverpod/show_card_ui_notifier.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

///
/// https://adaptivecards.io/explorer/Action.ShowCard.html
/// https://learn.microsoft.com/en-us/adaptive-cards/schema-explorer/action-show-card
///
/// Renders `Action.ShowCard` as a toggle button that expands or collapses the
/// nested `card` via [expandedShowCardIdProvider].
class AdaptiveActionShowCard({
  @override required final Map<String, dynamic> adaptiveMap,
}) extends ConsumerStatefulWidget with AdaptiveElementWidgetMixin {
  /// Creates an `Action.ShowCard` widget from [adaptiveMap].
  this : super(key: generateAdaptiveWidgetKey(adaptiveMap)) {
    id = loadId(adaptiveMap);
  }

  @override
  late final String id;

  @override
  AdaptiveActionShowCardState createState() => AdaptiveActionShowCardState();
}

/// State for [AdaptiveActionShowCard].
class AdaptiveActionShowCardState extends ConsumerState<AdaptiveActionShowCard>
    with
        AdaptiveActionMixin,
        AdaptiveActionStateMixin,
        AdaptiveElementMixin,
        AdaptiveVisibilityMixin,
        ProviderScopeMixin {
  /// Cached nested [AdaptiveCardElement] from the action's `card` property.
  AdaptiveCardElement? targetCard;
  String? _targetCardId;

  @override
  void didChangeDependencies() {
    // we cache the target of the show card widget
    // because it isn't in the tree if hidden (not visible)
    // should this be in didChangeDependencies instead?
    final Widget possibleTargetCard = cardTypeRegistry.getElement(
      map: adaptiveMap['card'],
    );
    if (possibleTargetCard is AdaptiveCardElement) {
      targetCard = possibleTargetCard;
      _targetCardId = possibleTargetCard.id;
    } else if (possibleTargetCard is AdaptiveElementWidgetMixin) {
      // we have a card but not the mandatory type
      _targetCardId = null;
    }
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final resolver = styleResolver;
    final expandedId = ref.watch(expandedShowCardIdProvider);
    final theButton = ElevatedButton(
      onPressed: actionEnabled
          ? () {
              final targetId = _targetCardId;
              if (targetId == null) return;
              ref.read(expandedShowCardIdProvider.notifier).toggle(targetId);
            }
          : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: resolver.resolveButtonBackgroundColor(
          context: context,
          style: style,
        ),
        foregroundColor: resolver.resolveButtonForegroundColor(
          context: context,
          style: style,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(title),
          // chevron state based on if our card being shown
          if (expandedId != _targetCardId)
            const Icon(Icons.keyboard_arrow_up)
          else
            const Icon(Icons.keyboard_arrow_down),
        ],
      ),
    );

    final wrappedButton = (tooltip != null)
        ? Tooltip(
            message: tooltip,
            child: theButton,
          )
        : theButton;

    return Visibility(
      visible: isVisible,
      child: SeparatorElement(
        adaptiveMap: adaptiveMap,
        child: wrappedButton,
      ),
    );
  }
}

/// Builds the nested cards that the `Action.ShowCard` widgets in [actions]
/// expand, for a [ShowCardSlot] in the same action strip.
List<AdaptiveCardElement> buildShowCardTargets(
  Iterable<Widget> actions,
  CardTypeRegistry registry,
) => actions
    .whereType<AdaptiveActionShowCard>()
    .map((action) => registry.getElement(map: action.adaptiveMap['card']))
    .whereType<AdaptiveCardElement>()
    .toList();

/// Gives the action strip under [child] its own expanded-ShowCard state.
///
/// Wrap each `ActionSet` element's buttons and [ShowCardSlot] in one so that
/// expanding a card there does not collapse a card expanded by another action
/// strip. `AdaptiveCardElement` installs the same override in its own scope.
class const ShowCardScope({
  super.key,

  /// The action buttons and [ShowCardSlot] that share this state.
  required final Widget child,
}) extends StatelessWidget {
  /// Creates a scope with no card expanded.
  this;

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [
      expandedShowCardIdProvider.overrideWith(ExpandedShowCardIdNotifier.new),
    ],
    child: child,
  );
}

/// Renders whichever of [targets] the enclosing scope has expanded, or
/// nothing when none is.
///
/// Place it below the action buttons whose `Action.ShowCard` built [targets].
class const ShowCardSlot({
  super.key,

  /// Nested cards from [buildShowCardTargets].
  required final List<AdaptiveCardElement> targets,
}) extends ConsumerWidget {
  /// Creates a slot for [targets].
  this;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expandedId = ref.watch(expandedShowCardIdProvider);
    if (expandedId == null) return const SizedBox.shrink();
    for (final target in targets) {
      if (target.id == expandedId) return target;
    }
    return const SizedBox.shrink();
  }
}
