// lib/analytics/widgets/analytics_bar_chart.dart
import 'package:flutter/material.dart';

/// Элемент горизонтальной диаграммы (bar chart).
///
/// ✅ Иммутабельная модель: все поля final. Не завязана на «категории» —
///通用 для любых метрик (статусы, категории, дни недели…).
class BarChartItem {
  final String label;
  final int value;

  /// Эмодзи/иконка слева от подписи (опционально, например '📚').
  final String? leading;

  /// Кастомный цвет бара. null — берётся `colorScheme.primary` из темы.
  final Color? color;

  const BarChartItem({
    required this.label,
    required this.value,
    this.leading,
    this.color,
  });
}

/// Горизонтальная диаграмма на чистом Flutter.
///
/// 🍬 Философия «пряников»: цвета — только из темы (`primary` или
/// явно переданные `tertiary`/`secondary`), БЕЗ красного/оранжевого.
/// Плавное появление бара (400 мс, easeOutCubic) — приятно, ненавязчиво.
///
/// Параметры:
///  - [items]                — строки диаграммы (label + value + опц.);
///  - [maxValue]             — шкала; null — максимум по items (мин. 1);
///  - [barHeight]            — толщина бара, дефолт 10;
///  - [showValues]           — показывать число справа от подписи;
///  - [animationDuration]    — длительность появления, дефолт 400 мс.
///
/// 📐 Заложено на расширение: добавить `subtitle`, `iconData` вместо
/// `leading`, `onTap` — без ломки сигнатуры (все новые — опциональные).
class AnalyticsBarChart extends StatelessWidget {
  final List<BarChartItem> items;
  final int? maxValue;
  final double barHeight;
  final bool showValues;
  final Duration animationDuration;

  const AnalyticsBarChart({
    super.key,
    required this.items,
    this.maxValue,
    this.barHeight = 10,
    this.showValues = true,
    this.animationDuration = const Duration(milliseconds: 400),
  });

  /// Знаменатель шкалы. Защита от деления на 0 и от всех нулей.
  int get _max {
    if (maxValue != null && maxValue! > 0) return maxValue!;
    var m = 0;
    for (final it in items) {
      if (it.value > m) m = it.value;
    }
    return m < 1 ? 1 : m;
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          _BarRow(
            item: items[i],
            maxValue: _max,
            barHeight: barHeight,
            showValues: showValues,
            animationDuration: animationDuration,
          ),
          if (i != items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// Внутренняя строка диаграммы: подпись + значение + бар.
class _BarRow extends StatelessWidget {
  final BarChartItem item;
  final int maxValue;
  final double barHeight;
  final bool showValues;
  final Duration animationDuration;

  const _BarRow({
    required this.item,
    required this.maxValue,
    required this.barHeight,
    required this.showValues,
    required this.animationDuration,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fill = item.color ?? theme.colorScheme.primary;
    final bg = theme.colorScheme.surfaceContainerHighest;
    final progress = (item.value / maxValue).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Подпись + число.
        Row(
          children: [
            if (item.leading != null) ...[
              Text(item.leading!, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (showValues)
              Text(
                '${item.value}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        // Сам бар.
        ClipRRect(
          borderRadius: BorderRadius.circular(barHeight / 2),
          child: SizedBox(
            height: barHeight,
            child: Stack(
              children: [
                // Фон бара.
                Container(color: bg),
                // Заполненная часть, анимируется при первом build
                // и при смене значения (TweenAnimationBuilder сам
                // подхватывает новый `end` и плавно переезжает).
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: animationDuration,
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: Container(color: fill),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}