// lib/journal/integration/summary_content_sliver.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../../widgets/summary_header_widget.dart';
import '../../widgets/summary_stats_widget.dart';
import '../../widgets/summary_review_widget.dart';
import '../../widgets/timeline_widget.dart';

/// ✅ НОВОЕ: sliver-обёртка содержимого таба «Итоги» завершённого объекта
/// (спека разд. 1, 2, 11: таб «Итоги» = текущий экран завершённого объекта).
///
/// Обёртка переносит текущее содержимое `SummaryScreen` в `SliverToBoxAdapter`,
/// чтобы встроить его в общий `CustomScrollView` вместе с pinned-сегментом
/// `[Итоги][Журнал]` и контентом Журнала (шаг 25c). Визуально экран «Итогов»
/// не меняется — просто другой контейнер.
///
/// Никакой логики: диалоги и запись в БД — в `SummaryScreen` (`_editRating`,
/// `_editReview`, `_editNote`). Здесь только компоновка.
class SummaryContentSliver extends StatelessWidget {
  final HobbyObject object;
  final List<Note> notes;

  /// Колбэк «Редактировать оценку» (звезда в AppBar — остаётся в SummaryScreen).
  final VoidCallback? onEditRating;

  /// Колбэк «Редактировать рецензию».
  final VoidCallback? onEditReview;

  /// Колбэк тапа по заметке в хронологии.
  final void Function(Note note)? onNoteTap;

  /// Внешний отступ (как в бывшем `SingleChildScrollView`). По умолчанию 16.
  final EdgeInsetsGeometry padding;

  const SummaryContentSliver({
    super.key,
    required this.object,
    required this.notes,
    this.onEditRating,
    this.onEditReview,
    this.onNoteTap,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              object.name,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SummaryHeaderWidget(
              object: object,
              currentRating: object.rating ?? 0,
            ),
            const SizedBox(height: 24),
            SummaryStatsWidget(object: object),
            const SizedBox(height: 24),
            SummaryReviewWidget(
              reviewText: object.reviewText,
              onEdit: onEditReview ?? () {},
            ),
            const SizedBox(height: 24),
            Text(
              'Хронология заметок',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TimelineWidget(
              notes: notes,
              onNoteTap: (note) => onNoteTap?.call(note),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}