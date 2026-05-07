import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mood_items.dart';
import '../effects/mood_effect_layer.dart';
import '../models/mood_item.dart';
import '../widgets/mood_card.dart';
import '../widgets/mood_message.dart';

class MoodSelectPage extends StatefulWidget {
  const MoodSelectPage({super.key});

  @override
  State<MoodSelectPage> createState() => _MoodSelectPageState();
}

class _MoodSelectPageState extends State<MoodSelectPage>
    with TickerProviderStateMixin {
  static const _displayDuration = Duration(seconds: 10);
  static const _fadeDuration = Duration(seconds: 2);
  static const _restoreDuration = Duration(seconds: 2);

  late final AnimationController _effectController;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  MoodItem? _selectedMood;
  bool _showMessage = false;
  bool _isFadingOut = false;
  bool _isRestoringInitial = false;
  Timer? _messageTimer;
  Timer? _autoFadeTimer;
  Timer? _clearAfterFadeTimer;
  Timer? _restoreDoneTimer;

  @override
  void initState() {
    super.initState();
    _effectController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 8), weight: 12),
      TweenSequenceItem(tween: Tween<double>(begin: 8, end: -7), weight: 12),
      TweenSequenceItem(tween: Tween<double>(begin: -7, end: 6), weight: 12),
      TweenSequenceItem(tween: Tween<double>(begin: 6, end: -4), weight: 14),
      TweenSequenceItem(tween: Tween<double>(begin: -4, end: 3), weight: 14),
      TweenSequenceItem(tween: Tween<double>(begin: 3, end: -2), weight: 14),
      TweenSequenceItem(tween: Tween<double>(begin: -2, end: 0), weight: 22),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _cancelScheduledTransitions();
    _effectController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _cancelScheduledTransitions() {
    _messageTimer?.cancel();
    _autoFadeTimer?.cancel();
    _clearAfterFadeTimer?.cancel();
    _restoreDoneTimer?.cancel();
  }

  void _selectMood(MoodItem mood) {
    HapticFeedback.lightImpact();
    _cancelScheduledTransitions();
    _effectController.stop();
    _shakeController.stop();

    setState(() {
      _selectedMood = mood;
      _showMessage = mood.type != MoodType.restless;
      _isFadingOut = false;
      _isRestoringInitial = false;
    });

    if (mood.type == MoodType.restless) {
      _shakeController.forward(from: 0);
      _messageTimer = Timer(const Duration(milliseconds: 3200), () {
        if (mounted && _selectedMood?.type == MoodType.restless) {
          setState(() => _showMessage = true);
        }
      });
    }

    _effectController.duration = _durationFor(mood.type);
    _effectController.repeat(reverse: mood.type == MoodType.angry);
    _autoFadeTimer = Timer(_displayDuration, _startAutoFade);
  }

  void _startAutoFade() {
    if (!mounted || _selectedMood == null) {
      return;
    }

    setState(() => _isFadingOut = true);

    _clearAfterFadeTimer = Timer(_fadeDuration, () {
      if (!mounted) {
        return;
      }

      _effectController.stop();
      _shakeController.stop();

      setState(() {
        _selectedMood = null;
        _showMessage = false;
        _isFadingOut = false;
        _isRestoringInitial = true;
      });

      _restoreDoneTimer = Timer(_restoreDuration, () {
        if (mounted) {
          setState(() => _isRestoringInitial = false);
        }
      });
    });
  }

  Duration _durationFor(MoodType type) {
    return switch (type) {
      MoodType.happy => const Duration(seconds: 7),
      MoodType.sad => const Duration(seconds: 9),
      MoodType.restless => const Duration(seconds: 4),
      MoodType.angry => const Duration(milliseconds: 1400),
      MoodType.calm => const Duration(seconds: 11),
      MoodType.tired => const Duration(seconds: 12),
    };
  }

  @override
  Widget build(BuildContext context) {
    final mood = _selectedMood;
    final gradient = mood?.gradient ??
        const [Color(0xFFFFF8F2), Color(0xFFFFECEF), Color(0xFFFFFDF9)];
    final isNight = mood?.type == MoodType.tired;

    return Scaffold(
      body: AnimatedContainer(
        duration: _isRestoringInitial
            ? _restoreDuration
            : const Duration(milliseconds: 580),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(
                child: IgnorePointer(child: DecorativeTreeLayer()),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _shakeAnimation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                        mood?.type == MoodType.restless
                            ? _shakeAnimation.value
                            : 0,
                        0,
                      ),
                      child: child,
                    );
                  },
                  child: _MoodContent(
                    selectedMood: mood,
                    isRestoringInitial: _isRestoringInitial,
                    isNight: isNight,
                    onSelect: _selectMood,
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedOpacity(
                  duration: _fadeDuration,
                  curve: Curves.easeInOut,
                  opacity: mood == null || _isFadingOut ? 0 : 1,
                  child: MoodEffectLayer(
                    mood: mood,
                    animation: _effectController,
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedOpacity(
                        duration: _fadeDuration,
                        curve: Curves.easeInOut,
                        opacity:
                            mood == null || !_showMessage || _isFadingOut ? 0 : 1,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 420),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: mood == null || !_showMessage
                              ? const SizedBox.shrink()
                              : MoodMessage(
                                  key: ValueKey(mood.type),
                                  mood: mood,
                                  isNight: isNight,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DecorativeTreeLayer extends StatelessWidget {
  const DecorativeTreeLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DecorativeTreePainter(),
      size: Size.infinite,
    );
  }
}

class _DecorativeTreePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    _drawTree(
      canvas,
      base: Offset(size.width * 0.095, size.height * 0.92),
      scale: size.shortestSide * 0.00115,
      lean: -0.10,
    );
    _drawTree(
      canvas,
      base: Offset(size.width * 0.905, size.height * 0.92),
      scale: size.shortestSide * 0.00118,
      lean: 0.10,
      mirror: true,
    );
  }

  void _drawTree(
    Canvas canvas, {
    required Offset base,
    required double scale,
    required double lean,
    bool mirror = false,
  }) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(mirror ? -scale : scale, scale);
    canvas.rotate(lean);

    final trunkPaint = Paint()
      ..color = const Color(0xFFD7A18A).withOpacity(0.18)
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final leafPaint = Paint()
      ..color = const Color(0xFF9AC8B6).withOpacity(0.16)
      ..style = PaintingStyle.fill;
    final leafPaintWarm = Paint()
      ..color = const Color(0xFFF2B8C6).withOpacity(0.13)
      ..style = PaintingStyle.fill;

    final trunk = Path()
      ..moveTo(0, 0)
      ..cubicTo(-8, -70, 10, -140, 0, -215)
      ..cubicTo(-5, -260, 12, -300, 22, -338);
    canvas.drawPath(trunk, trunkPaint);

    _branch(canvas, trunkPaint, Offset(4, -115), Offset(-78, -178));
    _branch(canvas, trunkPaint, Offset(8, -165), Offset(86, -230));
    _branch(canvas, trunkPaint, Offset(12, -228), Offset(-58, -294));
    _branch(canvas, trunkPaint, Offset(18, -282), Offset(72, -340));

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-84, -186), width: 92, height: 62),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(90, -238), width: 112, height: 76),
      leafPaintWarm,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-60, -304), width: 104, height: 74),
      leafPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(78, -350), width: 92, height: 64),
      leafPaintWarm,
    );
    canvas.drawCircle(const Offset(10, -388), 66, leafPaint);
    canvas.drawCircle(const Offset(-42, -366), 52, leafPaintWarm);

    canvas.restore();
  }

  void _branch(Canvas canvas, Paint paint, Offset start, Offset end) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(
        (start.dx + end.dx) / 2,
        start.dy - 26,
        end.dx,
        end.dy,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DecorativeTreePainter oldDelegate) => false;
}

class _MoodContent extends StatelessWidget {
  const _MoodContent({
    required this.selectedMood,
    required this.isRestoringInitial,
    required this.isNight,
    required this.onSelect,
  });

  final MoodItem? selectedMood;
  final bool isRestoringInitial;
  final bool isNight;
  final ValueChanged<MoodItem> onSelect;

  @override
  Widget build(BuildContext context) {
    final textColor = isNight ? Colors.white : const Color(0xFF3F3A3A);
    final subTextColor =
        isNight ? Colors.white.withOpacity(0.72) : const Color(0xFF8D8585);

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            22,
            32,
            22,
            selectedMood == null ? 24 : 132,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 56,
                maxWidth: 520,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '今天的心情是什么颜色？',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.22,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '选一个最靠近你的心情吧',
                    style: TextStyle(
                      color: subTextColor,
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 22),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: moodItems.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.55,
                    ),
                    itemBuilder: (context, index) {
                      final mood = moodItems[index];
                      return MoodCard(
                        mood: mood,
                        selected: selectedMood?.type == mood.type,
                        effectsActive: selectedMood != null,
                        isRestoringInitial: isRestoringInitial,
                        onTap: () => onSelect(mood),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
