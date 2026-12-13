import 'package:accessibility_tools/accessibility_tools.dart';
// widgetbook 3.25 (latest stable) still types MaterialThemeAddon against the
// SDK's ThemeData; only the addon's theme list uses this import.
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart' as legacy show ThemeData;
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;
import 'package:widgetbook_workspace/adaptive_cards_widgetbook_home.dart';

// If this file does not exist yet, it will be generated in build runner
import 'package:widgetbook_workspace/main.directories.g.dart';

// Light/dark themes for the use-case MaterialApp (package:material_ui).
final ThemeData _widgetbookLightTheme = ThemeData.light();
final ThemeData _widgetbookDarkTheme = ThemeData.dark();

// The addon only drives the Light/Dark selector; the appBuilder reads the
// selected brightness and applies the material_ui themes above.
final MaterialThemeAddon _materialThemeAddon = MaterialThemeAddon(
  themes: [
    WidgetbookTheme(name: 'Light', data: legacy.ThemeData.light()),
    WidgetbookTheme(name: 'Dark', data: legacy.ThemeData.dark()),
  ],
);

/// [MaterialApp] sits outside the addon tree, so forward the active theme
/// addon selection via [WidgetbookState] (same [MaterialThemeAddon] uses).
Widget _widgetbookAppBuilder(BuildContext context, Widget child) {
  final state = WidgetbookState.of(context);
  return ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      final groupMap = FieldCodec.decodeQueryGroup(
        state.queryParams[_materialThemeAddon.groupName],
      );
      final selectedTheme = _materialThemeAddon.valueFromQueryGroup(groupMap);
      final isDark = selectedTheme.data.brightness == Brightness.dark;

      return MaterialApp(
        theme: _widgetbookLightTheme,
        darkTheme: _widgetbookDarkTheme,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en', 'US'), Locale('vi', '')],
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Material(child: child)),
      );
    },
  );
}

void main() {
  runApp(const WidgetbookApp());
}

@widgetbook.App()
class const WidgetbookApp({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: directories,
      addons: [
        // DeviceFrame AddOn deprecated in favor of ViewportAddon
        ViewportAddon(Viewports.all),
        // Required for Widgetbook accessibility tooling, exp usage is expected
        // ignore: experimental_member_use
        SemanticsAddon(),
        _materialThemeAddon,
        // Accessibility AddOn deprecated in favor of BuilderAddon/AccessibilityTools
        BuilderAddon(
          name: 'Accessibility',
          // accessibility_tools 2.x builds SDK-Material widgets; the bridge
          // gives them a legacy Theme/Localizations ancestor mapped from the
          // material_ui theme. Remove once accessibility_tools migrates.
          builder: (context, child) =>
              // Temporary migration widget, deprecated by design.
              // ignore: deprecated_member_use
              MaterialUiCompatibilityBridge(
                child: AccessibilityTools(child: child),
              ),
        ),
        AlignmentAddon(),
      ],
      // to see snackbar messages. Maybe should use some other way to do this?
      appBuilder: _widgetbookAppBuilder,
      home: const AdaptiveCardsWidgetbookHome(),
    );
  }
}
