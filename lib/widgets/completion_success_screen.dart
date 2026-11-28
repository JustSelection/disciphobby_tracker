// lib/widgets/completion_success_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';

/// Экран успеха ритуала завершения: эмодзи + конфетти + название объекта.
///
/// Вынесен из next_object_step_widget.dart для соблюдения лимита строк.
class CompletionSuccessScreen extends StatelessWidget {
  final AnimationController controller;
  final String emoji;
  final String name;

  const CompletionSuccessScreen({
    super.key,
    required this.controller,
    required this.emoji,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _ConfettiPainter(controller: controller)),
        ),
        Center(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final scale = 0.5 + controller.value * 0.5;
              return Transform.scale(
                scale: scale,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.amber.withValues(alpha: 0.6 * controller.value),
                            Colors.amber.withValues(alpha: 0),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 80)),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Объект завершен!',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final AnimationController controller;
  final List<_ConfettiParticle> _particles = [];
  final Random _random = Random();

  _ConfettiPainter({required this.controller}) {
    for (int i = 0; i < 40; i++) {
      _particles.add(_ConfettiParticle(
        x: _random.nextDouble(),
        startY: -0.1 - _random.nextDouble() * 0.3,
        speed: 0.5 + _random.nextDouble() * 0.5,
        color: [
          Colors.amber,
          Colors.pink,
          Colors.cyan,
          Colors.green,
          Colors.purple
        ][_random.nextInt(5)],
        size: 4 + _random.nextDouble() * 6,
        rotation: _random.nextDouble() * pi * 2,
      ));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final progress = controller.value;
    for (final p in _particles) {
      final y = (p.startY + progress * p.speed * 1.5) * size.height;
      final x = p.x * size.width + sin(progress * 4 + p.rotation) * 20;
      final paint = Paint()
        ..color = p.color.withValues(alpha: 1.0 - progress * 0.5);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * 6 + p.rotation);
      canvas.drawRect(
        Rect.fromLTWH(-p.size / 2, -p.size / 2, p.size, p.size * 0.6),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _ConfettiParticle {
  final double x, startY, speed, rotation, size;
  final Color color;
  _ConfettiParticle({
    required this.x,
    required this.startY,
    required this.speed,
    required this.color,
    required this.size,
    required this.rotation,
  });
}