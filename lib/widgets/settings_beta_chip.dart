// lib/widgets/settings_beta_chip.dart
import 'package:flutter/material.dart';

/// Компактная метка «beta» для заголовков секций настроек.
///
/// ✅, не завязано на «аналитику» или «геймификацию».
/// Используется:
///  - `analytics_settings_section.dart` (заголовок «Аналитика»);
///  - `gamification_settings_section.dart` (заголовок «Геймификация»);
///  - в будущем — любые экспериментальные секции.
///
/// Встраивается через `SettingsSectionHeader.trailing` (см. правку
/// `settings_section_header.dart` следующим шагом).
///
/// 📐 Заложено на расширение:
///  - [label] — параметр (по умолчанию 'beta'); можно 'alpha', 'preview';
///  - [color] — опциональный акцент; по умолчанию `colorScheme.primary`.
///
/// 🍬 Пряниковый тон: нейтрально-мягкий (не красный «опасно»), просто
/// «это бета».
class SettingsBetaChip extends StatelessWidget {
  final String label;
  final Color? color;

  const SettingsBetaChip({
    super.key,
    this.label = 'beta',
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: accent,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}