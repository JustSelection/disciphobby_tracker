// lib/multitasking/widgets/carousel_indicators.dart
import 'package:flutter/material.dart';

/// Индикаторы карусели активных объектов.
///
/// ✅ count <= dotsThreshold → точки ПО ЦЕНТРУ (как было изначально).
///   При <= 10 точек влезают на любой экран, скролл не нужен.
/// ✅ count > dotsThreshold → компактный вид «текущий / всего»
///   (при 30+ объектах точки уходили вправо до бесконечности).
class CarouselIndicators extends StatelessWidget {
  final int count;
  final int currentIndex;

  /// Порог, после которого переключаемся на компактный вид.
  final int dotsThreshold;

  const CarouselIndicators({
    super.key,
    required this.count,
    required this.currentIndex,
    this.dotsThreshold = 10,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 1) return const SizedBox.shrink();

    final theme = Theme.of(context);

    // Много объектов — компактный вид «N / M».
    if (count > dotsThreshold) {
      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${currentIndex + 1} / $count',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    // Немного объектов — точки ПО ЦЕНТРУ (как было изначально).
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == currentIndex ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i == currentIndex
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
              ),
            ),
        ],
      ),
    );
  }
}