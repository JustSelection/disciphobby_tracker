// lib/analytics/challenges/widgets/challenge_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/analytics_snack.dart';
import '../models/daily_challenge.dart';

/// Карточка «Челлендж дня».
///
/// ✅ Все данные — из модели [DailyChallenge] (challenges/models/
/// daily_challenge.dart). Чтобы поменять тексты / пул / эмодзи —
/// правится только `daily_challenge.dart`, этот файл не трогается.
///
/// 🍬 Пряниковый тон:
///  - это мягкая подсказка «можно сегодня», НЕ задача со штрафом;
///  - прогресс в MVP не показывается (нет данных «сколько сегодня»);
///  - не выполнил — завтра будет другой, никаких «streak broken».
///
/// 📐 Заложено на расширение (B3):
///  - прогресс `N / target` — когда расширим `AnalyticsSnapshot`
///    полями `todayNotes` / `todayCompleted`, модель уже готова
///    (у [DailyChallenge] есть `metric` / `target`);
///  - кнопка действия («Скрыть на сегодня», «Открыть категорию») —
///    опциональный колбэк `onAction` в конструкторе;
///  - «праздник» при выполнении — сюда же, через тот же `onAction`.
class ChallengeCard extends StatelessWidget {
  final DailyChallenge challenge;

  /// Опциональный колбэк действия. null — только snackbar при тапе.
  final VoidCallback? onAction;

  const ChallengeCard({
    super.key,
    required this.challenge,
    this.onAction,
  });

  void _handleTap(BuildContext context) {
    HapticFeedback.lightImpact();

    // Основной текст — description (одна строка-идея).
    showAnalyticsSnack(context, '${challenge.emoji} ${challenge.description}');

    // Если снаружи передан колбэк — даём возможность сделать что-то ещё
    // (например, скрыть на сегодня, открыть категорию).
    onAction?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => _handleTap(context),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // Приятный «тёплый» акцент — primaryContainer с лёгкой
          // прозрачностью, чтобы отличать челлендж от обычных карточек.
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Emoji челленджа — из модели (меняется в одном месте).
            Text(
              challenge.emoji,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Название + подпись «на сегодня».
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          challenge.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Метка «сегодня» — визуально отделяет челлендж
                      // от остального контента, без отдельного заголовка.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary
                              .withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'сегодня',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    challenge.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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