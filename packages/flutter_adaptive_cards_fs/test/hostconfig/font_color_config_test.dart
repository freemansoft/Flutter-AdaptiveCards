import 'dart:convert';
import 'dart:io';

import 'package:flutter_adaptive_cards_fs/src/hostconfig/font_color_config.dart';
import 'package:flutter_adaptive_cards_fs/src/hostconfig/theme_color_fallbacks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('FontColorConfig should deserialize correctly from JSON', () {
    final file = File('test/hostconfig/font_color_config.json');
    final jsonString = file.readAsStringSync();
    final Map<String, dynamic> jsonMap =
        json.decode(jsonString) as Map<String, dynamic>;

    final config = FontColorConfig.fromJson(jsonMap);

    expect(config.defaultColor, const Color(0xFF123456));
    expect(config.subtleColor, const Color(0xB2654321));
  });

  test(
    'FontColorConfig should use theme-derived defaults when JSON is empty',
    () {
      final themeDefaults = ThemeColorFallbacks(
        ThemeData(),
      ).foregroundColors.defaultColor;
      final config = FontColorConfig.fromJson({});

      expect(config.defaultColor, themeDefaults.defaultColor);
      expect(config.subtleColor, themeDefaults.subtleColor);
    },
  );
}
