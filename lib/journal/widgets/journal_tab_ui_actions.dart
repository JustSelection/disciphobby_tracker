// lib/journal/widgets/journal_tab_ui_actions.dart
import 'package:flutter/material.dart';
import '../models/journal_toolbar_types.dart';
import '../services/journal_tab_handlers.dart';
import 'journal_save_view_dialog.dart';
import '../../database/app_database.dart';

/// ✅ НОВОЕ: UI-действия таба «Журнал» — диалоги и операции, требующие
/// `BuildContext`. Вынесены из `journal_tab_content.dart` (16c-2b),
/// чтобы тот уместился в 180 строк.
///
/// Все методы статические, не держат состояния.
class JournalTabUiActions {
  JournalTabUiActions._();

  /// Диалог «Сохранить вид» (14d) → возвращает готовый `JournalSavedView`
  /// (с текущими настройками фильтра/сорта/вида/раздела/поиска).
  ///
  /// Null — отмена / закрытие диалога. Уникальность имени не проверяем
  /// (спека не требует) — родитель (16c-2b) просто добавит в список.
  ///
  /// `id` — `microsecondsSinceEpoch` (монотонно растёт, уникален в рамках
  /// сессии; для персистентности — потом заменим на uuid, если понадобится).
  static Future<JournalSavedView?> saveViewDialog(
    BuildContext context, {
    required JournalFilter filter,
    required JournalSortOption sort,
    required JournalViewMode view,
    required int? sectionId,
    required String query,
  }) async {
    final name = await showJournalSaveViewDialog(context);
    if (name == null) return null;
    return JournalSavedView(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      label: name,
      filter: filter,
      sort: sort,
      view: view,
      sectionId: sectionId,
      query: query,
    );
  }

  /// Reorder заметок в пределах раздела (drag).
  ///
  /// `allNotes` — все заметки объекта (как пришли из потока).
  /// `sectionId` — раздел, внутри которого переставляем.
  /// `oldIndex` / `newIndex` — из `onReorderItem` (шаг 11), уже
  /// скорректированы фреймворком.
  ///
  /// Из `allNotes` отбираем `sectionId`, сортируем по `order` (порядок
  /// ДО drag — именно в этом порядке `ReorderableListView` считает
  /// индексы), передаём в `handlers.reorderNotesInSection`.
  static Future<void> reorder({
    required JournalTabHandlers handlers,
    required List<JournalNote> allNotes,
    required int sectionId,
    required int oldIndex,
    required int newIndex,
  }) {
    final sectionNotes = allNotes
        .where((n) => n.sectionId == sectionId)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return handlers.reorderNotesInSection(
      sectionNotes: sectionNotes,
      oldIndex: oldIndex,
      newIndex: newIndex,
    );
  }
}