// lib/screens/summary_screen_actions.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../widgets/edit_rating_dialog.dart';

/// ✅ НОВОЕ (25b): диалоги завершённого объекта, вынесены из
/// `summary_screen.dart` по лимиту 180 строк (паттерн проекта —
/// `active_object_screen_actions.dart`).
///
/// Тела перенесены БАЙТ-В-БАЙТ, изменены только имена (были приватные):
/// `_editRating → editSummaryRating`, `_editReview → editSummaryReview`,
/// `_editNote → editSummaryNote`. Префикс Summary — чтобы не столкнуться
/// с `editNote` из `active_object_screen_actions.dart`.
///
/// Подключение — шаг 25c (summary_screen вызывает эти функции вместо
/// приватных методов). До 25c файл никем не используется — безопасно.

/// Диалог редактирования оценки (звезда в AppBar завершённого объекта).
/// Запись `hobbyObjects.rating` + SnackBar «Оценка обновлена».
Future<void> editSummaryRating(BuildContext context, HobbyObject obj) async {
  HapticFeedback.selectionClick();
  final newRating = await showDialog<int>(
    context: context,
    builder: (ctx) => EditRatingDialog(initialRating: obj.rating ?? 0),
  );
  if (newRating != null && newRating != obj.rating && context.mounted) {
    HapticFeedback.mediumImpact();
    await (db.update(db.hobbyObjects)..where((t) => t.id.equals(obj.id))).write(
      HobbyObjectsCompanion(rating: drift.Value(newRating), updatedAt: drift.Value(DateTime.now())),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Оценка обновлена')));
    }
  }
}

/// Диалог редактирования рецензии. Запись `hobbyObjects.reviewText`
/// + SnackBar «Рецензия обновлена».
Future<void> editSummaryReview(BuildContext context, HobbyObject obj) async {
  final ctrl = TextEditingController(text: obj.reviewText ?? '');
  final res = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Рецензия'),
      content: TextField(controller: ctrl, maxLines: 5, autofocus: true, decoration: const InputDecoration(labelText: 'Текст')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Сохранить')),
      ],
    ),
  );
  if (res != null && res != obj.reviewText && context.mounted) {
    await (db.update(db.hobbyObjects)..where((t) => t.id.equals(obj.id))).write(
      HobbyObjectsCompanion(reviewText: drift.Value(res), updatedAt: drift.Value(DateTime.now())),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Рецензия обновлена')));
    }
  }
}

/// Диалог редактирования заметки дневника (тап по карточке в «Хронологии»).
/// Запись `notes.content`. Без SnackBar — как в оригинале.
Future<void> editSummaryNote(BuildContext context, Note note) async {
  final ctrl = TextEditingController(text: note.content);
  final res = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Заметка'),
      content: TextField(controller: ctrl, maxLines: 5, autofocus: true, decoration: const InputDecoration(labelText: 'Текст')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Сохранить')),
      ],
    ),
  );
  if (res != null && res.isNotEmpty && res != note.content && context.mounted) {
    await (db.update(db.notes)..where((t) => t.id.equals(note.id))).write(
      NotesCompanion(content: drift.Value(res), updatedAt: drift.Value(DateTime.now())),
    );
  }
}