// lib/journal/integration/journal_tab_content_factory.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../services/journal_sheet_orchestrator.dart';
import '../widgets/journal_tab_content.dart';

/// ✅ НОВОЕ: фабрика `JournalTabContent` с колбэками → оркестратору шитов.
///
/// Собирает контроллер таба «Журнал» (шаг 16c-2b) с 6 колбэками, каждый
/// из которых вызывает соответствующий метод `JournalSheetOrchestrator`
/// (шаг 22b). Вынесено из `active_object_screen.dart` (24b), чтобы тот
/// уместился в 180 строк.
///
/// Зачем фабрика, а не прямой вызов в build: `JournalTabContent` создаётся
/// один раз (в `initState` родителя) — чтобы при `setState` родителя не
/// пересоздавались closures и не терялось состояние контроллера.
///
/// `context` передаётся в замыкания на момент вызова (тап пользователя) —
/// к этому моменту `BuildContext` уже актуален (виджет жив → Element жив).
/// В `initState` context не читает Theme/MediaQuery — только пробрасывает
/// ссылку, поэтому безопасно вызывать фабрику в `initState`.
class JournalTabContentFactory {
  JournalTabContentFactory._();

  /// Собрать `JournalTabContent` с колбэками к оркестратору шитов.
  ///
  /// - `context` — `BuildContext` родителя (для открытия шитов)
  /// - `db` — `AppDatabase` (передаётся явно — не завязываемся на `main.dart`)
  /// - `objectId` — id активного/завершённого объекта
  /// - `isArchived` — ✅ НОВОЕ (25a): для завершённого объекта (архивный
  ///   режим — бирюзовая плашка вместо «Продолжить», спека разд. 11).
  ///   По умолчанию `false` — старое поведение для активного объекта (24b).
  static Widget build({
    required BuildContext context,
    required AppDatabase db,
    required int objectId,
    bool isArchived = false,
  }) {
    return JournalTabContent(
      db: db,
      objectId: objectId,
      isArchived: isArchived,
      // FAB «＋» на табе «Журнал» / «Первая заметка» в пустом состоянии.
      onNewNote: () => JournalSheetOrchestrator.openEditor(
        context, db: db, objectId: objectId,
      ),
      // «＋» в заголовке секции раздела → редактор с предвыбранным разделом.
      onAddNoteToSection: (s) => JournalSheetOrchestrator.openEditor(
        context, db: db, objectId: objectId, preselectedSectionId: s.id,
      ),
      // Тап по карточке заметки (в списке или в «Продолжить») → лист чтения.
      onNoteTap: (n) => JournalSheetOrchestrator.openNoteSheet(
        context, db: db, objectId: objectId, note: n,
      ),
      // «⋯» на карточке → меню действий (edit/pin/reminder/spoiler/duplicate/delete).
      onNoteMore: (n) => JournalSheetOrchestrator.openNoteActions(
        context, db: db, objectId: objectId, note: n,
      ),
      // «＋» в рейле разделов → редактор нового раздела.
      onNewSection: () => JournalSheetOrchestrator.openSectionEditor(
        context, db: db, objectId: objectId,
      ),
      // «⚙» в рейле разделов → управление разделами.
      onManageSections: () => JournalSheetOrchestrator.openSectionManager(
        context, db: db, objectId: objectId,
      ),
    );
  }
}