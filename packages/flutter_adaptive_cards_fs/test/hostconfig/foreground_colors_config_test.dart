import 'dart:convert';
import 'dart:io';

import 'package:flutter_adaptive_cards_fs/src/hostconfig/foreground_colors_config.dart';
import 'package:flutter_adaptive_cards_fs/src/hostconfig/theme_color_fallbacks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ForegroundColorsConfig', () {
    test('should deserialize correctly from JSON', () {
      final file = File('test/hostconfig/foreground_colors_config.json');
      final jsonString = file.readAsStringSync();
      final Map<String, dynamic> jsonMap =
          json.decode(jsonString) as Map<String, dynamic>;

      final config = ForegroundColorsConfig.fromJson(jsonMap);

      expect(config.defaultColor.defaultColor, const Color(0xFF111111));
      expect(config.accent.defaultColor, const Color(0xFF222222));
      expect(config.dark.defaultColor, const Color(0xFF333333));
      expect(config.light.defaultColor, const Color(0xFF444444));
      expect(config.good.defaultColor, const Color(0xFF555555));
      expect(config.warning.defaultColor, const Color(0xFF666666));
      expect(config.attention.defaultColor, const Color(0xFF777777));
    });

    test('should use theme-derived defaults when JSON is empty', () {
      final themeDefaults = ThemeColorFallbacks(ThemeData()).foregroundColors;
      final config = ForegroundColorsConfig.fromJson({});

      expect(
        config.defaultColor.defaultColor,
        themeDefaults.defaultColor.defaultColor,
      );
      expect(
        config.accent.defaultColor,
        themeDefaults.accent.defaultColor,
      );
    });

    test('fontColorConfig should return correct color config', () {
      final config = ForegroundColorsConfig.fromJson({});

      expect(config.fontColorConfig('accent'), config.accent);
      expect(config.fontColorConfig('GOOD'), config.good);
      expect(config.fontColorConfig('unknown'), config.defaultColor);
      expect(config.fontColorConfig(null), config.defaultColor);
    });
  });
}
