import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/mood_item.dart';

class MoodEffectLayer extends StatelessWidget {
  const MoodEffectLayer({
    required this.mood,
    required this.animation,
    super.key,
  });

  final MoodItem? mood;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    if (mood == null) {
      return const SizedBox.expand();
    }

    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        child: switch (mood!.type) {
          MoodType.happy => FallingEmojiEffect(
              key: const ValueKey('happy'),
              animation: animation,
              emoji: '😊',
            ),
          MoodType.sad => RainEffect(
              key: const ValueKey('sad'),
              animation: animation,
            ),
          MoodType.restless => RestlessGlowEffect(
              key: const ValueKey('restless'),
              animation: animation,
            ),
          MoodType.angry => FireEffect(
              key: const ValueKey('angry'),
              animation: animation,
            ),
          MoodType.calm => LeafEffect(
              key: const ValueKey('calm'),
              animation: animation,
            ),
          MoodType.tired => NightEffect(
              key: const ValueKey('tired'),
              animation: animation,
            ),
        },
      ),
    );
  }
}

class FallingEmojiEffect extends StatelessWidget {
  const FallingEmojiEffect({
    required this.animation,
    required this.emoji,
    super.key,
  });

  final Animation<double> animation;
  final String emoji;

  static const _seeds = [
    _ParticleSeed(0.08, 0.00, 26, 0.08),
    _ParticleSeed(0.22, 0.28, 20, 0.30),
    _ParticleSeed(0.36, 0.10, 28, 0.18),
    _ParticleSeed(0.52, 0.34, 22, 0.50),
    _ParticleSeed(0.68, 0.18, 30, 0.36),
    _ParticleSeed(0.82, 0.42, 24, 0.62),
    _ParticleSeed(0.94, 0.06, 19, 0.74),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                for (final seed in _seeds)
                  Positioned(
                    left: constraints.maxWidth * seed.x +
                        math.sin((animation.value + seed.phase) * math.pi * 4) * 14,
                    top: -54 +
                        constraints.maxHeight *
                            ((animation.value + seed.delay) % 1.0) *
                            0.94,
                    child: Opacity(
                      opacity: 0.28 + (1 - seed.delay) * 0.48,
                      child: Text(emoji, style: TextStyle(fontSize: seed.size)),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class LeafEffect extends StatelessWidget {
  const LeafEffect({
    required this.animation,
    super.key,
  });

  final Animation<double> animation;

  static const _seeds = [
    _ParticleSeed(0.14, 0.02, 26, 0.00),
    _ParticleSeed(0.28, 0.22, 19, 0.20),
    _ParticleSeed(0.48, 0.06, 24, 0.44),
    _ParticleSeed(0.67, 0.30, 18, 0.64),
    _ParticleSeed(0.84, 0.14, 22, 0.80),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CalmGlowPainter(animation.value),
                  ),
                ),
                for (final seed in _seeds)
                  Positioned(
                    left: constraints.maxWidth * seed.x +
                        math.sin((animation.value + seed.phase) * math.pi * 2) * 26,
                    bottom: -40 +
                        constraints.maxHeight *
                            ((animation.value + seed.delay) % 1.0) *
                            0.92,
                    child: Transform.rotate(
                      angle: math.sin((animation.value + seed.phase) * math.pi * 3) * 0.5,
                      child: Text('🍃', style: TextStyle(fontSize: seed.size)),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class FireEffect extends StatelessWidget {
  const FireEffect({
    required this.animation,
    super.key,
  });

  final Animation<double> animation;

  static const _seeds = [
    _ParticleSeed(0.12, 0.0, 28, 0.10),
    _ParticleSeed(0.32, 0.2, 34, 0.30),
    _ParticleSeed(0.52, 0.4, 30, 0.50),
    _ParticleSeed(0.72, 0.1, 36, 0.70),
    _ParticleSeed(0.88, 0.3, 25, 0.90),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _WarmPulsePainter(animation.value),
                  ),
                ),
                for (final seed in _seeds)
                  Positioned(
                    left: constraints.maxWidth * seed.x,
                    top: constraints.maxHeight * (0.52 + seed.delay * 0.22),
                    child: Transform.scale(
                      scale: 0.82 +
                          math.sin((animation.value + seed.phase) * math.pi) * 0.42,
                      child: Text('🔥', style: TextStyle(fontSize: seed.size)),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class NightEffect extends StatelessWidget {
  const NightEffect({
    required this.animation,
    super.key,
  });

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _NightPainter(animation.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class RainEffect extends StatelessWidget {
  const RainEffect({
    required this.animation,
    super.key,
  });

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _RainPainter(animation.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class RestlessGlowEffect extends StatelessWidget {
  const RestlessGlowEffect({
    required this.animation,
    super.key,
  });

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _RestlessPainter(animation.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _ParticleSeed {
  const _ParticleSeed(this.x, this.delay, this.size, this.phase);

  final double x;
  final double delay;
  final double size;
  final double phase;
}

class _RainPainter extends CustomPainter {
  const _RainPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final cloudPaint = Paint()..color = const Color(0xFF9DAFC2).withOpacity(0.35);
    final cloudY = size.height * 0.12;
    canvas.drawCircle(Offset(size.width * 0.32, cloudY + 24), 38, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.43, cloudY + 10), 50, cloudPaint);
    canvas.drawCircle(Offset(size.width * 0.57, cloudY + 24), 42, cloudPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.24, cloudY + 22, size.width * 0.48, 42),
        const Radius.circular(26),
      ),
      cloudPaint,
    );

    final rainPaint = Paint()
      ..color = const Color(0xFF7897B8).withOpacity(0.34)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 28; i++) {
      final x = size.width * ((i * 37 % 100) / 100);
      final phase = (i * 0.073) % 1;
      final y = size.height * ((progress + phase) % 1);
      canvas.drawLine(Offset(x, y), Offset(x - 7, y + 18), rainPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RainPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _NightPainter extends CustomPainter {
  const _NightPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final moonPaint = Paint()..color = const Color(0xFFFFEAB6).withOpacity(0.84);
    final cutPaint = Paint()..color = const Color(0xFF292B4A);
    final moonCenter = Offset(size.width * 0.78, size.height * 0.17);
    canvas.drawCircle(moonCenter, 34, moonPaint);
    canvas.drawCircle(moonCenter.translate(14, -8), 34, cutPaint);

    for (var i = 0; i < 34; i++) {
      final x = size.width * ((i * 29 % 100) / 100);
      final y = size.height * (0.06 + ((i * 47 % 46) / 100));
      final twinkle = 0.35 + math.sin((progress * math.pi * 2) + i) * 0.28;
      final paint = Paint()..color = Colors.white.withOpacity(twinkle.clamp(0.15, 0.72));
      canvas.drawCircle(Offset(x, y), 1.6 + (i % 3) * 0.7, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _NightPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _CalmGlowPainter extends CustomPainter {
  const _CalmGlowPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width * (0.38 + math.sin(progress * math.pi) * 0.08);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.38),
          const Color(0xFF9EDFE0).withOpacity(0.14),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.36),
          radius: radius,
        ),
      );
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.36), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _CalmGlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _WarmPulsePainter extends CustomPainter {
  const _WarmPulsePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFF8E73).withOpacity(0.22 + progress * 0.14),
          const Color(0xFFFFE0D3).withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.56),
          radius: size.width * (0.42 + progress * 0.12),
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.56),
      size.width * (0.42 + progress * 0.12),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _WarmPulsePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _RestlessPainter extends CustomPainter {
  const _RestlessPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1 - progress).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = const Color(0xFFFF9B86).withOpacity(0.18 * alpha)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 5; i++) {
      final top = size.height * (0.18 + i * 0.12);
      final path = Path()..moveTo(size.width * 0.12, top);
      for (var j = 0; j < 8; j++) {
        path.lineTo(
          size.width * (0.12 + j * 0.11),
          top + math.sin(j + progress * math.pi * 8 + i) * 8 * alpha,
        );
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RestlessPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
