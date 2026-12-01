// lib/widgets/deferred_unlock_progress.dart
import 'package:flutter/material.dart';
import '../utils/russian_plural.dart';

/// Визуальная шкала прогресса разблокировки отложенного слота.
///
/// ✅ Вынесено из `deferred_locked_widget.dart` при модуляризации.
/// Показывает:
///   - горизонтальную шкалу (`LinearProgressIndicator`) с прогрессом
///     `completed / threshold`;
///   - подпись слева `N / threshold`;
///   - подпись справа `Ещё M объектов` (плюрализация через
///     `pluralObjects`).
///
/// Параметры:
///   - [completed] — сколько уже завершено (clamp в [0, threshold]);
///   - [threshold] — порог разблокировки (>= 1).
///
/// ⚠️ Оба параметра обязательные — виджет通用, не завязан на
/// `kDeferredUnlockThreshold`, переиспользуется для других порогов.
class DeferredUnlockProgress extends StatelessWidget {
  final int completed;
  final int threshold;

  const DeferredUnlockProgress({
    super.key,
    required this.completed,
    required this.threshold,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Защита от некорректных данных: threshold не должен быть < 1,
    // completed — вне [0, threshold].
    final safeThreshold = threshold < 1 ? 1 : threshold;
    final safeCompleted = completed.clamp(0, safeThreshold);
    final remaining = safeThreshold - safeCompleted;
    final progress = safeCompleted / safeThreshold;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$safeCompleted / $safeThreshold',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Ещё $remaining ${pluralObjects(remaining)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ],
    );
  }
}