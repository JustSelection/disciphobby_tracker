// lib/widgets/settings_section_header.dart
import 'package:flutter/material.dart';

/// Заголовок секции на экране настроек.
///
/// ✅ [trailing] — опциональный виджет справа от заголовка (например,
/// [BetaBadge] для экспериментальных секций). Дефолт `null` —
/// виджет выглядит байт-в-байт как раньше, старые вызовы
/// `SettingsSectionHeader(title:, icon:)` не меняются.
class SettingsSectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  /// ✅ Опциональный виджет справа (badge/кнопка). Если `null` — не рисуется.
  final Widget? trailing;

  const SettingsSectionHeader({
    super.key,
    required this.title,
    required this.icon,
    this.trailing, // ✅ новое поле, опционально — обратная совместимость
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        // ✅ beta/бейдж справа от заголовка; при null — ничего не меняется
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}