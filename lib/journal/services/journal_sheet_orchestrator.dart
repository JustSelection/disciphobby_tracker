// lib/journal/services/journal_sheet_orchestrator.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../screens/journal_editor_sheet.dart';
import '../screens/journal_note_sheet.dart';
import '../screens/journal_note_actions_sheet.dart';
import '../screens/journal_section_editor_sheet.dart';
import '../screens/journal_section_manager_sheet.dart';
// ✅ НОВОЕ (2/9): лист «Перенести в раздел» (шаг 1/9).
import '../screens/journal_move_note_sheet.dart';
import 'journal_repository.dart';
import 'journal_tab_handlers.dart';

/// ✅ НОВОЕ: оркестратор шитов Журнала.
///
/// 5 статических методов открытия шитов + `duplicateNote`. Родитель
/// (шаг 24/25 — `active_object_screen` / `summary_screen`) вызывает эти
/// методы из колбэков `JournalTabContent` (16c-2b).
///
/// ✅ ИЗМЕНЕНО (2/9):
/// - `openEditor` — `ensureInbox` теперь только если `sections.isEmpty`
///   (фикс: Inbox пересоздавался постоянно, даже когда у пользователя
///   есть свои разделы). Если у объекта 0 разделов — Inbox создаётся
///   (иначе редактор упадёт на `sections.first`); если разделы есть —
///   Inbox не навязывается.
/// - `openNoteSheet` / `openNoteActions` — добавлен `onMove`, открывает
///   `showJournalMoveNoteSheet` (шаг 1/9). Перенос — в пределах объекта
///   (спека разд. 9, «В этом объекте»). Кросс-объектный — фаза 2.
/// - `_handleMove` — выбор раздела → `repo.updateNote(sectionId)` +
///   SnackBar «Перенесено в «X»».
///
/// `duplicateNote`: копируем `type`/`body`/`title`/`tags`/`isSpoiler`/
/// `isReminder`. НЕ копируем `isPinned` (иначе 2 закреплённых) и
/// `isCompleted` (копия — новая, не выполнена). `order` генерится
/// в `createNote` (maxOrder+1).
class JournalSheetOrchestrator {
  JournalSheetOrchestrator._();

  /// Открыть редактор заметки (создание или редактирование).
  ///
  /// ✅ ИЗМЕНЕНО (2/9): `ensureInbox` — ТОЛЬКО если у объекта нет ни
  /// одного раздела. Фикс бага: Inbox пересоздавался при каждом
  /// открытии редактора, даже если пользователь его удалил (у него
  /// есть свои разделы) — бесило и рассеивало внимание.
  static Future<void> openEditor(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
    JournalNote? editing,
    int? preselectedSectionId,
    JournalNoteType? preselectedType,
  }) async {
    final repo = JournalRepository(db);
    // ✅ Читаем sections ДО ensureInbox — если что-то уже есть, Inbox не нужен.
    var sections = await repo.getSectionsByObject(objectId);
    if (sections.isEmpty) {
      await repo.ensureInbox(objectId);
      sections = await repo.getSectionsByObject(objectId);
    }
    if (!context.mounted) return;
    await showJournalEditorSheet(
      context,
      db: db,
      objectId: objectId,
      sections: sections,
      editing: editing,
      preselectedSectionId: preselectedSectionId,
      preselectedType: preselectedType,
    );
  }

  /// Открыть лист чтения заметки.
  /// `onEdit` → openEditor; `onMore` → openNoteActions;
  /// `onMove` → _handleMove (✅ НОВОЕ, 2/9).
  static Future<void> openNoteSheet(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
    required JournalNote note,
  }) async {
    final repo = JournalRepository(db);
    final sections = await repo.getSectionsByObject(objectId);
    if (!context.mounted) return;
    await showJournalNoteSheet(
      context,
      db: db,
      note: note,
      sections: sections,
      onEdit: () => openEditor(
        context, db: db, objectId: objectId, editing: note,
      ),
      // ✅ НОВОЕ (2/9): перенос в другой раздел (в пределах объекта).
      onMove: () => _handleMove(
        context,
        db: db,
        objectId: objectId,
        note: note,
        sections: sections,
      ),
      onMore: () => openNoteActions(
        context, db: db, objectId: objectId, note: note,
      ),
    );
  }

  /// Открыть меню действий над заметкой (спека разд. 5, «⋯»).
  /// `onMove` → _handleMove (✅ НОВОЕ, 2/9). `onDelete` — handlers с undo.
  static Future<void> openNoteActions(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
    required JournalNote note,
  }) async {
    final repo = JournalRepository(db);
    final handlers = JournalTabHandlers(repo);
    final sections = await repo.getSectionsByObject(objectId);
    if (!context.mounted) return;
    await showJournalNoteActionsSheet(
      context,
      db: db,
      note: note,
      onEdit: () => openEditor(
        context, db: db, objectId: objectId, editing: note,
      ),
      // ✅ НОВОЕ (2/9): перенос в другой раздел.
      onMove: () => _handleMove(
        context,
        db: db,
        objectId: objectId,
        note: note,
        sections: sections,
      ),
      onDuplicate: () => duplicateNote(repo: repo, note: note),
      onDelete: () => handlers.deleteNote(context, note),
    );
  }

  /// ✅ НОВОЕ (2/9): «Перенести в раздел» (в пределах объекта).
  ///
  /// Открывает `showJournalMoveNoteSheet` (шаг 1/9). При выборе:
  /// - `repo.updateNote(note.id, sectionId: newId)`;
  /// - SnackBar «Перенесено в «X»» (имя раздела — из `sections`).
  ///
  /// Если пользователь отменил или выбрал тот же раздел — ничего.
  /// Undo-тост не показывается (перенос не деструктивен — спека разд. 9).
  static Future<void> _handleMove(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
    required JournalNote note,
    required List<JournalSection> sections,
  }) async {
    final newSectionId = await showJournalMoveNoteSheet(
      context,
      sections: sections,
      currentSectionId: note.sectionId,
    );
    if (newSectionId == null || newSectionId == note.sectionId) return;

    // Имя целевого раздела — для SnackBar.
    String targetName = '';
    for (final s in sections) {
      if (s.id == newSectionId) {
        targetName = s.name;
        break;
      }
    }

    final repo = JournalRepository(db);
    await repo.updateNote(note.id, sectionId: newSectionId);

    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          targetName.isEmpty
              ? 'Перенесено'
              : 'Перенесено в «$targetName»',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Дублировать заметку: копируем содержимое, не копируем pinned/completed.
  static Future<void> duplicateNote({
    required JournalRepository repo,
    required JournalNote note,
  }) {
    return repo.createNote(
      objectId: note.objectId,
      sectionId: note.sectionId,
      type: note.type,
      body: note.body,
      title: note.title,
      tags: note.tags,
      isPinned: false,
      isReminder: note.isReminder,
      isSpoiler: note.isSpoiler,
    );
  }

  /// Открыть редактор раздела (создание / редактирование).
  static Future<void> openSectionEditor(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
    JournalSection? editing,
  }) {
    return showJournalSectionEditorSheet(
      context, db: db, objectId: objectId, editing: editing,
    );
  }

  /// Открыть управление разделами («⚙» в рейле).
  static Future<void> openSectionManager(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
  }) {
    return showJournalSectionManagerSheet(
      context, db: db, objectId: objectId,
    );
  }
}