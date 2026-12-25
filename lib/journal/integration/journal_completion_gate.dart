// lib/journal/integration/journal_completion_gate.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../../repositories/note_repository.dart';
import '../services/journal_repository.dart';
import 'journal_completion_modal.dart';

/// ✅ НОВОЕ: гейт завершения объекта с учётом Журнала (спека разд. 10,
/// «Сцена I»).
///
/// Один вызов из `startCompletionFlow` (26b-2, `active_object_screen_actions`):
/// 1. Загружает открытые задачи Журнала + число дневниковых заметок.
/// 2. Показывает модалку `showJournalCompletionModal` (26a): статистика,
///    превью задач, радио-опции (если задачи есть).
/// 3. При отмене → `false` (flow не открывается).
/// 4. При подтверждении → `applyJournalCompletionChoice` (26a) применяет
///    выбор к БД, → `true` (можно открывать `CompletionFlowScreen`).
///
/// Вынесено из `active_object_screen_actions.dart`, чтобы тот уместился в
/// 180 строк. `journal_completion_modal.dart` (26a) не меняется.
///
/// Данные:
/// - `openTasks`: `JournalNote`, `type == task && !isCompleted` (26a ожидает
///   `List<JournalNote>` для превью).
/// - `notesCount`: число дневниковых `Note` (`NoteRepository`).
/// - `daysActive`: `DateTime.now().difference(startDate).inDays`; если
///   `startDate == null` (объект без явного старта) → 0.
Future<bool> runJournalCompletionGate({
  required BuildContext context,
  required AppDatabase db,
  required HobbyObject object,
}) async {
  // ---------- Загрузка данных ----------
  final journalRepo = JournalRepository(db);
  final noteRepo = NoteRepository(db);

  final allJournal = await journalRepo.getNotesByObject(object.id);
  final openTasks = allJournal
      .where((n) => n.type == JournalNoteType.task && !n.isCompleted)
      .toList();

  final diaryNotes = await noteRepo.getNotesByObjectId(object.id);
  final notesCount = diaryNotes.length;

  final startDate = object.startDate;
  final daysActive = startDate == null
      ? 0
      : DateTime.now().difference(startDate).inDays;

  if (!context.mounted) return false;

  // ---------- Модалка ----------
  final choice = await showJournalCompletionModal(
    context,
    openTasksCount: openTasks.length,
    previewTasks: openTasks,
    daysActive: daysActive,
    notesCount: notesCount,
  );

  // Отмена (крестик / тап вне / «Отмена» в диалоге) — flow не открываем.
  if (choice == null) return false;

  // ---------- Применение выбора ----------
  await applyJournalCompletionChoice(
    db: db,
    objectId: object.id,
    choice: choice,
  );

  return true;
}