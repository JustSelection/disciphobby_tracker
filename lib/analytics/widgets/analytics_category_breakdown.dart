// lib/analytics/widgets/analytics_category_breakdown.dart
import 'package:flutter/material.dart';

import '../../widgets/stat_card_widget.dart';
import '../models/analytics_snapshot.dart';
import 'analytics_bar_chart.dart';

/// Блок аналитики «по категориям».
///
/// ✅ FIX (шаг 9): в `_CategoryCard` сетка 2×2 вместо Row из трёх плиток.
/// «Завершено» больше не сползает на следующую строку; добавлена
/// 4-я плитка «Активных» (`category.active`) для симметрии.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ:
///  - [StatCardWidget] (lib/widgets/stat_card_widget.dart) — 4 ключевые
///    цифры (объекты / заметки / завершено / активных). Не дублируем стиль.
///  - [AnalyticsBarChart] — мини-полоса «завершено от общего» на категорию.
///
/// 🍬 Философия «пряников»: пустое состояние — мягкое, без назиданий.
/// Цвета — из темы (`primary`), никакого красного/оранжевого.
///
/// 📐 Заложено на расширение: добавить [onTap] на карточку категории
/// (переход в детали) — опциональный параметр, старые вызовы не сломаются.
class AnalyticsCategoryBreakdown extends StatelessWidget {
  final List<CategoryAnalytics> categories;

  const AnalyticsCategoryBreakdown({
    super.key,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const _CategoryBreakdownEmpty();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < categories.length; i++) ...[
          _CategoryCard(category: categories[i]),
          if (i != categories.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Одна карточка категории: заголовок + 4 цифры (2×2) + мини-прогресс.
class _CategoryCard extends StatelessWidget {
  final CategoryAnalytics category;

  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Заголовок: emoji + название.
          Row(
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // ✅ FIX: Сетка 2×2 — 4 плитки, чтобы «Завершено» не сползало.
          // Верхний ряд: Объектов / Заметок.
          Row(
            children: [
              Expanded(
                child: StatCardWidget(
                  label: 'Объектов',
                  value: '${category.objects}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatCardWidget(
                  label: 'Заметок',
                  value: '${category.notes}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8), // ✅ отступ между рядами
          // Нижний ряд: Завершено / Активных.
          Row(
            children: [
              Expanded(
                child: StatCardWidget(
                  label: 'Завершено',
                  value: '${category.completed}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                // ✅ 4-я плитка для симметрии. `category.active` уже есть
                // в модели `CategoryAnalytics` (поле active).
                child: StatCardWidget(
                  label: 'Активных',
                  value: '${category.active}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Мини-полоса прогресса: завершено от всех объектов категории.
          // Если объектов 0 — AnalyticsBarChart сам покажет пустую полосу
          // (защита от деления на 0 внутри виджета).
          AnalyticsBarChart(
            items: [
              BarChartItem(
                label: 'Прогресс категории',
                value: category.completed,
              ),
            ],
            maxValue: category.objects,
            showValues: false,
            barHeight: 8,
            animationDuration: const Duration(milliseconds: 500),
          ),
        ],
      ),
    );
  }
}

/// Пустое состояние блока категорий.
///
/// 🍬 Мягкий тон: «место для первой категории», без «нет данных» /
/// «пусто» / назиданий.
class _CategoryBreakdownEmpty extends StatelessWidget {
  const _CategoryBreakdownEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 32,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 8),
          Text(
            'Пока пусто — здесь будет аналитика по категориям',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}