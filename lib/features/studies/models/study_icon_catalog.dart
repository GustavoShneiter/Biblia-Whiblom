import 'package:flutter/material.dart';

class StudyIconCatalog {
  static const List<IconData> icons = [
    Icons.auto_stories,
    Icons.menu_book,
    Icons.church,
    Icons.favorite,
    Icons.shield,
    Icons.lightbulb,
    Icons.water_drop,
    Icons.family_restroom,
  ];

  static IconData fromCodePoint(int codePoint) {
    for (final icon in icons) {
      if (icon.codePoint == codePoint) return icon;
    }
    return Icons.auto_stories;
  }
}
