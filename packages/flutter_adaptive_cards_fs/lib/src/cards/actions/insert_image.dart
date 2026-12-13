import 'package:flutter_adaptive_cards_fs/src/adaptive_mixins.dart';
import 'package:flutter_adaptive_cards_fs/src/cards/actions/icon_button.dart';
import 'package:flutter_adaptive_cards_fs/src/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

///
/// https://adaptivecards.io/explorer/Action.InsertImage.html
///
/// Renders `Action.InsertImage` as an elevated button (stub implementation).
class AdaptiveActionInsertImage({
  @override required final Map<String, dynamic> adaptiveMap,
}) extends StatefulWidget with AdaptiveElementWidgetMixin {
  /// Creates an `Action.InsertImage` widget from [adaptiveMap].
  this : super(key: generateAdaptiveWidgetKey(adaptiveMap)) {
    id = loadId(adaptiveMap);
  }

  @override
  late final String id;

  @override
  AdaptiveActionInsertImageState createState() =>
      AdaptiveActionInsertImageState();
}

/// State for [AdaptiveActionInsertImage].
class AdaptiveActionInsertImageState extends State<AdaptiveActionInsertImage>
    with AdaptiveActionMixin, AdaptiveElementMixin, ProviderScopeMixin {
  @override
  Widget build(BuildContext context) {
    return IconButtonAction(
      adaptiveMap: adaptiveMap,
      onTapped: (BuildContext context) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Action.InsertImage triggered (Not fully implemented)',
            ),
          ),
        );
      },
    );
  }
}
