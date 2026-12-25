// lib/journal/integration/summary_edit_actions.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/app_database.dart';
import '../../widgets/edit_rating_dialog.dart';

/// ✅ НОВОЕ: статические действия редактирования для `SummaryScreen` (25c-2).
///
/// Точные копии методов `_editRating` / `_editReview` / `_editNote` из
/// бывшего `summary_screen.dart` — логика БАЙТ-В-БАЙТ (HapticFeedback,
/// EditRatingDialog, AlertDialog, Companions, SnackBar). Отличия:
/// - методы статические (класс-неймспейс, не extension);
/// - `db` — параметр (не глобальная переменная из main.dart).
///
/// Вынесено, чтобы `summary_screen.dart` после интеграции Журнала
/// уместился в 180 строк.
class SummaryEditActions {
  SummaryEditActions._();

  /// Редактировать оценку (звезда в AppBar).
  ///
  /// Логика как в бывшем `_editRating`: HapticFeedback → `EditRatingDialog`
  /// → обновление `hobbyObjects.rating` → SnackBar «Оценка обновлена».
  /// Если значение не изменилось — ничего не пишем и не показываем SnackBar.
  static Future<void> editRating(
    BuildContext context,
    AppDatabase db,
    HobbyObject obj,
  ) async {
    HapticFeedback.selectionClick();
    final newRating = await showDialog<int>(
      context: context,
      builder: (ctx) => EditRatingDialog(initialRating: obj.rating ?? 0),
    );
    if (newRating != null && newRating != obj.rating && context.mounted) {
      HapticFeedback.mediumImpact();
      await (db.update(db.hobbyObjects)
            ..where((t) => t.id.equals(obj.id)))
          .write(HobbyObjectsCompanion(
        rating: drift.Value(newRating),
        updatedAt: drift.Value(DateTime.now()),
      ));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Оценка обновлена')),
        );
      }
    }
  }

  /// Редактировать рецензию (`SummaryReviewWidget.onEdit`).
  ///
  /// Логика как в бывшем `_editReview`: `AlertDialog` с TextField
  /// (maxLines: 5, autofocus) → обновление `hobbyObjects.reviewText`
  /// → SnackBar «Рецензия обновлена». Пустой/неизменённый результат —
  /// не пишем (как раньше: `res != null && res != obj.reviewText`).
  static Future<void> editReview(
    BuildContext context,
    AppDatabase db,
    HobbyObject obj,
  ) async {
    final ctrl = TextEditingController(text: obj.reviewText ?? '');
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Рецензия'),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Текст'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (res != null && res != obj.reviewText && context.mounted) {
      await (db.update(db.hobbyObjects)
            ..where((t) => t.id.equals(obj.id)))
          .write(HobbyObjectsCompanion(
        reviewText: drift.Value(res),
        updatedAt: drift.Value(DateTime.now()),
      ));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Рецензия обновлена')),
        );
      }
    }
  }

  /// Редактировать дневниковую заметку (тап в хронологии `TimelineWidget`).
  ///
  /// Логика как в бывшем `_editNote`: `AlertDialog` → обновление
  /// `notes.content`. Пустой или неизменённый результат — не пишем
  /// (как раньше: `res != null && res.isNotEmpty && res != note.content`).
  /// SnackBar не показывается (как и раньше — в `_editNote` его не было).
  static Future<void> editNote(
    BuildContext context,
    AppDatabase db,
    Note note,
  ) async {
    final ctrl = TextEditingController(text: note.content);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Заметка'),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Текст'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (res != null && res.isNotEmpty && res != note.content && context.mounted) {
      await (db.update(db.notes)..where((t) => t.id.equals(note.id)))
          .write(NotesCompanion(
        content: drift.Value(res),
        updatedAt: drift.Value(DateTime.now()),
      ));
    }
  }
}