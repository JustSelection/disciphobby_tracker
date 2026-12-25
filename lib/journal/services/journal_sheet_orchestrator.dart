// lib/journal/services/journal_sheet_orchestrator.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../screens/journal_editor_sheet.dart';
import '../screens/journal_note_sheet.dart';
import '../screens/journal_note_actions_sheet.dart';
import '../screens/journal_section_editor_sheet.dart';
import '../screens/journal_section_manager_sheet.dart';
import 'journal_repository.dart';
import 'journal_tab_handlers.dart';

/// ✅ НОВОЕ: оркестратор шитов Журнала.
///
/// 5 статических методов открытия шитов + `duplicateNote`. Родитель
/// (шаг 24/25 — `active_object_screen` / `summary_screen`) вызывает эти
/// методы из колбэков `JournalTabContent` (16c-2b).
///
/// Порядок открытия и защита:
/// - `openEditor` — ОБЯЗАТЕЛЬНО `ensureInbox` перед показом (иначе
///   `sections` может быть пуст, редактор упадёт на `sections.first`).
///   Перечитываем `sections` из репо — на случай изменений.
/// - `openNoteSheet` / `openNoteActions` — тоже перечитываем `sections`
///   (актуальные для чипов и мета-сетки).
/// - Колбэк `onEdit` в `note_sheet` / `note_actions` вызывает
///   `openEditor` с `editing: note`. Колбэк `onMore` в `note_sheet` →
///   `openNoteActions`.
///
/// ⚠️ `journal_note_sheet.dart` (18c) в текущей версии кнопки футера
/// вызывает колбэк БЕЗ `Navigator.pop()`. Значит, при переходе
/// `note_sheet → editor` или `note_sheet → actions_sheet` лист чтения
/// останется открыт под новым листом. Исправляется отдельным шагом —
/// мод 18c (pop перед колбэком). `note_actions_sheet` (19) — уже с
/// `_popAndCall`, там всё корректно.
///
/// `duplicateNote`: копируем `type`/`body`/`title`/`tags`/`isSpoiler`/
/// `isReminder`. НЕ копируем `isPinned` (иначе 2 закреплённых) и
/// `isCompleted` (копия — новая, не выполнена). `order` генерится
/// в `createNote` (maxOrder+1).
class JournalSheetOrchestrator {
  JournalSheetOrchestrator._();

  /// Открыть редактор заметки (создание или редактирование).
  /// `ensureInbox` + актуальные sections + `showJournalEditorSheet`.
  static Future<void> openEditor(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
    JournalNote? editing,
    int? preselectedSectionId,
    JournalNoteType? preselectedType,
  }) async {
    final repo = JournalRepository(db);
    await repo.ensureInbox(objectId);
    final sections = await repo.getSectionsByObject(objectId);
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

  /// Открыть лист чтения заметки. `onEdit` → openEditor;
  /// `onMore` → openNoteActions.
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
      onMore: () => openNoteActions(
        context, db: db, objectId: objectId, note: note,
      ),
    );
  }

  /// Открыть меню действий над заметкой (спека разд. 5, «⋯»).
  /// `onMove` — null (перенос — фаза 2). `onDelete` — handlers с undo-тостом.
  static Future<void> openNoteActions(
    BuildContext context, {
    required AppDatabase db,
    required int objectId,
    required JournalNote note,
  }) async {
    final repo = JournalRepository(db);
    final handlers = JournalTabHandlers(repo);
    await showJournalNoteActionsSheet(
      context,
      db: db,
      note: note,
      onEdit: () => openEditor(
        context, db: db, objectId: objectId, editing: note,
      ),
      onDuplicate: () => duplicateNote(repo: repo, note: note),
      onDelete: () => handlers.deleteNote(context, note),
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