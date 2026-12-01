// lib/analytics/widgets/analytics_section_header.dart
import 'package:flutter/material.dart';

/// Заголовок секции на экране аналитики.
///
/// ✅ Вынесен из `analytics_screen.dart` при модуляризации:
///通用, используется в `_Content` (и в будущем — на других экранах
/// аналитики). Не путать с `SettingsSectionHeader` — там
/// `titleMedium bold` + иконка, здесь компактнее и без иконки.
///
/// 📐 Заложено на расширение: добавить `subtitle`, `icon` —
/// опциональные параметры, старые вызовы не переписываются.
class AnalyticsSectionHeader extends StatelessWidget {
  final String title;

  const AnalyticsSectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}