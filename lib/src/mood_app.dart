import 'package:flutter/material.dart';

import 'pages/mood_select_page.dart';

class MoodApp extends StatelessWidget {
  const MoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mood App',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF6A7B8),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8F2),
        fontFamilyFallback: const ['PingFang SC', 'Microsoft YaHei', 'Arial'],
      ),
      home: const MoodSelectPage(),
    );
  }
}
