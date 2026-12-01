// lib/analytics/widgets/analytics_error_state.dart
import 'package:flutter/material.dart';

/// Мягкое состояние ошибки на экране аналитики.
///
/// ✅ Вынесено из `analytics_screen.dart` при модуляризации:
///通用, переиспользуется в `_Content` / других экранах аналитики.
/// Не путать с обычным ErrorWidget — это «человеческое» сообщение
/// без стектрейса и назиданий.
///
/// 🍬 Пряниковый тон: «попробуй ещё раз», без «Ошибка!», без красного.
///
/// 📐 Заложено на расширение: добавить `onRetry` (кнопка «Повторить»)
/// и `customMessage` — опциональные параметры, старые вызовы
/// не переписываются.
class AnalyticsErrorState extends StatelessWidget {
  const AnalyticsErrorState({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(
          Icons.auto_awesome_outlined,
          size: 40,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          'Не получилось обновить аналитику — попробуй ещё раз',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}