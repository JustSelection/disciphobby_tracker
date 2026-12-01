// lib/widgets/dashed_border_painter.dart
import 'package:flutter/material.dart';

/// Кастомный painter для пунктирной рамки со скруглёнными углами.
///
/// ✅ Вынесено из `deferred_locked_widget.dart` при модуляризации
/// (было приватным `_DashedBorderPainter`). Логика `paint` перенесена
/// байт-в-байт. Публичный — чтобы переиспользовать в других виджетах
/// (например, в будущих «слотах» или карточках статуса).
///
/// Параметры:
///   - [color] — цвет штрихов (обычно `theme.colorScheme.outlineVariant`).
class DashedBorderPainter extends CustomPainter {
  final Color color;

  DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 1.5;
    const dashLength = 6.0;
    const dashGap = 4.0;
    const borderRadius = 20.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(borderRadius),
    );
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0.0, metric.length);
        final extractPath = metric.extractPath(distance, end);
        canvas.drawPath(extractPath, paint);
        distance += dashLength + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}