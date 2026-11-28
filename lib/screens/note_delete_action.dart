// lib/screens/note_delete_action.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';

/// Удаление заметки с подтверждением (используется из Dismissible).
///
/// Возвращает:
///   true  — заметка удалена (Dismissible анимирует удаление);
///   false — отмена / ошибка (карточка возвращается на место).
///
/// Оформлено по образцу _confirmDelete из queue_card_widget:
/// AlertDialog со скруглением 20, title/content/actions, красная кнопка.
/// Вынесено из active_object_screen_actions.dart для лимита 180 строк.
Future<bool> deleteNoteWithConfirm({
  required BuildContext context,
  required Note note,
  required VoidCallback onDataChanged,
}) async {
  HapticFeedback.selectionClick();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Удалить заметку?'),
      content: Text(
        'Заметка «${note.content.length > 60 ? '${note.content.substring(0, 60)}…' : note.content}» '
        'будет удалена без возможности восстановления.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Отмена'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Удалить'),
        ),
      ],
    ),
  );

  if (confirmed != true) return false;

  HapticFeedback.mediumImpact();
  final success =
      await (db.delete(db.notes)..where((t) => t.id.equals(note.id))).go() > 0;

  if (success && context.mounted) {
    onDataChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Заметка удалена'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }
  return success;
}