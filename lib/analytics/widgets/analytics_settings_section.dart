// lib/analytics/widgets/analytics_settings_section.dart
import 'package:flutter/material.dart';

import '../../database/app_database.dart';
import '../screens/analytics_screen.dart';

/// Секция «Аналитика» в настройках.
///
/// ✅ По варианту А: принимает [db] в конструкторе — изоляция слоёв,
/// аналитика не тянет глобальные переменные из `main.dart`.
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
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Аналитика',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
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
            subtitle: const Text('Твой прогресс, мысли и категории'),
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