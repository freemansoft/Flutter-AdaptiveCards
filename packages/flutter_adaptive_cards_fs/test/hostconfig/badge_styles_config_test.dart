import 'dart:convert';
import 'dart:io';

import 'package:flutter_adaptive_cards_fs/src/hostconfig/badge_styles_config.dart';
import 'package:flutter_adaptive_cards_fs/src/hostconfig/theme_color_fallbacks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('BadgeStylesConfig', () {
    test('should deserialize correctly from JSON', () {
      final file = File('test/hostconfig/badge_styles_config.json');
      final jsonString = file.readAsStringSync();
      final Map<String, dynamic> jsonMap =
          json.decode(jsonString) as Map<String, dynamic>;

      final config = BadgeStylesConfig.fromJson(jsonMap);

      expect(
        config.filled.backgroundColors.defaultColor.defaultColor,
        const Color(0xFF111111),
      );
      expect(
        config.filled.foregroundColors.accent.defaultColor,
        const Color(0xFF222222),
      );

      expect(
        config.tint.backgroundColors.good.defaultColor,
        const Color(0xFF333333),
      );
      expect(
        config.tint.foregroundColors.warning.defaultColor,
        const Color(0xFF444444),
      );
    });

    test('should use theme-derived defaults when JSON is empty', () {
      final themeDefaults = ThemeColorFallbacks(ThemeData()).foregroundColors;
      final config = BadgeStylesConfig.fromJson({});

      expect(
        config.filled.backgroundColors.defaultColor.defaultColor,
        themeDefaults.defaultColor.defaultColor,
      );
      expect(
        config.tint.foregroundColors.defaultColor.defaultColor,
        themeDefaults.defaultColor.defaultColor,
      );
    });
  });
}
