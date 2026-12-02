// lib/analytics/widgets/analytics_settings_section.dart
import 'package:flutter/material.dart';

import '../../database/app_database.dart';
import '../../widgets/settings_section_header.dart'; // ✅ общий заголовок секций
import '../screens/analytics_screen.dart';
import 'beta_badge.dart'; // ✅ плашка «beta»

/// Секция «Аналитика» в настройках.
///
/// ✅ По варианту А: принимает [db] в конструкторе — изоляция слоёв,
/// аналитика не тянет глобальные переменные из `main.dart`.
///
/// ✅ FIX 1: заголовок приведён к общему стилю секций настроек —
/// вместо кастомного `Padding + Text(titleSmall)` теперь
/// [SettingsSectionHeader] (как в «Геймификации» / «Биометрии»):
/// та же иконка слева, `titleMedium + bold`, отступ `SizedBox(8)`.
/// Справа — [BetaBadge], маркер экспериментальной фичи.
///
/// ✅ FIX 2: subtitle получил тот же стиль, что у соседних секций —
/// `bodySmall` + `outline` (серый, мелкий). Раньше был `bodyMedium`
/// по умолчанию (тёмный, крупнее) — из-за этого подпись «выбивалась».
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ:
///  - паттерн оформления секций настроек (карточка + ListTile),
///    как в `settings_screen.dart`;
///  - [AnalyticsScreen] (шаг 8/11) — навигация по тапу.
///
/// 🍬 Пряниковый тон: subtitle про «что есть», не про «что упущено».
///
/// 📐 Заложено на расширение (B2): сюда же добавится переключатель
/// «Геймификация вкл/выкл» — отдельным ListTile в этой же карточке,
/// сигнатура секции не поменяется.
class AnalyticsSettingsSection extends StatelessWidget {
  final AppDatabase db;

  const AnalyticsSettingsSection({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ✅ Общий заголовок секции + beta-бейдж (было: кастомный Text).
        const SettingsSectionHeader(
          title: 'Аналитика',
          icon: Icons.insights_outlined,
          trailing: BetaBadge(),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: Icon(
              Icons.insights_outlined,
              color: theme.colorScheme.primary,
            ),
            title: const Text('Открыть аналитику'),
            // ✅ FIX 2: тот же стиль subtitle, что у «Геймификации» /
            // «Биометрии» / «Данных» — мелкий серый, не дефолтный тёмный.
            subtitle: Text(
              'Твой прогресс, мысли и категории',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AnalyticsScreen(db: db),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}