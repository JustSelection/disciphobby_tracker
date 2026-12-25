// lib/journal/screens/journal_editor_actions.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../services/journal_repository.dart';
import '../services/journal_undo_service.dart';

/// ✅ НОВОЕ: логика сохранения и удаления заметки из листа редактора
/// (шаг 17d-4). Вынесено, чтобы `journal_editor_sheet.dart` уместился
/// в 180 строк.
///
/// Две операции:
/// - `save` — создать или обновить заметку (по `editing != null`).
///   Возвращает id сохранённой заметки.
/// - `delete` — удалить заметку + undo-тост «Заметка удалена · Отменить»
///   (5 сек, спека разд. 5). Возвращает true, если удалилось.
///
/// Все поля сохраняются как есть (trim уже сделан вызывающим). Пустые
/// `title`/`tags`: update → `''` (перезаписать старое значение),
/// create → `null` («нет поля»). Для UI эквивалентно — карточка (шаг 9)
/// проверяет `title != null && title!.isNotEmpty`.
///
/// ⚠️ Про `updateNote`: `JournalRepository.updateNote` (шаг 5) принимает
/// `String? title` и при `null` оставляет поле как есть (`Value.absent`).
/// Поэтому при обновлении передаём `title`/`tags` всегда как строку
/// (возможно пустую) — так мы можем «очистить» заголовок/теги.
/// `createNote` наоборот — при пустой строке сохраняем `null`.
class JournalEditorActions {
  JournalEditorActions._();

  /// Сохранить заметку (create или update). Возвращает id.
  static Future<int> save({
    required AppDatabase db,
    required int objectId,
    required int sectionId,
    required JournalNoteType type,
    required String body,
    required String title,
    required String tags,
    required bool isPinned,
    required bool isReminder,
    required bool isSpoiler,
    JournalNote? editing,
  }) async {
    final repo = JournalRepository(db);
    if (editing != null) {
      await repo.updateNote(
        editing.id,
        sectionId: sectionId,
        type: type,
        body: body,
        title: title, // '' допустимо — «нет заголовка» для UI
        tags: tags,   // '' допустимо
        isPinned: isPinned,
        isReminder: isReminder,
        isSpoiler: isSpoiler,
      );
      return editing.id;
    }
    return repo.createNote(
      objectId: objectId,
      sectionId: sectionId,
      type: type,
      body: body,
      title: title.isEmpty ? null : title,
      tags: tags.isEmpty ? null : tags,
      isPinned: isPinned,
      isReminder: isReminder,
      isSpoiler: isSpoiler,
    );
  }

  /// Удалить заметку + undo-тост. Возвращает true, если удалено.
  ///
  /// Undo-тост показываем до pop'а листа (вызывающий вызовет `pop` сразу
  /// после `delete`). `ScaffoldMessenger.maybeOf(context)` найдёт root
  /// messenger, пока контекст ещё жив.
  static Future<bool> delete(
    BuildContext context,
    AppDatabase db,
    JournalNote note,
  ) async {
    final repo = JournalRepository(db);
    final removed = await repo.deleteNoteReturning(note.id);
    if (removed == null) return false;
    if (context.mounted) {
      JournalUndoService.showDeleted(context, onUndo: () async {
        await repo.restoreNote(removed);
      });
    }
    return true;
  }
}