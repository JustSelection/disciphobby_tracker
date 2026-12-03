// lib/analytics/widgets/beta_badge.dart
import 'package:flutter/material.dart';

/// Маленькая плашка «beta» для экспериментальных пунктов настроек.
///
/// ✅ Используется в секциях «Аналитика» и «Геймификация»
/// (lib/analytics/widgets/analytics_settings_section.dart,
/// lib/analytics/gamification/widgets/gamification_settings_section.dart),
/// чтобы пометить экспериментальные блоки без отдельного флага.
///
/// 🍬 Ненавязчивый тон: спокойный `primaryContainer`, маленький размер,
/// без капса и восклицаний — лишь маркер «экспериментально».
///
/// 📐 Заложено на расширение: если понадобится другой лейбл
/// (`alpha`, `new`) — параметр [label] с дефолтом `'beta'`.
///
/// ✅ Тап по плашке показывает короткое сообщение-подсказку
/// ([message]) через `SnackBar` — поясняет, что фича в тестировании.
class BetaBadge extends StatelessWidget {
  /// Текст бейджа. По умолчанию `'beta'`.
  final String label;

  /// ✅ Текст сообщения при тапе. По умолчанию — предупреждение о тесте.
  final String message;

  const BetaBadge({
    super.key,
    this.label = 'beta',
    this.message = 'Эта функция пока тестируется и требует доработки.',
  });

  /// ✅ Показать SnackBar с [message].
  ///
  /// `clearSnackBars()` — чтобы повторный тап не копил сообщения в очереди,
  /// а сразу заменял текущее свежим.
  void _showMessage(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // ✅ GestureDetector с opaque — вся площадь Container ловит тап,
    // визуальные размеры не меняются (padding/размер шрифта — прежние).
    return GestureDetector(
      onTap: () => _showMessage(context),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
            fontSize: 10,
            height: 1.2,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}