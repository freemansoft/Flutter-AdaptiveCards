import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:material_ui/material_ui.dart';

/// Widgetbook page for root-card `refresh` with SnackBar feedback on invoke.
class const RefreshDemoPage({super.key}) extends StatelessWidget {
  static const _assetPath = 'lib/samples/v1.4/refresh_demo.json';

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: InheritedAdaptiveCardHandlers(
          onSubmit: (_) {},
          onExecute: (_) {},
          onOpenUrl: (_) {},
          onOpenUrlDialog: (_) {},
          onChange: (_) {},
          onRefresh: (invoke) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'onRefresh: verb=${invoke.verb ?? '(none)'} '
                  'data=${invoke.data}',
                ),
              ),
            );
          },
          child: AdaptiveCardsCanvas.asset(
            assetPath: _assetPath,
            currentUserId: 'demo-user',
            hostConfigs: HostConfigs(),
            showDebugJson: true,
          ),
        ),
      ),
    );
  }
}
