import 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';
import 'package:flutter_adaptive_cards_fs/src/additional.dart';
import 'package:flutter_adaptive_cards_fs/src/security/inherited_security_policy.dart';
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
    final icon = resolvedIconUrl == null
        ? null
        : _iconWidget(
            resolvedIconUrl,
            iconPlacement == 'aboveTitle' ? 24 : 36,
          );

    Widget theButton;
    if (icon == null) {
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
            icon,
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      );
    } else {
      theButton = ElevatedButton.icon(
        onPressed: onPressed,
        style: buttonStyle,
        icon: icon,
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
  /// Returns null when the URI policy denies [url].
  Widget? _iconWidget(String url, double size) {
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
    return AdaptiveImageUtils.getDecorativeImage(
      url,
      height: size,
      uriPolicy: InheritedAdaptiveCardSecurityPolicy.uriPolicyOf(context),
    );
  }
}
