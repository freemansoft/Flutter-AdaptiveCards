import 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';
import 'package:flutter_adaptive_cards_fs/src/additional.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/adaptive_image_utils.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/fluent_icon_map.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared elevated-button renderer for Adaptive Card actions.
///
/// Reads title, style, `iconUrl`, and tooltip from [adaptiveMap] and invokes
/// [onTapped] when the action is enabled.
class IconButtonAction({
  @override required final Map<String, dynamic> adaptiveMap,

  /// Invoked when the user taps the button and the action is enabled.
  required final void Function(BuildContext context) onTapped,
}) extends ConsumerStatefulWidget with AdaptiveElementWidgetMixin {
  /// Creates an action button for [adaptiveMap] that calls [onTapped] on press.
  this : super(key: generateAdaptiveWidgetKey(adaptiveMap)) {
    id = loadId(adaptiveMap);
  }

  @override
  late final String id;

  @override
  IconButtonActionState createState() => IconButtonActionState();
}

/// State for [IconButtonAction].
class IconButtonActionState extends ConsumerState<IconButtonAction>
    with
        AdaptiveActionMixin,
        AdaptiveActionStateMixin,
        AdaptiveElementMixin,
        AdaptiveVisibilityMixin,
        ProviderScopeMixin {
  @override
  Widget build(BuildContext context) {
    final resolver = styleResolver;
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: resolver.resolveButtonBackgroundColor(
        context: context,
        style: style,
      ),
      foregroundColor: resolver.resolveButtonForegroundColor(
        context: context,
        style: style,
      ),
    );

    final onPressed = actionEnabled ? () => widget.onTapped(context) : null;
    final resolvedIconUrl = iconUrl;

    final iconPlacement =
        resolver.getActionsConfig()?.iconPlacement ?? 'aboveTitle';

    Widget theButton;
    if (resolvedIconUrl == null) {
      theButton = ElevatedButton(
        onPressed: onPressed,
        style: buttonStyle,
        child: Text(title),
      );
    } else if (iconPlacement == 'aboveTitle') {
      theButton = ElevatedButton(
        onPressed: onPressed,
        style: buttonStyle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _iconWidget(resolvedIconUrl, 24),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      );
    } else {
      theButton = ElevatedButton.icon(
        onPressed: onPressed,
        style: buttonStyle,
        icon: _iconWidget(resolvedIconUrl, 36),
        label: Text(title),
      );
    }

    final wrappedButton = (tooltip != null)
        ? Tooltip(
            message: tooltip,
            child: theButton,
          )
        : theButton;

    final result = Visibility(
      visible: isVisible,
      child: SeparatorElement(
        adaptiveMap: adaptiveMap,
        child: wrappedButton,
      ),
    );

    return result;
  }

  /// Resolves an action `iconUrl` to an icon widget.
  ///
  /// Supports the Adaptive Cards 1.6 Fluent-icon reference `icon:<name>`
  /// (e.g. `icon:Send`), resolved via the same [resolveFluentIcon] map the
  /// `Icon` element uses; any other value is loaded as an image URL / data URI.
  /// The icon carries no name of its own: the button's title text announces it.
  Widget _iconWidget(String url, double size) {
    const fluentPrefix = 'icon:';
    if (url.startsWith(fluentPrefix)) {
      final data = resolveFluentIcon(
        url.substring(fluentPrefix.length),
        filled: false,
      );
      if (data != null) {
        return Icon(data, size: size);
      }
    }
    return AdaptiveImageUtils.getImage(url, height: size);
  }
}
