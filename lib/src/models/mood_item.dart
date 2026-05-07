import 'package:flutter/material.dart';

enum MoodType {
  happy,
  sad,
  restless,
  angry,
  calm,
  tired,
}

class MoodItem {
  const MoodItem({
    required this.type,
    required this.label,
    required this.emoji,
    required this.description,
    required this.message,
    required this.messageColor,
    required this.gradient,
    required this.accent,
  });

  final MoodType type;
  final String label;
  final String emoji;
  final String description;
  final String message;
  final Color messageColor;
  final List<Color> gradient;
  final Color accent;
}
