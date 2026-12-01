import 'package:flutter/material.dart';

class TaskCategoryTokens {
  TaskCategoryTokens._();

  static const List<String> categories = [
    'General',
    'Work',
    'Study',
    'Personal',
    'Health',
  ];

  // Colors mapped 1:1 with frontend/src/Feature6/lib/taskCategories.ts
  static const Map<String, Color> categoryColors = {
    'Health': Color(0xFF6BE38F), // 138°
    'Study': Color(0xFF5FC0EE), // 199°
    'Work': Color(0xFFB79DE5), // 262°
    'Personal': Color(0xFFF286BC), // 330°
    'General': Color(0xFF9B93B8), // Neutral
  };

  // Fallbacks for custom user categories
  static const List<Color> fallbacks = [
    Color(0xFFF0A93B),
    Color(0xFFFB9A54),
    Color(0xFF5AD9B0),
    Color(0xFFF4718A),
    Color(0xFFD08BE8),
  ];

  static Color getColor(String category) {
    if (categoryColors.containsKey(category)) {
      return categoryColors[category]!;
    }
    final index = category.hashCode.abs() % fallbacks.length;
    return fallbacks[index];
  }
}