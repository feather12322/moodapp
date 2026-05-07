import 'package:flutter/material.dart';

import '../models/mood_item.dart';

class MoodCard extends StatefulWidget {
  const MoodCard({
    required this.mood,
    required this.selected,
    required this.effectsActive,
    required this.isRestoringInitial,
    required this.onTap,
    super.key,
  });

  final MoodItem mood;
  final bool selected;
  final bool effectsActive;
  final bool isRestoringInitial;
  final VoidCallback onTap;

  @override
  State<MoodCard> createState() => _MoodCardState();
}

class _MoodCardState extends State<MoodCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _pressed ? 0.96 : (widget.selected ? 1.04 : 1.0);
    final cardOpacity = widget.effectsActive ? 0.24 : 0.78;
    final contentOpacity = widget.effectsActive ? 0.68 : 1.0;
    final cardColor = const Color(0xFFFFE4EC);
    final restoreDuration = widget.isRestoringInitial
        ? const Duration(seconds: 2)
        : const Duration(milliseconds: 260);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: '选择${widget.mood.label}心情',
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        scale: scale,
        curve: Curves.easeOutBack,
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: restoreDuration,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: cardColor.withOpacity(cardOpacity),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.selected
                    ? widget.mood.accent.withOpacity(
                        widget.effectsActive ? 0.46 : 0.88,
                      )
                    : const Color(0xFFF3DDE2).withOpacity(
                        widget.effectsActive ? 0.34 : 1,
                      ),
                width: widget.selected ? 1.6 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.selected
                      ? widget.mood.accent.withOpacity(
                          widget.effectsActive ? 0.08 : 0.24,
                        )
                      : const Color(0xFFE8B8C2).withOpacity(
                          widget.effectsActive ? 0.04 : 0.16,
                        ),
                  blurRadius: widget.effectsActive ? 8 : (widget.selected ? 20 : 14),
                  spreadRadius: widget.effectsActive ? 0 : (widget.selected ? 2 : 0),
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: AnimatedOpacity(
              duration: restoreDuration,
              curve: Curves.easeOutCubic,
              opacity: contentOpacity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    duration: const Duration(milliseconds: 260),
                    scale: widget.selected ? 1.12 : 1,
                    curve: Curves.easeOutBack,
                    child: MoodIcon(mood: widget.mood),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.mood.label,
                    style: const TextStyle(
                      color: Color(0xFF3F3A3A),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Flexible(
                    child: Text(
                      widget.mood.description,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8D8585),
                        fontSize: 12,
                        height: 1.25,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MoodIcon extends StatelessWidget {
  const MoodIcon({
    required this.mood,
    super.key,
  });

  final MoodItem mood;

  @override
  Widget build(BuildContext context) {
    if (mood.type == MoodType.calm) {
      return const SizedBox(
        width: 40,
        height: 40,
        child: CustomPaint(painter: _CalmFacePainter()),
      );
    }

    return Text(
      mood.emoji,
      style: const TextStyle(fontSize: 38),
    );
  }
}

class _CalmFacePainter extends CustomPainter {
  const _CalmFacePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final facePaint = Paint()..color = const Color(0xFFFFD43B);
    final shadowPaint = Paint()
      ..color = const Color(0xFFD79B00).withOpacity(0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final featurePaint = Paint()
      ..color = const Color(0xFF3F3A3A)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center.translate(0, 1.5), size.width * 0.42, shadowPaint);
    canvas.drawCircle(center, size.width * 0.40, facePaint);

    final leftEye = Path()
      ..moveTo(size.width * 0.29, size.height * 0.39)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.46,
        size.width * 0.43,
        size.height * 0.39,
      );
    final rightEye = Path()
      ..moveTo(size.width * 0.57, size.height * 0.39)
      ..quadraticBezierTo(
        size.width * 0.64,
        size.height * 0.46,
        size.width * 0.71,
        size.height * 0.39,
      );
    final mouth = Path()
      ..moveTo(size.width * 0.36, size.height * 0.61)
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.72,
        size.width * 0.64,
        size.height * 0.61,
      );

    canvas.drawPath(leftEye, featurePaint);
    canvas.drawPath(rightEye, featurePaint);
    canvas.drawPath(mouth, featurePaint);
  }

  @override
  bool shouldRepaint(covariant _CalmFacePainter oldDelegate) => false;
}
