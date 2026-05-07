import 'package:flutter/material.dart';

import '../models/mood_item.dart';

class MoodMessage extends StatelessWidget {
  const MoodMessage({
    required this.mood,
    required this.isNight,
    super.key,
  });

  final MoodItem mood;
  final bool isNight;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          mood.message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: mood.messageColor,
            fontSize: 19,
            height: 1.4,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
