// lib/utils/color_utils.dart
import 'package:flutter/material.dart';
//هذه الدالة تغير لون appbar و bottomNavigation ياخذو لون اغمق 
Color darken(Color color, [double amount = 0.25]) {
  assert(amount >= 0 && amount <= 1);
  final hsl = HSLColor.fromColor(color);
  final hslDark =
      hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
  return hslDark.toColor();
}
//دوال فيها منطق (حسابات) وتُستخدم لتحويل الألوان: