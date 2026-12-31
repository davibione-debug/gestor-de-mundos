import 'package:flutter/material.dart';

class TipoPoderCores {
  static Color cor(String nome) {
    var hash = 2166136261;
    for (final rune in nome.trim().toLowerCase().runes) {
      hash = ((hash ^ rune) * 16777619) & 0x7fffffff;
    }
    final hue = (hash % 3600) / 10.0;
    final saturation = 0.65 + ((hash >> 12) % 25) / 100.0;
    final lightness = 0.38 + ((hash >> 19) % 15) / 100.0;
    return HSLColor.fromAHSL(1, hue, saturation, lightness).toColor();
  }
}
