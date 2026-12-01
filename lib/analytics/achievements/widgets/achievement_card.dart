// lib/analytics/achievements/widgets/achievement_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../widgets/animated_star_widget.dart';
import '../../gamification/services/gamification_service.dart';
import '../../utils/analytics_snack.dart';
import '../../utils/date_format.dart';

/// Карточка одной вехи (достижения).
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ:
///  - [AnimatedStarWidget] (lib/widgets/animated_star_widget.dart) —
///    звёздочка + искры. Без правок, как есть;
///  - [formatShortDate] (utils/date_format.dart) — формат `dd.MM.yyyy`
///    для подписи «открыто <дата>»;
///  - [showAnalyticsSnack] (utils/analytics_snack.dart) —通用 snackbar
///    (clear + floating + длительность).
///
/// ✅ Все тексты и эмодзи — из модели [Achievement]. Чтобы поменять
/// название/описание/порог — правится ТОЛЬКО
/// `achievements/models/achievement.dart`, этот файл не трогается.
///
/// 🍬 Пряниковый тон:
///  - открытая веха — загоревшаяся звезда + «Открыто»;
///  - неоткрытая — прогресс `N / M` (не «осталось M−N»);
///  - snackbar на неоткрытой — прогресс, не «не хватает».
///
/// 📐 Заложено на расширение:
///  - `onTap` — уже опциональный, для будущих действий (детали, share);
///  - кастомные цвета — добавить `Color? accent` в модель, здесь
///    использовать с fallback на `colorScheme.primary`;
///  - «праздник» при разблокировке — тот же `_spark.forward(from: 0)`.
class AchievementCard extends StatefulWidget {
  final AchievementState state;

  /// Опциональный колбэк при тапе (для будущего: открыть детали,
  /// поделиться и т.п.). По умолчанию null — работает только snackbar.
  final VoidCallback? onTap;

  const AchievementCard({
    super.key,
    required this.state,
    this.onTap,
  });

  @override
  State<AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<AchievementCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spark;

  @override
  void initState() {
    super.initState();
    // Один контроллер на карточку — дёшево, живёт с карточкой.
    _spark = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
  }

  @override
  void didUpdateWidget(covariant AchievementCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ✅ Проиграть искры при переходе false → true (первое открытие).
    // При простом рендере (unlocked уже был) — не проигрываем.
    if (!oldWidget.state.unlocked && widget.state.unlocked) {
      _spark.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _spark.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    final a = widget.state.achievement;
    final String message;
    if (widget.state.unlocked) {
      final d = widget.state.firstUnlockedAt;
      message = d != null
          ? '${a.title}: открыто ${formatShortDate(d)}'
          : '${a.title}: открыто';
    } else {
      // Прогресс (не «осталось»), тон — пряниковый.
      message = '${a.title}: ${widget.state.progressText}';
    }

    widget.onTap?.call();

    if (!mounted) return;
    showAnalyticsSnack(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = widget.state.achievement;
    final unlocked = widget.state.unlocked;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unlocked
                ? theme.colorScheme.primary.withValues(alpha: 0.35)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Звёздочка (переиспользуем существующий виджет, без правок).
            // onTap пробрасываем на тот же _handleTap — тап по звезде
            // даёт тот же эффект, что тап по карточке.
            AnimatedStarWidget(
              isLit: unlocked,
              sparkController: _spark,
              onTap: _handleTap,
              starSize: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Emoji + название (оба — из модели, правятся в одном месте).
                  Row(
                    children: [
                      Text(a.emoji, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          a.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    a.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Прогресс-бар. У открытых — заполнен полностью.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: widget.state.progressRatio,
                      minHeight: 4,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.state.progressText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: unlocked
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                      fontWeight:
                          unlocked ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}